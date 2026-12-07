/*
 # Draft Chaos — Auction zero-start production parity V2.8.2

 Records and reconciles the production hotfix (23514 on start_live_auction):
   auctions_starting_price_check now allows starting_price in [0, 5].

 Safe to run when production already applied the constraint manually, or after
 SETUP_GAMEPLAY_UX_V2_8.sql / SETUP_AUCTION_ZERO_START_V2_8_1.sql.

 Does NOT delete data, catalog rows, images, or rooms.
*/

-- ---------------------------------------------------------------------------
-- 1. Constraints (idempotent DROP + ADD)
-- ---------------------------------------------------------------------------

ALTER TABLE public.auctions
  DROP CONSTRAINT IF EXISTS auctions_starting_price_check;

ALTER TABLE public.auctions
  ADD CONSTRAINT auctions_starting_price_check
  CHECK (starting_price >= 0 AND starting_price <= 5);

COMMENT ON CONSTRAINT auctions_starting_price_check ON public.auctions IS
  'V2.8.2: new live auctions use starting_price = 0; legacy rows may show 1–5.';

ALTER TABLE public.auction_bids
  DROP CONSTRAINT IF EXISTS auction_bids_amount_check;

ALTER TABLE public.auction_bids
  ADD CONSTRAINT auction_bids_amount_check
  CHECK (amount >= 0);

ALTER TABLE public.auctions
  DROP CONSTRAINT IF EXISTS auctions_current_bid_non_negative_check;

ALTER TABLE public.auctions
  ADD CONSTRAINT auctions_current_bid_non_negative_check
  CHECK (current_bid IS NULL OR current_bid >= 0);

-- ---------------------------------------------------------------------------
-- 2. Belt-and-suspenders: every NEW auction row starts at $0
--    (covers any stale open_next_auction still using random $1–$5)
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.auctions_normalize_zero_start()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  NEW.starting_price := 0;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS auctions_enforce_zero_start_ins ON public.auctions;

CREATE TRIGGER auctions_enforce_zero_start_ins
  BEFORE INSERT ON public.auctions
  FOR EACH ROW
  EXECUTE FUNCTION public.auctions_normalize_zero_start();

-- ---------------------------------------------------------------------------
-- 3. Min-next bid (aligned with frontend auctionFeasibility.ts)
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.auction_min_next_bid(p_auction auctions)
RETURNS integer
LANGUAGE sql
STABLE
AS $$
  SELECT CASE
    WHEN p_auction.status <> 'open' THEN NULL::integer
    WHEN p_auction.current_bid IS NULL THEN 0
    ELSE p_auction.current_bid + 1
  END;
$$;

