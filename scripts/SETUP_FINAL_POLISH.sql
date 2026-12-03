/*
 # SETUP_FINAL_POLISH.sql
 # Additive: Arena reaction allowlist (laugh/shock), 2s rate limit, polish version probe.
 #
 # Apply order:
 #   1) scripts/UPDATE_FOOD_IMAGES_V3_1.sql
 #   2) scripts/SETUP_FINAL_POLISH.sql
 # If V3.0 image reliability SQL is not yet applied, apply those first.
 #
 # Safe to re-run. Does not delete catalog rows or change gameplay economy.
*/

CREATE OR REPLACE FUNCTION public.post_draft_reaction(
  p_round_id uuid,
  p_reaction_key text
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
  v_me room_players%ROWTYPE;
  v_allowed text[] := ARRAY[
    'skull','fire','laugh','shock','clown','crying','w','l','aura-up','aura-down','cooked'
  ];
  v_recent integer;
  v_label text;
  v_row room_reactions%ROWTYPE;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;
  IF NOT (p_reaction_key = ANY (v_allowed)) THEN RAISE EXCEPTION 'INVALID_REACTION'; END IF;

  SELECT * INTO v_round FROM rounds WHERE id = p_round_id;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROUND_NOT_FOUND'; END IF;
  SELECT * INTO v_room FROM rooms WHERE id = v_round.room_id;
  IF NOT public.is_room_member(v_room.id) THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;

  SELECT * INTO v_me FROM room_players
  WHERE room_id = v_room.id AND user_id = v_uid AND is_removed = false
  LIMIT 1;
  IF NOT FOUND THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;

  -- One reaction every 2 seconds per player (any key).
  SELECT count(*)::integer INTO v_recent
  FROM room_reactions
  WHERE room_player_id = v_me.id
    AND created_at > now() - interval '2 seconds';

  IF v_recent > 0 THEN RAISE EXCEPTION 'REACTION_RATE_LIMIT'; END IF;

  v_label := CASE p_reaction_key
    WHEN 'skull' THEN '💀'
    WHEN 'fire' THEN '🔥'
    WHEN 'laugh' THEN '😂'
    WHEN 'shock' THEN '😱'
    WHEN 'clown' THEN '🤡'
    WHEN 'crying' THEN '😭'
    WHEN 'w' THEN 'W'
    WHEN 'l' THEN 'L'
    WHEN 'aura-up' THEN 'Aura +1000'
    WHEN 'aura-down' THEN 'Aura -1000'
    WHEN 'cooked' THEN 'Cooked'
    ELSE p_reaction_key
  END;

  INSERT INTO room_reactions (room_id, round_id, room_player_id, reaction_key, message)
  VALUES (v_room.id, p_round_id, v_me.id, p_reaction_key, v_label)
  RETURNING * INTO v_row;

  RETURN jsonb_build_object(
    'ok', true,
    'reaction', jsonb_build_object(
      'id', v_row.id,
      'room_id', v_row.room_id,
      'round_id', v_row.round_id,
      'room_player_id', v_row.room_player_id,
      'display_name', v_me.display_name,
      'avatar', v_me.avatar,
      'reaction_key', v_row.reaction_key,
      'message', v_row.message,
      'created_at', v_row.created_at
    )
  );
END;
$$;

GRANT EXECUTE ON FUNCTION public.post_draft_reaction(uuid, text) TO authenticated;

CREATE OR REPLACE FUNCTION public.polish_rules_version()
RETURNS text
LANGUAGE sql
STABLE
AS $$
  SELECT 'v3.1'::text;
$$;

GRANT EXECUTE ON FUNCTION public.polish_rules_version() TO authenticated, anon;
