/*
# Milestone 4 — Server-authoritative $20 draft gameplay

1. Plain-English summary
   Adds player_round_states, draft_picks, room_reactions and SECURITY DEFINER RPCs
   that deal a shared balanced deck, enforce buy/skip feasibility, auto-fill on
   timeout, and advance the room into Draft Reveal when every player finishes.

2. Apply manually after Milestone 3. Do not auto-apply from the app.

3. Free-tier timeout note
   Supabase free tier has no reliable unattended cron. Clients (especially the
   host) should call finalize_draft_timeouts after phase_ends_at. The RPC is
   idempotent and safe for reconnect/recovery when a browser was offline.
*/

-- ---------------------------------------------------------------------------
-- Tables
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS player_round_states (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  round_id uuid NOT NULL REFERENCES rounds(id) ON DELETE CASCADE,
  room_player_id uuid NOT NULL REFERENCES room_players(id) ON DELETE CASCADE,
  budget_remaining integer NOT NULL DEFAULT 20 CHECK (budget_remaining >= 0 AND budget_remaining <= 20),
  deck jsonb NOT NULL DEFAULT '[]'::jsonb,
  deck_item_ids uuid[] NOT NULL DEFAULT '{}',
  current_card_index integer NOT NULL DEFAULT 0 CHECK (current_card_index >= 0),
  picks_count integer NOT NULL DEFAULT 0 CHECK (picks_count >= 0 AND picks_count <= 5),
  draft_status text NOT NULL DEFAULT 'drafting'
    CHECK (draft_status IN ('drafting', 'completed', 'timeout_completed')),
  draft_title text,
  last_action_id text,
  last_action_at timestamptz,
  completed_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (round_id, room_player_id)
);

CREATE INDEX IF NOT EXISTS player_round_states_round_idx ON player_round_states (round_id);
CREATE INDEX IF NOT EXISTS player_round_states_player_idx ON player_round_states (room_player_id);

CREATE TABLE IF NOT EXISTS draft_picks (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  round_id uuid NOT NULL REFERENCES rounds(id) ON DELETE CASCADE,
  room_player_id uuid NOT NULL REFERENCES room_players(id) ON DELETE CASCADE,
  category_item_id uuid NOT NULL REFERENCES category_items(id),
  slot_index integer NOT NULL CHECK (slot_index >= 0 AND slot_index <= 4),
  price_paid integer NOT NULL CHECK (price_paid >= 1 AND price_paid <= 10),
  item_name text NOT NULL,
  item_family text,
  is_auto_filled boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (round_id, room_player_id, slot_index),
  UNIQUE (round_id, room_player_id, category_item_id)
);

CREATE INDEX IF NOT EXISTS draft_picks_round_player_idx ON draft_picks (round_id, room_player_id);

CREATE TABLE IF NOT EXISTS room_reactions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  room_id uuid NOT NULL REFERENCES rooms(id) ON DELETE CASCADE,
  round_id uuid REFERENCES rounds(id) ON DELETE CASCADE,
  room_player_id uuid NOT NULL REFERENCES room_players(id) ON DELETE CASCADE,
  reaction_key text NOT NULL,
  message text,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS room_reactions_room_created_idx ON room_reactions (room_id, created_at DESC);
CREATE INDEX IF NOT EXISTS room_reactions_round_idx ON room_reactions (round_id, created_at DESC);

ALTER TABLE rounds
  ADD COLUMN IF NOT EXISTS shared_deck jsonb NOT NULL DEFAULT '[]'::jsonb,
  ADD COLUMN IF NOT EXISTS draft_seed text;

ALTER TABLE player_round_states ENABLE ROW LEVEL SECURITY;
ALTER TABLE draft_picks ENABLE ROW LEVEL SECURITY;
ALTER TABLE room_reactions ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON player_round_states FROM anon, authenticated;
REVOKE ALL ON draft_picks FROM anon, authenticated;
REVOKE ALL ON room_reactions FROM anon, authenticated;

GRANT SELECT ON player_round_states TO authenticated;
GRANT SELECT ON draft_picks TO authenticated;
GRANT SELECT ON room_reactions TO authenticated;

-- Own state always; other players' decks/picks only after drafting ends
DROP POLICY IF EXISTS "Own or revealed player round states" ON player_round_states;
CREATE POLICY "Own or revealed player round states"
ON player_round_states FOR SELECT TO authenticated
USING (
  EXISTS (
    SELECT 1 FROM room_players rp
    WHERE rp.id = room_player_id AND rp.user_id = auth.uid() AND rp.is_removed = false
  )
  OR EXISTS (
    SELECT 1 FROM rounds r
    WHERE r.id = round_id
      AND public.is_room_member(r.room_id)
      AND r.status IN ('reveal', 'voting', 'complete')
  )
);

DROP POLICY IF EXISTS "Own or revealed draft picks" ON draft_picks;
CREATE POLICY "Own or revealed draft picks"
ON draft_picks FOR SELECT TO authenticated
USING (
  EXISTS (
    SELECT 1 FROM room_players rp
    WHERE rp.id = room_player_id AND rp.user_id = auth.uid() AND rp.is_removed = false
  )
  OR EXISTS (
    SELECT 1 FROM rounds r
    WHERE r.id = round_id
      AND public.is_room_member(r.room_id)
      AND r.status IN ('reveal', 'voting', 'complete')
  )
);

DROP POLICY IF EXISTS "Members can read room reactions" ON room_reactions;
CREATE POLICY "Members can read room reactions"
ON room_reactions FOR SELECT TO authenticated
USING (public.is_room_member(room_id));

