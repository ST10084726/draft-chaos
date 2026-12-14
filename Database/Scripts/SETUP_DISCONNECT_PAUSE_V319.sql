/*
# Draft Chaos V3.19 — Mid-game disconnect grace + auction pause

## Policy decisions (documented before implement)

1. pagehide / mark_disconnected: set is_connected=false immediately for UI
   ("Reconnecting…") and start grace_until = now() + presence grace (18s).
2. During grace: player remains in auction_incomplete_players (no auto-pass /
   unanimous skip shrink / free-allocate targeting them as "gone").
3. Hard-connected count < 2 during auctioning: authoritative PAUSE — freeze
   remaining ms on open auction; do not finalize, open next, or consume skips.
4. After grace expires: disconnected players leave the incomplete set. If >=2
   hard-connected remain, game continues among them. Leading bids are NOT
   cleared; awards still go to highest_bidder when a lot completes.
5. Hard-connected = 0: stay paused (EVERYONE_DISCONNECTED) until someone
   heartbeats back — do not finish the round automatically.
6. incomplete=1 auto-fill only when hard-connected >= 2 (true solo leftover
   among a live table — not "everyone else DC'd").
7. Host transfer grace (45s) stays separate from presence grace (18s).
8. Mid-game reconnect does not require lobby Ready-up.
9. Intentionally left / removed players never receive grace.

Unresolved / deferred:
- Whether a disconnected leading bidder should void on grace expiry (NO — keep bid).
- Host-only "force continue" UI (not built; auto-resume when connected >= 2).

Apply manually after V3.18. Safe to re-run.
*/

BEGIN;

ALTER TABLE public.room_players
  ADD COLUMN IF NOT EXISTS grace_until timestamptz;

ALTER TABLE public.auctions
  ADD COLUMN IF NOT EXISTS paused_at timestamptz,
  ADD COLUMN IF NOT EXISTS pause_remaining_ms integer;

COMMENT ON COLUMN public.room_players.grace_until IS
  'Soft-disconnect grace; while > now(), still counts for auction eligibility';

-- ---------------------------------------------------------------------------
-- Presence with grace
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.apply_room_presence_stale(p_room_id uuid)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_grace interval;
BEGIN
  v_grace := make_interval(secs => public.room_presence_grace_seconds());

  -- Missed heartbeats while still marked connected → soft disconnect + grace
  UPDATE room_players
  SET is_connected = false,
      is_ready = false,
      prepared_attempt_id = NULL,
      grace_until = coalesce(grace_until, now() + v_grace)
  WHERE room_id = p_room_id
    AND is_removed = false
    AND intentionally_left = false
    AND is_connected = true
    AND last_seen_at < now() - v_grace;

  -- Expire grace windows
  UPDATE room_players
  SET grace_until = NULL
  WHERE room_id = p_room_id
    AND grace_until IS NOT NULL
    AND grace_until <= now();

  PERFORM public.sync_auction_connection_pause(p_room_id);
END;
$$;

