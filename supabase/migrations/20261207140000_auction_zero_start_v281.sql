/*
 # Draft Chaos Auction Zero-Start Hotfix V2.8.1

 Fixes production 23514 on start_live_auction → open_next_auction INSERT:
   auctions.starting_price CHECK (BETWEEN 1 AND 5) blocked starting_price = 0.

 Also allows $0 opening bids (auction_bids.amount >= 0) and updates min-next bid logic.

 Apply in Supabase SQL Editor AFTER gameplay_ux_v28.sql.
 Safe to re-run (DROP CONSTRAINT IF EXISTS / CREATE OR REPLACE).
*/

-- ---------------------------------------------------------------------------
-- Table constraints: zero-inclusive starting prices and bid amounts
-- ---------------------------------------------------------------------------

ALTER TABLE public.auctions
  DROP CONSTRAINT IF EXISTS auctions_starting_price_check;

ALTER TABLE public.auctions
  ADD CONSTRAINT auctions_starting_price_check
  CHECK (starting_price >= 0 AND starting_price <= 5);

COMMENT ON CONSTRAINT auctions_starting_price_check ON public.auctions IS
  'V2.8.1+: new auctions use starting_price = 0; legacy rows may retain 1–5.';

ALTER TABLE public.auction_bids
  DROP CONSTRAINT IF EXISTS auction_bids_amount_check;

ALTER TABLE public.auction_bids
  ADD CONSTRAINT auction_bids_amount_check
  CHECK (amount >= 0);

-- Optional guard: paid bids on closed rows stay non-negative (current_bid unset = no bid yet)
ALTER TABLE public.auctions
  DROP CONSTRAINT IF EXISTS auctions_current_bid_non_negative_check;

ALTER TABLE public.auctions
  ADD CONSTRAINT auctions_current_bid_non_negative_check
  CHECK (current_bid IS NULL OR current_bid >= 0);

-- ---------------------------------------------------------------------------
-- Min next bid: $0 opening bid when no bid; then +$1 increments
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
-- place_auction_bid: reject negatives; allow $0 only as first bid on item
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

CREATE OR REPLACE FUNCTION public.gameplay_rules_version()
RETURNS text LANGUAGE sql STABLE AS $$ SELECT 'v2.8.1'::text; $$;

CREATE OR REPLACE FUNCTION public.pass_rules_version()
RETURNS text LANGUAGE sql STABLE AS $$ SELECT 'v2.8.1'::text; $$;

CREATE OR REPLACE FUNCTION public.arena_rules_version()
RETURNS text LANGUAGE sql STABLE AS $$ SELECT 'v2.8.1'::text; $$;

GRANT EXECUTE ON FUNCTION public.place_auction_bid(uuid, integer) TO authenticated;