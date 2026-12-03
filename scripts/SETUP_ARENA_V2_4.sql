/*
 # Draft Chaos Arena V2.4

 Fixes:
 1. Return to Lobby → Start Game fails because start_live_auction always
    inserts rounds.round_number = 1 while prior rounds remain
    (UNIQUE room_id, round_number).
 2. Default bid window becomes 30s; every accepted bid resets ends_at to now()+30s.

 Apply in Supabase SQL Editor after V2.2/V2.3 are in place.
 Safe to re-run (CREATE OR REPLACE / additive updates only).
 Does not delete historical rounds, bids, picks, votes, or scores.
*/

-- ---------------------------------------------------------------------------
-- Duration helper: default 30; allow 10–60 in settings
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.auction_duration_seconds(p_room rooms)
RETURNS integer
LANGUAGE sql
STABLE
AS $$
  SELECT GREATEST(10, LEAST(60, coalesce((p_room.settings ->> 'auction_seconds')::integer, 30)));
$$;

-- ---------------------------------------------------------------------------
-- return_to_lobby: preserve history; make room startable again
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.return_to_lobby(p_room_id uuid)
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

  -- Idempotent
  IF v_room.status = 'lobby' THEN
    RETURN jsonb_build_object('room', to_jsonb(v_room), 'already_lobby', true);
  END IF;

  IF v_room.status NOT IN ('finished', 'round_results') THEN
    RAISE EXCEPTION 'SESSION_NOT_FINISHED';
  END IF;

  -- Close any stray open auctions from the finished session (should be none)
  UPDATE auctions a
  SET status = 'cancelled', finalized_at = coalesce(finalized_at, now())
  FROM rounds r
  WHERE a.round_id = r.id
    AND r.room_id = p_room_id
    AND a.status = 'open';

  UPDATE room_players
  SET is_ready = false
  WHERE room_id = p_room_id AND is_removed = false;

  UPDATE rooms SET
    status = 'lobby',
    -- Clear category-memory so the same category can be replayed (Scenario B)
    used_category_slugs = '{}',
    -- Force next game onto the 30s standard even if settings still say 15
    settings = coalesce(settings, '{}'::jsonb) || jsonb_build_object('auction_seconds', 30),
    session_payload = coalesce(session_payload, '{}'::jsonb) - 'active_auction_id' - 'auction',
    updated_at = now(),
    expires_at = greatest(coalesce(expires_at, now()), now() + interval '24 hours')
  WHERE id = p_room_id
  RETURNING * INTO v_room;

  RETURN jsonb_build_object('room', to_jsonb(v_room));
END;
$$;

-- ---------------------------------------------------------------------------
-- play_again: keep wipe behaviour but default auction_seconds to 30
-- ---------------------------------------------------------------------------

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

  -- Historical wipe path (Run It Back) — intentional for play_again only
  DELETE FROM auction_passes WHERE auction_id IN (
    SELECT a.id FROM auctions a JOIN rounds r ON r.id = a.round_id WHERE r.room_id = p_room_id
  );
  DELETE FROM auction_bids WHERE auction_id IN (
    SELECT a.id FROM auctions a JOIN rounds r ON r.id = a.round_id WHERE r.room_id = p_room_id
  );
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
    settings = coalesce(settings, '{}'::jsonb) || jsonb_build_object('auction_seconds', 30),
    updated_at = now(),
    expires_at = now() + interval '24 hours'
  WHERE id = p_room_id
  RETURNING * INTO v_room;

  RETURN jsonb_build_object('room', to_jsonb(v_room), 'reset', true);
END;
$$;

