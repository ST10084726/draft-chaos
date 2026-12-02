/*
# Simplify Start Game — no ready-up; start straight into auction / wheel

Additive. Replaces start_game ready checks and adds start_live_auction.
Does not drop tables or wipe rooms.
*/

-- ---------------------------------------------------------------------------
-- start_live_auction: lobby → random/choose auction OR wheel
-- p_mode: 'random' | 'choose' | 'wheel'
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

  UPDATE rooms SET
    settings = coalesce(settings, '{}'::jsonb) || jsonb_build_object(
      'gameplay', 'auction',
      'category_start_mode', v_mode
    ),
    updated_at = now()
  WHERE id = p_room_id
  RETURNING * INTO v_room;

  -- Wheel path: open wheel, client auto-spins → finalize_wheel_reveal → auction
  IF v_mode = 'wheel' THEN
    INSERT INTO rounds (
      room_id, round_number, status, phase_started_at, phase_ends_at, wheel_payload
    ) VALUES (
      p_room_id, 1, 'wheel', now(), NULL, '{}'::jsonb
    )
    RETURNING * INTO v_round;

    v_payload := public.build_wheel_payload(v_room, v_round);

    UPDATE rounds SET wheel_payload = v_payload WHERE id = v_round.id
    RETURNING * INTO v_round;

    UPDATE rooms SET
      status = 'wheel',
      current_round = 1,
      updated_at = now()
    WHERE id = p_room_id
    RETURNING * INTO v_room;

    RETURN jsonb_build_object('room', to_jsonb(v_room), 'round', to_jsonb(v_round), 'mode', 'wheel');
  END IF;

  -- Resolve category slug
  IF v_mode = 'choose' THEN
    IF p_category_slug IS NULL OR length(trim(p_category_slug)) = 0 THEN
      RAISE EXCEPTION 'INVALID_CATEGORY';
    END IF;
    v_slug := trim(p_category_slug);
  ELSE
    -- random eligible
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
    p_room_id, 1, 'category_reveal',
    v_cat.id, v_cat.slug,
    now(), now()
  )
  RETURNING * INTO v_round;

  UPDATE rooms SET
    status = 'category_reveal',
    current_round = 1,
    used_category_slugs = CASE
      WHEN v_slug = ANY (used_category_slugs) THEN used_category_slugs
      ELSE array_append(used_category_slugs, v_slug)
    END,
    updated_at = now()
  WHERE id = p_room_id
  RETURNING * INTO v_room;

  -- Immediately open shared auction
  RETURN public.start_auction_round(v_round.id);
END;
$$;

-- ---------------------------------------------------------------------------
-- start_game: no ready-up; delegates to start_live_auction(random)
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.start_game(p_room_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  RETURN public.start_live_auction(p_room_id, 'random', NULL);
END;
$$;

GRANT EXECUTE ON FUNCTION public.start_live_auction(uuid, text, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.start_game(uuid) TO authenticated;
