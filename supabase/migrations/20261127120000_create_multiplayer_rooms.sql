/*
# Multiplayer rooms, membership and lobby RPCs (Milestone 2)

1. Plain-English summary
   Adds server-authoritative rooms and room_players for Draft Chaos lobbies.
   All create/join/ready/settings/host/start/leave flows go through SECURITY DEFINER
   RPCs. Clients never write host privileges or membership directly.

2. New tables
   - rooms
   - room_players

3. Security
   - RLS enabled; members can SELECT their room/players.
   - Non-members cannot enumerate rooms; join uses exact code via RPC.
   - Mutations happen only through RPCs that check auth.uid().

4. Apply manually
   Review this file, then run it in the Supabase SQL editor (or CLI) after enabling
   Anonymous Auth. Do not auto-apply from the app.
*/

CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- ---------------------------------------------------------------------------
-- Tables
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS rooms (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code text NOT NULL,
  host_user_id uuid NOT NULL,
  status text NOT NULL DEFAULT 'lobby'
    CHECK (status IN ('lobby', 'nominating', 'wheel', 'drafting', 'reveal', 'voting', 'round_results', 'finished')),
  current_round integer NOT NULL DEFAULT 0 CHECK (current_round >= 0),
  total_rounds integer NOT NULL DEFAULT 3 CHECK (total_rounds BETWEEN 1 AND 10),
  max_players integer NOT NULL DEFAULT 8 CHECK (max_players BETWEEN 2 AND 10),
  draft_timer_seconds integer NOT NULL DEFAULT 60 CHECK (draft_timer_seconds IN (30, 60, 90, 120)),
  category_selection_mode text NOT NULL DEFAULT 'wheel_of_brainrot'
    CHECK (category_selection_mode IN ('wheel_of_brainrot', 'group_vote', 'host_pick')),
  wheel_mode text NOT NULL DEFAULT 'fair_chaos'
    CHECK (wheel_mode IN ('fair_chaos', 'democracy_chaos', 'absolute_brainrot')),
  brainrot_intensity text NOT NULL DEFAULT 'cooked'
    CHECK (brainrot_intensity IN ('mild', 'cooked', 'unhinged')),
  is_public boolean NOT NULL DEFAULT false,
  mystery_slice_enabled boolean NOT NULL DEFAULT true,
  host_grace_seconds integer NOT NULL DEFAULT 45 CHECK (host_grace_seconds BETWEEN 15 AND 300),
  settings jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  expires_at timestamptz NOT NULL DEFAULT (now() + interval '24 hours'),
  CONSTRAINT rooms_code_format CHECK (code ~ '^[A-Z0-9]{6}$')
);

CREATE UNIQUE INDEX IF NOT EXISTS rooms_code_uidx ON rooms (code);
CREATE INDEX IF NOT EXISTS rooms_expires_at_idx ON rooms (expires_at);
CREATE INDEX IF NOT EXISTS rooms_status_idx ON rooms (status);
CREATE INDEX IF NOT EXISTS rooms_is_public_idx ON rooms (is_public) WHERE is_public = true;

CREATE TABLE IF NOT EXISTS room_players (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  room_id uuid NOT NULL REFERENCES rooms(id) ON DELETE CASCADE,
  user_id uuid NOT NULL,
  display_name text NOT NULL,
  avatar text NOT NULL DEFAULT '🎮',
  color_theme text NOT NULL DEFAULT 'lime',
  is_host boolean NOT NULL DEFAULT false,
  is_ready boolean NOT NULL DEFAULT false,
  is_connected boolean NOT NULL DEFAULT true,
  is_removed boolean NOT NULL DEFAULT false,
  intentionally_left boolean NOT NULL DEFAULT false,
  score integer NOT NULL DEFAULT 0,
  joined_at timestamptz NOT NULL DEFAULT now(),
  last_seen_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT room_players_name_len CHECK (char_length(trim(display_name)) BETWEEN 1 AND 20),
  CONSTRAINT room_players_color CHECK (color_theme IN ('lime', 'grape', 'punch')),
  UNIQUE (room_id, user_id)
);

CREATE INDEX IF NOT EXISTS room_players_room_id_idx ON room_players (room_id);
CREATE INDEX IF NOT EXISTS room_players_user_id_idx ON room_players (user_id);
CREATE UNIQUE INDEX IF NOT EXISTS room_players_one_host_per_room
  ON room_players (room_id)
  WHERE is_host = true AND is_removed = false AND intentionally_left = false;

