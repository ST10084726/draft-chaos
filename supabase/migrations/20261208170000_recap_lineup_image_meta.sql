/*
# Recap export — include image review metadata on lineup picks (additive)
Safe to re-run.
*/

BEGIN;

CREATE OR REPLACE FUNCTION public.build_draft_lineup_json(p_round_id uuid, p_room_player_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_picks jsonb;
  v_state player_round_states%ROWTYPE;
  v_spent integer;
BEGIN
  SELECT * INTO v_state
  FROM player_round_states
  WHERE round_id = p_round_id AND room_player_id = p_room_player_id;

  SELECT coalesce(jsonb_agg(
    jsonb_build_object(
      'slot_index', dp.slot_index,
      'category_item_id', dp.category_item_id,
      'item_name', dp.item_name,
      'item_family', dp.item_family,
      'price_paid', dp.price_paid,
      'is_auto_filled', dp.is_auto_filled,
      'allocation_kind', coalesce(dp.allocation_kind, 'purchased'),
      'image_url', ci.image_url,
      'image_verified', ci.image_verified,
      'image_review_status', ci.image_review_status,
      'meme_tag', ci.meme_tag,
      'description', ci.description
    ) ORDER BY dp.slot_index
  ), '[]'::jsonb)
  INTO v_picks
  FROM draft_picks dp
  LEFT JOIN category_items ci ON ci.id = dp.category_item_id
  WHERE dp.round_id = p_round_id AND dp.room_player_id = p_room_player_id;

  v_spent := coalesce((
    SELECT sum(price_paid)::integer FROM draft_picks
    WHERE round_id = p_round_id AND room_player_id = p_room_player_id
  ), 0);

  RETURN jsonb_build_object(
    'room_player_id', p_room_player_id,
    'budget_remaining', coalesce(v_state.budget_remaining, greatest(0, 20 - v_spent)),
    'money_spent', v_spent,
    'draft_title', coalesce(v_state.draft_title, 'Mystery Merchant'),
    'draft_status', coalesce(v_state.draft_status, 'completed'),
    'picks', v_picks
  );
END;
$$;

COMMIT;