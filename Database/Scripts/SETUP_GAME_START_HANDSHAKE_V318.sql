/*
# Draft Chaos V3.18 — Game-start handshake (prepare → ack → countdown → commit)

Two-stage start:
  1) Lobby readiness (V3.17)
  2) Preparing Battle + client ack + 3s countdown, then commit auctions

- No rounds / auctions / decks / group skips until countdown completes
- Unique start_attempt_id; stale acks ignored
- Idempotent prepare / ack / advance / commit
- Cancel returns all to lobby and clears failed players' ready

Apply manually in Supabase SQL Editor after SETUP_LOBBY_READY_V317.sql.
Safe to re-run.
*/

BEGIN;

-- ---------------------------------------------------------------------------
-- Schema
-- ---------------------------------------------------------------------------

ALTER TABLE public.rooms DROP CONSTRAINT IF EXISTS rooms_status_check;
ALTER TABLE public.rooms ADD CONSTRAINT rooms_status_check
  CHECK (status IN (
    'lobby', 'nominating', 'category_select', 'category_vote', 'wheel', 'category_reveal',
    'preparing', 'drafting', 'auctioning', 'reveal', 'voting', 'round_results', 'finished'
  ));

ALTER TABLE public.rooms
  ADD COLUMN IF NOT EXISTS start_attempt_id uuid;

ALTER TABLE public.room_players
  ADD COLUMN IF NOT EXISTS prepared_attempt_id uuid;

COMMENT ON COLUMN public.rooms.start_attempt_id IS 'Active prepare/countdown attempt; null in lobby/gameplay';
COMMENT ON COLUMN public.room_players.prepared_attempt_id IS 'start_attempt_id this player has acknowledged';

-- ---------------------------------------------------------------------------
-- Presence: clear prepare ack on disconnect / stale / reconnect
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
  UPDATE room_players
  SET is_connected = false,
      is_ready = false,
      prepared_attempt_id = NULL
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
      prepared_attempt_id = NULL,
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
  RETURN jsonb_build_object('player', to_jsonb(v_player), 'server_time', now());
END;
$$;

-- ---------------------------------------------------------------------------
-- Helpers
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.game_prepare_timeout_seconds()
RETURNS integer
LANGUAGE sql
IMMUTABLE
AS $$ SELECT 25 $$;

CREATE OR REPLACE FUNCTION public.game_start_countdown_seconds()
RETURNS integer
LANGUAGE sql
IMMUTABLE
AS $$ SELECT 3 $$;

