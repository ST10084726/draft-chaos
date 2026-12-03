/*
 # Draft Chaos Pass System V2.7 — protected passes

 Replaces all-pass / no-bid force_allocate_auction with protected skips:
 1. Each player starts an auction round with protected_passes = 2 (0–2).
 2. Scenario A: every incomplete player still has protection → skip item,
    decrement each incomplete player's protected_passes by 1 (never below 0),
    do NOT assign the item.
 3. Scenario B: at least one incomplete player has protected_passes = 0 →
    force-allocate $0 to ONE unprotected incomplete via fair rotation
    (opener_index % unprotected_count). Protected players are not decremented.
 4. Bidding / awarding a purchase never consumes protected_passes.
 5. Pass recording itself never consumes protected_passes.
 6. Category capacity: items AND unique families >= players*5 + 4 (skip buffer).
 7. Version probes: gameplay_rules_version / pass_rules_version /
    arena_rules_version → 'v2.7'.

 Apply in Supabase SQL Editor AFTER Gameplay Stability V2.6.
 Wait for the host/operator to apply manually — do not auto-apply from the app.
 Safe to re-run (CREATE OR REPLACE / ADD COLUMN IF NOT EXISTS / additive only).
 Does not delete historical rounds, bids, picks, votes, or scores.
*/

-- ---------------------------------------------------------------------------
-- Schema: protected_passes on player_round_states
-- ---------------------------------------------------------------------------

ALTER TABLE public.player_round_states
  ADD COLUMN IF NOT EXISTS protected_passes integer NOT NULL DEFAULT 2
    CHECK (protected_passes BETWEEN 0 AND 2);

-- ---------------------------------------------------------------------------
-- resolve_no_bid_auction — replaces force_allocate_auction for no-bid closes
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.resolve_no_bid_auction(p_auction_id uuid)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_auction auctions%ROWTYPE;
  v_round rounds%ROWTYPE;
  v_item category_items%ROWTYPE;
  v_incomplete integer;
  v_unprotected integer;
  v_target uuid;
  v_all_protected boolean;
BEGIN
  SELECT * INTO v_auction FROM auctions WHERE id = p_auction_id FOR UPDATE;
  IF NOT FOUND THEN RETURN; END IF;
  -- Idempotent: already closed
  IF v_auction.status <> 'open' THEN RETURN; END IF;

  SELECT * INTO v_round FROM rounds WHERE id = v_auction.round_id FOR UPDATE;
  SELECT * INTO v_item FROM category_items WHERE id = v_auction.category_item_id;

  SELECT count(*)::integer INTO v_incomplete
  FROM public.auction_incomplete_players(v_auction.round_id);

  IF v_incomplete = 0 THEN
    UPDATE auctions SET
      status = 'skipped',
      allocation_kind = NULL,
      finalized_at = now()
    WHERE id = p_auction_id;
    UPDATE rounds SET
      last_auction_outcome = jsonb_build_object(
        'kind', 'skipped',
        'item_name', v_item.name,
        'price', NULL,
        'room_player_id', NULL,
        'at', now()
      ),
      opener_index = opener_index + 1
    WHERE id = v_round.id;
    RETURN;
  END IF;

  SELECT count(*)::integer INTO v_unprotected
  FROM public.auction_incomplete_players(v_auction.round_id) p
  JOIN player_round_states prs
    ON prs.round_id = v_auction.round_id
   AND prs.room_player_id = p.room_player_id
  WHERE coalesce(prs.protected_passes, 0) = 0;

  v_all_protected := (v_unprotected = 0);

  -- Scenario A: all incomplete players still have protection → skip item
  IF v_all_protected THEN
    UPDATE player_round_states prs SET
      protected_passes = GREATEST(0, protected_passes - 1),
      updated_at = now()
    WHERE prs.round_id = v_auction.round_id
      AND prs.room_player_id IN (
        SELECT p.room_player_id
        FROM public.auction_incomplete_players(v_auction.round_id) p
      )
      AND prs.protected_passes > 0;

    UPDATE auctions SET
      status = 'skipped',
      allocation_kind = NULL,
      finalized_at = now()
    WHERE id = p_auction_id;

    UPDATE rounds SET
      last_auction_outcome = jsonb_build_object(
        'kind', 'skipped',
        'item_name', v_item.name,
        'price', NULL,
        'room_player_id', NULL,
        'at', now()
      ),
      opener_index = opener_index + 1
    WHERE id = v_round.id;

    RETURN;
  END IF;

  -- Scenario B: force ONE unprotected incomplete via fair rotation
  SELECT p.room_player_id INTO v_target
  FROM (
    SELECT
      up.room_player_id,
      (row_number() OVER (ORDER BY up.joined_at ASC))::integer - 1 AS uord
    FROM public.auction_incomplete_players(v_auction.round_id) up
    JOIN player_round_states prs
      ON prs.round_id = v_auction.round_id
     AND prs.room_player_id = up.room_player_id
    WHERE coalesce(prs.protected_passes, 0) = 0
  ) p
  WHERE p.uord = (v_round.opener_index % GREATEST(v_unprotected, 1))
  LIMIT 1;

  IF v_target IS NULL THEN
    SELECT up.room_player_id INTO v_target
    FROM public.auction_incomplete_players(v_auction.round_id) up
    JOIN player_round_states prs
      ON prs.round_id = v_auction.round_id
     AND prs.room_player_id = up.room_player_id
    WHERE coalesce(prs.protected_passes, 0) = 0
    ORDER BY up.joined_at ASC
    LIMIT 1;
  END IF;

  IF v_target IS NULL THEN
    -- Safety fallback (should not happen when v_unprotected > 0)
    SELECT room_player_id INTO v_target
    FROM public.auction_incomplete_players(v_auction.round_id)
    LIMIT 1;
  END IF;

  -- Do NOT decrement protected_passes of protected players
  PERFORM public.assign_auction_item(p_auction_id, v_target, 0, 'forced');
  UPDATE rounds SET opener_index = opener_index + 1 WHERE id = v_round.id;
