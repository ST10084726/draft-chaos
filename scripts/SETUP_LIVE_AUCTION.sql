/*
# Live shared auction (additive)

Shared live auction replaces multiplayer buy/skip drafting.
Preserves existing tables; writes wins into draft_picks + player_round_states
so Milestone 5 reveal/voting still works.

Free-tier note: auction deadline finalisation is idempotent via finalize_auction
RPC (client/host triggered). No pg_cron required.
*/

-- ---------------------------------------------------------------------------
-- Status checks: add auctioning + category_select
-- ---------------------------------------------------------------------------

ALTER TABLE rooms DROP CONSTRAINT IF EXISTS rooms_status_check;
ALTER TABLE rooms ADD CONSTRAINT rooms_status_check
  CHECK (status IN (
    'lobby', 'nominating', 'category_select', 'category_vote', 'wheel', 'category_reveal',
    'drafting', 'auctioning', 'reveal', 'voting', 'round_results', 'finished'
  ));

ALTER TABLE rounds DROP CONSTRAINT IF EXISTS rounds_status_check;
ALTER TABLE rounds ADD CONSTRAINT rounds_status_check
  CHECK (status IN (
    'nominating', 'category_select', 'category_vote', 'wheel', 'category_reveal',
    'drafting', 'auctioning', 'reveal', 'voting', 'complete'
  ));

-- ---------------------------------------------------------------------------
-- Tables
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.auctions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  round_id uuid NOT NULL REFERENCES public.rounds(id) ON DELETE CASCADE,
  room_id uuid NOT NULL REFERENCES public.rooms(id) ON DELETE CASCADE,
  category_item_id uuid NOT NULL REFERENCES public.category_items(id),
  sequence_index integer NOT NULL DEFAULT 0,
  starting_price integer NOT NULL CHECK (starting_price BETWEEN 1 AND 5),
  current_bid integer,
  highest_bidder_id uuid REFERENCES public.room_players(id),
  status text NOT NULL DEFAULT 'open'
    CHECK (status IN ('open', 'awarded', 'skipped', 'cancelled')),
  opens_at timestamptz NOT NULL DEFAULT now(),
  ends_at timestamptz NOT NULL,
  extended boolean NOT NULL DEFAULT false,
  winning_price integer,
  created_at timestamptz NOT NULL DEFAULT now(),
  finalized_at timestamptz
);

CREATE UNIQUE INDEX IF NOT EXISTS auctions_one_open_per_round
  ON public.auctions (round_id)
  WHERE status = 'open';

CREATE INDEX IF NOT EXISTS auctions_round_idx ON public.auctions (round_id);
CREATE INDEX IF NOT EXISTS auctions_room_idx ON public.auctions (room_id);

