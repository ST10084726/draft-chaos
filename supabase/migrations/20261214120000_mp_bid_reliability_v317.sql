/*
# Draft Chaos V3.17 — bid/pass reliability (timeouts + idempotency)

Root cause addressed:
- Concurrent place_auction_bid holds FOR UPDATE while get_auction_state runs,
  so rival bids block. Clients had no RPC timeout → SUBMITTING… stuck forever.

This script:
- Adds optional client_action_id for bid idempotency (safe retries after timeout)
- Sets statement_timeout + lock_timeout so hung locks fail fast
- Keeps bidding rules unchanged ($1 min step, budget, feasibility, timer)

Apply manually in Supabase SQL Editor after V3.16.
Safe to re-run.
*/

BEGIN;

ALTER TABLE public.auction_bids
  ADD COLUMN IF NOT EXISTS client_action_id uuid;

CREATE UNIQUE INDEX IF NOT EXISTS auction_bids_client_action_id_uidx
  ON public.auction_bids (client_action_id)
  WHERE client_action_id IS NOT NULL;

-- Replace 2-arg signature with DEFAULT NULL third arg (PostgREST accepts 2 or 3 params).
DROP FUNCTION IF EXISTS public.place_auction_bid(uuid, integer);
DROP FUNCTION IF EXISTS public.place_auction_bid(uuid, integer, uuid);