-- ---------------------------------------------------------------------------
-- start_live_auction: next round_number; never reuse 1 when history exists
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.start_live_auction(
  p_room_id uuid,
  p_mode text DEFAULT 'random',
  p_category_slug text DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_room rooms%ROWTYPE;
  v_active_count integer;
  v_connected_count integer;
  v_round rounds%ROWTYPE;
  v_mode text := lower(coalesce(nullif(trim(p_mode), ''), 'random'));
  v_slug text;
  v_cat categories%ROWTYPE;
  v_payload jsonb;
  v_next_round integer;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;

  SELECT * INTO v_room FROM rooms WHERE id = p_room_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROOM_NOT_FOUND'; END IF;
  IF v_room.host_user_id <> v_uid THEN RAISE EXCEPTION 'HOST_ONLY'; END IF;

  -- Idempotent: already past lobby
  IF v_room.status <> 'lobby' THEN
    SELECT * INTO v_round FROM rounds
    WHERE room_id = p_room_id
    ORDER BY round_number DESC
    LIMIT 1;
    RETURN jsonb_build_object(
      'room', to_jsonb(v_room),
      'round', to_jsonb(v_round),
      'already_started', true
    );
  END IF;

  SELECT
    count(*) FILTER (WHERE is_removed = false AND intentionally_left = false),
    count(*) FILTER (
      WHERE is_removed = false
        AND intentionally_left = false
        AND is_connected = true
    )
  INTO v_active_count, v_connected_count
  FROM room_players
  WHERE room_id = p_room_id;

  IF v_active_count < 2 THEN RAISE EXCEPTION 'NEED_MORE_PLAYERS'; END IF;
  IF v_connected_count < 2 THEN RAISE EXCEPTION 'NEED_MORE_PLAYERS'; END IF;

  IF v_mode NOT IN ('random', 'choose', 'wheel') THEN
    RAISE EXCEPTION 'INVALID_CATEGORY';
  END IF;

  SELECT coalesce(max(round_number), 0) + 1 INTO v_next_round
  FROM rounds
  WHERE room_id = p_room_id;

  UPDATE rooms SET
    settings = coalesce(settings, '{}'::jsonb) || jsonb_build_object(
      'gameplay', 'auction',
      'category_start_mode', v_mode,
      'auction_seconds', 30
    ),
    used_category_slugs = '{}',
    updated_at = now()
  WHERE id = p_room_id
  RETURNING * INTO v_room;

  IF v_mode = 'wheel' THEN
    INSERT INTO rounds (
      room_id, round_number, status, phase_started_at, phase_ends_at, wheel_payload
    ) VALUES (
      p_room_id, v_next_round, 'wheel', now(), NULL, '{}'::jsonb
    )
    RETURNING * INTO v_round;

    v_payload := public.build_wheel_payload(v_room, v_round);

    UPDATE rounds SET wheel_payload = v_payload WHERE id = v_round.id
    RETURNING * INTO v_round;

    UPDATE rooms SET
      status = 'wheel',
      current_round = v_next_round,
      updated_at = now()
    WHERE id = p_room_id
    RETURNING * INTO v_room;

    RETURN jsonb_build_object('room', to_jsonb(v_room), 'round', to_jsonb(v_round), 'mode', 'wheel');
  END IF;

  IF v_mode = 'choose' THEN
    IF p_category_slug IS NULL OR length(trim(p_category_slug)) = 0 THEN
      RAISE EXCEPTION 'INVALID_CATEGORY';
    END IF;
    v_slug := trim(p_category_slug);
  ELSE
    SELECT e.slug INTO v_slug
    FROM public.eligible_category_rows(p_room_id) e
    ORDER BY random()
    LIMIT 1;
    IF v_slug IS NULL THEN RAISE EXCEPTION 'NO_ELIGIBLE_CATEGORIES'; END IF;
  END IF;

  PERFORM public.validate_auction_category(p_room_id, v_slug);
  SELECT * INTO v_cat FROM categories WHERE slug = v_slug AND is_active = true;
  IF NOT FOUND THEN RAISE EXCEPTION 'INVALID_CATEGORY'; END IF;

  INSERT INTO rounds (
    room_id, round_number, status,
    selected_category_id, selected_category_slug,
    phase_started_at, phase_ends_at
  ) VALUES (
    p_room_id, v_next_round, 'category_reveal',
    v_cat.id, v_cat.slug,
    now(), now()
  )
  RETURNING * INTO v_round;

  UPDATE rooms SET
    status = 'category_reveal',
    current_round = v_next_round,
    used_category_slugs = ARRAY[v_slug],
    updated_at = now()
  WHERE id = p_room_id
  RETURNING * INTO v_room;

  RETURN public.start_auction_round(v_round.id);
END;
$$;

-- ---------------------------------------------------------------------------
-- place_auction_bid: full deadline reset on every accepted bid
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
  v_expected integer;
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

  IF v_auction.current_bid IS NULL THEN
    v_expected := v_auction.starting_price;
  ELSE
    v_expected := v_auction.current_bid + 1;
  END IF;
  IF p_amount <> v_expected THEN RAISE EXCEPTION 'INVALID_BID'; END IF;

  SELECT budget_remaining INTO v_budget FROM player_round_states
  WHERE round_id = v_auction.round_id AND room_player_id = v_me.id;
  IF p_amount > v_budget THEN RAISE EXCEPTION 'INSUFFICIENT_FUNDS'; END IF;

  IF NOT public.auction_can_afford_bid(
    v_auction.round_id, v_me.id, p_amount, v_round.selected_category_id, v_auction.category_item_id
  ) THEN
    RAISE EXCEPTION 'FEASIBILITY_BLOCK';
  END IF;

  v_secs := public.auction_duration_seconds(v_room);

  INSERT INTO auction_bids (auction_id, room_player_id, amount)
  VALUES (p_auction_id, v_me.id, p_amount);

  -- Full reset from authoritative server now (not +30 on previous deadline)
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

-- Prefer 30 in preference defaults when unset
CREATE OR REPLACE FUNCTION public.set_auction_preferences(
  p_room_id uuid,
  p_keep_reserve boolean DEFAULT NULL,
  p_auction_seconds integer DEFAULT NULL,
  p_gives_each integer DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_room rooms%ROWTYPE;
  v_settings jsonb;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;
  SELECT * INTO v_room FROM rooms WHERE id = p_room_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROOM_NOT_FOUND'; END IF;
  IF v_room.host_user_id <> v_uid THEN RAISE EXCEPTION 'HOST_ONLY'; END IF;
  IF v_room.status <> 'lobby' THEN RAISE EXCEPTION 'GAME_ALREADY_STARTED'; END IF;

  v_settings := coalesce(v_room.settings, '{}'::jsonb);

  IF p_keep_reserve IS NOT NULL THEN
    v_settings := v_settings || jsonb_build_object('keep_reserve', p_keep_reserve);
  END IF;

  IF p_auction_seconds IS NOT NULL THEN
    IF p_auction_seconds NOT IN (10, 15, 20, 30, 45, 60) THEN
      RAISE EXCEPTION 'INVALID_DRAFT_TIMER';
    END IF;
    v_settings := v_settings || jsonb_build_object('auction_seconds', p_auction_seconds);
  END IF;

  IF p_gives_each IS NOT NULL THEN
    IF p_gives_each < 0 OR p_gives_each > 5 THEN RAISE EXCEPTION 'INVALID_DRAFT_TIMER'; END IF;
    v_settings := v_settings || jsonb_build_object('gives_each', p_gives_each);
  END IF;

  UPDATE rooms SET settings = v_settings, updated_at = now()
  WHERE id = p_room_id
  RETURNING * INTO v_room;

  RETURN jsonb_build_object('room', to_jsonb(v_room));
END;
$$;

CREATE OR REPLACE FUNCTION public.arena_rules_version()
RETURNS text
LANGUAGE sql
STABLE
AS $$
  SELECT 'v2.4'::text;
$$;

GRANT EXECUTE ON FUNCTION public.return_to_lobby(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.play_again(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.start_live_auction(uuid, text, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.place_auction_bid(uuid, integer) TO authenticated;
GRANT EXECUTE ON FUNCTION public.set_auction_preferences(uuid, boolean, integer, integer) TO authenticated;
GRANT EXECUTE ON FUNCTION public.arena_rules_version() TO authenticated;
GRANT EXECUTE ON FUNCTION public.arena_rules_version() TO anon;
