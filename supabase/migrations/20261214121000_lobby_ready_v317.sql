/*
# Draft Chaos V3.17 — Lobby Ready-Up (server enforcement)

Reuses existing room_players.is_ready / set_ready / is_connected.
Restores PLAYERS_NOT_READY on start_live_auction (removed by simplify-start).
Clears ready when a player disconnects or goes stale.

Apply manually in Supabase SQL Editor. Safe to re-run.
Phase 3 preparing handshake is NOT included yet.
*/

BEGIN;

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
  UPDATE room_players
  SET is_connected = false,
      is_ready = false
  WHERE room_id = p_room_id
    AND is_removed = false
    AND intentionally_left = false
    AND is_connected = true
    AND last_seen_at < now() - v_grace;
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
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;

  UPDATE room_players
  SET is_connected = false,
      is_ready = false,
      last_seen_at = now()
  WHERE room_id = p_room_id
    AND user_id = v_uid
    AND intentionally_left = false
    AND is_removed = false;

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
      is_ready = CASE
        WHEN coalesce(v_was_connected, false) THEN is_ready
        ELSE false
      END
  WHERE room_id = p_room_id
    AND user_id = v_uid
    AND is_removed = false
    AND intentionally_left = false
  RETURNING * INTO v_player;

  IF NOT FOUND THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;
  RETURN jsonb_build_object('player', to_jsonb(v_player), 'server_time', now());
END;
$$;

-- Patch start_live_auction: keep Arena V2.4 flow, add ready + roster checks.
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
  v_ready_count integer;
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

  PERFORM public.apply_room_presence_stale(p_room_id);

  SELECT
    count(*) FILTER (WHERE is_removed = false AND intentionally_left = false),
    count(*) FILTER (
      WHERE is_removed = false
        AND intentionally_left = false
        AND is_connected = true
    ),
    count(*) FILTER (
      WHERE is_removed = false
        AND intentionally_left = false
        AND is_connected = true
        AND is_ready = true
    )
  INTO v_active_count, v_connected_count, v_ready_count
  FROM room_players
  WHERE room_id = p_room_id;

  IF v_active_count < 2 THEN RAISE EXCEPTION 'NEED_MORE_PLAYERS'; END IF;
  IF v_connected_count < 2 THEN RAISE EXCEPTION 'NEED_MORE_PLAYERS'; END IF;
  IF v_ready_count < v_connected_count THEN RAISE EXCEPTION 'PLAYERS_NOT_READY'; END IF;
  -- Host must remove disconnected roster seats before start (no silent exclude).
  IF v_active_count > v_connected_count THEN
    RAISE EXCEPTION 'PLAYERS_NOT_READY';
  END IF;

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

REVOKE ALL ON FUNCTION public.apply_room_presence_stale(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.apply_room_presence_stale(uuid) TO authenticated;
REVOKE ALL ON FUNCTION public.mark_disconnected(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.mark_disconnected(uuid) TO authenticated;
REVOKE ALL ON FUNCTION public.heartbeat(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.heartbeat(uuid) TO authenticated;
REVOKE ALL ON FUNCTION public.start_live_auction(uuid, text, text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.start_live_auction(uuid, text, text) TO authenticated;

COMMIT;
