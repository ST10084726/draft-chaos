/*
 # Draft Chaos Gameplay Stability V2.6

 Fixes / rules:
 1. Self-voting allowed (drop draft_votes_no_self; cast_draft_vote accepts self).
 2. No budget reservation on buy/skip — free / auto picks fill remaining slots.
 3. Vote deadline enforced (phase_ends_at); changing a vote does NOT extend it.
 4. Family capacity: auction categories need players*5 items AND unique families.
 5. Vote RLS: during voting members only see own rows; after close, all room votes.
 6. Version probe: arena_rules_version + gameplay_rules_version → 'v2.6'.

 Apply in Supabase SQL Editor after Arena V2.4 / categories V2.5 are in place.
 Wait for the host/operator to apply manually — do not auto-apply from the app.
 Safe to re-run (CREATE OR REPLACE / DROP IF EXISTS / additive only).
 Does not delete historical rounds, bids, picks, votes, or scores.
*/

-- ---------------------------------------------------------------------------
-- Allow self-votes at the table level
-- ---------------------------------------------------------------------------

ALTER TABLE public.draft_votes DROP CONSTRAINT IF EXISTS draft_votes_no_self;

-- ---------------------------------------------------------------------------
-- draft_votes SELECT RLS — hide others' votes while voting is open
-- ---------------------------------------------------------------------------

DROP POLICY IF EXISTS "Members can read draft votes" ON public.draft_votes;
CREATE POLICY "Members can read draft votes"
ON public.draft_votes FOR SELECT TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.rounds r
    WHERE r.id = draft_votes.round_id
      AND public.is_room_member(r.room_id)
      AND (
        -- After voting closed: all room votes are visible
        r.status <> 'voting'
        -- During voting: only the caller's own vote row
        OR EXISTS (
          SELECT 1
          FROM public.room_players rp
          WHERE rp.id = draft_votes.voter_room_player_id
            AND rp.user_id = auth.uid()
            AND rp.is_removed = false
        )
      )
  )
);

-- ---------------------------------------------------------------------------
-- draft_eligible_card_count — remaining unique eligible cards
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.draft_eligible_card_count(
  p_deck jsonb,
  p_from_index integer,
  p_owned_names text[],
  p_owned_families text[]
)
RETURNS integer
LANGUAGE sql
STABLE
SET search_path = public
AS $$
  SELECT coalesce(
    array_length(
      public.draft_eligible_prices(p_deck, p_from_index, p_owned_names, p_owned_families),
      1
    ),
    0
  );
$$;

-- ---------------------------------------------------------------------------
-- draft_can_complete — card-count only (free/auto picks allowed; ignore budget)
-- ---------------------------------------------------------------------------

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
BEGIN
  IF p_slots_needed <= 0 THEN
    RETURN true;
  END IF;

  -- p_budget retained for signature compatibility; free/auto fills mean money
  -- reservation is no longer required.
  RETURN public.draft_eligible_card_count(
    p_deck, p_from_index, p_owned_names, p_owned_families
  ) >= p_slots_needed;
END;
$$;

-- ---------------------------------------------------------------------------
-- auto_fill_player_draft — paid first, then free ($0) fills; no double-deduct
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
  v_price_paid integer;
  v_name text;
  v_family text;
  v_item_id uuid;
  v_free boolean;
  v_inserted integer;
  v_alloc text;