END;
$$;

-- Keep old name as thin delegate so any stale callers stay correct
CREATE OR REPLACE FUNCTION public.force_allocate_auction(p_auction_id uuid)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  PERFORM public.resolve_no_bid_auction(p_auction_id);
END;
$$;

-- ---------------------------------------------------------------------------
-- award_auction: bid → purchase; else resolve_no_bid_auction
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.award_auction(p_auction_id uuid)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_auction auctions%ROWTYPE;
BEGIN
  SELECT * INTO v_auction FROM auctions WHERE id = p_auction_id FOR UPDATE;
  IF v_auction.status <> 'open' THEN RETURN; END IF;

  IF v_auction.highest_bidder_id IS NOT NULL AND v_auction.current_bid IS NOT NULL THEN
    PERFORM public.assign_auction_item(
      p_auction_id, v_auction.highest_bidder_id, v_auction.current_bid, 'purchased'
    );
    UPDATE rounds SET opener_index = opener_index + 1 WHERE id = v_auction.round_id;
    RETURN;
  END IF;

  PERFORM public.resolve_no_bid_auction(p_auction_id);
END;
$$;

-- ---------------------------------------------------------------------------
-- start_auction_round: seed protected_passes = 2 per player
-- (start_live_auction in V2.4 delegates here — no separate INSERT path)
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.start_auction_round(p_round_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_round rounds%ROWTYPE;
  v_room rooms%ROWTYPE;
  v_player room_players%ROWTYPE;
  v_gives integer;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;
  SELECT * INTO v_round FROM rounds WHERE id = p_round_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROUND_NOT_FOUND'; END IF;
  SELECT * INTO v_room FROM rooms WHERE id = v_round.room_id FOR UPDATE;
  IF NOT public.is_room_member(v_room.id) THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;
  IF v_round.selected_category_id IS NULL THEN RAISE EXCEPTION 'INVALID_CATEGORY'; END IF;

  IF v_round.status = 'auctioning' AND EXISTS (
    SELECT 1 FROM auctions WHERE round_id = p_round_id AND status = 'open'
  ) THEN
    RETURN public.get_auction_state(p_round_id);
  END IF;

  v_gives := public.auction_gives_default(v_room);

  FOR v_player IN SELECT * FROM public.auction_active_players(v_room.id) LOOP
    INSERT INTO player_round_states (
      round_id, room_player_id, budget_remaining, deck, deck_item_ids,
      current_card_index, picks_count, draft_status, gives_remaining, protected_passes
    ) VALUES (
      p_round_id, v_player.id, 20, '[]'::jsonb, ARRAY[]::uuid[],
      0, 0, 'drafting', v_gives, 2
    )
    ON CONFLICT (round_id, room_player_id) DO UPDATE SET
      budget_remaining = 20,
      picks_count = 0,
      draft_status = 'drafting',
      deck = '[]'::jsonb,
      gives_remaining = v_gives,
      protected_passes = 2,
      updated_at = now();
  END LOOP;

  DELETE FROM draft_picks WHERE round_id = p_round_id;
  DELETE FROM auctions WHERE round_id = p_round_id;

  PERFORM public.build_auction_deck(p_round_id);

  UPDATE rounds SET
    status = 'auctioning',
    phase_started_at = now(),
    opener_index = 0,
    auction_deck_cursor = 0,
    last_auction_outcome = '{}'::jsonb
  WHERE id = p_round_id;

  UPDATE rooms SET
    status = 'auctioning',
    settings = coalesce(settings, '{}'::jsonb) || jsonb_build_object(
      'gameplay', 'auction',
      'keep_reserve', coalesce((settings ->> 'keep_reserve')::boolean, false),
      'auction_seconds', coalesce((settings ->> 'auction_seconds')::integer, 30),
      'gives_each', v_gives
    ),
    updated_at = now()
  WHERE id = v_room.id;

  RETURN public.open_next_auction(p_round_id);
END;
$$;

-- ---------------------------------------------------------------------------
-- pass_auction: record pass only; resolve via resolve_no_bid / award
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.pass_auction(p_auction_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_auction auctions%ROWTYPE;
  v_me room_players%ROWTYPE;
  v_eligible integer;
  v_passed integer;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;
  SELECT * INTO v_auction FROM auctions WHERE id = p_auction_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'AUCTION_NOT_FOUND'; END IF;
  IF v_auction.status <> 'open' THEN RAISE EXCEPTION 'AUCTION_CLOSED'; END IF;

  SELECT * INTO v_me FROM room_players
  WHERE room_id = v_auction.room_id AND user_id = v_uid AND is_removed = false
  LIMIT 1;
  IF NOT FOUND THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;

  IF v_auction.highest_bidder_id = v_me.id THEN
    RAISE EXCEPTION 'CANNOT_PASS_WHILE_LEADING';
  END IF;

  IF EXISTS (
    SELECT 1 FROM player_round_states
    WHERE round_id = v_auction.round_id AND room_player_id = v_me.id AND picks_count >= 5
  ) THEN
    RAISE EXCEPTION 'DRAFT_FULL';
  END IF;

  -- Recording a pass does NOT consume protected_passes
  INSERT INTO auction_passes (auction_id, room_player_id)
  VALUES (p_auction_id, v_me.id)
  ON CONFLICT DO NOTHING;

  SELECT count(*)::integer INTO v_eligible
  FROM public.auction_incomplete_players(v_auction.round_id);

  SELECT count(*)::integer INTO v_passed
  FROM auction_passes ap
  JOIN player_round_states prs ON prs.room_player_id = ap.room_player_id AND prs.round_id = v_auction.round_id
  WHERE ap.auction_id = p_auction_id AND prs.picks_count < 5;

  IF v_auction.highest_bidder_id IS NOT NULL THEN
    IF v_passed >= v_eligible - 1 THEN
      PERFORM public.award_auction(p_auction_id);
      RETURN public.open_next_auction(v_auction.round_id);
    END IF;
  ELSE
    -- Everyone passed with no bid → protected-pass resolution (not raw force)
    IF v_passed >= v_eligible THEN
      PERFORM public.resolve_no_bid_auction(p_auction_id);
      RETURN public.open_next_auction(v_auction.round_id);
    END IF;
  END IF;

  RETURN public.get_auction_state(v_auction.round_id);
END;
$$;

-- ---------------------------------------------------------------------------
-- finalize_auction: timer check → award → open_next (idempotent)
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.finalize_auction(p_auction_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_auction auctions%ROWTYPE;
BEGIN
  SELECT * INTO v_auction FROM auctions WHERE id = p_auction_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'AUCTION_NOT_FOUND'; END IF;

  IF v_auction.status <> 'open' THEN
    RETURN public.get_auction_state(v_auction.round_id);
  END IF;

  IF now() < v_auction.ends_at THEN
    RAISE EXCEPTION 'TIMER_NOT_EXPIRED';
  END IF;

  PERFORM public.award_auction(p_auction_id);
  RETURN public.open_next_auction(v_auction.round_id);
END;
$$;

-- ---------------------------------------------------------------------------
-- validate_auction_category — players*5 + 4 skip buffer
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.validate_auction_category(
  p_room_id uuid,
  p_category_slug text
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_cat categories%ROWTYPE;
  v_players integer;
  v_items integer;
  v_families integer;
  v_needed integer;
BEGIN
  SELECT * INTO v_cat FROM categories WHERE slug = p_category_slug AND is_active = true;
  IF NOT FOUND THEN RAISE EXCEPTION 'INVALID_CATEGORY'; END IF;

  SELECT count(*)::integer INTO v_players FROM public.auction_active_players(p_room_id);
  -- Base squad slots + safety buffer for protected full-table skips
  v_needed := v_players * 5 + 4;

  SELECT count(*)::integer INTO v_items
  FROM category_items WHERE category_id = v_cat.id AND is_active = true;

  SELECT count(DISTINCT coalesce(family, name))::integer INTO v_families
  FROM category_items WHERE category_id = v_cat.id AND is_active = true;

  IF v_items < v_needed OR v_families < v_needed THEN
    RAISE EXCEPTION 'CATEGORY_CAPACITY';
  END IF;

  RETURN jsonb_build_object(
    'ok', true,
    'category_id', v_cat.id,
    'slug', v_cat.slug,
    'players', v_players,
    'items', v_items,
    'families', v_families,
    'needed', v_needed
  );
END;
$$;

-- ---------------------------------------------------------------------------
-- get_auction_state — V2.2 base + protected_passes + last_resolution hint
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.get_auction_state(p_round_id uuid)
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
  v_auction auctions%ROWTYPE;
  v_item category_items%ROWTYPE;
  v_cat categories%ROWTYPE;
  v_bidder room_players%ROWTYPE;
  v_state player_round_states%ROWTYPE;
  v_picks jsonb;
  v_players jsonb;
  v_squads jsonb;
  v_passes uuid[];
  v_next_bid integer;
  v_last_kind text;
  v_last_resolution text;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;
  SELECT * INTO v_round FROM rounds WHERE id = p_round_id;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROUND_NOT_FOUND'; END IF;
  SELECT * INTO v_room FROM rooms WHERE id = v_round.room_id;
  IF NOT public.is_room_member(v_room.id) THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;

  SELECT * INTO v_me FROM room_players
  WHERE room_id = v_room.id AND user_id = v_uid AND is_removed = false LIMIT 1;

  SELECT * INTO v_auction FROM auctions
  WHERE round_id = p_round_id
  ORDER BY sequence_index DESC
  LIMIT 1;

  IF v_auction.category_item_id IS NOT NULL THEN
    SELECT * INTO v_item FROM category_items WHERE id = v_auction.category_item_id;
  END IF;
  IF v_round.selected_category_id IS NOT NULL THEN
    SELECT * INTO v_cat FROM categories WHERE id = v_round.selected_category_id;
  END IF;
  IF v_auction.highest_bidder_id IS NOT NULL THEN
    SELECT * INTO v_bidder FROM room_players WHERE id = v_auction.highest_bidder_id;
  END IF;

  SELECT * INTO v_state FROM player_round_states
  WHERE round_id = p_round_id AND room_player_id = v_me.id;

  SELECT coalesce(jsonb_agg(
    jsonb_build_object(
      'id', dp.id,
      'slot_index', dp.slot_index,
      'price_paid', dp.price_paid,
      'item_name', dp.item_name,
      'item_family', dp.item_family,
      'category_item_id', dp.category_item_id,
      'is_auto_filled', dp.is_auto_filled,
      'allocation_kind', coalesce(dp.allocation_kind, 'purchased'),
      'image_url', ci.image_url
    ) ORDER BY dp.slot_index
  ), '[]'::jsonb)
  INTO v_picks
  FROM draft_picks dp
  LEFT JOIN category_items ci ON ci.id = dp.category_item_id
  WHERE dp.round_id = p_round_id AND dp.room_player_id = v_me.id;

  SELECT coalesce(array_agg(room_player_id), ARRAY[]::uuid[])
  INTO v_passes FROM auction_passes WHERE auction_id = v_auction.id;

  SELECT coalesce(jsonb_agg(jsonb_build_object(
    'room_player_id', rp.id,
    'display_name', rp.display_name,
    'avatar', rp.avatar,
    'budget_remaining', coalesce(prs.budget_remaining, 20),
    'picks_count', coalesce(prs.picks_count, 0),
    'protected_passes', coalesce(prs.protected_passes, 2),
    'is_self', rp.id = v_me.id,
    'is_spectator', coalesce(prs.picks_count, 0) >= 5,
    'is_connected', rp.is_connected,
    'is_opener', v_auction.opener_room_player_id = rp.id,
    'has_passed', rp.id = ANY (v_passes),
    'is_leading', v_auction.highest_bidder_id = rp.id
  ) ORDER BY rp.joined_at), '[]'::jsonb)
  INTO v_players
  FROM public.auction_active_players(v_room.id) rp
  LEFT JOIN player_round_states prs ON prs.room_player_id = rp.id AND prs.round_id = p_round_id;

  SELECT coalesce(jsonb_agg(squad ORDER BY joined_at), '[]'::jsonb)
  INTO v_squads
  FROM (
    SELECT
      rp.joined_at,
      jsonb_build_object(
        'room_player_id', rp.id,
        'display_name', rp.display_name,
        'avatar', rp.avatar,
        'budget_remaining', coalesce(prs.budget_remaining, 20),
        'picks_count', coalesce(prs.picks_count, 0),
        'protected_passes', coalesce(prs.protected_passes, 2),
        'is_self', rp.id = v_me.id,
        'squad_locked', coalesce(prs.picks_count, 0) >= 5,
        'picks', coalesce((
          SELECT jsonb_agg(
            jsonb_build_object(
              'slot_index', dp.slot_index,
              'item_name', dp.item_name,
              'price_paid', dp.price_paid,
              'allocation_kind', coalesce(dp.allocation_kind, 'purchased'),
              'image_url', ci.image_url,
              'category_item_id', dp.category_item_id
            ) ORDER BY dp.slot_index
          )
          FROM draft_picks dp
          LEFT JOIN category_items ci ON ci.id = dp.category_item_id
          WHERE dp.round_id = p_round_id AND dp.room_player_id = rp.id
        ), '[]'::jsonb)
      ) AS squad
    FROM public.auction_active_players(v_room.id) rp
    LEFT JOIN player_round_states prs ON prs.room_player_id = rp.id AND prs.round_id = p_round_id
  ) s;

  IF v_auction.status = 'open' THEN
    IF v_auction.current_bid IS NULL THEN
      v_next_bid := v_auction.starting_price;
    ELSE
      v_next_bid := v_auction.current_bid + 1;
    END IF;
  END IF;

  v_last_kind := coalesce(v_round.last_auction_outcome->>'kind', '');
  v_last_resolution := CASE
    WHEN v_last_kind = 'skipped' THEN 'skipped'
    WHEN v_last_kind = 'forced' THEN 'forced'
    WHEN v_last_kind IN ('purchased', 'gifted') THEN 'sold'
    ELSE NULL
  END;

  RETURN jsonb_build_object(
    'room', to_jsonb(v_room),
    'round', to_jsonb(v_round) || jsonb_build_object('last_resolution', v_last_resolution),
    'me_room_player_id', v_me.id,
    'category', CASE WHEN v_cat.id IS NULL THEN NULL ELSE jsonb_build_object(
      'id', v_cat.id, 'slug', v_cat.slug, 'name', v_cat.name, 'emoji', v_cat.emoji, 'objective', v_cat.objective
    ) END,
    'auction', CASE WHEN v_auction.id IS NULL THEN NULL ELSE jsonb_build_object(
      'id', v_auction.id,
      'status', v_auction.status,
      'sequence_index', v_auction.sequence_index,
      'starting_price', v_auction.starting_price,
      'current_bid', v_auction.current_bid,
      'next_bid', v_next_bid,
      'opens_at', v_auction.opens_at,
      'ends_at', v_auction.ends_at,
      'extended', v_auction.extended,
      'highest_bidder_id', v_auction.highest_bidder_id,
      'highest_bidder_name', v_bidder.display_name,
      'highest_bidder_avatar', v_bidder.avatar,
      'opener_room_player_id', v_auction.opener_room_player_id,
      'allocation_kind', v_auction.allocation_kind,
      'passed_ids', to_jsonb(v_passes),
      'item', CASE WHEN v_item.id IS NULL THEN NULL ELSE jsonb_build_object(
        'id', v_item.id,
        'name', v_item.name,
        'price_catalog', v_item.price,
        'description', v_item.description,
        'image_url', v_item.image_url,
        'image_attribution', v_item.image_attribution,
        'meme_tag', v_item.meme_tag
      ) END
    ) END,
    'me', jsonb_build_object(
      'budget_remaining', coalesce(v_state.budget_remaining, 20),
      'picks_count', coalesce(v_state.picks_count, 0),
      'protected_passes', coalesce(v_state.protected_passes, 2),
      'draft_status', coalesce(v_state.draft_status, 'drafting'),
      'picks', coalesce(v_picks, '[]'::jsonb),
      'is_spectator', coalesce(v_state.picks_count, 0) >= 5,
      'has_passed', v_me.id = ANY (v_passes),
      'is_leading', v_auction.highest_bidder_id = v_me.id,
      'is_opener', v_auction.opener_room_player_id = v_me.id,
      'can_bid', v_auction.status = 'open'
        AND coalesce(v_state.picks_count, 0) < 5
        AND NOT (v_me.id = ANY (v_passes))
        AND v_auction.highest_bidder_id IS DISTINCT FROM v_me.id
        AND now() < v_auction.ends_at
        AND coalesce(v_state.budget_remaining, 0) >= coalesce(v_next_bid, 999),
      'can_pass', v_auction.status = 'open'
        AND coalesce(v_state.picks_count, 0) < 5
        AND v_auction.highest_bidder_id IS DISTINCT FROM v_me.id
        AND NOT (v_me.id = ANY (v_passes)),
      'can_give', false
    ),
    'squads', coalesce(v_squads, '[]'::jsonb),
    'give_targets', '[]'::jsonb,
    'last_outcome', coalesce(v_round.last_auction_outcome, '{}'::jsonb),
    'last_resolution', v_last_resolution,
    'players', v_players,
    'server_time', now(),
    'keep_reserve', public.auction_room_setting_bool(v_room, 'keep_reserve', false),
    'arena_version', 'v2.7'
  );
END;
$$;

-- ---------------------------------------------------------------------------
-- Version probes
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.gameplay_rules_version()
RETURNS text
LANGUAGE sql
STABLE
AS $$
  SELECT 'v2.7'::text;
$$;

CREATE OR REPLACE FUNCTION public.pass_rules_version()
RETURNS text
LANGUAGE sql
STABLE
AS $$
  SELECT 'v2.7'::text;
$$;

CREATE OR REPLACE FUNCTION public.arena_rules_version()
RETURNS text
LANGUAGE sql
STABLE
AS $$
  SELECT 'v2.7'::text;
$$;

-- ---------------------------------------------------------------------------
-- Grants
-- ---------------------------------------------------------------------------

GRANT EXECUTE ON FUNCTION public.pass_auction(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.finalize_auction(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.start_auction_round(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_auction_state(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.validate_auction_category(uuid, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.gameplay_rules_version() TO authenticated;
GRANT EXECUTE ON FUNCTION public.gameplay_rules_version() TO anon;
GRANT EXECUTE ON FUNCTION public.pass_rules_version() TO authenticated;
GRANT EXECUTE ON FUNCTION public.pass_rules_version() TO anon;
GRANT EXECUTE ON FUNCTION public.arena_rules_version() TO authenticated;
GRANT EXECUTE ON FUNCTION public.arena_rules_version() TO anon;

REVOKE EXECUTE ON FUNCTION public.resolve_no_bid_auction(uuid) FROM authenticated, anon;
REVOKE EXECUTE ON FUNCTION public.force_allocate_auction(uuid) FROM authenticated, anon;
REVOKE EXECUTE ON FUNCTION public.award_auction(uuid) FROM authenticated, anon;