CREATE TABLE IF NOT EXISTS public.auction_bids (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  auction_id uuid NOT NULL REFERENCES public.auctions(id) ON DELETE CASCADE,
  room_player_id uuid NOT NULL REFERENCES public.room_players(id) ON DELETE CASCADE,
  amount integer NOT NULL CHECK (amount >= 1),
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS auction_bids_auction_idx ON public.auction_bids (auction_id, created_at DESC);

CREATE TABLE IF NOT EXISTS public.auction_passes (
  auction_id uuid NOT NULL REFERENCES public.auctions(id) ON DELETE CASCADE,
  room_player_id uuid NOT NULL REFERENCES public.room_players(id) ON DELETE CASCADE,
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (auction_id, room_player_id)
);

ALTER TABLE public.auctions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.auction_bids ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.auction_passes ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON public.auctions FROM anon, authenticated;
REVOKE ALL ON public.auction_bids FROM anon, authenticated;
REVOKE ALL ON public.auction_passes FROM anon, authenticated;
GRANT SELECT ON public.auctions TO authenticated;
GRANT SELECT ON public.auction_bids TO authenticated;
GRANT SELECT ON public.auction_passes TO authenticated;

DROP POLICY IF EXISTS "Members can read auctions" ON public.auctions;
CREATE POLICY "Members can read auctions"
ON public.auctions FOR SELECT TO authenticated
USING (public.is_room_member(room_id));

DROP POLICY IF EXISTS "Members can read auction bids" ON public.auction_bids;
CREATE POLICY "Members can read auction bids"
ON public.auction_bids FOR SELECT TO authenticated
USING (
  EXISTS (
    SELECT 1 FROM public.auctions a
    WHERE a.id = auction_bids.auction_id AND public.is_room_member(a.room_id)
  )
);

DROP POLICY IF EXISTS "Members can read auction passes" ON public.auction_passes;
CREATE POLICY "Members can read auction passes"
ON public.auction_passes FOR SELECT TO authenticated
USING (
  EXISTS (
    SELECT 1 FROM public.auctions a
    WHERE a.id = auction_passes.auction_id AND public.is_room_member(a.room_id)
  )
);

-- ---------------------------------------------------------------------------
-- Helpers
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.auction_active_players(p_room_id uuid)
RETURNS SETOF public.room_players
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT * FROM public.room_players
  WHERE room_id = p_room_id
    AND is_removed = false
    AND intentionally_left = false
  ORDER BY joined_at;
$$;

CREATE OR REPLACE FUNCTION public.auction_owned_item_ids(p_round_id uuid)
RETURNS uuid[]
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT coalesce(array_agg(category_item_id), ARRAY[]::uuid[])
  FROM draft_picks WHERE round_id = p_round_id;
$$;

CREATE OR REPLACE FUNCTION public.auction_can_afford_bid(
  p_round_id uuid,
  p_room_player_id uuid,
  p_bid integer,
  p_category_id uuid,
  p_exclude_item_id uuid DEFAULT NULL
)
RETURNS boolean
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_budget integer;
  v_picks integer;
  v_slots_after integer;
  v_owned uuid[];
  v_cheap_count integer;
BEGIN
  SELECT budget_remaining, picks_count INTO v_budget, v_picks
  FROM player_round_states
  WHERE round_id = p_round_id AND room_player_id = p_room_player_id;
  IF NOT FOUND THEN RETURN false; END IF;
  IF p_bid > v_budget THEN RETURN false; END IF;
  IF v_picks >= 5 THEN RETURN false; END IF;

  v_slots_after := 5 - (v_picks + 1);
  IF v_slots_after <= 0 THEN RETURN true; END IF;

  -- Remaining budget after this win must cover cheapest remaining unique items
  -- (excluding the lot being purchased — it is paid via p_bid, not catalog price).
  v_owned := public.auction_owned_item_ids(p_round_id);

  SELECT count(*)::integer INTO v_cheap_count
  FROM (
    SELECT ci.price
    FROM category_items ci
    WHERE ci.category_id = p_category_id
      AND ci.is_active = true
      AND NOT (ci.id = ANY (v_owned))
      AND (p_exclude_item_id IS NULL OR ci.id <> p_exclude_item_id)
    ORDER BY ci.price ASC, ci.name ASC
    LIMIT v_slots_after
  ) x
  WHERE true;

  IF v_cheap_count < v_slots_after THEN RETURN false; END IF;

  RETURN (
    SELECT coalesce(sum(price), 0) <= (v_budget - p_bid)
    FROM (
      SELECT ci.price
      FROM category_items ci
      WHERE ci.category_id = p_category_id
        AND ci.is_active = true
        AND NOT (ci.id = ANY (v_owned))
        AND (p_exclude_item_id IS NULL OR ci.id <> p_exclude_item_id)
      ORDER BY ci.price ASC, ci.name ASC
      LIMIT v_slots_after
    ) cheap
  );
END;
$$;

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
  v_needed integer;
BEGIN
  SELECT * INTO v_cat FROM categories WHERE slug = p_category_slug AND is_active = true;
  IF NOT FOUND THEN RAISE EXCEPTION 'INVALID_CATEGORY'; END IF;

  SELECT count(*)::integer INTO v_players FROM public.auction_active_players(p_room_id);
  v_needed := v_players * 5;

  SELECT count(*)::integer INTO v_items
  FROM category_items WHERE category_id = v_cat.id AND is_active = true;

  IF v_items < v_needed THEN
    RAISE EXCEPTION 'CATEGORY_CAPACITY';
  END IF;

  RETURN jsonb_build_object(
    'ok', true,
    'category_id', v_cat.id,
    'slug', v_cat.slug,
    'players', v_players,
    'items', v_items,
    'needed', v_needed
  );
END;
$$;

-- ---------------------------------------------------------------------------
-- start_game → category_select for auction default
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.start_game(p_room_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_room rooms%ROWTYPE;
  v_active_count integer;
  v_ready_count integer;
  v_round rounds%ROWTYPE;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;

  SELECT * INTO v_room FROM rooms WHERE id = p_room_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROOM_NOT_FOUND'; END IF;
  IF v_room.host_user_id <> v_uid THEN RAISE EXCEPTION 'HOST_ONLY'; END IF;
  IF v_room.status <> 'lobby' THEN RAISE EXCEPTION 'GAME_ALREADY_STARTED'; END IF;

  SELECT
    count(*) FILTER (WHERE is_removed = false AND intentionally_left = false),
    count(*) FILTER (WHERE is_removed = false AND intentionally_left = false AND is_ready = true AND is_connected = true)
  INTO v_active_count, v_ready_count
  FROM room_players
  WHERE room_id = p_room_id;

  IF v_active_count < 2 THEN RAISE EXCEPTION 'NEED_MORE_PLAYERS'; END IF;
  IF v_ready_count < v_active_count THEN RAISE EXCEPTION 'PLAYERS_NOT_READY'; END IF;

  INSERT INTO rounds (
    room_id, round_number, status, phase_started_at, phase_ends_at
  ) VALUES (
    p_room_id, 1, 'category_select', now(), NULL
  )
  RETURNING * INTO v_round;

  UPDATE rooms
  SET status = 'category_select',
      current_round = 1,
      settings = coalesce(settings, '{}'::jsonb) || jsonb_build_object('gameplay', 'auction'),
      updated_at = now()
  WHERE id = p_room_id
  RETURNING * INTO v_room;

  RETURN jsonb_build_object('room', to_jsonb(v_room), 'round', to_jsonb(v_round));
END;
$$;

CREATE OR REPLACE FUNCTION public.lock_category_for_auction(
  p_round_id uuid,
  p_category_slug text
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
  v_cat categories%ROWTYPE;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;
  SELECT * INTO v_round FROM rounds WHERE id = p_round_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROUND_NOT_FOUND'; END IF;
  SELECT * INTO v_room FROM rooms WHERE id = v_round.room_id FOR UPDATE;
  IF v_room.host_user_id <> v_uid THEN RAISE EXCEPTION 'HOST_ONLY'; END IF;
  IF v_round.status NOT IN ('category_select', 'wheel', 'category_reveal') THEN
    RAISE EXCEPTION 'REVEAL_NOT_READY';
  END IF;

  PERFORM public.validate_auction_category(v_room.id, p_category_slug);
  SELECT * INTO v_cat FROM categories WHERE slug = p_category_slug AND is_active = true;

  UPDATE rounds SET
    selected_category_id = v_cat.id,
    selected_category_slug = v_cat.slug,
    status = 'category_reveal',
    phase_started_at = now(),
    phase_ends_at = now() + interval '1 second',
    reveal_ends_at = now() + interval '1 second'
  WHERE id = p_round_id
  RETURNING * INTO v_round;

  UPDATE rooms SET
    status = 'category_reveal',
    used_category_slugs = CASE
      WHEN p_category_slug = ANY (used_category_slugs) THEN used_category_slugs
      ELSE array_append(used_category_slugs, p_category_slug)
    END,
    updated_at = now()
  WHERE id = v_room.id
  RETURNING * INTO v_room;

  RETURN public.start_auction_round(p_round_id);
END;
$$;

CREATE OR REPLACE FUNCTION public.open_next_auction(p_round_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_round rounds%ROWTYPE;
  v_room rooms%ROWTYPE;
  v_item category_items%ROWTYPE;
  v_owned uuid[];
  v_seq integer;
  v_start integer;
  v_auction auctions%ROWTYPE;
  v_incomplete integer;
BEGIN
  SELECT * INTO v_round FROM rounds WHERE id = p_round_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROUND_NOT_FOUND'; END IF;
  SELECT * INTO v_room FROM rooms WHERE id = v_round.room_id FOR UPDATE;

  IF EXISTS (SELECT 1 FROM auctions WHERE round_id = p_round_id AND status = 'open') THEN
    RAISE EXCEPTION 'AUCTION_ALREADY_OPEN';
  END IF;

  SELECT count(*)::integer INTO v_incomplete
  FROM player_round_states prs
  JOIN room_players rp ON rp.id = prs.room_player_id
  WHERE prs.round_id = p_round_id
    AND prs.picks_count < 5
    AND rp.is_removed = false
    AND rp.intentionally_left = false;

  IF v_incomplete = 0 THEN
    RETURN public.auction_finish_round(p_round_id);
  END IF;

  v_owned := public.auction_owned_item_ids(p_round_id);

  SELECT * INTO v_item
  FROM category_items ci
  WHERE ci.category_id = v_round.selected_category_id
    AND ci.is_active = true
    AND NOT (ci.id = ANY (v_owned))
  ORDER BY random()
  LIMIT 1;

  IF NOT FOUND THEN
    RETURN public.auction_autofill_incomplete(p_round_id);
  END IF;

  SELECT coalesce(max(sequence_index), 0) + 1 INTO v_seq FROM auctions WHERE round_id = p_round_id;
  v_start := 1 + floor(random() * 5)::integer;

  INSERT INTO auctions (
    round_id, room_id, category_item_id, sequence_index,
    starting_price, current_bid, status, opens_at, ends_at
  ) VALUES (
    p_round_id, v_room.id, v_item.id, v_seq,
    v_start, NULL, 'open', now(), now() + interval '10 seconds'
  )
  RETURNING * INTO v_auction;

  UPDATE rounds SET
    status = 'auctioning',
    phase_started_at = now(),
    phase_ends_at = v_auction.ends_at
  WHERE id = p_round_id;

  UPDATE rooms SET status = 'auctioning', updated_at = now() WHERE id = v_room.id;

  RETURN public.get_auction_state(p_round_id);
END;
$$;

CREATE OR REPLACE FUNCTION public.start_auction_round(p_round_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_round rounds%ROWTYPE;
  v_room rooms%ROWTYPE;
  v_player room_players%ROWTYPE;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;
  SELECT * INTO v_round FROM rounds WHERE id = p_round_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROUND_NOT_FOUND'; END IF;
  SELECT * INTO v_room FROM rooms WHERE id = v_round.room_id FOR UPDATE;
  IF NOT public.is_room_member(v_room.id) THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;
  IF v_round.selected_category_id IS NULL THEN RAISE EXCEPTION 'INVALID_CATEGORY'; END IF;

  IF v_round.status = 'auctioning' AND EXISTS (
    SELECT 1 FROM auctions WHERE round_id = p_round_id AND status = 'open'
  ) THEN
    RETURN public.get_auction_state(p_round_id);
  END IF;

  FOR v_player IN SELECT * FROM public.auction_active_players(v_room.id) LOOP
    INSERT INTO player_round_states (
      round_id, room_player_id, budget_remaining, deck, deck_item_ids,
      current_card_index, picks_count, draft_status
    ) VALUES (
      p_round_id, v_player.id, 20, '[]'::jsonb, ARRAY[]::uuid[],
      0, 0, 'drafting'
    )
    ON CONFLICT (round_id, room_player_id) DO UPDATE SET
      budget_remaining = 20,
      picks_count = 0,
      draft_status = 'drafting',
      deck = '[]'::jsonb,
      updated_at = now();
  END LOOP;

  DELETE FROM draft_picks WHERE round_id = p_round_id;

  UPDATE rounds SET status = 'auctioning', phase_started_at = now() WHERE id = p_round_id;
  UPDATE rooms SET status = 'auctioning', updated_at = now() WHERE id = v_room.id;

  RETURN public.open_next_auction(p_round_id);
END;
$$;

CREATE OR REPLACE FUNCTION public.award_auction(p_auction_id uuid)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_auction auctions%ROWTYPE;
  v_item category_items%ROWTYPE;
  v_state player_round_states%ROWTYPE;
  v_price integer;
  v_slot integer;
BEGIN
  SELECT * INTO v_auction FROM auctions WHERE id = p_auction_id FOR UPDATE;
  IF v_auction.status <> 'open' THEN RETURN; END IF;
  IF v_auction.highest_bidder_id IS NULL OR v_auction.current_bid IS NULL THEN
    UPDATE auctions SET status = 'skipped', finalized_at = now() WHERE id = p_auction_id;
    RETURN;
  END IF;

  v_price := v_auction.current_bid;
  SELECT * INTO v_item FROM category_items WHERE id = v_auction.category_item_id;
  SELECT * INTO v_state FROM player_round_states
  WHERE round_id = v_auction.round_id AND room_player_id = v_auction.highest_bidder_id
  FOR UPDATE;

  IF v_state.picks_count >= 5 OR v_price > v_state.budget_remaining THEN
    UPDATE auctions SET status = 'skipped', finalized_at = now() WHERE id = p_auction_id;
    RETURN;
  END IF;

  v_slot := v_state.picks_count;
  INSERT INTO draft_picks (
    round_id, room_player_id, category_item_id, slot_index,
    price_paid, item_name, item_family, is_auto_filled
  ) VALUES (
    v_auction.round_id, v_auction.highest_bidder_id, v_item.id, v_slot,
    v_price, v_item.name, v_item.family, false
  )
  ON CONFLICT (round_id, room_player_id, slot_index) DO NOTHING;

  UPDATE player_round_states SET
    budget_remaining = budget_remaining - v_price,
    picks_count = picks_count + 1,
    draft_status = CASE WHEN picks_count + 1 >= 5 THEN 'completed' ELSE 'drafting' END,
    draft_title = CASE
      WHEN picks_count + 1 >= 5 THEN public.draft_pick_title(budget_remaining - v_price, false)
      ELSE draft_title
    END,
    completed_at = CASE WHEN picks_count + 1 >= 5 THEN now() ELSE completed_at END,
    updated_at = now()
  WHERE id = v_state.id;

  UPDATE auctions SET
    status = 'awarded',
    winning_price = v_price,
    finalized_at = now()
  WHERE id = p_auction_id;
END;
$$;

CREATE OR REPLACE FUNCTION public.place_auction_bid(
  p_auction_id uuid,
  p_amount integer
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_auction auctions%ROWTYPE;
  v_round rounds%ROWTYPE;
  v_me room_players%ROWTYPE;
  v_expected integer;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;

  SELECT * INTO v_auction FROM auctions WHERE id = p_auction_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'AUCTION_NOT_FOUND'; END IF;
  IF v_auction.status <> 'open' THEN RAISE EXCEPTION 'AUCTION_CLOSED'; END IF;
  IF now() >= v_auction.ends_at THEN RAISE EXCEPTION 'TIMER_EXPIRED'; END IF;

  SELECT * INTO v_round FROM rounds WHERE id = v_auction.round_id;
  SELECT * INTO v_me FROM room_players
  WHERE room_id = v_auction.room_id AND user_id = v_uid AND is_removed = false
  LIMIT 1;
  IF NOT FOUND THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;

  IF EXISTS (
    SELECT 1 FROM player_round_states
    WHERE round_id = v_auction.round_id AND room_player_id = v_me.id AND picks_count >= 5
  ) THEN
    RAISE EXCEPTION 'DRAFT_FULL';
  END IF;

  IF EXISTS (
    SELECT 1 FROM auction_passes WHERE auction_id = p_auction_id AND room_player_id = v_me.id
  ) THEN
    RAISE EXCEPTION 'ALREADY_PASSED';
  END IF;

  IF v_auction.current_bid IS NULL THEN
    v_expected := v_auction.starting_price;
  ELSE
    v_expected := v_auction.current_bid + 1;
  END IF;

  IF p_amount <> v_expected THEN RAISE EXCEPTION 'INVALID_BID'; END IF;

  IF NOT public.auction_can_afford_bid(
    v_auction.round_id, v_me.id, p_amount, v_round.selected_category_id, v_auction.category_item_id
  ) THEN
    RAISE EXCEPTION 'FEASIBILITY_BLOCK';
  END IF;

  INSERT INTO auction_bids (auction_id, room_player_id, amount)
  VALUES (p_auction_id, v_me.id, p_amount);

  -- Re-enter if previously passed (allowed only if not highest — passes stay; bidding clears pass)
  DELETE FROM auction_passes WHERE auction_id = p_auction_id AND room_player_id = v_me.id;

  UPDATE auctions SET
    current_bid = p_amount,
    highest_bidder_id = v_me.id,
    ends_at = CASE
      WHEN ends_at - now() < interval '3 seconds' THEN now() + interval '3 seconds'
      ELSE ends_at
    END,
    extended = CASE
      WHEN ends_at - now() < interval '3 seconds' THEN true
      ELSE extended
    END
  WHERE id = p_auction_id
  RETURNING * INTO v_auction;

  UPDATE rounds SET phase_ends_at = v_auction.ends_at WHERE id = v_auction.round_id;

  RETURN public.get_auction_state(v_auction.round_id);
END;
$$;

CREATE OR REPLACE FUNCTION public.pass_auction(p_auction_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_auction auctions%ROWTYPE;
  v_me room_players%ROWTYPE;
  v_eligible integer;
  v_passed integer;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;
  SELECT * INTO v_auction FROM auctions WHERE id = p_auction_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'AUCTION_NOT_FOUND'; END IF;
  IF v_auction.status <> 'open' THEN RAISE EXCEPTION 'AUCTION_CLOSED'; END IF;

  SELECT * INTO v_me FROM room_players
  WHERE room_id = v_auction.room_id AND user_id = v_uid AND is_removed = false
  LIMIT 1;
  IF NOT FOUND THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;

  IF v_auction.highest_bidder_id = v_me.id THEN
    RAISE EXCEPTION 'CANNOT_PASS_WHILE_LEADING';
  END IF;

  IF EXISTS (
    SELECT 1 FROM player_round_states
    WHERE round_id = v_auction.round_id AND room_player_id = v_me.id AND picks_count >= 5
  ) THEN
    RAISE EXCEPTION 'DRAFT_FULL';
  END IF;

  INSERT INTO auction_passes (auction_id, room_player_id)
  VALUES (p_auction_id, v_me.id)
  ON CONFLICT DO NOTHING;

  -- Eligible = incomplete active players
  SELECT count(*)::integer INTO v_eligible
  FROM player_round_states prs
  JOIN room_players rp ON rp.id = prs.room_player_id
  WHERE prs.round_id = v_auction.round_id
    AND prs.picks_count < 5
    AND rp.is_removed = false
    AND rp.intentionally_left = false;

  SELECT count(*)::integer INTO v_passed
  FROM auction_passes ap
  JOIN player_round_states prs ON prs.room_player_id = ap.room_player_id AND prs.round_id = v_auction.round_id
  WHERE ap.auction_id = p_auction_id AND prs.picks_count < 5;

  -- If everyone except possible high bidder has passed, and there is a bid → award
  IF v_auction.highest_bidder_id IS NOT NULL THEN
    IF v_passed >= v_eligible - 1 THEN
      PERFORM public.award_auction(p_auction_id);
      RETURN public.open_next_auction(v_auction.round_id);
    END IF;
  ELSE
    -- No bids and all eligible passed → skip
    IF v_passed >= v_eligible THEN
      UPDATE auctions SET status = 'skipped', finalized_at = now() WHERE id = p_auction_id;
      RETURN public.open_next_auction(v_auction.round_id);
    END IF;
  END IF;

  RETURN public.get_auction_state(v_auction.round_id);
END;
$$;

CREATE OR REPLACE FUNCTION public.finalize_auction(p_auction_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_auction auctions%ROWTYPE;
BEGIN
  SELECT * INTO v_auction FROM auctions WHERE id = p_auction_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'AUCTION_NOT_FOUND'; END IF;

  IF v_auction.status <> 'open' THEN
    RETURN public.get_auction_state(v_auction.round_id);
  END IF;

  IF now() < v_auction.ends_at THEN
    RAISE EXCEPTION 'TIMER_NOT_EXPIRED';
  END IF;

  PERFORM public.award_auction(p_auction_id);
  RETURN public.open_next_auction(v_auction.round_id);
END;
$$;

CREATE OR REPLACE FUNCTION public.auction_autofill_incomplete(p_round_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_round rounds%ROWTYPE;
  v_player record;
  v_item category_items%ROWTYPE;
  v_owned uuid[];
  v_state player_round_states%ROWTYPE;
BEGIN
  SELECT * INTO v_round FROM rounds WHERE id = p_round_id FOR UPDATE;

  FOR v_player IN
    SELECT prs.*, rp.id AS pid
    FROM player_round_states prs
    JOIN room_players rp ON rp.id = prs.room_player_id
    WHERE prs.round_id = p_round_id
      AND prs.picks_count < 5
      AND rp.is_removed = false
    ORDER BY prs.picks_count ASC, rp.joined_at ASC
  LOOP
    LOOP
      SELECT * INTO v_state FROM player_round_states WHERE id = v_player.id FOR UPDATE;
      EXIT WHEN v_state.picks_count >= 5 OR v_state.budget_remaining < 1;
      v_owned := public.auction_owned_item_ids(p_round_id);

      SELECT * INTO v_item
      FROM category_items ci
      WHERE ci.category_id = v_round.selected_category_id
        AND ci.is_active = true
        AND ci.price <= v_state.budget_remaining
        AND NOT (ci.id = ANY (v_owned))
      ORDER BY ci.price ASC, ci.name ASC
      LIMIT 1;

      EXIT WHEN NOT FOUND;

      INSERT INTO draft_picks (
        round_id, room_player_id, category_item_id, slot_index,
        price_paid, item_name, item_family, is_auto_filled
      ) VALUES (
        p_round_id, v_state.room_player_id, v_item.id, v_state.picks_count,
        v_item.price, v_item.name, v_item.family, true
      );

      UPDATE player_round_states SET
        budget_remaining = budget_remaining - v_item.price,
        picks_count = picks_count + 1,
        draft_status = CASE WHEN picks_count + 1 >= 5 THEN 'completed' ELSE draft_status END,
        draft_title = CASE WHEN picks_count + 1 >= 5 THEN public.draft_pick_title(budget_remaining - v_item.price, true) ELSE draft_title END,
        completed_at = CASE WHEN picks_count + 1 >= 5 THEN now() ELSE completed_at END,
        updated_at = now()
      WHERE id = v_state.id;
    END LOOP;
  END LOOP;

  RETURN public.auction_finish_round(p_round_id);
END;
$$;

CREATE OR REPLACE FUNCTION public.auction_finish_round(p_round_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_round rounds%ROWTYPE;
  v_room rooms%ROWTYPE;
  v_incomplete integer;
BEGIN
  SELECT * INTO v_round FROM rounds WHERE id = p_round_id FOR UPDATE;
  SELECT * INTO v_room FROM rooms WHERE id = v_round.room_id FOR UPDATE;

  SELECT count(*)::integer INTO v_incomplete
  FROM player_round_states prs
  JOIN room_players rp ON rp.id = prs.room_player_id
  WHERE prs.round_id = p_round_id
    AND prs.picks_count < 5
    AND rp.is_removed = false;

  IF v_incomplete > 0 THEN
    RETURN public.auction_autofill_incomplete(p_round_id);
  END IF;

  UPDATE player_round_states SET
    draft_status = 'completed',
    draft_title = coalesce(draft_title, public.draft_pick_title(budget_remaining, false)),
    completed_at = coalesce(completed_at, now())
  WHERE round_id = p_round_id AND draft_status <> 'completed';

  UPDATE rounds SET
    status = 'reveal',
    phase_started_at = now(),
    phase_ends_at = now() + interval '12 seconds',
    scoring_applied = false,
    result_payload = '{}'::jsonb
  WHERE id = p_round_id;

  UPDATE rooms SET status = 'reveal', updated_at = now() WHERE id = v_room.id;

  RETURN public.get_auction_state(p_round_id);
END;
$$;

CREATE OR REPLACE FUNCTION public.get_auction_state(p_round_id uuid)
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
  v_auction auctions%ROWTYPE;
  v_item category_items%ROWTYPE;
  v_cat categories%ROWTYPE;
  v_bidder room_players%ROWTYPE;
  v_state player_round_states%ROWTYPE;
  v_picks jsonb;
  v_players jsonb;
  v_passes uuid[];
  v_next_bid integer;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;
  SELECT * INTO v_round FROM rounds WHERE id = p_round_id;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROUND_NOT_FOUND'; END IF;
  SELECT * INTO v_room FROM rooms WHERE id = v_round.room_id;
  IF NOT public.is_room_member(v_room.id) THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;

  SELECT * INTO v_me FROM room_players
  WHERE room_id = v_room.id AND user_id = v_uid AND is_removed = false LIMIT 1;

  SELECT * INTO v_auction FROM auctions
  WHERE round_id = p_round_id
  ORDER BY sequence_index DESC
  LIMIT 1;

  IF v_auction.category_item_id IS NOT NULL THEN
    SELECT * INTO v_item FROM category_items WHERE id = v_auction.category_item_id;
  END IF;
  IF v_round.selected_category_id IS NOT NULL THEN
    SELECT * INTO v_cat FROM categories WHERE id = v_round.selected_category_id;
  END IF;
  IF v_auction.highest_bidder_id IS NOT NULL THEN
    SELECT * INTO v_bidder FROM room_players WHERE id = v_auction.highest_bidder_id;
  END IF;

  SELECT * INTO v_state FROM player_round_states
  WHERE round_id = p_round_id AND room_player_id = v_me.id;

  SELECT coalesce(jsonb_agg(to_jsonb(dp) ORDER BY dp.slot_index), '[]'::jsonb)
  INTO v_picks FROM draft_picks dp
  WHERE dp.round_id = p_round_id AND dp.room_player_id = v_me.id;

  SELECT coalesce(array_agg(room_player_id), ARRAY[]::uuid[])
  INTO v_passes FROM auction_passes WHERE auction_id = v_auction.id;

  SELECT coalesce(jsonb_agg(jsonb_build_object(
    'room_player_id', rp.id,
    'display_name', rp.display_name,
    'avatar', rp.avatar,
    'budget_remaining', coalesce(prs.budget_remaining, 20),
    'picks_count', coalesce(prs.picks_count, 0),
    'is_self', rp.id = v_me.id,
    'is_spectator', coalesce(prs.picks_count, 0) >= 5,
    'is_connected', rp.is_connected
  ) ORDER BY rp.joined_at), '[]'::jsonb)
  INTO v_players
  FROM public.auction_active_players(v_room.id) rp
  LEFT JOIN player_round_states prs ON prs.room_player_id = rp.id AND prs.round_id = p_round_id;

  IF v_auction.status = 'open' THEN
    IF v_auction.current_bid IS NULL THEN
      v_next_bid := v_auction.starting_price;
    ELSE
      v_next_bid := v_auction.current_bid + 1;
    END IF;
  END IF;

  RETURN jsonb_build_object(
    'room', to_jsonb(v_room),
    'round', to_jsonb(v_round),
    'me_room_player_id', v_me.id,
    'category', CASE WHEN v_cat.id IS NULL THEN NULL ELSE jsonb_build_object(
      'id', v_cat.id, 'slug', v_cat.slug, 'name', v_cat.name, 'emoji', v_cat.emoji, 'objective', v_cat.objective
    ) END,
    'auction', CASE WHEN v_auction.id IS NULL THEN NULL ELSE jsonb_build_object(
      'id', v_auction.id,
      'status', v_auction.status,
      'sequence_index', v_auction.sequence_index,
      'starting_price', v_auction.starting_price,
      'current_bid', v_auction.current_bid,
      'next_bid', v_next_bid,
      'ends_at', v_auction.ends_at,
      'extended', v_auction.extended,
      'highest_bidder_id', v_auction.highest_bidder_id,
      'highest_bidder_name', v_bidder.display_name,
      'highest_bidder_avatar', v_bidder.avatar,
      'passed_ids', to_jsonb(v_passes),
      'item', CASE WHEN v_item.id IS NULL THEN NULL ELSE jsonb_build_object(
        'id', v_item.id,
        'name', v_item.name,
        'price_catalog', v_item.price,
        'description', v_item.description,
        'image_url', v_item.image_url,
        'meme_tag', v_item.meme_tag
      ) END
    ) END,
    'me', jsonb_build_object(
      'budget_remaining', coalesce(v_state.budget_remaining, 20),
      'picks_count', coalesce(v_state.picks_count, 0),
      'draft_status', coalesce(v_state.draft_status, 'drafting'),
      'picks', coalesce(v_picks, '[]'::jsonb),
      'is_spectator', coalesce(v_state.picks_count, 0) >= 5,
      'has_passed', v_me.id = ANY (v_passes),
      'is_leading', v_auction.highest_bidder_id = v_me.id,
      'can_bid', v_auction.status = 'open'
        AND coalesce(v_state.picks_count, 0) < 5
        AND NOT (v_me.id = ANY (v_passes))
        AND now() < v_auction.ends_at,
      'can_pass', v_auction.status = 'open'
        AND coalesce(v_state.picks_count, 0) < 5
        AND v_auction.highest_bidder_id IS DISTINCT FROM v_me.id
        AND NOT (v_me.id = ANY (v_passes))
    ),
    'players', v_players,
    'server_time', now()
  );
END;
$$;

-- Wire wheel finalize → auction instead of long reveal for auction rooms
CREATE OR REPLACE FUNCTION public.finalize_wheel_reveal(p_round_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_round rounds%ROWTYPE;
  v_room rooms%ROWTYPE;
  v_winner jsonb;
  v_slug text;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;
  SELECT * INTO v_round FROM rounds WHERE id = p_round_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROUND_NOT_FOUND'; END IF;
  SELECT * INTO v_room FROM rooms WHERE id = v_round.room_id FOR UPDATE;
  IF v_room.host_user_id <> v_uid THEN RAISE EXCEPTION 'HOST_ONLY'; END IF;
  IF v_round.status <> 'wheel' THEN
    RETURN jsonb_build_object('room', to_jsonb(v_room), 'round', to_jsonb(v_round));
  END IF;
  IF v_round.spin_started_at IS NULL THEN RAISE EXCEPTION 'WHEEL_NOT_READY'; END IF;

  v_winner := v_round.wheel_payload -> 'winner';
  IF v_winner IS NULL OR v_winner = 'null'::jsonb THEN RAISE EXCEPTION 'WHEEL_NOT_READY'; END IF;
  v_slug := v_winner ->> 'slug';

  -- Auction rooms: lock and start immediately
  IF coalesce(v_room.settings->>'gameplay', 'auction') = 'auction' THEN
    RETURN public.lock_category_for_auction(p_round_id, v_slug);
  END IF;

  UPDATE rounds SET
    selected_category_slug = v_slug,
    selected_category_id = (SELECT id FROM categories WHERE slug = v_slug),
    was_mystery_slice = coalesce((v_winner ->> 'is_mystery')::boolean, false),
    status = 'category_reveal',
    reveal_ends_at = now() + interval '3 seconds',
    phase_ends_at = now() + interval '3 seconds',
    phase_started_at = now()
  WHERE id = p_round_id
  RETURNING * INTO v_round;

  UPDATE rooms SET
    status = 'category_reveal',
    used_category_slugs = CASE
      WHEN v_slug = ANY (used_category_slugs) THEN used_category_slugs
      ELSE array_append(used_category_slugs, v_slug)
    END,
    updated_at = now()
  WHERE id = v_room.id
  RETURNING * INTO v_room;

  RETURN jsonb_build_object('room', to_jsonb(v_room), 'round', to_jsonb(v_round));
END;
$$;

CREATE OR REPLACE FUNCTION public.begin_auction_wheel(p_round_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_round rounds%ROWTYPE;
  v_room rooms%ROWTYPE;
  v_payload jsonb;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;
  SELECT * INTO v_round FROM rounds WHERE id = p_round_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROUND_NOT_FOUND'; END IF;
  SELECT * INTO v_room FROM rooms WHERE id = v_round.room_id FOR UPDATE;
  IF v_room.host_user_id <> v_uid THEN RAISE EXCEPTION 'HOST_ONLY'; END IF;
  IF v_round.status NOT IN ('category_select', 'wheel') THEN
    RAISE EXCEPTION 'WHEEL_NOT_READY';
  END IF;

  v_payload := public.build_wheel_payload(v_room, v_round);
  UPDATE rounds SET
    status = 'wheel',
    wheel_payload = v_payload,
    phase_started_at = now(),
    phase_ends_at = NULL,
    spin_started_at = NULL,
    winning_segment_index = NULL,
    target_rotation_deg = NULL
  WHERE id = p_round_id
  RETURNING * INTO v_round;

  UPDATE rooms SET status = 'wheel', updated_at = now() WHERE id = v_room.id
  RETURNING * INTO v_room;

  RETURN jsonb_build_object('room', to_jsonb(v_room), 'round', to_jsonb(v_round));
END;
$$;

CREATE OR REPLACE FUNCTION public.start_next_round(p_room_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_room rooms%ROWTYPE;
  v_round rounds%ROWTYPE;
  v_next integer;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;

  SELECT * INTO v_room FROM rooms WHERE id = p_room_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROOM_NOT_FOUND'; END IF;
  IF v_room.host_user_id <> v_uid THEN RAISE EXCEPTION 'HOST_ONLY'; END IF;
  IF v_room.status <> 'round_results' THEN RAISE EXCEPTION 'NOT_READY_FOR_NEXT_ROUND'; END IF;
  IF v_room.current_round >= v_room.total_rounds THEN RAISE EXCEPTION 'SESSION_COMPLETE'; END IF;

  v_next := v_room.current_round + 1;

  INSERT INTO rounds (
    room_id, round_number, status, nomination_ends_at, phase_started_at, phase_ends_at
  ) VALUES (
    p_room_id, v_next, 'category_select',
    NULL, now(), NULL
  )
  RETURNING * INTO v_round;

  UPDATE rooms SET
    status = 'category_select',
    current_round = v_next,
    settings = coalesce(settings, '{}'::jsonb) || jsonb_build_object('gameplay', 'auction'),
    updated_at = now()
  WHERE id = p_room_id
  RETURNING * INTO v_room;

  RETURN jsonb_build_object('room', to_jsonb(v_room), 'round', to_jsonb(v_round));
END;
$$;

CREATE OR REPLACE FUNCTION public.play_again(p_room_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_room rooms%ROWTYPE;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;

  SELECT * INTO v_room FROM rooms WHERE id = p_room_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROOM_NOT_FOUND'; END IF;
  IF v_room.host_user_id <> v_uid THEN RAISE EXCEPTION 'HOST_ONLY'; END IF;
  IF v_room.status NOT IN ('finished', 'round_results', 'lobby') THEN
    RAISE EXCEPTION 'NOT_READY_FOR_PLAY_AGAIN';
  END IF;

  UPDATE room_players
  SET score = 0, is_ready = false
  WHERE room_id = p_room_id AND is_removed = false;

  DELETE FROM auction_bids WHERE auction_id IN (SELECT id FROM auctions WHERE room_id = p_room_id);
  DELETE FROM auction_passes WHERE auction_id IN (SELECT id FROM auctions WHERE room_id = p_room_id);
  DELETE FROM auctions WHERE room_id = p_room_id;
  DELETE FROM draft_votes WHERE round_id IN (SELECT id FROM rounds WHERE room_id = p_room_id);
  DELETE FROM round_scores WHERE room_id = p_room_id;
  DELETE FROM room_reactions WHERE room_id = p_room_id;
  DELETE FROM draft_picks WHERE round_id IN (SELECT id FROM rounds WHERE room_id = p_room_id);
  DELETE FROM player_round_states WHERE round_id IN (SELECT id FROM rounds WHERE room_id = p_room_id);
  DELETE FROM category_votes WHERE round_id IN (SELECT id FROM rounds WHERE room_id = p_room_id);
  DELETE FROM category_nominations WHERE round_id IN (SELECT id FROM rounds WHERE room_id = p_room_id);
  DELETE FROM rounds WHERE room_id = p_room_id;

  UPDATE rooms SET
    status = 'lobby',
    current_round = 0,
    used_category_slugs = '{}',
    session_payload = '{}'::jsonb,
    settings = coalesce(settings, '{}'::jsonb) || jsonb_build_object('gameplay', 'auction'),
    updated_at = now(),
    expires_at = now() + interval '24 hours'
  WHERE id = p_room_id
  RETURNING * INTO v_room;

  RETURN jsonb_build_object('room', to_jsonb(v_room), 'reset', true);
END;
$$;

GRANT EXECUTE ON FUNCTION public.validate_auction_category(uuid, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.lock_category_for_auction(uuid, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.begin_auction_wheel(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.start_auction_round(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.open_next_auction(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.place_auction_bid(uuid, integer) TO authenticated;
GRANT EXECUTE ON FUNCTION public.pass_auction(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.finalize_auction(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_auction_state(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.auction_autofill_incomplete(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.auction_finish_round(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.start_game(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.finalize_wheel_reveal(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.start_next_round(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.play_again(uuid) TO authenticated;

DO $$
BEGIN
  BEGIN ALTER PUBLICATION supabase_realtime ADD TABLE auctions; EXCEPTION WHEN duplicate_object THEN NULL; END;
  BEGIN ALTER PUBLICATION supabase_realtime ADD TABLE auction_bids; EXCEPTION WHEN duplicate_object THEN NULL; END;
  BEGIN ALTER PUBLICATION supabase_realtime ADD TABLE auction_passes; EXCEPTION WHEN duplicate_object THEN NULL; END;
END $$;

ALTER TABLE public.auctions REPLICA IDENTITY FULL;
ALTER TABLE public.auction_bids REPLICA IDENTITY FULL;
ALTER TABLE public.auction_passes REPLICA IDENTITY FULL;