BEGIN
  IF v_state.draft_status <> 'drafting' THEN
    RETURN v_state;
  END IF;

  v_len := jsonb_array_length(COALESCE(v_state.deck, '[]'::jsonb));

  WHILE v_state.picks_count < 5 LOOP
    v_owned_names := public.draft_owned_names(v_state.round_id, v_state.room_player_id);
    v_owned_families := public.draft_owned_families(v_state.round_id, v_state.room_player_id);
    v_candidate_idx := NULL;
    v_free := false;

    -- Pass 1: cheapest eligible that fits remaining budget (no money-reservation check)
    FOR v_idx IN v_state.current_card_index .. (v_len - 1) LOOP
      v_card := v_state.deck -> v_idx;
      v_name := v_card ->> 'name';
      v_family := NULLIF(v_card ->> 'family', '');
      v_price := (v_card ->> 'price')::integer;
      IF v_name = ANY (v_owned_names) THEN CONTINUE; END IF;
      IF v_family IS NOT NULL AND v_family = ANY (v_owned_families) THEN CONTINUE; END IF;
      IF v_price > v_state.budget_remaining THEN CONTINUE; END IF;

      IF v_candidate_idx IS NULL
         OR v_price < ((v_state.deck -> v_candidate_idx ->> 'price')::integer)
         OR (
           v_price = ((v_state.deck -> v_candidate_idx ->> 'price')::integer)
           AND v_name < (v_state.deck -> v_candidate_idx ->> 'name')
         ) THEN
        v_candidate_idx := v_idx;
      END IF;
    END LOOP;

    -- Pass 2: free / auto pick from remaining eligible cards (price_paid = 0)
    IF v_candidate_idx IS NULL THEN
      FOR v_idx IN v_state.current_card_index .. (v_len - 1) LOOP
        v_card := v_state.deck -> v_idx;
        v_name := v_card ->> 'name';
        v_family := NULLIF(v_card ->> 'family', '');
        IF v_name = ANY (v_owned_names) THEN CONTINUE; END IF;
        IF v_family IS NOT NULL AND v_family = ANY (v_owned_families) THEN CONTINUE; END IF;

        IF v_candidate_idx IS NULL
           OR (v_card ->> 'name') < (v_state.deck -> v_candidate_idx ->> 'name') THEN
          v_candidate_idx := v_idx;
        END IF;
      END LOOP;
      IF v_candidate_idx IS NOT NULL THEN
        v_free := true;
      END IF;
    END IF;

    IF v_candidate_idx IS NULL THEN
      EXIT;
    END IF;

    v_card := v_state.deck -> v_candidate_idx;
    v_item_id := (v_card ->> 'item_id')::uuid;
    v_name := v_card ->> 'name';
    v_family := NULLIF(v_card ->> 'family', '');
    v_price := (v_card ->> 'price')::integer;
    v_price_paid := CASE WHEN v_free THEN 0 ELSE v_price END;
    v_alloc := CASE WHEN v_free THEN 'forced' ELSE 'purchased' END;

    INSERT INTO draft_picks (
      round_id, room_player_id, category_item_id, slot_index,
      price_paid, item_name, item_family, is_auto_filled, allocation_kind
    ) VALUES (
      v_state.round_id, v_state.room_player_id, v_item_id, v_state.picks_count,
      v_price_paid, v_name, v_family, true, v_alloc
    )
    ON CONFLICT DO NOTHING;

    GET DIAGNOSTICS v_inserted = ROW_COUNT;

    IF v_inserted > 0 THEN
      v_state.picks_count := v_state.picks_count + 1;
      IF NOT v_free THEN
        v_state.budget_remaining := v_state.budget_remaining - v_price;
      END IF;
      v_state.current_card_index := v_candidate_idx + 1;
    ELSE
      -- Conflict: do not double-deduct; resync pick count and advance past card
      SELECT count(*)::integer INTO v_state.picks_count
      FROM draft_picks
      WHERE round_id = v_state.round_id AND room_player_id = v_state.room_player_id;
      v_state.current_card_index := greatest(v_state.current_card_index, v_candidate_idx + 1);
    END IF;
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
-- get_draft_state — buy without money reservation; skip by card count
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
      -- No draft_can_complete money check — free/auto fills later if needed
      v_can_buy := true;
    END IF;

    IF v_state.picks_count < 5 THEN
      IF public.draft_eligible_card_count(
        v_state.deck,
        v_state.current_card_index + 1,
        v_owned_names,
        v_owned_families
      ) >= (5 - v_state.picks_count) THEN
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
-- draft_action — buy without FEASIBILITY_BLOCK money gate; skip by card count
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

    -- No FEASIBILITY_BLOCK after funds check — free/auto picks may fill later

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
    -- Skip only blocked when not enough unique cards remain after this skip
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
-- begin_draft_voting — 30s deadline (changing votes must not extend it)
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.begin_draft_voting(p_round_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_round rounds%ROWTYPE;
  v_room rooms%ROWTYPE;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;

  SELECT * INTO v_round FROM rounds WHERE id = p_round_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROUND_NOT_FOUND'; END IF;
  SELECT * INTO v_room FROM rooms WHERE id = v_round.room_id FOR UPDATE;
  IF NOT public.is_room_member(v_room.id) THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;

  IF v_round.status = 'voting' THEN
    RETURN public.get_post_draft_state(v_room.id);
  END IF;
  IF v_round.status <> 'reveal' THEN RAISE EXCEPTION 'REVEAL_NOT_READY'; END IF;

  UPDATE rounds SET
    status = 'voting',
    phase_started_at = now(),
    phase_ends_at = now() + interval '30 seconds'
  WHERE id = p_round_id;

  UPDATE rooms SET status = 'voting', updated_at = now() WHERE id = v_room.id;

  RETURN public.get_post_draft_state(v_room.id);
END;
$$;

-- ---------------------------------------------------------------------------
-- cast_draft_vote — self-votes OK; deadline hard close; no deadline extension
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.cast_draft_vote(
  p_round_id uuid,
  p_target_room_player_id uuid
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
  v_target room_players%ROWTYPE;
  v_eligible integer;
  v_cast integer;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;

  SELECT * INTO v_round FROM rounds WHERE id = p_round_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROUND_NOT_FOUND'; END IF;

  IF v_round.status <> 'voting'
     OR (v_round.phase_ends_at IS NOT NULL AND now() > v_round.phase_ends_at) THEN
    RAISE EXCEPTION 'VOTING_CLOSED';
  END IF;

  SELECT * INTO v_room FROM rooms WHERE id = v_round.room_id;
  IF NOT public.is_room_member(v_room.id) THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;

  SELECT * INTO v_me FROM room_players
  WHERE room_id = v_room.id AND user_id = v_uid AND is_removed = false
  LIMIT 1;
  IF NOT FOUND THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;

  -- Self-votes allowed (NO_SELF_VOTE removed)

  SELECT * INTO v_target FROM room_players
  WHERE id = p_target_room_player_id
    AND room_id = v_room.id
    AND is_removed = false
    AND intentionally_left = false;
  IF NOT FOUND THEN RAISE EXCEPTION 'INVALID_VOTE_TARGET'; END IF;

  IF NOT EXISTS (
    SELECT 1 FROM player_round_states
    WHERE round_id = p_round_id AND room_player_id = p_target_room_player_id
  ) THEN
    RAISE EXCEPTION 'INVALID_VOTE_TARGET';
  END IF;

  -- UPSERT on unique voter; updated_at only — does NOT touch phase_ends_at
  INSERT INTO draft_votes (round_id, voter_room_player_id, target_room_player_id)
  VALUES (p_round_id, v_me.id, p_target_room_player_id)
  ON CONFLICT (round_id, voter_room_player_id)
  DO UPDATE SET
    target_room_player_id = EXCLUDED.target_room_player_id,
    updated_at = now();

  SELECT count(*)::integer INTO v_eligible FROM public.active_room_players(v_room.id);
  SELECT count(*)::integer INTO v_cast FROM draft_votes WHERE round_id = p_round_id;

  IF v_cast >= v_eligible AND v_eligible > 0 THEN
    RETURN public.finalize_draft_votes(p_round_id);
  END IF;

  RETURN public.get_post_draft_state(v_room.id);
END;
$$;

-- ---------------------------------------------------------------------------
-- finalize_draft_votes — idempotent scoring; no double-award; zero-vote draw
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.finalize_draft_votes(p_round_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_round rounds%ROWTYPE;
  v_room rooms%ROWTYPE;
  v_player record;
  v_vote_count integer;
  v_spent integer;
  v_rows jsonb := '[]'::jsonb;
  v_sorted jsonb;
  v_place integer;
  v_prev_votes integer;
  v_idx integer := 0;
  v_points integer;
  v_is_winner boolean;
  v_winners uuid[] := ARRAY[]::uuid[];
  v_headline text;
  v_award text;
  v_budget_id uuid;
  v_budget_spent integer;
  v_fraud_id uuid;
  v_min_votes integer;
  v_max_votes integer;
  v_winner_count integer;
  v_is_draw boolean;
  v_entry jsonb;
  v_score_id uuid;
  v_player_count integer;
  v_votes_cast integer;
  v_abstentions integer;
  v_reaction text;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;

  SELECT * INTO v_round FROM rounds WHERE id = p_round_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROUND_NOT_FOUND'; END IF;
  SELECT * INTO v_room FROM rooms WHERE id = v_round.room_id FOR UPDATE;
  IF NOT public.is_room_member(v_room.id) THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;

  -- Idempotent via scoring_applied
  IF v_round.scoring_applied THEN
    RETURN public.get_post_draft_state(v_room.id);
  END IF;

  IF v_round.status NOT IN ('voting', 'reveal') THEN
    IF v_round.status <> 'complete' THEN
      RAISE EXCEPTION 'VOTING_CLOSED';
    END IF;
    RETURN public.get_post_draft_state(v_room.id);
  END IF;

  SELECT count(*)::integer INTO v_votes_cast
  FROM draft_votes WHERE round_id = p_round_id;

  -- Build vote tallies for every active player
  FOR v_player IN SELECT * FROM public.active_room_players(v_room.id) LOOP
    SELECT count(*)::integer INTO v_vote_count
    FROM draft_votes
    WHERE round_id = p_round_id AND target_room_player_id = v_player.id;

    SELECT coalesce(sum(price_paid), 0)::integer INTO v_spent
    FROM draft_picks
    WHERE round_id = p_round_id AND room_player_id = v_player.id;

    v_rows := v_rows || jsonb_build_array(jsonb_build_object(
      'room_player_id', v_player.id,
      'display_name', v_player.display_name,
      'avatar', v_player.avatar,
      'vote_count', v_vote_count,
      'money_spent', v_spent
    ));
  END LOOP;

  v_player_count := coalesce(jsonb_array_length(v_rows), 0);
  v_abstentions := greatest(v_player_count - v_votes_cast, 0);

  -- Placement sort: votes DESC, then room_player_id (NOT money_spent)
  SELECT coalesce(
    jsonb_agg(e ORDER BY (e->>'vote_count')::int DESC, e->>'room_player_id'),
    '[]'::jsonb
  )
  INTO v_sorted
  FROM jsonb_array_elements(v_rows) e;

  v_prev_votes := NULL;
  v_place := 1;
  v_max_votes := -1;
  v_min_votes := 2147483647;

  FOR v_idx IN 0 .. greatest(jsonb_array_length(v_sorted) - 1, -1) LOOP
    v_entry := v_sorted -> v_idx;
    v_vote_count := (v_entry->>'vote_count')::integer;
    IF v_prev_votes IS NULL THEN
      v_place := 1;
    ELSIF v_vote_count < v_prev_votes THEN
      v_place := v_idx + 1;
    END IF;
    v_prev_votes := v_vote_count;
    v_max_votes := greatest(v_max_votes, v_vote_count);
    v_min_votes := least(v_min_votes, v_vote_count);

    v_sorted := jsonb_set(v_sorted, ARRAY[v_idx::text, 'placement'], to_jsonb(v_place), true);
  END LOOP;

  -- Zero votes submitted: everyone gets non-winning consolation points
  IF v_max_votes <= 0 THEN
    v_is_draw := true;
    v_winners := ARRAY[]::uuid[];
    v_winner_count := 0;
    v_headline := 'No votes submitted';
    v_reaction := 'DEMOCRACY IS COOKED';
    v_place := greatest(v_player_count, 4);
    v_points := public.points_for_placement(v_place);

    FOR v_idx IN 0 .. greatest(jsonb_array_length(v_sorted) - 1, -1) LOOP
      v_entry := v_sorted -> v_idx;
      v_sorted := jsonb_set(v_sorted, ARRAY[v_idx::text, 'placement'], to_jsonb(v_place), true);

      v_score_id := NULL;
      INSERT INTO round_scores (
        round_id, room_id, room_player_id, vote_count, placement,
        points_awarded, is_winner, meme_award, money_spent
      ) VALUES (
        p_round_id, v_room.id, (v_entry->>'room_player_id')::uuid,
        (v_entry->>'vote_count')::integer, v_place, v_points, false, NULL,
        (v_entry->>'money_spent')::integer
      )
      ON CONFLICT (round_id, room_player_id) DO NOTHING
      RETURNING id INTO v_score_id;

      IF v_score_id IS NOT NULL THEN
        UPDATE room_players
        SET score = score + v_points
        WHERE id = (v_entry->>'room_player_id')::uuid;
      END IF;
    END LOOP;
  ELSE
    SELECT count(*)::integer INTO v_winner_count
    FROM jsonb_array_elements(v_sorted) e
    WHERE (e->>'placement')::integer = 1;

    v_is_draw := v_winner_count > 1;

    SELECT (e->>'room_player_id')::uuid, (e->>'money_spent')::integer
    INTO v_budget_id, v_budget_spent
    FROM jsonb_array_elements(v_sorted) e
    ORDER BY (e->>'money_spent')::int ASC, e->>'room_player_id'
    LIMIT 1;

    SELECT (e->>'room_player_id')::uuid INTO v_fraud_id
    FROM jsonb_array_elements(v_sorted) e
    WHERE (e->>'placement')::integer > 1 OR v_winner_count = jsonb_array_length(v_sorted)
    ORDER BY (e->>'vote_count')::int ASC, (e->>'money_spent')::int DESC, e->>'room_player_id'
    LIMIT 1;

    FOR v_idx IN 0 .. greatest(jsonb_array_length(v_sorted) - 1, -1) LOOP
      v_entry := v_sorted -> v_idx;
      v_place := (v_entry->>'placement')::integer;
      v_points := public.points_for_placement(v_place);
      v_is_winner := v_place = 1;
      IF v_is_winner THEN
        v_winners := array_append(v_winners, (v_entry->>'room_player_id')::uuid);
      END IF;

      v_award := NULL;
      IF v_is_winner THEN
        IF v_is_draw THEN
          v_award := 'ABSOLUTE CINEMA';
        ELSIF v_max_votes >= 2 AND jsonb_array_length(v_sorted) > 2 THEN
          v_award := 'GENERATIONAL AURA';
        ELSIF (v_entry->>'money_spent')::int <= 12 THEN
          v_award := 'LET HIM COOK';
        ELSE
          v_award := 'CERTIFIED CHEF';
        END IF;
      ELSIF v_fraud_id IS NOT NULL AND (v_entry->>'room_player_id')::uuid = v_fraud_id THEN
        IF (v_entry->>'vote_count')::int = 0 THEN
          v_award := 'PROFESSIONAL FRAUD';
        ELSE
          v_award := 'BRO IS COOKED';
        END IF;
      ELSIF v_budget_id IS NOT NULL
        AND (v_entry->>'room_player_id')::uuid = v_budget_id
        AND NOT v_is_winner THEN
        v_award := 'BUDGET MERCHANT';
      END IF;

      v_score_id := NULL;
      INSERT INTO round_scores (
        round_id, room_id, room_player_id, vote_count, placement,
        points_awarded, is_winner, meme_award, money_spent
      ) VALUES (
        p_round_id, v_room.id, (v_entry->>'room_player_id')::uuid,
        (v_entry->>'vote_count')::integer, v_place, v_points, v_is_winner, v_award,
        (v_entry->>'money_spent')::integer
      )
      ON CONFLICT (round_id, room_player_id) DO NOTHING
      RETURNING id INTO v_score_id;

      -- Only bump room score when the round_scores row was newly inserted
      IF v_score_id IS NOT NULL THEN
        UPDATE room_players
        SET score = score + v_points
        WHERE id = (v_entry->>'room_player_id')::uuid;
      END IF;
    END LOOP;

    IF v_is_draw THEN
      v_headline := 'IT''S A DRAW — SHARED AURA';
      v_reaction := 'ABSOLUTE CINEMA';
    ELSE
      SELECT display_name INTO v_headline
      FROM room_players WHERE id = v_winners[1];
      v_headline := coalesce(v_headline, 'Winner') || ' TAKES THE ROUND';
      v_reaction := 'LET HIM COOK';
    END IF;
  END IF;

  UPDATE rounds SET
    status = 'complete',
    scoring_applied = true,
    phase_started_at = now(),
    phase_ends_at = NULL,
    result_payload = jsonb_build_object(
      'headline', v_headline,
      'is_draw', v_is_draw,
      'winner_ids', to_jsonb(v_winners),
      'winner_count', v_winner_count,
      'max_votes', greatest(v_max_votes, 0),
      'votes_cast', v_votes_cast,
      'abstentions', v_abstentions,
      'reaction', v_reaction
    )
  WHERE id = p_round_id
  RETURNING * INTO v_round;

  IF v_room.current_round >= v_room.total_rounds THEN
    UPDATE rooms SET
      status = 'finished',
      updated_at = now(),
      session_payload = coalesce(session_payload, '{}'::jsonb) || jsonb_build_object(
        'finished_at', now(),
        'final_round', v_room.current_round
      )
    WHERE id = v_room.id
    RETURNING * INTO v_room;
  ELSE
    UPDATE rooms SET status = 'round_results', updated_at = now()
    WHERE id = v_room.id
    RETURNING * INTO v_room;
  END IF;

  RETURN public.get_post_draft_state(v_room.id);
END;
$$;

-- ---------------------------------------------------------------------------
-- validate_auction_category — items AND unique families >= players*5
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.validate_auction_category(
  p_room_id uuid,
  p_category_slug text
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_cat categories%ROWTYPE;
  v_players integer;
  v_items integer;
  v_families integer;
  v_needed integer;
BEGIN
  SELECT * INTO v_cat FROM categories WHERE slug = p_category_slug AND is_active = true;
  IF NOT FOUND THEN RAISE EXCEPTION 'INVALID_CATEGORY'; END IF;

  SELECT count(*)::integer INTO v_players FROM public.auction_active_players(p_room_id);
  v_needed := v_players * 5;

  SELECT count(*)::integer INTO v_items
  FROM category_items WHERE category_id = v_cat.id AND is_active = true;

  SELECT count(DISTINCT coalesce(family, name))::integer INTO v_families
  FROM category_items WHERE category_id = v_cat.id AND is_active = true;

  IF v_items < v_needed OR v_families < v_needed THEN
    RAISE EXCEPTION 'CATEGORY_CAPACITY';
  END IF;

  RETURN jsonb_build_object(
    'ok', true,
    'category_id', v_cat.id,
    'slug', v_cat.slug,
    'players', v_players,
    'items', v_items,
    'families', v_families,
    'needed', v_needed
  );
END;
$$;

-- ---------------------------------------------------------------------------
-- Version probes
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.gameplay_rules_version()
RETURNS text
LANGUAGE sql
STABLE
AS $$
  SELECT 'v2.6'::text;
$$;

CREATE OR REPLACE FUNCTION public.arena_rules_version()
RETURNS text
LANGUAGE sql
STABLE
AS $$
  SELECT 'v2.6'::text;
$$;

-- ---------------------------------------------------------------------------
-- Grants
-- ---------------------------------------------------------------------------

GRANT EXECUTE ON FUNCTION public.draft_eligible_card_count(jsonb, integer, text[], text[]) TO authenticated;
GRANT EXECUTE ON FUNCTION public.draft_can_complete(jsonb, integer, integer, integer, text[], text[]) TO authenticated;
GRANT EXECUTE ON FUNCTION public.auto_fill_player_draft(player_round_states, boolean) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_draft_state(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.draft_action(uuid, text, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.begin_draft_voting(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.cast_draft_vote(uuid, uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.finalize_draft_votes(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.validate_auction_category(uuid, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.gameplay_rules_version() TO authenticated;
GRANT EXECUTE ON FUNCTION public.gameplay_rules_version() TO anon;
GRANT EXECUTE ON FUNCTION public.arena_rules_version() TO authenticated;
GRANT EXECUTE ON FUNCTION public.arena_rules_version() TO anon;