CREATE OR REPLACE FUNCTION public.cancel_game_prepare_internal(
  p_room_id uuid,
  p_failed_user_ids uuid[],
  p_fail_reason text
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_room rooms%ROWTYPE;
  v_names text[];
  v_handshake jsonb;
BEGIN
  SELECT array_agg(display_name ORDER BY joined_at)
  INTO v_names
  FROM room_players
  WHERE room_id = p_room_id
    AND user_id = ANY (coalesce(p_failed_user_ids, ARRAY[]::uuid[]));

  UPDATE room_players
  SET is_ready = false,
      prepared_attempt_id = NULL
  WHERE room_id = p_room_id
    AND user_id = ANY (coalesce(p_failed_user_ids, ARRAY[]::uuid[]));

  UPDATE room_players
  SET prepared_attempt_id = NULL
  WHERE room_id = p_room_id;

  v_handshake := jsonb_build_object(
    'phase', 'failed',
    'fail_reason', coalesce(p_fail_reason, 'PREPARE_FAILED'),
    'failed_user_ids', to_jsonb(coalesce(p_failed_user_ids, ARRAY[]::uuid[])),
    'failed_names', to_jsonb(coalesce(v_names, ARRAY[]::text[])),
    'failed_at', now()
  );

  UPDATE rooms SET
    status = 'lobby',
    start_attempt_id = NULL,
    settings = coalesce(settings, '{}'::jsonb) || jsonb_build_object('start_handshake', v_handshake),
    updated_at = now()
  WHERE id = p_room_id
  RETURNING * INTO v_room;

  RETURN jsonb_build_object(
    'room', to_jsonb(v_room),
    'cancelled', true,
    'fail_reason', coalesce(p_fail_reason, 'PREPARE_FAILED'),
    'failed_user_ids', to_jsonb(coalesce(p_failed_user_ids, ARRAY[]::uuid[])),
    'failed_names', to_jsonb(coalesce(v_names, ARRAY[]::text[]))
  );
END;
$$;

-- Commit after successful countdown (creates round / opens wheel or auction).
CREATE OR REPLACE FUNCTION public.commit_live_auction_start(p_room_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_room rooms%ROWTYPE;
  v_handshake jsonb;
  v_mode text;
  v_slug text;
  v_cat categories%ROWTYPE;
  v_payload jsonb;
  v_round rounds%ROWTYPE;
  v_next_round integer;
  v_attempt uuid;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;

  SELECT * INTO v_room FROM rooms WHERE id = p_room_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROOM_NOT_FOUND'; END IF;
  IF NOT public.is_room_member(p_room_id) THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;

  -- Already committed past preparing
  IF v_room.status IS DISTINCT FROM 'preparing' THEN
    IF v_room.status = 'lobby' THEN
      RAISE EXCEPTION 'PREPARE_NOT_ACTIVE';
    END IF;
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

  v_handshake := coalesce(v_room.settings -> 'start_handshake', '{}'::jsonb);
  v_attempt := v_room.start_attempt_id;
  IF v_attempt IS NULL OR (v_handshake ->> 'attempt_id') IS DISTINCT FROM v_attempt::text THEN
    RAISE EXCEPTION 'PREPARE_NOT_ACTIVE';
  END IF;
  IF coalesce(v_handshake ->> 'phase', '') <> 'countdown' THEN
    RAISE EXCEPTION 'COUNTDOWN_NOT_READY';
  END IF;
  IF (v_handshake ->> 'countdown_ends_at') IS NULL
     OR (v_handshake ->> 'countdown_ends_at')::timestamptz > now() THEN
    RAISE EXCEPTION 'COUNTDOWN_NOT_READY';
  END IF;

  v_mode := lower(coalesce(nullif(v_handshake ->> 'mode', ''), 'random'));

  -- Clear handshake before allocating game resources (idempotent path above covers races)
  UPDATE rooms SET
    start_attempt_id = NULL,
    settings = (coalesce(settings, '{}'::jsonb) - 'start_handshake') || jsonb_build_object(
      'gameplay', 'auction',
      'category_start_mode', v_mode,
      'auction_seconds', 30
    ),
    used_category_slugs = '{}',
    updated_at = now()
  WHERE id = p_room_id
  RETURNING * INTO v_room;

  UPDATE room_players
  SET prepared_attempt_id = NULL,
      is_ready = false
  WHERE room_id = p_room_id;

  SELECT coalesce(max(round_number), 0) + 1 INTO v_next_round
  FROM rounds
  WHERE room_id = p_room_id;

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
    v_slug := nullif(trim(coalesce(v_handshake ->> 'category_slug', '')), '');
    IF v_slug IS NULL THEN RAISE EXCEPTION 'INVALID_CATEGORY'; END IF;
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
-- Public RPCs
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.begin_game_prepare(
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
  v_mode text := lower(coalesce(nullif(trim(p_mode), ''), 'random'));
  v_attempt uuid;
  v_roster uuid[];
  v_handshake jsonb;
  v_expires timestamptz;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;

  SELECT * INTO v_room FROM rooms WHERE id = p_room_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROOM_NOT_FOUND'; END IF;
  IF v_room.host_user_id <> v_uid THEN RAISE EXCEPTION 'HOST_ONLY'; END IF;

  -- Idempotent: already preparing / countdown for this host
  IF v_room.status = 'preparing' AND v_room.start_attempt_id IS NOT NULL THEN
    RETURN jsonb_build_object(
      'room', to_jsonb(v_room),
      'already_preparing', true,
      'start_attempt_id', v_room.start_attempt_id
    );
  END IF;

  IF v_room.status <> 'lobby' THEN
    RAISE EXCEPTION 'GAME_ALREADY_STARTED';
  END IF;

  IF v_mode NOT IN ('random', 'choose', 'wheel') THEN
    RAISE EXCEPTION 'INVALID_CATEGORY';
  END IF;
  IF v_mode = 'choose' AND (p_category_slug IS NULL OR length(trim(p_category_slug)) = 0) THEN
    RAISE EXCEPTION 'INVALID_CATEGORY';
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

  IF v_active_count < 2 OR v_connected_count < 2 THEN
    RAISE EXCEPTION 'NEED_MORE_PLAYERS';
  END IF;
  IF v_ready_count < v_connected_count THEN
    RAISE EXCEPTION 'PLAYERS_NOT_READY';
  END IF;
  IF v_active_count > v_connected_count THEN
    RAISE EXCEPTION 'PLAYERS_NOT_READY';
  END IF;

  SELECT array_agg(user_id ORDER BY joined_at)
  INTO v_roster
  FROM room_players
  WHERE room_id = p_room_id
    AND is_removed = false
    AND intentionally_left = false
    AND is_connected = true;

  v_attempt := gen_random_uuid();
  v_expires := now() + make_interval(secs => public.game_prepare_timeout_seconds());

  UPDATE room_players
  SET prepared_attempt_id = NULL
  WHERE room_id = p_room_id;

  v_handshake := jsonb_build_object(
    'attempt_id', v_attempt,
    'mode', v_mode,
    'category_slug', CASE WHEN v_mode = 'choose' THEN trim(p_category_slug) ELSE NULL END,
    'roster_user_ids', to_jsonb(v_roster),
    'prepare_expires_at', v_expires,
    'countdown_ends_at', NULL,
    'phase', 'loading',
    'fail_reason', NULL,
    'failed_user_ids', '[]'::jsonb,
    'failed_names', '[]'::jsonb
  );

  UPDATE rooms SET
    status = 'preparing',
    start_attempt_id = v_attempt,
    settings = coalesce(settings, '{}'::jsonb) || jsonb_build_object('start_handshake', v_handshake),
    updated_at = now()
  WHERE id = p_room_id
  RETURNING * INTO v_room;

  RETURN jsonb_build_object(
    'room', to_jsonb(v_room),
    'start_attempt_id', v_attempt,
    'prepare_expires_at', v_expires
  );
END;
$$;

CREATE OR REPLACE FUNCTION public.ack_game_prepare(
  p_room_id uuid,
  p_attempt_id uuid
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_room rooms%ROWTYPE;
  v_player room_players%ROWTYPE;
  v_handshake jsonb;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;
  IF p_attempt_id IS NULL THEN RAISE EXCEPTION 'INVALID_ATTEMPT'; END IF;

  SELECT * INTO v_room FROM rooms WHERE id = p_room_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROOM_NOT_FOUND'; END IF;

  IF v_room.status <> 'preparing'
     OR v_room.start_attempt_id IS DISTINCT FROM p_attempt_id THEN
    -- Stale ack from a previous attempt — ignore without mutating
    RETURN jsonb_build_object(
      'ok', false,
      'stale', true,
      'room', to_jsonb(v_room)
    );
  END IF;

  v_handshake := coalesce(v_room.settings -> 'start_handshake', '{}'::jsonb);
  IF NOT EXISTS (
    SELECT 1
    FROM jsonb_array_elements_text(coalesce(v_handshake -> 'roster_user_ids', '[]'::jsonb)) AS t(x)
    WHERE x::uuid = v_uid
  ) THEN
    RAISE EXCEPTION 'NOT_IN_START_ROSTER';
  END IF;

  UPDATE room_players
  SET prepared_attempt_id = p_attempt_id,
      is_connected = true,
      last_seen_at = now()
  WHERE room_id = p_room_id
    AND user_id = v_uid
    AND is_removed = false
    AND intentionally_left = false
  RETURNING * INTO v_player;

  IF NOT FOUND THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;

  RETURN jsonb_build_object(
    'ok', true,
    'player', to_jsonb(v_player),
    'room', to_jsonb(v_room),
    'start_attempt_id', p_attempt_id
  );
END;
$$;

CREATE OR REPLACE FUNCTION public.advance_game_prepare(p_room_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_room rooms%ROWTYPE;
  v_handshake jsonb;
  v_attempt uuid;
  v_roster uuid[];
  v_uid_el uuid;
  v_failed uuid[] := ARRAY[]::uuid[];
  v_missing uuid[] := ARRAY[]::uuid[];
  v_connected_ok boolean;
  v_all_prepared boolean;
  v_phase text;
  v_expires timestamptz;
  v_countdown_ends timestamptz;
  v_countdown_at timestamptz;
  v_player record;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;

  SELECT * INTO v_room FROM rooms WHERE id = p_room_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROOM_NOT_FOUND'; END IF;
  IF NOT public.is_room_member(p_room_id) THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;

  IF v_room.status IS DISTINCT FROM 'preparing' THEN
    RETURN jsonb_build_object(
      'room', to_jsonb(v_room),
      'advanced', false,
      'status', v_room.status
    );
  END IF;

  PERFORM public.apply_room_presence_stale(p_room_id);

  v_handshake := coalesce(v_room.settings -> 'start_handshake', '{}'::jsonb);
  v_attempt := v_room.start_attempt_id;
  v_phase := coalesce(v_handshake ->> 'phase', 'loading');
  v_expires := NULLIF(v_handshake ->> 'prepare_expires_at', '')::timestamptz;
  v_countdown_ends := NULLIF(v_handshake ->> 'countdown_ends_at', '')::timestamptz;

  SELECT array_agg(x::uuid)
  INTO v_roster
  FROM jsonb_array_elements_text(coalesce(v_handshake -> 'roster_user_ids', '[]'::jsonb)) AS t(x);

  IF v_attempt IS NULL OR v_roster IS NULL OR coalesce(array_length(v_roster, 1), 0) < 2 THEN
    RETURN public.cancel_game_prepare_internal(p_room_id, ARRAY[]::uuid[], 'PREPARE_INVALID');
  END IF;

  -- Collect failed / missing from locked roster
  FOREACH v_uid_el IN ARRAY v_roster LOOP
    SELECT * INTO v_player
    FROM room_players
    WHERE room_id = p_room_id
      AND user_id = v_uid_el
      AND is_removed = false
      AND intentionally_left = false;

    IF NOT FOUND OR NOT coalesce(v_player.is_connected, false) THEN
      v_failed := array_append(v_failed, v_uid_el);
    ELSIF v_player.prepared_attempt_id IS DISTINCT FROM v_attempt THEN
      v_missing := array_append(v_missing, v_uid_el);
    END IF;
  END LOOP;

  v_connected_ok := coalesce(array_length(v_failed, 1), 0) = 0;
  v_all_prepared := v_connected_ok AND coalesce(array_length(v_missing, 1), 0) = 0;

  IF v_phase = 'loading' THEN
    IF NOT v_connected_ok THEN
      RETURN public.cancel_game_prepare_internal(p_room_id, v_failed, 'PLAYER_DISCONNECT_PREPARE');
    END IF;
    IF v_expires IS NOT NULL AND now() > v_expires THEN
      RETURN public.cancel_game_prepare_internal(
        p_room_id,
        CASE WHEN coalesce(array_length(v_missing, 1), 0) > 0 THEN v_missing ELSE v_roster END,
        'PREPARE_TIMEOUT'
      );
    END IF;
    IF v_all_prepared THEN
      v_countdown_at := now() + make_interval(secs => public.game_start_countdown_seconds());
      v_handshake := v_handshake || jsonb_build_object(
        'phase', 'countdown',
        'countdown_ends_at', v_countdown_at
      );
      UPDATE rooms SET
        settings = coalesce(settings, '{}'::jsonb) || jsonb_build_object('start_handshake', v_handshake),
        updated_at = now()
      WHERE id = p_room_id
      RETURNING * INTO v_room;

      RETURN jsonb_build_object(
        'room', to_jsonb(v_room),
        'advanced', true,
        'phase', 'countdown',
        'countdown_ends_at', v_countdown_at
      );
    END IF;

    RETURN jsonb_build_object(
      'room', to_jsonb(v_room),
      'advanced', false,
      'phase', 'loading',
      'waiting_user_ids', to_jsonb(v_missing)
    );
  END IF;

  IF v_phase = 'countdown' THEN
    IF NOT v_connected_ok THEN
      RETURN public.cancel_game_prepare_internal(p_room_id, v_failed, 'PLAYER_DISCONNECT_COUNTDOWN');
    END IF;
    IF NOT v_all_prepared THEN
      RETURN public.cancel_game_prepare_internal(p_room_id, v_missing, 'PREPARE_ACK_LOST');
    END IF;
    IF v_countdown_ends IS NOT NULL AND now() >= v_countdown_ends THEN
      RETURN public.commit_live_auction_start(p_room_id);
    END IF;
    RETURN jsonb_build_object(
      'room', to_jsonb(v_room),
      'advanced', false,
      'phase', 'countdown',
      'countdown_ends_at', v_countdown_ends
    );
  END IF;

  RETURN jsonb_build_object('room', to_jsonb(v_room), 'advanced', false, 'phase', v_phase);
END;
$$;

CREATE OR REPLACE FUNCTION public.cancel_game_prepare(
  p_room_id uuid,
  p_reason text DEFAULT 'HOST_CANCELLED'
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_room rooms%ROWTYPE;
  v_roster uuid[];
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;

  SELECT * INTO v_room FROM rooms WHERE id = p_room_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROOM_NOT_FOUND'; END IF;
  IF v_room.host_user_id <> v_uid THEN RAISE EXCEPTION 'HOST_ONLY'; END IF;

  IF v_room.status <> 'preparing' THEN
    RETURN jsonb_build_object('room', to_jsonb(v_room), 'cancelled', false);
  END IF;

  SELECT array_agg(x::uuid)
  INTO v_roster
  FROM jsonb_array_elements_text(
    coalesce(v_room.settings -> 'start_handshake' -> 'roster_user_ids', '[]'::jsonb)
  ) AS t(x);

  RETURN public.cancel_game_prepare_internal(
    p_room_id,
    coalesce(v_roster, ARRAY[]::uuid[]),
    coalesce(nullif(trim(p_reason), ''), 'HOST_CANCELLED')
  );
END;
$$;

-- Host Start Game entry: always go through prepare handshake (no immediate auctions).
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
BEGIN
  RETURN public.begin_game_prepare(p_room_id, p_mode, p_category_slug);
END;
$$;

REVOKE ALL ON FUNCTION public.begin_game_prepare(uuid, text, text) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.ack_game_prepare(uuid, uuid) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.advance_game_prepare(uuid) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.cancel_game_prepare(uuid, text) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.commit_live_auction_start(uuid) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.cancel_game_prepare_internal(uuid, uuid[], text) FROM PUBLIC;

GRANT EXECUTE ON FUNCTION public.begin_game_prepare(uuid, text, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.ack_game_prepare(uuid, uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.advance_game_prepare(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.cancel_game_prepare(uuid, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.commit_live_auction_start(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.apply_room_presence_stale(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.mark_disconnected(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.heartbeat(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.start_live_auction(uuid, text, text) TO authenticated;

COMMIT;