-- ---------------------------------------------------------------------------
-- 4. open_next_auction — explicit $0 insert (V2.8)
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.open_next_auction(p_round_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_round rounds%ROWTYPE;
  v_room rooms%ROWTYPE;
  v_item_id uuid;
  v_item category_items%ROWTYPE;
  v_owned uuid[];
  v_seq integer;
  v_auction auctions%ROWTYPE;
  v_incomplete integer;
  v_secs integer;
  v_opener uuid;
  v_count integer;
  v_cursor integer;
  v_only uuid;
BEGIN
  SELECT * INTO v_round FROM rounds WHERE id = p_round_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROUND_NOT_FOUND'; END IF;
  SELECT * INTO v_room FROM rooms WHERE id = v_round.room_id FOR UPDATE;

  IF EXISTS (SELECT 1 FROM auctions WHERE round_id = p_round_id AND status = 'open') THEN
    RAISE EXCEPTION 'AUCTION_ALREADY_OPEN';
  END IF;

  SELECT count(*)::integer INTO v_incomplete
  FROM public.auction_incomplete_players(p_round_id);

  IF v_incomplete = 0 THEN
    RETURN public.auction_finish_round(p_round_id);
  END IF;

  IF v_incomplete = 1 THEN
    SELECT room_player_id INTO v_only FROM public.auction_incomplete_players(p_round_id) LIMIT 1;
    PERFORM public.auction_fill_remaining_free(p_round_id, v_only);
    UPDATE rounds SET
      last_auction_outcome = jsonb_build_object(
        'kind', 'forced',
        'item_name', 'Squad auto-completed',
        'price', 0,
        'room_player_id', v_only,
        'at', now()
      )
    WHERE id = p_round_id;
    RETURN public.auction_finish_round(p_round_id);
  END IF;

  IF coalesce(array_length(v_round.auction_deck, 1), 0) = 0 THEN
    PERFORM public.build_auction_deck(p_round_id);
    SELECT * INTO v_round FROM rounds WHERE id = p_round_id;
  END IF;

  v_owned := public.auction_owned_item_ids(p_round_id);
  v_cursor := v_round.auction_deck_cursor;
  v_item_id := NULL;

  WHILE v_cursor < coalesce(array_length(v_round.auction_deck, 1), 0) LOOP
    v_item_id := v_round.auction_deck[v_cursor + 1];
    v_cursor := v_cursor + 1;
    IF v_item_id IS NOT NULL AND NOT (v_item_id = ANY (v_owned)) THEN
      EXIT;
    END IF;
    v_item_id := NULL;
  END LOOP;

  UPDATE rounds SET auction_deck_cursor = v_cursor WHERE id = p_round_id;

  IF v_item_id IS NULL THEN
    RETURN public.auction_autofill_incomplete(p_round_id);
  END IF;

  SELECT * INTO v_item FROM category_items WHERE id = v_item_id;
  SELECT count(*)::integer INTO v_count FROM public.auction_incomplete_players(p_round_id);
  SELECT room_player_id INTO v_opener
  FROM public.auction_incomplete_players(p_round_id) p
  WHERE p.ord = (v_round.opener_index % GREATEST(v_count, 1))
  LIMIT 1;

  SELECT coalesce(max(sequence_index), 0) + 1 INTO v_seq FROM auctions WHERE round_id = p_round_id;
  v_secs := public.auction_duration_seconds(v_room);

  INSERT INTO auctions (
    round_id, room_id, category_item_id, sequence_index,
    starting_price, current_bid, status, opens_at, ends_at,
    opener_room_player_id
  ) VALUES (
    p_round_id, v_room.id, v_item.id, v_seq,
    0, NULL, 'open', now(), now() + make_interval(secs => v_secs),
    v_opener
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

-- ---------------------------------------------------------------------------
-- 5. place_auction_bid — non-negative; min via auction_min_next_bid; no > budget
-- ---------------------------------------------------------------------------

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
  v_room rooms%ROWTYPE;
  v_me room_players%ROWTYPE;
  v_min integer;
  v_budget integer;
  v_eligible_others integer;
  v_secs integer;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;

  SELECT * INTO v_auction FROM auctions WHERE id = p_auction_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'AUCTION_NOT_FOUND'; END IF;
  IF v_auction.status <> 'open' THEN RAISE EXCEPTION 'AUCTION_CLOSED'; END IF;
  IF now() >= v_auction.ends_at THEN RAISE EXCEPTION 'TIMER_EXPIRED'; END IF;

  SELECT * INTO v_round FROM rounds WHERE id = v_auction.round_id;
  SELECT * INTO v_room FROM rooms WHERE id = v_auction.room_id;
  SELECT * INTO v_me FROM room_players
  WHERE room_id = v_auction.room_id AND user_id = v_uid AND is_removed = false
  LIMIT 1;
  IF NOT FOUND THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;

  IF p_amount IS NULL OR p_amount < 0 THEN
    RAISE EXCEPTION 'INVALID_BID';
  END IF;

  IF EXISTS (
    SELECT 1 FROM player_round_states
    WHERE round_id = v_auction.round_id AND room_player_id = v_me.id AND picks_count >= 5
  ) THEN
    RAISE EXCEPTION 'DRAFT_FULL';
  END IF;

  IF v_auction.highest_bidder_id IS NOT NULL AND v_auction.highest_bidder_id = v_me.id THEN
    RAISE EXCEPTION 'ALREADY_LEADING';
  END IF;

  IF EXISTS (
    SELECT 1 FROM auction_passes WHERE auction_id = p_auction_id AND room_player_id = v_me.id
  ) THEN
    RAISE EXCEPTION 'ALREADY_PASSED';
  END IF;

  v_min := public.auction_min_next_bid(v_auction);
  IF p_amount < v_min THEN
    RAISE EXCEPTION 'INVALID_BID';
  END IF;

  SELECT budget_remaining INTO v_budget FROM player_round_states
  WHERE round_id = v_auction.round_id AND room_player_id = v_me.id;
  IF p_amount > coalesce(v_budget, 0) THEN RAISE EXCEPTION 'INSUFFICIENT_FUNDS'; END IF;

  IF p_amount > 0 AND NOT public.auction_can_afford_bid(
    v_auction.round_id, v_me.id, p_amount, v_round.selected_category_id, v_auction.category_item_id
  ) THEN
    RAISE EXCEPTION 'FEASIBILITY_BLOCK';
  END IF;

  v_secs := public.auction_duration_seconds(v_room);

  INSERT INTO auction_bids (auction_id, room_player_id, amount)
  VALUES (p_auction_id, v_me.id, p_amount);

  UPDATE auctions SET
    current_bid = p_amount,
    highest_bidder_id = v_me.id,
    ends_at = now() + make_interval(secs => v_secs),
    extended = true
  WHERE id = p_auction_id
  RETURNING * INTO v_auction;

  UPDATE rounds SET phase_ends_at = v_auction.ends_at WHERE id = v_auction.round_id;

  SELECT count(*)::integer INTO v_eligible_others
  FROM public.auction_incomplete_players(v_auction.round_id) p
  WHERE p.room_player_id <> v_me.id
    AND NOT EXISTS (
      SELECT 1 FROM auction_passes ap
      WHERE ap.auction_id = p_auction_id AND ap.room_player_id = p.room_player_id
    );

  IF v_eligible_others = 0 THEN
    PERFORM public.award_auction(p_auction_id);
    RETURN public.open_next_auction(v_auction.round_id);
  END IF;

  RETURN public.get_auction_state(v_auction.round_id);
END;
$$;

-- ---------------------------------------------------------------------------
-- Version probes
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.gameplay_rules_version()
RETURNS text LANGUAGE sql STABLE AS $$ SELECT 'v2.8.2'::text; $$;

CREATE OR REPLACE FUNCTION public.pass_rules_version()
RETURNS text LANGUAGE sql STABLE AS $$ SELECT 'v2.8.2'::text; $$;

CREATE OR REPLACE FUNCTION public.arena_rules_version()
RETURNS text LANGUAGE sql STABLE AS $$ SELECT 'v2.8.2'::text; $$;

GRANT EXECUTE ON FUNCTION public.auction_min_next_bid(auctions) TO authenticated;
GRANT EXECUTE ON FUNCTION public.open_next_auction(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.place_auction_bid(uuid, integer) TO authenticated;