-- ---------------------------------------------------------------------------
-- Helpers
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS rooms_set_updated_at ON rooms;
CREATE TRIGGER rooms_set_updated_at
BEFORE UPDATE ON rooms
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE OR REPLACE FUNCTION public.is_room_member(p_room_id uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM room_players rp
    WHERE rp.room_id = p_room_id
      AND rp.user_id = auth.uid()
      AND rp.is_removed = false
      AND rp.intentionally_left = false
  );
$$;

CREATE OR REPLACE FUNCTION public.normalize_display_name(p_name text)
RETURNS text
LANGUAGE plpgsql
IMMUTABLE
AS $$
DECLARE
  cleaned text;
BEGIN
  cleaned := trim(regexp_replace(coalesce(p_name, ''), '\s+', ' ', 'g'));
  IF char_length(cleaned) < 1 OR char_length(cleaned) > 20 THEN
    RAISE EXCEPTION 'INVALID_DISPLAY_NAME';
  END IF;
  RETURN cleaned;
END;
$$;

CREATE OR REPLACE FUNCTION public.generate_room_code()
RETURNS text
LANGUAGE plpgsql
AS $$
DECLARE
  alphabet text := 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  candidate text;
  attempt integer;
  pos integer;
BEGIN
  FOR attempt IN 1..40 LOOP
    candidate := '';
    FOR pos IN 1..6 LOOP
      candidate := candidate || substr(alphabet, 1 + floor(random() * length(alphabet))::int, 1);
    END LOOP;
    IF NOT EXISTS (SELECT 1 FROM rooms r WHERE r.code = candidate AND r.expires_at > now()) THEN
      RETURN candidate;
    END IF;
  END LOOP;
  RAISE EXCEPTION 'ROOM_CODE_GENERATION_FAILED';
END;
$$;

-- ---------------------------------------------------------------------------
-- RLS
-- ---------------------------------------------------------------------------

ALTER TABLE rooms ENABLE ROW LEVEL SECURITY;
ALTER TABLE room_players ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON rooms FROM anon, authenticated;
REVOKE ALL ON room_players FROM anon, authenticated;
GRANT SELECT ON rooms TO authenticated;
GRANT SELECT ON room_players TO authenticated;

DROP POLICY IF EXISTS "Members can read their rooms" ON rooms;
CREATE POLICY "Members can read their rooms"
ON rooms FOR SELECT
TO authenticated
USING (public.is_room_member(id));

DROP POLICY IF EXISTS "Members can read room players" ON room_players;
CREATE POLICY "Members can read room players"
ON room_players FOR SELECT
TO authenticated
USING (public.is_room_member(room_id));