-- ---------------------------------------------------------------------------
-- Pure helpers (feasibility)
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.draft_eligible_prices(
  p_deck jsonb,
  p_from_index integer,
  p_owned_names text[],
  p_owned_families text[]
)
RETURNS integer[]
LANGUAGE plpgsql
STABLE
SET search_path = public
AS $$
DECLARE
  v_card jsonb;
  v_prices integer[] := '{}';
  v_name text;
  v_family text;
  v_price integer;
  i integer;
  v_len integer;
BEGIN
  v_len := jsonb_array_length(COALESCE(p_deck, '[]'::jsonb));
  FOR i IN GREATEST(p_from_index, 0) .. (v_len - 1) LOOP
    v_card := p_deck -> i;
    v_name := v_card ->> 'name';
    v_family := NULLIF(v_card ->> 'family', '');
    v_price := (v_card ->> 'price')::integer;
    IF v_name = ANY (p_owned_names) THEN CONTINUE; END IF;
    IF v_family IS NOT NULL AND v_family = ANY (p_owned_families) THEN CONTINUE; END IF;
    v_prices := array_append(v_prices, v_price);
  END LOOP;
  RETURN v_prices;
END;
$$;

CREATE OR REPLACE FUNCTION public.draft_can_complete(
  p_deck jsonb,
  p_from_index integer,
  p_slots_needed integer,
  p_budget integer,
  p_owned_names text[],
  p_owned_families text[]
)
RETURNS boolean
LANGUAGE plpgsql
STABLE
SET search_path = public
AS $$
DECLARE
  v_prices integer[];
  v_sorted integer[];
  v_sum integer := 0;
  i integer;
BEGIN
  IF p_slots_needed <= 0 THEN RETURN true; END IF;
  IF p_budget < 0 THEN RETURN false; END IF;

  v_prices := public.draft_eligible_prices(p_deck, p_from_index, p_owned_names, p_owned_families);
  IF coalesce(array_length(v_prices, 1), 0) < p_slots_needed THEN
    RETURN false;
  END IF;

  SELECT array_agg(p ORDER BY p)
  INTO v_sorted
  FROM unnest(v_prices) AS p;

  FOR i IN 1 .. p_slots_needed LOOP
    v_sum := v_sum + v_sorted[i];
  END LOOP;

  RETURN v_sum <= p_budget;
END;
$$;

CREATE OR REPLACE FUNCTION public.draft_owned_names(p_round_id uuid, p_room_player_id uuid)
RETURNS text[]
LANGUAGE sql
STABLE
SET search_path = public
AS $$
  SELECT coalesce(array_agg(item_name ORDER BY slot_index), '{}'::text[])
  FROM draft_picks
  WHERE round_id = p_round_id AND room_player_id = p_room_player_id;
$$;

CREATE OR REPLACE FUNCTION public.draft_owned_families(p_round_id uuid, p_room_player_id uuid)
RETURNS text[]
LANGUAGE sql
STABLE
SET search_path = public
AS $$
  SELECT coalesce(array_agg(DISTINCT item_family) FILTER (WHERE item_family IS NOT NULL), '{}'::text[])
  FROM draft_picks
  WHERE round_id = p_round_id AND room_player_id = p_room_player_id;
$$;

CREATE OR REPLACE FUNCTION public.build_shared_draft_deck(p_category_id uuid, p_seed text)
RETURNS jsonb
LANGUAGE plpgsql
STABLE
SET search_path = public
AS $$
DECLARE
  v_cards jsonb := '[]'::jsonb;
  v_row record;
  v_prices integer[];
  v_min5 integer;
  v_count integer;
BEGIN
  SELECT count(*)::integer INTO v_count
  FROM category_items
  WHERE category_id = p_category_id AND is_active = true;

  IF v_count < 12 THEN
    RAISE EXCEPTION 'NO_CATEGORY_ITEMS';
  END IF;

  -- Deterministic-ish order: hash(seed || name) then name
  FOR v_row IN
    SELECT
      ci.id,
      ci.name,
      ci.price,
      ci.description,
      ci.meme_tag,
      ci.family,
      ci.image_url
    FROM category_items ci
    WHERE ci.category_id = p_category_id AND ci.is_active = true
    ORDER BY md5(p_seed || ci.name), ci.name
  LOOP
    v_cards := v_cards || jsonb_build_array(jsonb_build_object(
      'item_id', v_row.id,
      'key', v_row.id::text,
      'name', v_row.name,
      'price', v_row.price,
      'description', coalesce(v_row.description, ''),
      'meme_tag', v_row.meme_tag,
      'family', v_row.family,
      'image_url', v_row.image_url
    ));
  END LOOP;

  SELECT array_agg((c ->> 'price')::integer ORDER BY (c ->> 'price')::integer)
  INTO v_prices
  FROM jsonb_array_elements(v_cards) c;

  IF coalesce(array_length(v_prices, 1), 0) < 5 THEN
    RAISE EXCEPTION 'NO_CATEGORY_ITEMS';
  END IF;

  v_min5 := v_prices[1] + v_prices[2] + v_prices[3] + v_prices[4] + v_prices[5];
  IF v_min5 > 20 THEN
    RAISE EXCEPTION 'CATEGORY_NOT_FEASIBLE';
  END IF;

  RETURN v_cards;
END;
$$;

CREATE OR REPLACE FUNCTION public.draft_contextual_message(p_price integer, p_budget_after integer)
RETURNS text
LANGUAGE sql
IMMUTABLE
AS $$
  SELECT CASE
    WHEN p_price >= 9 THEN 'Bro has expensive taste.'
    WHEN p_budget_after <= 3 THEN 'Financial recovery arc.'
    WHEN p_price <= 2 THEN 'Budget merchant.'
    WHEN p_price >= 7 THEN 'LET HIM COOK.'
    ELSE 'Absolute cinema.'
  END;