CREATE OR REPLACE FUNCTION public.place_auction_bid(
  p_auction_id uuid,
  p_amount integer,
  p_client_action_id uuid DEFAULT NULL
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
  v_secs integer;
  v_existing auction_bids%ROWTYPE;
BEGIN
  SET LOCAL statement_timeout = '8s';
  SET LOCAL lock_timeout = '3s';

  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;

  -- Idempotent replay: same client action already inserted.
  IF p_client_action_id IS NOT NULL THEN
    SELECT * INTO v_existing FROM auction_bids WHERE client_action_id = p_client_action_id LIMIT 1;
    IF FOUND THEN
      SELECT * INTO v_auction FROM auctions WHERE id = v_existing.auction_id;
      IF FOUND THEN
        RETURN public.get_auction_state(v_auction.round_id);
      END IF;
      RETURN public.get_auction_state(
        (SELECT round_id FROM auctions WHERE id = p_auction_id)
      );
    END IF;
  END IF;

  SELECT * INTO v_auction FROM auctions WHERE id = p_auction_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'AUCTION_NOT_FOUND'; END IF;
  IF v_auction.status <> 'open' THEN RAISE EXCEPTION 'AUCTION_CLOSED'; END IF;
  IF now() >= v_auction.ends_at THEN RAISE EXCEPTION 'TIMER_EXPIRED'; END IF;

  SELECT * INTO v_round FROM rounds WHERE id = v_auction.round_id FOR UPDATE;
  SELECT * INTO v_room FROM rooms WHERE id = v_auction.room_id;
  PERFORM public.apply_room_presence_stale(v_room.id);

  SELECT * INTO v_me FROM room_players
  WHERE room_id = v_auction.room_id AND user_id = v_uid AND is_removed = false LIMIT 1;
  IF NOT FOUND THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;

  IF p_amount IS NULL OR p_amount < 1 THEN RAISE EXCEPTION 'INVALID_BID'; END IF;

  IF EXISTS (
    SELECT 1 FROM player_round_states
    WHERE round_id = v_auction.round_id AND room_player_id = v_me.id AND picks_count >= 5
  ) THEN RAISE EXCEPTION 'DRAFT_FULL'; END IF;

  IF v_auction.highest_bidder_id IS NOT NULL AND v_auction.highest_bidder_id = v_me.id THEN
    RAISE EXCEPTION 'ALREADY_LEADING';
  END IF;

  IF EXISTS (
    SELECT 1 FROM auction_passes WHERE auction_id = p_auction_id AND room_player_id = v_me.id
  ) THEN RAISE EXCEPTION 'ALREADY_PASSED'; END IF;

  v_min := public.auction_min_next_bid(v_auction);
  IF p_amount < v_min THEN RAISE EXCEPTION 'OUTBID'; END IF;

  SELECT budget_remaining INTO v_budget FROM player_round_states
  WHERE round_id = v_auction.round_id AND room_player_id = v_me.id;
  IF p_amount > coalesce(v_budget, 0) THEN RAISE EXCEPTION 'INSUFFICIENT_FUNDS'; END IF;

  IF NOT public.auction_can_afford_bid(
    v_auction.round_id, v_me.id, p_amount, v_round.selected_category_id, v_auction.category_item_id
  ) THEN RAISE EXCEPTION 'FEASIBILITY_BLOCK'; END IF;

  v_secs := public.auction_duration_seconds(v_room);

  BEGIN
    INSERT INTO auction_bids (auction_id, room_player_id, amount, client_action_id)
    VALUES (p_auction_id, v_me.id, p_amount, p_client_action_id);
  EXCEPTION WHEN unique_violation THEN
    -- Concurrent duplicate client_action_id — treat as success and return live state.
    RETURN public.get_auction_state(v_auction.round_id);
  END;

  UPDATE auctions SET
    current_bid = p_amount, highest_bidder_id = v_me.id,
    ends_at = now() + make_interval(secs => v_secs), extended = true
  WHERE id = p_auction_id RETURNING * INTO v_auction;

  UPDATE rounds SET phase_ends_at = v_auction.ends_at WHERE id = v_auction.round_id;

  IF public.auction_try_close_early(p_auction_id) THEN
    RETURN public.open_next_auction(v_auction.round_id);
  END IF;

  RETURN public.get_auction_state(v_auction.round_id);
END;
$$;

DROP FUNCTION IF EXISTS public.pass_auction(uuid);
DROP FUNCTION IF EXISTS public.pass_auction(uuid, uuid);

CREATE OR REPLACE FUNCTION public.pass_auction(
  p_auction_id uuid,
  p_client_action_id uuid DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_auction auctions%ROWTYPE;
  v_me room_players%ROWTYPE;
BEGIN
  SET LOCAL statement_timeout = '8s';
  SET LOCAL lock_timeout = '3s';

  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;
  -- p_client_action_id reserved for client correlation; pass is already idempotent via PK.
  PERFORM p_client_action_id;

  SELECT * INTO v_auction FROM auctions WHERE id = p_auction_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'AUCTION_NOT_FOUND'; END IF;
  IF v_auction.status <> 'open' THEN RAISE EXCEPTION 'AUCTION_CLOSED'; END IF;

  PERFORM public.apply_room_presence_stale(v_auction.room_id);

  SELECT * INTO v_me FROM room_players
  WHERE room_id = v_auction.room_id AND user_id = v_uid AND is_removed = false LIMIT 1;
  IF NOT FOUND THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;

  IF v_auction.highest_bidder_id = v_me.id AND v_auction.current_bid IS NOT NULL THEN
    RAISE EXCEPTION 'CANNOT_PASS_WHILE_LEADING';
  END IF;

  IF EXISTS (
    SELECT 1 FROM player_round_states
    WHERE round_id = v_auction.round_id AND room_player_id = v_me.id AND picks_count >= 5
  ) THEN RAISE EXCEPTION 'DRAFT_FULL'; END IF;

  IF EXISTS (
    SELECT 1 FROM auction_passes WHERE auction_id = p_auction_id AND room_player_id = v_me.id
  ) THEN
    RETURN public.get_auction_state(v_auction.round_id);
  END IF;

  INSERT INTO auction_passes (auction_id, room_player_id, used_protected_pass)
  VALUES (p_auction_id, v_me.id, false);

  IF public.auction_try_close_early(p_auction_id) THEN
    RETURN public.open_next_auction(v_auction.round_id);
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
  SET LOCAL statement_timeout = '8s';
  SET LOCAL lock_timeout = '3s';

  SELECT * INTO v_auction FROM auctions WHERE id = p_auction_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'AUCTION_NOT_FOUND'; END IF;

  IF v_auction.status <> 'open' THEN
    RETURN public.get_auction_state(v_auction.round_id);
  END IF;

  IF now() < v_auction.ends_at THEN
    RAISE EXCEPTION 'TIMER_NOT_EXPIRED';
  END IF;

  PERFORM public.apply_room_presence_stale(v_auction.room_id);
  PERFORM public.award_auction(p_auction_id);
  RETURN public.open_next_auction(v_auction.round_id);
END;
$$;

REVOKE ALL ON FUNCTION public.place_auction_bid(uuid, integer, uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.place_auction_bid(uuid, integer, uuid) TO authenticated;

REVOKE ALL ON FUNCTION public.pass_auction(uuid, uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.pass_auction(uuid, uuid) TO authenticated;

REVOKE ALL ON FUNCTION public.finalize_auction(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.finalize_auction(uuid) TO authenticated;

COMMIT;