CREATE OR REPLACE FUNCTION public.mark_disconnected(p_room_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_grace interval;
  v_room rooms%ROWTYPE;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;
  v_grace := make_interval(secs => public.room_presence_grace_seconds());

  SELECT * INTO v_room FROM rooms WHERE id = p_room_id;

  UPDATE room_players
  SET is_connected = false,
      is_ready = false,
      prepared_attempt_id = NULL,
      last_seen_at = now(),
      grace_until = CASE
        WHEN v_room.status IN ('lobby', 'finished') THEN NULL
        ELSE coalesce(grace_until, now() + v_grace)
      END
  WHERE room_id = p_room_id
    AND user_id = v_uid
    AND intentionally_left = false
    AND is_removed = false;

  IF v_room.status IS NOT NULL AND v_room.status NOT IN ('lobby', 'finished') THEN
    PERFORM public.sync_auction_connection_pause(p_room_id);
  END IF;

  RETURN jsonb_build_object('ok', true);
END;
$$;

CREATE OR REPLACE FUNCTION public.heartbeat(p_room_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_player room_players%ROWTYPE;
  v_was_connected boolean;
  v_status text;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;

  SELECT is_connected INTO v_was_connected
  FROM room_players
  WHERE room_id = p_room_id
    AND user_id = v_uid
    AND is_removed = false
    AND intentionally_left = false;

  UPDATE room_players
  SET is_connected = true,
      last_seen_at = now(),
      grace_until = NULL,
      is_ready = CASE
        WHEN coalesce(v_was_connected, false) THEN is_ready
        ELSE false
      END,
      prepared_attempt_id = CASE
        WHEN coalesce(v_was_connected, false) THEN prepared_attempt_id
        ELSE NULL
      END
  WHERE room_id = p_room_id
    AND user_id = v_uid
    AND is_removed = false
    AND intentionally_left = false
  RETURNING * INTO v_player;

  IF NOT FOUND THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;

  SELECT status INTO v_status FROM rooms WHERE id = p_room_id;
  IF v_status IS NOT NULL AND v_status NOT IN ('lobby', 'finished') THEN
    PERFORM public.sync_auction_connection_pause(p_room_id);
  END IF;

  RETURN jsonb_build_object('player', to_jsonb(v_player), 'server_time', now());
END;
$$;

-- ---------------------------------------------------------------------------
-- Pause / resume
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.auction_hard_connected_count(p_room_id uuid)
RETURNS integer
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT count(*)::integer
  FROM room_players
  WHERE room_id = p_room_id
    AND is_removed = false
    AND intentionally_left = false
    AND is_connected = true;
$$;

CREATE OR REPLACE FUNCTION public.sync_auction_connection_pause(p_room_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_room rooms%ROWTYPE;
  v_auction auctions%ROWTYPE;
  v_connected integer;
  v_reason text;
  v_remaining integer;
  v_pause jsonb;
BEGIN
  SELECT * INTO v_room FROM rooms WHERE id = p_room_id FOR UPDATE;
  IF NOT FOUND THEN RETURN jsonb_build_object('ok', false); END IF;

  IF v_room.status IS DISTINCT FROM 'auctioning' THEN
    -- Clear stale pause metadata outside live auctions
    IF (v_room.settings -> 'auction_pause' ->> 'active') = 'true' THEN
      UPDATE rooms SET
        settings = coalesce(settings, '{}'::jsonb) - 'auction_pause',
        updated_at = now()
      WHERE id = p_room_id;
    END IF;
    RETURN jsonb_build_object('ok', true, 'paused', false);
  END IF;

  SELECT * INTO v_auction FROM auctions
  WHERE room_id = p_room_id AND status = 'open'
  ORDER BY sequence_index DESC
  LIMIT 1
  FOR UPDATE;

  IF NOT FOUND THEN
    RETURN jsonb_build_object('ok', true, 'paused', false);
  END IF;

  v_connected := public.auction_hard_connected_count(p_room_id);

  IF v_connected < 2 THEN
    v_reason := CASE WHEN v_connected = 0 THEN 'EVERYONE_DISCONNECTED' ELSE 'INSUFFICIENT_PLAYERS' END;

    IF v_auction.paused_at IS NULL THEN
      v_remaining := GREATEST(
        0,
        floor(EXTRACT(EPOCH FROM (v_auction.ends_at - now())) * 1000)
      )::integer;
      -- Cap absurd far-future ends_at
      IF v_remaining > 120000 THEN v_remaining := 30000; END IF;

      UPDATE auctions SET
        paused_at = now(),
        pause_remaining_ms = v_remaining,
        ends_at = now() + interval '100 years'
      WHERE id = v_auction.id;

      UPDATE rounds SET phase_ends_at = now() + interval '100 years'
      WHERE id = v_auction.round_id;

      v_pause := jsonb_build_object(
        'active', true,
        'reason', v_reason,
        'auction_id', v_auction.id,
        'remaining_ms', v_remaining,
        'paused_at', now(),
        'connected_count', v_connected
      );
      UPDATE rooms SET
        settings = coalesce(settings, '{}'::jsonb) || jsonb_build_object('auction_pause', v_pause),
        updated_at = now()
      WHERE id = p_room_id;
    ELSE
      -- Refresh reason / connected count only
      v_pause := coalesce(v_room.settings -> 'auction_pause', '{}'::jsonb) || jsonb_build_object(
        'active', true,
        'reason', v_reason,
        'connected_count', v_connected
      );
      UPDATE rooms SET
        settings = coalesce(settings, '{}'::jsonb) || jsonb_build_object('auction_pause', v_pause),
        updated_at = now()
      WHERE id = p_room_id;
    END IF;

    RETURN jsonb_build_object('ok', true, 'paused', true, 'reason', v_reason, 'connected', v_connected);
  END IF;

  -- Resume if previously paused
  IF v_auction.paused_at IS NOT NULL THEN
    v_remaining := coalesce(v_auction.pause_remaining_ms, 30000);
    UPDATE auctions SET
      ends_at = now() + (v_remaining::text || ' milliseconds')::interval,
      paused_at = NULL,
      pause_remaining_ms = NULL
    WHERE id = v_auction.id
    RETURNING * INTO v_auction;

    UPDATE rounds SET phase_ends_at = v_auction.ends_at WHERE id = v_auction.round_id;

    UPDATE rooms SET
      settings = coalesce(settings, '{}'::jsonb) - 'auction_pause',
      updated_at = now()
    WHERE id = p_room_id;

    RETURN jsonb_build_object('ok', true, 'paused', false, 'resumed', true, 'ends_at', v_auction.ends_at);
  END IF;

  -- Ensure pause flag cleared
  IF (v_room.settings -> 'auction_pause' ->> 'active') = 'true' THEN
    UPDATE rooms SET
      settings = coalesce(settings, '{}'::jsonb) - 'auction_pause',
      updated_at = now()
    WHERE id = p_room_id;
  END IF;

  RETURN jsonb_build_object('ok', true, 'paused', false, 'connected', v_connected);
END;
$$;

-- ---------------------------------------------------------------------------
-- Eligibility: connected OR still in grace
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.auction_incomplete_players(p_round_id uuid)
RETURNS TABLE (room_player_id uuid, joined_at timestamptz, picks_count integer, ord integer)
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT rp.id, rp.joined_at, prs.picks_count,
         (row_number() OVER (ORDER BY rp.joined_at ASC))::integer - 1 AS ord
  FROM player_round_states prs
  JOIN room_players rp ON rp.id = prs.room_player_id
  WHERE prs.round_id = p_round_id
    AND prs.picks_count < 5
    AND rp.is_removed = false
    AND rp.intentionally_left = false
    AND (
      rp.is_connected = true
      OR (rp.grace_until IS NOT NULL AND rp.grace_until > now())
    )
  ORDER BY rp.joined_at ASC;
$$;

-- ---------------------------------------------------------------------------
-- open_next_auction: pause gate + safer solo auto-fill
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
  v_connected integer;
  v_pause jsonb;
BEGIN
  SELECT * INTO v_round FROM rounds WHERE id = p_round_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROUND_NOT_FOUND'; END IF;
  SELECT * INTO v_room FROM rooms WHERE id = v_round.room_id FOR UPDATE;

  IF EXISTS (SELECT 1 FROM auctions WHERE round_id = p_round_id AND status = 'open') THEN
    RETURN public.get_auction_state(p_round_id);
  END IF;

  PERFORM public.apply_room_presence_stale(v_room.id);
  -- Re-read room after pause sync
  SELECT * INTO v_room FROM rooms WHERE id = v_round.room_id;

  v_connected := public.auction_hard_connected_count(v_room.id);
  IF v_connected < 2 THEN
    v_pause := jsonb_build_object(
      'active', true,
      'reason', CASE WHEN v_connected = 0 THEN 'EVERYONE_DISCONNECTED' ELSE 'INSUFFICIENT_PLAYERS' END,
      'connected_count', v_connected,
      'blocked_open_next', true,
      'paused_at', now()
    );
    UPDATE rooms SET
      settings = coalesce(settings, '{}'::jsonb) || jsonb_build_object('auction_pause', v_pause),
      updated_at = now()
    WHERE id = v_room.id;
    RETURN public.get_auction_state(p_round_id);
  END IF;

  SELECT count(*)::integer INTO v_incomplete FROM public.auction_incomplete_players(p_round_id);
  IF v_incomplete = 0 THEN RETURN public.auction_finish_round(p_round_id); END IF;

  IF v_incomplete = 1 AND v_connected >= 2 THEN
    SELECT room_player_id INTO v_only FROM public.auction_incomplete_players(p_round_id) LIMIT 1;
    PERFORM public.auction_fill_remaining_free(p_round_id, v_only);
    UPDATE rounds SET last_auction_outcome = jsonb_build_object(
      'kind', 'forced', 'item_name', 'Squad auto-completed', 'price', 0,
      'room_player_id', v_only, 'at', now()) WHERE id = p_round_id;
    RETURN public.auction_finish_round(p_round_id);
  END IF;

  IF v_incomplete = 1 AND v_connected < 2 THEN
    RETURN public.get_auction_state(p_round_id);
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
    IF v_item_id IS NOT NULL AND NOT (v_item_id = ANY (v_owned)) THEN EXIT; END IF;
    v_item_id := NULL;
  END LOOP;
  UPDATE rounds SET auction_deck_cursor = v_cursor WHERE id = p_round_id;

  IF v_item_id IS NULL THEN RETURN public.auction_autofill_incomplete(p_round_id); END IF;

  SELECT * INTO v_item FROM category_items WHERE id = v_item_id;
  SELECT count(*)::integer INTO v_count FROM public.auction_incomplete_players(p_round_id);
  SELECT room_player_id INTO v_opener
  FROM public.auction_incomplete_players(p_round_id) p
  WHERE p.ord = (v_round.opener_index % GREATEST(v_count, 1)) LIMIT 1;

  SELECT coalesce(max(sequence_index), 0) + 1 INTO v_seq FROM auctions WHERE round_id = p_round_id;
  v_secs := public.auction_duration_seconds(v_room);

  INSERT INTO auctions (
    round_id, room_id, category_item_id, sequence_index,
    starting_price, current_bid, status, opens_at, ends_at, opener_room_player_id
  ) VALUES (
    p_round_id, v_room.id, v_item.id, v_seq,
    1, NULL, 'open', now(), now() + make_interval(secs => v_secs), v_opener
  ) RETURNING * INTO v_auction;

  UPDATE rounds SET status = 'auctioning', phase_started_at = now(), phase_ends_at = v_auction.ends_at
  WHERE id = p_round_id;
  UPDATE rooms SET
    status = 'auctioning',
    settings = coalesce(settings, '{}'::jsonb) - 'auction_pause',
    updated_at = now()
  WHERE id = v_room.id;

  RETURN public.get_auction_state(p_round_id);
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

  PERFORM public.apply_room_presence_stale(v_auction.room_id);
  SELECT * INTO v_auction FROM auctions WHERE id = p_auction_id;

  IF v_auction.paused_at IS NOT NULL THEN
    RETURN public.get_auction_state(v_auction.round_id);
  END IF;

  IF now() < v_auction.ends_at THEN
    RAISE EXCEPTION 'TIMER_NOT_EXPIRED';
  END IF;

  PERFORM public.award_auction(p_auction_id);
  RETURN public.open_next_auction(v_auction.round_id);
END;
$$;

CREATE OR REPLACE FUNCTION public.auction_try_close_early(p_auction_id uuid)
RETURNS boolean
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_auction auctions%ROWTYPE;
  v_left integer;
BEGIN
  SELECT * INTO v_auction FROM auctions WHERE id = p_auction_id FOR UPDATE;
  IF NOT FOUND OR v_auction.status <> 'open' THEN RETURN false; END IF;

  PERFORM public.apply_room_presence_stale(v_auction.room_id);
  SELECT * INTO v_auction FROM auctions WHERE id = p_auction_id;
  IF v_auction.paused_at IS NOT NULL THEN RETURN false; END IF;
  IF public.auction_hard_connected_count(v_auction.room_id) < 2 THEN RETURN false; END IF;

  IF v_auction.highest_bidder_id IS NOT NULL AND v_auction.current_bid IS NOT NULL THEN
    v_left := public.auction_competitors_remaining(v_auction);
    IF v_left > 0 THEN RETURN false; END IF;
  ELSE
    IF NOT public.auction_unanimous_pass(v_auction) THEN RETURN false; END IF;
  END IF;

  PERFORM public.award_auction(p_auction_id);
  RETURN true;
END;
$$;

-- Bid/pass: reject while paused (re-read after presence sync)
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

  SELECT * INTO v_round FROM rounds WHERE id = v_auction.round_id FOR UPDATE;
  SELECT * INTO v_room FROM rooms WHERE id = v_auction.room_id;
  PERFORM public.apply_room_presence_stale(v_room.id);
  SELECT * INTO v_auction FROM auctions WHERE id = p_auction_id;

  IF v_auction.paused_at IS NOT NULL THEN RAISE EXCEPTION 'AUCTION_PAUSED'; END IF;
  IF now() >= v_auction.ends_at THEN RAISE EXCEPTION 'TIMER_EXPIRED'; END IF;

  SELECT * INTO v_me FROM room_players
  WHERE room_id = v_auction.room_id AND user_id = v_uid AND is_removed = false LIMIT 1;
  IF NOT FOUND THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;
  IF NOT coalesce(v_me.is_connected, false) THEN RAISE EXCEPTION 'AUCTION_PAUSED'; END IF;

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
  PERFORM p_client_action_id;

  SELECT * INTO v_auction FROM auctions WHERE id = p_auction_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'AUCTION_NOT_FOUND'; END IF;
  IF v_auction.status <> 'open' THEN RAISE EXCEPTION 'AUCTION_CLOSED'; END IF;

  PERFORM public.apply_room_presence_stale(v_auction.room_id);
  SELECT * INTO v_auction FROM auctions WHERE id = p_auction_id;
  IF v_auction.paused_at IS NOT NULL THEN RAISE EXCEPTION 'AUCTION_PAUSED'; END IF;

  SELECT * INTO v_me FROM room_players
  WHERE room_id = v_auction.room_id AND user_id = v_uid AND is_removed = false LIMIT 1;
  IF NOT FOUND THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;
  IF NOT coalesce(v_me.is_connected, false) THEN RAISE EXCEPTION 'AUCTION_PAUSED'; END IF;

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

REVOKE ALL ON FUNCTION public.sync_auction_connection_pause(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.sync_auction_connection_pause(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.auction_hard_connected_count(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.apply_room_presence_stale(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.mark_disconnected(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.heartbeat(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.open_next_auction(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.finalize_auction(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.auction_try_close_early(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.place_auction_bid(uuid, integer, uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.pass_auction(uuid, uuid) TO authenticated;

COMMIT;