$$;

CREATE OR REPLACE FUNCTION public.draft_pick_title(p_budget_remaining integer, p_auto boolean)
RETURNS text
LANGUAGE sql
IMMUTABLE
AS $$
  SELECT CASE
    WHEN p_auto THEN 'Timeout Merchant'
    WHEN p_budget_remaining >= 10 THEN 'Budget Merchant'
    WHEN p_budget_remaining <= 2 THEN 'Financially Unstable'
    ELSE 'Certified Chef'
  END;
$$;

-- ---------------------------------------------------------------------------
-- Insert system reaction (no rate limit)
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.insert_system_reaction(
  p_room_id uuid,
  p_round_id uuid,
  p_room_player_id uuid,
  p_key text,
  p_message text
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  INSERT INTO room_reactions (room_id, round_id, room_player_id, reaction_key, message)
  VALUES (p_room_id, p_round_id, p_room_player_id, p_key, p_message);
END;
$$;

-- ---------------------------------------------------------------------------
-- Auto-fill remaining slots for one player
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.auto_fill_player_draft(
  p_state player_round_states,
  p_as_timeout boolean DEFAULT true
)
RETURNS player_round_states
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_state player_round_states := p_state;
  v_card jsonb;
  v_owned_names text[];
  v_owned_families text[];
  v_idx integer;
  v_len integer;
  v_candidate_idx integer;
  v_price integer;
  v_name text;
  v_family text;
  v_item_id uuid;
  v_found boolean;
  v_next_names text[];
  v_next_families text[];
BEGIN
  IF v_state.draft_status <> 'drafting' THEN
    RETURN v_state;
  END IF;

  v_len := jsonb_array_length(COALESCE(v_state.deck, '[]'::jsonb));

  WHILE v_state.picks_count < 5 LOOP
    v_owned_names := public.draft_owned_names(v_state.round_id, v_state.room_player_id);
    v_owned_families := public.draft_owned_families(v_state.round_id, v_state.room_player_id);
    v_found := false;
    v_candidate_idx := NULL;

    -- Prefer cheapest eligible that keeps draft feasible
    FOR v_idx IN v_state.current_card_index .. (v_len - 1) LOOP
      v_card := v_state.deck -> v_idx;
      v_name := v_card ->> 'name';
      v_family := NULLIF(v_card ->> 'family', '');
      v_price := (v_card ->> 'price')::integer;
      IF v_name = ANY (v_owned_names) THEN CONTINUE; END IF;
      IF v_family IS NOT NULL AND v_family = ANY (v_owned_families) THEN CONTINUE; END IF;
      IF v_price > v_state.budget_remaining THEN CONTINUE; END IF;

      v_next_names := array_append(v_owned_names, v_name);
      IF v_family IS NOT NULL THEN
        v_next_families := array_append(v_owned_families, v_family);
      ELSE
        v_next_families := v_owned_families;
      END IF;

      IF public.draft_can_complete(
        v_state.deck,
        v_idx + 1,
        5 - (v_state.picks_count + 1),
        v_state.budget_remaining - v_price,
        v_next_names,
        v_next_families
      ) THEN
        IF v_candidate_idx IS NULL
           OR v_price < ((v_state.deck -> v_candidate_idx ->> 'price')::integer)
           OR (v_price = ((v_state.deck -> v_candidate_idx ->> 'price')::integer)
               AND v_name < (v_state.deck -> v_candidate_idx ->> 'name')) THEN
          v_candidate_idx := v_idx;
        END IF;
      END IF;
    END LOOP;

    -- Fallback: cheapest eligible that fits budget
    IF v_candidate_idx IS NULL THEN
      FOR v_idx IN v_state.current_card_index .. (v_len - 1) LOOP
        v_card := v_state.deck -> v_idx;
        v_name := v_card ->> 'name';
        v_family := NULLIF(v_card ->> 'family', '');
        v_price := (v_card ->> 'price')::integer;
        IF v_name = ANY (v_owned_names) THEN CONTINUE; END IF;
        IF v_family IS NOT NULL AND v_family = ANY (v_owned_families) THEN CONTINUE; END IF;
        IF v_price > v_state.budget_remaining THEN CONTINUE; END IF;
        IF v_candidate_idx IS NULL
           OR v_price < ((v_state.deck -> v_candidate_idx ->> 'price')::integer) THEN
          v_candidate_idx := v_idx;
        END IF;
      END LOOP;
    END IF;

    IF v_candidate_idx IS NULL THEN
      EXIT;
    END IF;

    v_card := v_state.deck -> v_candidate_idx;
    v_item_id := (v_card ->> 'item_id')::uuid;
    v_name := v_card ->> 'name';
    v_family := NULLIF(v_card ->> 'family', '');
    v_price := (v_card ->> 'price')::integer;

    INSERT INTO draft_picks (
      round_id, room_player_id, category_item_id, slot_index,
      price_paid, item_name, item_family, is_auto_filled
    ) VALUES (
      v_state.round_id, v_state.room_player_id, v_item_id, v_state.picks_count,
      v_price, v_name, v_family, true
    )
    ON CONFLICT DO NOTHING;

    v_state.picks_count := v_state.picks_count + 1;
    v_state.budget_remaining := v_state.budget_remaining - v_price;
    v_state.current_card_index := v_candidate_idx + 1;
    v_found := true;
  END LOOP;

  IF v_state.picks_count >= 5 THEN
    v_state.draft_status := CASE WHEN p_as_timeout THEN 'timeout_completed' ELSE 'completed' END;
    v_state.completed_at := coalesce(v_state.completed_at, now());
    v_state.draft_title := coalesce(
      v_state.draft_title,
      public.draft_pick_title(v_state.budget_remaining, p_as_timeout)
    );
  END IF;

  v_state.updated_at := now();
  UPDATE player_round_states SET
    budget_remaining = v_state.budget_remaining,
    current_card_index = v_state.current_card_index,
    picks_count = v_state.picks_count,
    draft_status = v_state.draft_status,
    draft_title = v_state.draft_title,
    completed_at = v_state.completed_at,
    updated_at = v_state.updated_at
  WHERE id = v_state.id;

  RETURN v_state;
END;
$$;

-- ---------------------------------------------------------------------------
-- Advance round to reveal when everyone is done (or after timeout sweep)
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.try_advance_draft_to_reveal(p_round_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_round rounds%ROWTYPE;
  v_room rooms%ROWTYPE;
  v_active integer;
  v_done integer;
  v_deadline_passed boolean;
BEGIN
  SELECT * INTO v_round FROM rounds WHERE id = p_round_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROUND_NOT_FOUND'; END IF;
  IF v_round.status <> 'drafting' THEN
    SELECT * INTO v_room FROM rooms WHERE id = v_round.room_id;
    RETURN jsonb_build_object('room', to_jsonb(v_room), 'round', to_jsonb(v_round), 'advanced', false);
  END IF;

  SELECT * INTO v_room FROM rooms WHERE id = v_round.room_id FOR UPDATE;

  SELECT count(*)::integer INTO v_active
  FROM room_players
  WHERE room_id = v_room.id AND is_removed = false AND intentionally_left = false;

  SELECT count(*)::integer INTO v_done
  FROM player_round_states prs
  JOIN room_players rp ON rp.id = prs.room_player_id
  WHERE prs.round_id = p_round_id
    AND prs.draft_status IN ('completed', 'timeout_completed')
    AND rp.is_removed = false
    AND rp.intentionally_left = false;

  v_deadline_passed := v_round.phase_ends_at IS NOT NULL AND now() >= v_round.phase_ends_at;

  IF v_done < v_active AND NOT v_deadline_passed THEN
    RETURN jsonb_build_object('room', to_jsonb(v_room), 'round', to_jsonb(v_round), 'advanced', false);
  END IF;

  -- If deadline passed, ensure unfinished drafts are auto-filled first
  IF v_deadline_passed AND v_done < v_active THEN
    PERFORM public.finalize_draft_timeouts(p_round_id);
    SELECT * INTO v_round FROM rounds WHERE id = p_round_id;
    SELECT * INTO v_room FROM rooms WHERE id = v_round.room_id;
    IF v_round.status <> 'drafting' THEN
      RETURN jsonb_build_object('room', to_jsonb(v_room), 'round', to_jsonb(v_round), 'advanced', true);
    END IF;
    SELECT count(*)::integer INTO v_done
    FROM player_round_states prs
    JOIN room_players rp ON rp.id = prs.room_player_id
    WHERE prs.round_id = p_round_id
      AND prs.draft_status IN ('completed', 'timeout_completed')
      AND rp.is_removed = false
      AND rp.intentionally_left = false;
  END IF;

  IF v_done < v_active THEN
    RETURN jsonb_build_object('room', to_jsonb(v_room), 'round', to_jsonb(v_round), 'advanced', false);
  END IF;

  UPDATE rounds SET
    status = 'reveal',
    phase_started_at = now(),
    phase_ends_at = now() + interval '30 seconds'
  WHERE id = p_round_id
  RETURNING * INTO v_round;

  UPDATE rooms SET status = 'reveal', updated_at = now() WHERE id = v_room.id RETURNING * INTO v_room;

  RETURN jsonb_build_object('room', to_jsonb(v_room), 'round', to_jsonb(v_round), 'advanced', true);
END;
$$;

-- ---------------------------------------------------------------------------
-- Rewrite begin_drafting to initialise shared decks
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.begin_drafting(p_round_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_round rounds%ROWTYPE;
  v_room rooms%ROWTYPE;
  v_deck jsonb;
  v_seed text;
  v_player record;
  v_item_ids uuid[];
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;
  SELECT * INTO v_round FROM rounds WHERE id = p_round_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROUND_NOT_FOUND'; END IF;
  IF v_round.status = 'drafting' THEN
    SELECT * INTO v_room FROM rooms WHERE id = v_round.room_id;
    RETURN jsonb_build_object(
      'room', to_jsonb(v_room),
      'round', to_jsonb(v_round),
      'draft_engine_ready', true,
      'message', 'Draft already initialised.'
    );
  END IF;
  IF v_round.status <> 'category_reveal' THEN RAISE EXCEPTION 'REVEAL_NOT_READY'; END IF;
  IF v_round.selected_category_slug IS NULL THEN RAISE EXCEPTION 'NO_CATEGORY_SELECTED'; END IF;

  SELECT * INTO v_room FROM rooms WHERE id = v_round.room_id FOR UPDATE;
  IF v_room.host_user_id <> v_uid
     AND (v_round.reveal_ends_at IS NULL OR now() < v_round.reveal_ends_at) THEN
    RAISE EXCEPTION 'HOST_ONLY';
  END IF;

  IF v_round.selected_category_id IS NULL THEN
    SELECT id INTO v_round.selected_category_id
    FROM categories WHERE slug = v_round.selected_category_slug LIMIT 1;
  END IF;
  IF v_round.selected_category_id IS NULL THEN RAISE EXCEPTION 'NO_CATEGORY_SELECTED'; END IF;

  v_seed := coalesce(v_round.draft_seed, md5(p_round_id::text || coalesce(v_round.selected_category_slug, '')));
  v_deck := public.build_shared_draft_deck(v_round.selected_category_id, v_seed);

  SELECT array_agg((c ->> 'item_id')::uuid)
  INTO v_item_ids
  FROM jsonb_array_elements(v_deck) c;

  IF v_room.no_repeat_categories THEN
    UPDATE rooms SET
      used_category_slugs = array_append(used_category_slugs, v_round.selected_category_slug)
    WHERE id = v_room.id
      AND NOT (v_round.selected_category_slug = ANY (used_category_slugs));
  END IF;

  UPDATE rounds SET
    status = 'drafting',
    selected_category_id = v_round.selected_category_id,
    shared_deck = v_deck,
    draft_seed = v_seed,
    phase_started_at = now(),
    phase_ends_at = now() + make_interval(secs => v_room.draft_timer_seconds)
  WHERE id = p_round_id
  RETURNING * INTO v_round;

  DELETE FROM player_round_states WHERE round_id = p_round_id;
  DELETE FROM draft_picks WHERE round_id = p_round_id;

  FOR v_player IN
    SELECT id FROM room_players
    WHERE room_id = v_room.id AND is_removed = false AND intentionally_left = false
  LOOP
    INSERT INTO player_round_states (
      round_id, room_player_id, budget_remaining, deck, deck_item_ids,
      current_card_index, picks_count, draft_status
    ) VALUES (
      p_round_id, v_player.id, 20, v_deck, coalesce(v_item_ids, '{}'),
      0, 0, 'drafting'
    );
  END LOOP;

  UPDATE rooms SET status = 'drafting', updated_at = now() WHERE id = v_room.id RETURNING * INTO v_room;

  RETURN jsonb_build_object(
    'room', to_jsonb(v_room),
    'round', to_jsonb(v_round),
    'draft_engine_ready', true,
    'message', 'Shared $20 draft decks dealt.'
  );
END;
$$;

-- ---------------------------------------------------------------------------
-- get_draft_state — personalized, hides opponent picks during drafting
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.get_draft_state(p_round_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_round rounds%ROWTYPE;
  v_room rooms%ROWTYPE;
  v_me room_players%ROWTYPE;
  v_state player_round_states%ROWTYPE;
  v_card jsonb;
  v_owned_names text[];
  v_owned_families text[];
  v_can_buy boolean := false;
  v_can_skip boolean := false;
  v_buy_reason text;
  v_skip_reason text;
  v_picks jsonb := '[]'::jsonb;
  v_opponents jsonb := '[]'::jsonb;
  v_reactions jsonb := '[]'::jsonb;
  v_price integer;
  v_name text;
  v_family text;
  v_next_names text[];
  v_next_families text[];
  v_deadline_passed boolean;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;
  SELECT * INTO v_round FROM rounds WHERE id = p_round_id;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROUND_NOT_FOUND'; END IF;
  SELECT * INTO v_room FROM rooms WHERE id = v_round.room_id;
  IF NOT public.is_room_member(v_room.id) THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;

  SELECT * INTO v_me FROM room_players
  WHERE room_id = v_room.id AND user_id = v_uid AND is_removed = false
  LIMIT 1;
  IF NOT FOUND THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;

  SELECT * INTO v_state FROM player_round_states
  WHERE round_id = p_round_id AND room_player_id = v_me.id;
  IF NOT FOUND THEN RAISE EXCEPTION 'DRAFT_NOT_READY'; END IF;

  v_deadline_passed := v_round.phase_ends_at IS NOT NULL AND now() >= v_round.phase_ends_at;

  SELECT coalesce(jsonb_agg(to_jsonb(dp) ORDER BY dp.slot_index), '[]'::jsonb)
  INTO v_picks
  FROM draft_picks dp
  WHERE dp.round_id = p_round_id AND dp.room_player_id = v_me.id;

  v_owned_names := public.draft_owned_names(p_round_id, v_me.id);
  v_owned_families := public.draft_owned_families(p_round_id, v_me.id);

  IF v_state.draft_status = 'drafting' AND NOT v_deadline_passed
     AND v_state.current_card_index < jsonb_array_length(v_state.deck) THEN
    v_card := v_state.deck -> v_state.current_card_index;
    v_price := (v_card ->> 'price')::integer;
    v_name := v_card ->> 'name';
    v_family := NULLIF(v_card ->> 'family', '');

    IF v_state.picks_count >= 5 THEN
      v_buy_reason := 'DRAFT_FULL';
      v_skip_reason := 'DRAFT_FULL';
    ELSIF v_name = ANY (v_owned_names) THEN
      v_buy_reason := 'DUPLICATE_ITEM';
    ELSIF v_family IS NOT NULL AND v_family = ANY (v_owned_families) THEN
      v_buy_reason := 'DUPLICATE_FAMILY';
    ELSIF v_price > v_state.budget_remaining THEN
      v_buy_reason := 'INSUFFICIENT_FUNDS';
    ELSE
      v_next_names := array_append(v_owned_names, v_name);
      IF v_family IS NOT NULL THEN
        v_next_families := array_append(v_owned_families, v_family);
      ELSE
        v_next_families := v_owned_families;
      END IF;
      IF public.draft_can_complete(
        v_state.deck, v_state.current_card_index + 1,
        5 - (v_state.picks_count + 1),
        v_state.budget_remaining - v_price,
        v_next_names, v_next_families
      ) THEN
        v_can_buy := true;
      ELSE
        v_buy_reason := 'FEASIBILITY_BLOCK';
      END IF;
    END IF;

    IF v_state.picks_count < 5 THEN
      IF public.draft_can_complete(
        v_state.deck, v_state.current_card_index + 1,
        5 - v_state.picks_count,
        v_state.budget_remaining,
        v_owned_names, v_owned_families
      ) THEN
        v_can_skip := true;
      ELSE
        v_skip_reason := 'FEASIBILITY_BLOCK';
      END IF;
    END IF;
  END IF;

  SELECT coalesce(jsonb_agg(jsonb_build_object(
    'room_player_id', rp.id,
    'display_name', rp.display_name,
    'avatar', rp.avatar,
    'color_theme', rp.color_theme,
    'picks_count', prs.picks_count,
    'draft_status', prs.draft_status,
    'is_connected', rp.is_connected,
    'is_self', rp.id = v_me.id
  ) ORDER BY rp.joined_at), '[]'::jsonb)
  INTO v_opponents
  FROM player_round_states prs
  JOIN room_players rp ON rp.id = prs.room_player_id
  WHERE prs.round_id = p_round_id
    AND rp.is_removed = false;

  SELECT coalesce(jsonb_agg(jsonb_build_object(
    'id', rr.id,
    'reaction_key', rr.reaction_key,
    'message', rr.message,
    'room_player_id', rr.room_player_id,
    'display_name', rp.display_name,
    'avatar', rp.avatar,
    'created_at', rr.created_at
  ) ORDER BY rr.created_at DESC), '[]'::jsonb)
  INTO v_reactions
  FROM (
    SELECT * FROM room_reactions
    WHERE room_id = v_room.id AND (round_id = p_round_id OR round_id IS NULL)
    ORDER BY created_at DESC
    LIMIT 20
  ) rr
  JOIN room_players rp ON rp.id = rr.room_player_id;

  RETURN jsonb_build_object(
    'room', to_jsonb(v_room),
    'round', jsonb_build_object(
      'id', v_round.id,
      'room_id', v_round.room_id,
      'round_number', v_round.round_number,
      'status', v_round.status,
      'selected_category_id', v_round.selected_category_id,
      'selected_category_slug', v_round.selected_category_slug,
      'phase_started_at', v_round.phase_started_at,
      'phase_ends_at', v_round.phase_ends_at,
      'was_mystery_slice', v_round.was_mystery_slice
      -- shared_deck intentionally omitted from client payload
    ),
    'me', jsonb_build_object(
      'room_player_id', v_me.id,
      'budget_remaining', v_state.budget_remaining,
      'picks_count', v_state.picks_count,
      'current_card_index', v_state.current_card_index,
      'draft_status', v_state.draft_status,
      'draft_title', v_state.draft_title,
      'completed_at', v_state.completed_at,
      'current_card', CASE
        WHEN v_state.draft_status = 'drafting' AND NOT v_deadline_passed THEN v_card
        ELSE NULL
      END,
      'can_buy', v_can_buy,
      'can_skip', v_can_skip,
      'buy_block_reason', v_buy_reason,
      'skip_block_reason', v_skip_reason,
      'picks', v_picks
    ),
    'opponents', v_opponents,
    'reactions', v_reactions,
    'server_time', now(),
    'deadline_passed', v_deadline_passed
  );
END;
$$;

-- ---------------------------------------------------------------------------
-- draft_action — buy | skip with idempotency
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.draft_action(
  p_round_id uuid,
  p_action text,
  p_client_action_id text DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_round rounds%ROWTYPE;
  v_room rooms%ROWTYPE;
  v_me room_players%ROWTYPE;
  v_state player_round_states%ROWTYPE;
  v_card jsonb;
  v_owned_names text[];
  v_owned_families text[];
  v_price integer;
  v_name text;
  v_family text;
  v_item_id uuid;
  v_next_names text[];
  v_next_families text[];
  v_message text;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;
  IF p_action NOT IN ('buy', 'skip') THEN RAISE EXCEPTION 'INVALID_ACTION'; END IF;

  SELECT * INTO v_round FROM rounds WHERE id = p_round_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROUND_NOT_FOUND'; END IF;
  IF v_round.status <> 'drafting' THEN RAISE EXCEPTION 'DRAFT_CLOSED'; END IF;
  IF v_round.phase_ends_at IS NOT NULL AND now() >= v_round.phase_ends_at THEN
    RAISE EXCEPTION 'TIMER_EXPIRED';
  END IF;

  SELECT * INTO v_room FROM rooms WHERE id = v_round.room_id;
  IF NOT public.is_room_member(v_room.id) THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;

  SELECT * INTO v_me FROM room_players
  WHERE room_id = v_room.id AND user_id = v_uid AND is_removed = false
  LIMIT 1;
  IF NOT FOUND THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;

  SELECT * INTO v_state FROM player_round_states
  WHERE round_id = p_round_id AND room_player_id = v_me.id
  FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'DRAFT_NOT_READY'; END IF;

  -- Idempotent replay
  IF p_client_action_id IS NOT NULL AND v_state.last_action_id = p_client_action_id THEN
    RETURN public.get_draft_state(p_round_id) || jsonb_build_object('idempotent', true);
  END IF;

  IF v_state.draft_status <> 'drafting' THEN RAISE EXCEPTION 'DRAFT_ALREADY_COMPLETE'; END IF;
  IF v_state.picks_count >= 5 THEN RAISE EXCEPTION 'DRAFT_FULL'; END IF;
  IF v_state.current_card_index >= jsonb_array_length(v_state.deck) THEN
    RAISE EXCEPTION 'NO_CARD';
  END IF;

  v_card := v_state.deck -> v_state.current_card_index;
  v_owned_names := public.draft_owned_names(p_round_id, v_me.id);
  v_owned_families := public.draft_owned_families(p_round_id, v_me.id);

  IF p_action = 'buy' THEN
    v_price := (v_card ->> 'price')::integer;
    v_name := v_card ->> 'name';
    v_family := NULLIF(v_card ->> 'family', '');
    v_item_id := (v_card ->> 'item_id')::uuid;

    IF v_name = ANY (v_owned_names) THEN RAISE EXCEPTION 'DUPLICATE_ITEM'; END IF;
    IF v_family IS NOT NULL AND v_family = ANY (v_owned_families) THEN
      RAISE EXCEPTION 'DUPLICATE_FAMILY';
    END IF;
    IF v_price > v_state.budget_remaining THEN RAISE EXCEPTION 'INSUFFICIENT_FUNDS'; END IF;

    v_next_names := array_append(v_owned_names, v_name);
    IF v_family IS NOT NULL THEN
      v_next_families := array_append(v_owned_families, v_family);
    ELSE
      v_next_families := v_owned_families;
    END IF;

    IF NOT public.draft_can_complete(
      v_state.deck, v_state.current_card_index + 1,
      5 - (v_state.picks_count + 1),
      v_state.budget_remaining - v_price,
      v_next_names, v_next_families
    ) THEN
      RAISE EXCEPTION 'FEASIBILITY_BLOCK';
    END IF;

    INSERT INTO draft_picks (
      round_id, room_player_id, category_item_id, slot_index,
      price_paid, item_name, item_family, is_auto_filled
    ) VALUES (
      p_round_id, v_me.id, v_item_id, v_state.picks_count,
      v_price, v_name, v_family, false
    );

    v_state.budget_remaining := v_state.budget_remaining - v_price;
    v_state.picks_count := v_state.picks_count + 1;
    v_state.current_card_index := v_state.current_card_index + 1;
    v_message := public.draft_contextual_message(v_price, v_state.budget_remaining);

    PERFORM public.insert_system_reaction(
      v_room.id, p_round_id, v_me.id, 'buy', v_message
    );
  ELSE
    IF NOT public.draft_can_complete(
      v_state.deck, v_state.current_card_index + 1,
      5 - v_state.picks_count,
      v_state.budget_remaining,
      v_owned_names, v_owned_families
    ) THEN
      RAISE EXCEPTION 'FEASIBILITY_BLOCK';
    END IF;
    v_state.current_card_index := v_state.current_card_index + 1;
    v_message := 'Negative aura.';
    PERFORM public.insert_system_reaction(
      v_room.id, p_round_id, v_me.id, 'skip', v_message
    );
  END IF;

  IF v_state.picks_count >= 5 THEN
    v_state.draft_status := 'completed';
    v_state.completed_at := now();
    v_state.draft_title := public.draft_pick_title(v_state.budget_remaining, false);
    PERFORM public.insert_system_reaction(
      v_room.id, p_round_id, v_me.id, 'complete', 'Generational draft.'
    );
  END IF;

  UPDATE player_round_states SET
    budget_remaining = v_state.budget_remaining,
    current_card_index = v_state.current_card_index,
    picks_count = v_state.picks_count,
    draft_status = v_state.draft_status,
    draft_title = v_state.draft_title,
    completed_at = v_state.completed_at,
    last_action_id = coalesce(p_client_action_id, last_action_id),
    last_action_at = now(),
    updated_at = now()
  WHERE id = v_state.id;

  PERFORM public.try_advance_draft_to_reveal(p_round_id);

  RETURN public.get_draft_state(p_round_id) || jsonb_build_object(
    'action', p_action,
    'feed_message', v_message,
    'idempotent', false
  );
END;
$$;

-- ---------------------------------------------------------------------------
-- finalize_draft_timeouts — idempotent recovery / host or any member
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.finalize_draft_timeouts(p_round_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_round rounds%ROWTYPE;
  v_room rooms%ROWTYPE;
  v_state player_round_states%ROWTYPE;
  v_states player_round_states[];
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;
  SELECT * INTO v_round FROM rounds WHERE id = p_round_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROUND_NOT_FOUND'; END IF;

  SELECT * INTO v_room FROM rooms WHERE id = v_round.room_id;
  IF NOT public.is_room_member(v_room.id) THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;

  IF v_round.status <> 'drafting' THEN
    RETURN jsonb_build_object('room', to_jsonb(v_room), 'round', to_jsonb(v_round), 'finalized', 0);
  END IF;

  IF v_round.phase_ends_at IS NOT NULL AND now() < v_round.phase_ends_at THEN
    RAISE EXCEPTION 'TIMER_NOT_EXPIRED';
  END IF;

  FOR v_state IN
    SELECT prs.* FROM player_round_states prs
    JOIN room_players rp ON rp.id = prs.room_player_id
    WHERE prs.round_id = p_round_id
      AND prs.draft_status = 'drafting'
      AND rp.is_removed = false
    FOR UPDATE OF prs
  LOOP
    v_state := public.auto_fill_player_draft(v_state, true);
    PERFORM public.insert_system_reaction(
      v_room.id, p_round_id, v_state.room_player_id, 'timeout', 'Bro is NOT cooking.'
    );
  END LOOP;

  RETURN public.try_advance_draft_to_reveal(p_round_id) || jsonb_build_object('timeout_pass', true);
END;
$$;

-- Recreate try_advance without recursion issues: finalize calls try_advance,
-- try_advance previously called finalize. Break cycle by inlining auto-fill here.
CREATE OR REPLACE FUNCTION public.try_advance_draft_to_reveal(p_round_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_round rounds%ROWTYPE;
  v_room rooms%ROWTYPE;
  v_active integer;
  v_done integer;
  v_deadline_passed boolean;
  v_state player_round_states%ROWTYPE;
BEGIN
  SELECT * INTO v_round FROM rounds WHERE id = p_round_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROUND_NOT_FOUND'; END IF;
  IF v_round.status <> 'drafting' THEN
    SELECT * INTO v_room FROM rooms WHERE id = v_round.room_id;
    RETURN jsonb_build_object('room', to_jsonb(v_room), 'round', to_jsonb(v_round), 'advanced', false);
  END IF;

  SELECT * INTO v_room FROM rooms WHERE id = v_round.room_id FOR UPDATE;
  v_deadline_passed := v_round.phase_ends_at IS NOT NULL AND now() >= v_round.phase_ends_at;

  IF v_deadline_passed THEN
    FOR v_state IN
      SELECT prs.* FROM player_round_states prs
      JOIN room_players rp ON rp.id = prs.room_player_id
      WHERE prs.round_id = p_round_id
        AND prs.draft_status = 'drafting'
        AND rp.is_removed = false
      FOR UPDATE OF prs
    LOOP
      PERFORM public.auto_fill_player_draft(v_state, true);
    END LOOP;
  END IF;

  SELECT count(*)::integer INTO v_active
  FROM room_players
  WHERE room_id = v_room.id AND is_removed = false AND intentionally_left = false;

  SELECT count(*)::integer INTO v_done
  FROM player_round_states prs
  JOIN room_players rp ON rp.id = prs.room_player_id
  WHERE prs.round_id = p_round_id
    AND prs.draft_status IN ('completed', 'timeout_completed')
    AND rp.is_removed = false
    AND rp.intentionally_left = false;

  IF v_done < v_active THEN
    RETURN jsonb_build_object('room', to_jsonb(v_room), 'round', to_jsonb(v_round), 'advanced', false);
  END IF;

  UPDATE rounds SET
    status = 'reveal',
    phase_started_at = now(),
    phase_ends_at = now() + interval '30 seconds'
  WHERE id = p_round_id
  RETURNING * INTO v_round;

  UPDATE rooms SET status = 'reveal', updated_at = now() WHERE id = v_room.id RETURNING * INTO v_room;

  RETURN jsonb_build_object('room', to_jsonb(v_room), 'round', to_jsonb(v_round), 'advanced', true);
END;
$$;

-- ---------------------------------------------------------------------------
-- Player emoji reactions (rate limited)
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.post_draft_reaction(
  p_round_id uuid,
  p_reaction_key text
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_round rounds%ROWTYPE;
  v_room rooms%ROWTYPE;
  v_me room_players%ROWTYPE;
  v_allowed text[] := ARRAY[
    'skull','fire','clown','crying','w','l','aura-up','aura-down','cooked'
  ];
  v_recent integer;
  v_label text;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;
  IF NOT (p_reaction_key = ANY (v_allowed)) THEN RAISE EXCEPTION 'INVALID_REACTION'; END IF;

  SELECT * INTO v_round FROM rounds WHERE id = p_round_id;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROUND_NOT_FOUND'; END IF;
  SELECT * INTO v_room FROM rooms WHERE id = v_round.room_id;
  IF NOT public.is_room_member(v_room.id) THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;

  SELECT * INTO v_me FROM room_players
  WHERE room_id = v_room.id AND user_id = v_uid AND is_removed = false
  LIMIT 1;
  IF NOT FOUND THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;

  SELECT count(*)::integer INTO v_recent
  FROM room_reactions
  WHERE room_player_id = v_me.id
    AND created_at > now() - interval '3 seconds'
    AND reaction_key = ANY (v_allowed);

  IF v_recent > 0 THEN RAISE EXCEPTION 'REACTION_RATE_LIMIT'; END IF;

  v_label := CASE p_reaction_key
    WHEN 'skull' THEN '💀'
    WHEN 'fire' THEN '🔥'
    WHEN 'clown' THEN '🤡'
    WHEN 'crying' THEN '😭'
    WHEN 'w' THEN 'W'
    WHEN 'l' THEN 'L'
    WHEN 'aura-up' THEN 'Aura +1000'
    WHEN 'aura-down' THEN 'Aura -1000'
    WHEN 'cooked' THEN 'Cooked'
    ELSE p_reaction_key
  END;

  INSERT INTO room_reactions (room_id, round_id, room_player_id, reaction_key, message)
  VALUES (v_room.id, p_round_id, v_me.id, p_reaction_key, v_label);

  RETURN public.get_draft_state(p_round_id);
END;
$$;

GRANT EXECUTE ON FUNCTION public.draft_can_complete(jsonb, integer, integer, integer, text[], text[]) TO authenticated;
GRANT EXECUTE ON FUNCTION public.begin_drafting(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_draft_state(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.draft_action(uuid, text, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.finalize_draft_timeouts(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.try_advance_draft_to_reveal(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.post_draft_reaction(uuid, text) TO authenticated;

DO $$
BEGIN
  BEGIN ALTER PUBLICATION supabase_realtime ADD TABLE player_round_states; EXCEPTION WHEN duplicate_object THEN NULL; END;
  BEGIN ALTER PUBLICATION supabase_realtime ADD TABLE draft_picks; EXCEPTION WHEN duplicate_object THEN NULL; END;
  BEGIN ALTER PUBLICATION supabase_realtime ADD TABLE room_reactions; EXCEPTION WHEN duplicate_object THEN NULL; END;
END $$;