-- ---------------------------------------------------------------------------
-- RPCs
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.create_room(
  p_display_name text,
  p_avatar text DEFAULT '🎮',
  p_color_theme text DEFAULT 'lime',
  p_max_players integer DEFAULT 8,
  p_total_rounds integer DEFAULT 3,
  p_draft_timer_seconds integer DEFAULT 60,
  p_category_selection_mode text DEFAULT 'wheel_of_brainrot',
  p_brainrot_intensity text DEFAULT 'cooked',
  p_is_public boolean DEFAULT false,
  p_mystery_slice_enabled boolean DEFAULT true,
  p_wheel_mode text DEFAULT 'fair_chaos'
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_name text;
  v_code text;
  v_room rooms%ROWTYPE;
  v_player room_players%ROWTYPE;
BEGIN
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'NOT_AUTHENTICATED';
  END IF;

  v_name := public.normalize_display_name(p_display_name);

  IF p_max_players < 2 OR p_max_players > 10 THEN RAISE EXCEPTION 'INVALID_MAX_PLAYERS'; END IF;
  IF p_total_rounds < 1 OR p_total_rounds > 10 THEN RAISE EXCEPTION 'INVALID_ROUNDS'; END IF;
  IF p_draft_timer_seconds NOT IN (30, 60, 90, 120) THEN RAISE EXCEPTION 'INVALID_DRAFT_TIMER'; END IF;
  IF p_category_selection_mode NOT IN ('wheel_of_brainrot', 'group_vote', 'host_pick') THEN
    RAISE EXCEPTION 'INVALID_CATEGORY_MODE';
  END IF;
  IF p_brainrot_intensity NOT IN ('mild', 'cooked', 'unhinged') THEN
    RAISE EXCEPTION 'INVALID_BRAINROT_INTENSITY';
  END IF;
  IF p_wheel_mode NOT IN ('fair_chaos', 'democracy_chaos', 'absolute_brainrot') THEN
    RAISE EXCEPTION 'INVALID_WHEEL_MODE';
  END IF;
  IF p_color_theme NOT IN ('lime', 'grape', 'punch') THEN
    RAISE EXCEPTION 'INVALID_COLOR_THEME';
  END IF;
  IF char_length(trim(coalesce(p_avatar, ''))) < 1 OR char_length(p_avatar) > 8 THEN
    RAISE EXCEPTION 'INVALID_AVATAR';
  END IF;

  v_code := public.generate_room_code();

  INSERT INTO rooms (
    code, host_user_id, status, total_rounds, max_players, draft_timer_seconds,
    category_selection_mode, wheel_mode, brainrot_intensity, is_public, mystery_slice_enabled
  ) VALUES (
    v_code, v_uid, 'lobby', p_total_rounds, p_max_players, p_draft_timer_seconds,
    p_category_selection_mode, p_wheel_mode, p_brainrot_intensity, coalesce(p_is_public, false),
    coalesce(p_mystery_slice_enabled, true)
  )
  RETURNING * INTO v_room;

  INSERT INTO room_players (
    room_id, user_id, display_name, avatar, color_theme, is_host, is_ready, is_connected
  ) VALUES (
    v_room.id, v_uid, v_name, trim(p_avatar), p_color_theme, true, true, true
  )
  RETURNING * INTO v_player;

  RETURN jsonb_build_object('room', to_jsonb(v_room), 'player', to_jsonb(v_player));
END;
$$;

CREATE OR REPLACE FUNCTION public.join_room(
  p_code text,
  p_display_name text,
  p_avatar text DEFAULT '🎮',
  p_color_theme text DEFAULT 'lime'
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_name text;
  v_code text;
  v_room rooms%ROWTYPE;
  v_player room_players%ROWTYPE;
  v_active_count integer;
BEGIN
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'NOT_AUTHENTICATED';
  END IF;

  v_code := upper(trim(coalesce(p_code, '')));
  IF v_code !~ '^[A-Z0-9]{6}$' THEN
    RAISE EXCEPTION 'ROOM_NOT_FOUND';
  END IF;

  v_name := public.normalize_display_name(p_display_name);
  IF p_color_theme NOT IN ('lime', 'grape', 'punch') THEN
    RAISE EXCEPTION 'INVALID_COLOR_THEME';
  END IF;
  IF char_length(trim(coalesce(p_avatar, ''))) < 1 OR char_length(p_avatar) > 8 THEN
    RAISE EXCEPTION 'INVALID_AVATAR';
  END IF;

  SELECT * INTO v_room
  FROM rooms
  WHERE code = v_code
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'ROOM_NOT_FOUND';
  END IF;

  IF v_room.expires_at <= now() THEN
    RAISE EXCEPTION 'ROOM_EXPIRED';
  END IF;

  SELECT * INTO v_player
  FROM room_players
  WHERE room_id = v_room.id AND user_id = v_uid
  FOR UPDATE;

  IF FOUND THEN
    IF v_player.is_removed THEN
      RAISE EXCEPTION 'PLAYER_REMOVED';
    END IF;

    -- Reconnect / re-enter after refresh or temporary disconnect.
    UPDATE room_players
    SET display_name = v_name,
        avatar = trim(p_avatar),
        color_theme = p_color_theme,
        is_connected = true,
        intentionally_left = false,
        last_seen_at = now()
    WHERE id = v_player.id
    RETURNING * INTO v_player;

    RETURN jsonb_build_object('room', to_jsonb(v_room), 'player', to_jsonb(v_player), 'reconnected', true);
  END IF;

  IF v_room.status <> 'lobby' THEN
    RAISE EXCEPTION 'GAME_ALREADY_STARTED';
  END IF;

  SELECT count(*) INTO v_active_count
  FROM room_players
  WHERE room_id = v_room.id
    AND is_removed = false
    AND intentionally_left = false;

  IF v_active_count >= v_room.max_players THEN
    RAISE EXCEPTION 'ROOM_FULL';
  END IF;

  IF EXISTS (
    SELECT 1 FROM room_players
    WHERE room_id = v_room.id
      AND lower(display_name) = lower(v_name)
      AND is_removed = false
      AND intentionally_left = false
  ) THEN
    RAISE EXCEPTION 'DISPLAY_NAME_TAKEN';
  END IF;

  INSERT INTO room_players (
    room_id, user_id, display_name, avatar, color_theme, is_host, is_ready, is_connected
  ) VALUES (
    v_room.id, v_uid, v_name, trim(p_avatar), p_color_theme, false, false, true
  )
  RETURNING * INTO v_player;

  RETURN jsonb_build_object('room', to_jsonb(v_room), 'player', to_jsonb(v_player), 'reconnected', false);
END;
$$;

CREATE OR REPLACE FUNCTION public.leave_room(p_room_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_player room_players%ROWTYPE;
  v_room rooms%ROWTYPE;
  v_new_host room_players%ROWTYPE;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;

  SELECT * INTO v_room FROM rooms WHERE id = p_room_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROOM_NOT_FOUND'; END IF;

  SELECT * INTO v_player
  FROM room_players
  WHERE room_id = p_room_id AND user_id = v_uid
  FOR UPDATE;

  IF NOT FOUND THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;

  UPDATE room_players
  SET intentionally_left = true,
      is_connected = false,
      is_ready = false,
      is_host = false,
      last_seen_at = now()
  WHERE id = v_player.id
  RETURNING * INTO v_player;

  IF v_room.host_user_id = v_uid AND v_room.status = 'lobby' THEN
    SELECT * INTO v_new_host
    FROM room_players
    WHERE room_id = p_room_id
      AND is_removed = false
      AND intentionally_left = false
      AND user_id <> v_uid
    ORDER BY joined_at ASC
    LIMIT 1
    FOR UPDATE;

    IF FOUND THEN
      UPDATE room_players SET is_host = true, is_ready = true WHERE id = v_new_host.id;
      UPDATE rooms SET host_user_id = v_new_host.user_id WHERE id = p_room_id
      RETURNING * INTO v_room;
    END IF;
  END IF;

  RETURN jsonb_build_object('ok', true, 'room', to_jsonb(v_room), 'player', to_jsonb(v_player));
END;
$$;

CREATE OR REPLACE FUNCTION public.set_ready(p_room_id uuid, p_ready boolean)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_player room_players%ROWTYPE;
  v_room rooms%ROWTYPE;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;

  SELECT * INTO v_room FROM rooms WHERE id = p_room_id;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROOM_NOT_FOUND'; END IF;
  IF v_room.status <> 'lobby' THEN RAISE EXCEPTION 'GAME_ALREADY_STARTED'; END IF;

  UPDATE room_players
  SET is_ready = coalesce(p_ready, false),
      is_connected = true,
      last_seen_at = now()
  WHERE room_id = p_room_id
    AND user_id = v_uid
    AND is_removed = false
    AND intentionally_left = false
  RETURNING * INTO v_player;

  IF NOT FOUND THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;

  RETURN jsonb_build_object('player', to_jsonb(v_player));
END;
$$;

CREATE OR REPLACE FUNCTION public.update_room_settings(
  p_room_id uuid,
  p_max_players integer DEFAULT NULL,
  p_total_rounds integer DEFAULT NULL,
  p_draft_timer_seconds integer DEFAULT NULL,
  p_category_selection_mode text DEFAULT NULL,
  p_brainrot_intensity text DEFAULT NULL,
  p_is_public boolean DEFAULT NULL,
  p_mystery_slice_enabled boolean DEFAULT NULL,
  p_wheel_mode text DEFAULT NULL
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
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;

  SELECT * INTO v_room FROM rooms WHERE id = p_room_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROOM_NOT_FOUND'; END IF;
  IF v_room.host_user_id <> v_uid THEN RAISE EXCEPTION 'HOST_ONLY'; END IF;
  IF v_room.status <> 'lobby' THEN RAISE EXCEPTION 'GAME_ALREADY_STARTED'; END IF;

  IF p_max_players IS NOT NULL THEN
    IF p_max_players < 2 OR p_max_players > 10 THEN RAISE EXCEPTION 'INVALID_MAX_PLAYERS'; END IF;
    SELECT count(*) INTO v_active_count
    FROM room_players
    WHERE room_id = p_room_id AND is_removed = false AND intentionally_left = false;
    IF p_max_players < v_active_count THEN RAISE EXCEPTION 'MAX_PLAYERS_BELOW_CURRENT'; END IF;
    v_room.max_players := p_max_players;
  END IF;

  IF p_total_rounds IS NOT NULL THEN
    IF p_total_rounds < 1 OR p_total_rounds > 10 THEN RAISE EXCEPTION 'INVALID_ROUNDS'; END IF;
    v_room.total_rounds := p_total_rounds;
  END IF;

  IF p_draft_timer_seconds IS NOT NULL THEN
    IF p_draft_timer_seconds NOT IN (30, 60, 90, 120) THEN RAISE EXCEPTION 'INVALID_DRAFT_TIMER'; END IF;
    v_room.draft_timer_seconds := p_draft_timer_seconds;
  END IF;

  IF p_category_selection_mode IS NOT NULL THEN
    IF p_category_selection_mode NOT IN ('wheel_of_brainrot', 'group_vote', 'host_pick') THEN
      RAISE EXCEPTION 'INVALID_CATEGORY_MODE';
    END IF;
    v_room.category_selection_mode := p_category_selection_mode;
  END IF;

  IF p_brainrot_intensity IS NOT NULL THEN
    IF p_brainrot_intensity NOT IN ('mild', 'cooked', 'unhinged') THEN
      RAISE EXCEPTION 'INVALID_BRAINROT_INTENSITY';
    END IF;
    v_room.brainrot_intensity := p_brainrot_intensity;
  END IF;

  IF p_wheel_mode IS NOT NULL THEN
    IF p_wheel_mode NOT IN ('fair_chaos', 'democracy_chaos', 'absolute_brainrot') THEN
      RAISE EXCEPTION 'INVALID_WHEEL_MODE';
    END IF;
    v_room.wheel_mode := p_wheel_mode;
  END IF;

  IF p_is_public IS NOT NULL THEN v_room.is_public := p_is_public; END IF;
  IF p_mystery_slice_enabled IS NOT NULL THEN v_room.mystery_slice_enabled := p_mystery_slice_enabled; END IF;

  UPDATE rooms SET
    max_players = v_room.max_players,
    total_rounds = v_room.total_rounds,
    draft_timer_seconds = v_room.draft_timer_seconds,
    category_selection_mode = v_room.category_selection_mode,
    brainrot_intensity = v_room.brainrot_intensity,
    wheel_mode = v_room.wheel_mode,
    is_public = v_room.is_public,
    mystery_slice_enabled = v_room.mystery_slice_enabled
  WHERE id = p_room_id
  RETURNING * INTO v_room;

  RETURN jsonb_build_object('room', to_jsonb(v_room));
END;
$$;

CREATE OR REPLACE FUNCTION public.remove_player(p_room_id uuid, p_target_user_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_room rooms%ROWTYPE;
  v_target room_players%ROWTYPE;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;
  IF p_target_user_id = v_uid THEN RAISE EXCEPTION 'CANNOT_REMOVE_SELF'; END IF;

  SELECT * INTO v_room FROM rooms WHERE id = p_room_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROOM_NOT_FOUND'; END IF;
  IF v_room.host_user_id <> v_uid THEN RAISE EXCEPTION 'HOST_ONLY'; END IF;
  IF v_room.status <> 'lobby' THEN RAISE EXCEPTION 'GAME_ALREADY_STARTED'; END IF;

  UPDATE room_players
  SET is_removed = true,
      is_connected = false,
      is_ready = false,
      is_host = false,
      last_seen_at = now()
  WHERE room_id = p_room_id
    AND user_id = p_target_user_id
    AND is_removed = false
  RETURNING * INTO v_target;

  IF NOT FOUND THEN RAISE EXCEPTION 'PLAYER_NOT_FOUND'; END IF;

  RETURN jsonb_build_object('player', to_jsonb(v_target));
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
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;

  UPDATE room_players
  SET is_connected = true,
      last_seen_at = now()
  WHERE room_id = p_room_id
    AND user_id = v_uid
    AND is_removed = false
    AND intentionally_left = false
  RETURNING * INTO v_player;

  IF NOT FOUND THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;
  RETURN jsonb_build_object('player', to_jsonb(v_player), 'server_time', now());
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
      last_seen_at = now()
  WHERE room_id = p_room_id
    AND user_id = v_uid
    AND intentionally_left = false
    AND is_removed = false;

  RETURN jsonb_build_object('ok', true);
END;
$$;

CREATE OR REPLACE FUNCTION public.transfer_host_if_needed(p_room_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_room rooms%ROWTYPE;
  v_host room_players%ROWTYPE;
  v_new_host room_players%ROWTYPE;
  v_grace interval;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;
  IF NOT public.is_room_member(p_room_id) THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;

  SELECT * INTO v_room FROM rooms WHERE id = p_room_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROOM_NOT_FOUND'; END IF;

  SELECT * INTO v_host
  FROM room_players
  WHERE room_id = p_room_id AND user_id = v_room.host_user_id
  FOR UPDATE;

  IF NOT FOUND THEN
    -- orphaned host pointer; pick earliest eligible member
    SELECT * INTO v_new_host
    FROM room_players
    WHERE room_id = p_room_id
      AND is_removed = false
      AND intentionally_left = false
    ORDER BY is_connected DESC, joined_at ASC
    LIMIT 1
    FOR UPDATE;
  ELSE
    v_grace := make_interval(secs => v_room.host_grace_seconds);
    IF v_host.is_connected
       OR v_host.intentionally_left
       OR v_host.is_removed
       OR v_host.last_seen_at > now() - v_grace THEN
      RETURN jsonb_build_object('transferred', false, 'room', to_jsonb(v_room));
    END IF;

    SELECT * INTO v_new_host
    FROM room_players
    WHERE room_id = p_room_id
      AND user_id <> v_room.host_user_id
      AND is_removed = false
      AND intentionally_left = false
      AND is_connected = true
    ORDER BY joined_at ASC
    LIMIT 1
    FOR UPDATE;
  END IF;

  IF NOT FOUND THEN
    RETURN jsonb_build_object('transferred', false, 'room', to_jsonb(v_room));
  END IF;

  UPDATE room_players SET is_host = false WHERE room_id = p_room_id AND is_host = true;
  UPDATE room_players SET is_host = true, is_ready = true WHERE id = v_new_host.id;
  UPDATE rooms SET host_user_id = v_new_host.user_id WHERE id = p_room_id
  RETURNING * INTO v_room;

  RETURN jsonb_build_object('transferred', true, 'room', to_jsonb(v_room), 'new_host_user_id', v_new_host.user_id);
END;
$$;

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

  UPDATE rooms
  SET status = 'nominating',
      current_round = 1
  WHERE id = p_room_id
  RETURNING * INTO v_room;

  RETURN jsonb_build_object('room', to_jsonb(v_room));
END;
$$;

CREATE OR REPLACE FUNCTION public.get_room_lobby(p_code text)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_code text;
  v_room rooms%ROWTYPE;
  v_players jsonb;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;
  v_code := upper(trim(coalesce(p_code, '')));

  SELECT * INTO v_room FROM rooms WHERE code = v_code;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROOM_NOT_FOUND'; END IF;
  IF NOT public.is_room_member(v_room.id) THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;

  SELECT coalesce(jsonb_agg(to_jsonb(rp) ORDER BY rp.joined_at ASC), '[]'::jsonb)
  INTO v_players
  FROM room_players rp
  WHERE rp.room_id = v_room.id
    AND rp.is_removed = false
    AND rp.intentionally_left = false;

  RETURN jsonb_build_object('room', to_jsonb(v_room), 'players', v_players);
END;
$$;

GRANT EXECUTE ON FUNCTION public.create_room(text, text, text, integer, integer, integer, text, text, boolean, boolean, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.join_room(text, text, text, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.leave_room(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.set_ready(uuid, boolean) TO authenticated;
GRANT EXECUTE ON FUNCTION public.update_room_settings(uuid, integer, integer, integer, text, text, boolean, boolean, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.remove_player(uuid, uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.heartbeat(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.mark_disconnected(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.transfer_host_if_needed(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.start_game(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_room_lobby(text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.is_room_member(uuid) TO authenticated;

-- Realtime publication (safe to re-run)
DO $$
BEGIN
  BEGIN
    ALTER PUBLICATION supabase_realtime ADD TABLE rooms;
  EXCEPTION WHEN duplicate_object THEN NULL;
  END;
  BEGIN
    ALTER PUBLICATION supabase_realtime ADD TABLE room_players;
  EXCEPTION WHEN duplicate_object THEN NULL;
  END;
END $$;
