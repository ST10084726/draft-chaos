/*
# Draft Chaos V3.15 — mobile multiplayer: presence grace, auction eligibility, image metadata in get_auction_state

Additive / replace functions only. Safe to re-run.
Apply in Supabase SQL editor or via migration pipeline — NOT production without approval.
*/

BEGIN;

-- ---------------------------------------------------------------------------
-- Presence: stale heartbeat sweep (18s grace after last_seen_at)
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.room_presence_grace_seconds()
RETURNS integer
LANGUAGE sql
IMMUTABLE
AS $$ SELECT 18; $$;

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
  SET is_connected = false
  WHERE room_id = p_room_id
    AND is_removed = false
    AND intentionally_left = false
    AND is_connected = true
    AND last_seen_at < now() - v_grace;
END;
$$;

REVOKE ALL ON FUNCTION public.apply_room_presence_stale(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.apply_room_presence_stale(uuid) TO authenticated;

-- ---------------------------------------------------------------------------
-- Auction eligibility excludes disconnected players (after grace sweep)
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
    AND rp.is_connected = true
  ORDER BY rp.joined_at ASC;
$$;

-- ---------------------------------------------------------------------------
-- Early close / timer finalize — sweep presence before counting responses
-- ---------------------------------------------------------------------------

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

  PERFORM public.apply_room_presence_stale(v_auction.room_id);
  PERFORM public.award_auction(p_auction_id);
  RETURN public.open_next_auction(v_auction.round_id);
END;
$$;

-- ---------------------------------------------------------------------------
-- Bid / pass / state — presence sweep + image review metadata on picks
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.place_auction_bid(p_auction_id uuid, p_amount integer)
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
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;
  SELECT * INTO v_auction FROM auctions WHERE id = p_auction_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'AUCTION_NOT_FOUND'; END IF;
  IF v_auction.status <> 'open' THEN RAISE EXCEPTION 'AUCTION_CLOSED'; END IF;
  IF now() >= v_auction.ends_at THEN RAISE EXCEPTION 'TIMER_EXPIRED'; END IF;

  SELECT * INTO v_round FROM rounds WHERE id = v_auction.round_id;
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
  IF p_amount < v_min THEN RAISE EXCEPTION 'INVALID_BID'; END IF;

  SELECT budget_remaining INTO v_budget FROM player_round_states
  WHERE round_id = v_auction.round_id AND room_player_id = v_me.id;
  IF p_amount > coalesce(v_budget, 0) THEN RAISE EXCEPTION 'INSUFFICIENT_FUNDS'; END IF;

  IF NOT public.auction_can_afford_bid(
    v_auction.round_id, v_me.id, p_amount, v_round.selected_category_id, v_auction.category_item_id
  ) THEN RAISE EXCEPTION 'FEASIBILITY_BLOCK'; END IF;

  v_secs := public.auction_duration_seconds(v_room);

  INSERT INTO auction_bids (auction_id, room_player_id, amount) VALUES (p_auction_id, v_me.id, p_amount);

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
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;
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
  v_min_next integer;
  v_last_kind text;
  v_last_resolution text;
  v_display_price integer;
  v_me_status text;
  v_me_passed boolean;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;
  SELECT * INTO v_round FROM rounds WHERE id = p_round_id;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROUND_NOT_FOUND'; END IF;
  SELECT * INTO v_room FROM rooms WHERE id = v_round.room_id;
  IF NOT public.is_room_member(v_room.id) THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;

  PERFORM public.apply_room_presence_stale(v_room.id);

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
      'image_url', ci.image_url,
      'image_verified', ci.image_verified,
      'image_review_status', ci.image_review_status
    ) ORDER BY dp.slot_index
  ), '[]'::jsonb)
  INTO v_picks
  FROM draft_picks dp
  LEFT JOIN category_items ci ON ci.id = dp.category_item_id
  WHERE dp.round_id = p_round_id AND dp.room_player_id = v_me.id;

  SELECT coalesce(array_agg(room_player_id), ARRAY[]::uuid[])
  INTO v_passes FROM auction_passes WHERE auction_id = v_auction.id;

  v_min_next := public.auction_min_next_bid(v_auction);
  v_next_bid := v_min_next;
  v_display_price := coalesce(v_auction.current_bid, v_auction.starting_price, 1);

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
    'is_leading', v_auction.highest_bidder_id = rp.id,
    'has_bid_this_auction', EXISTS (
      SELECT 1 FROM auction_bids ab
      WHERE ab.auction_id = v_auction.id AND ab.room_player_id = rp.id
    ),
    'auction_status', public.auction_player_live_status(
      v_auction, rp.id, p_round_id,
      coalesce(prs.budget_remaining, 20),
      coalesce(prs.picks_count, 0),
      rp.is_connected,
      rp.id = ANY (v_passes),
      EXISTS (
        SELECT 1 FROM auction_bids ab
        WHERE ab.auction_id = v_auction.id AND ab.room_player_id = rp.id
      )
    )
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
              'image_verified', ci.image_verified,
              'image_review_status', ci.image_review_status,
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

  v_me_passed := v_me.id = ANY (v_passes);
  v_me_status := public.auction_player_live_status(
    v_auction, v_me.id, p_round_id,
    coalesce(v_state.budget_remaining, 20),
    coalesce(v_state.picks_count, 0),
    (SELECT is_connected FROM room_players WHERE id = v_me.id),
    v_me_passed,
    EXISTS (
      SELECT 1 FROM auction_bids ab
      WHERE ab.auction_id = v_auction.id AND ab.room_player_id = v_me.id
    )
  );

  v_last_kind := coalesce(v_round.last_auction_outcome->>'kind', '');
  v_last_resolution := CASE
    WHEN v_last_kind = 'skipped' THEN 'skipped'
    WHEN v_last_kind = 'forced' THEN 'forced'
    WHEN v_last_kind IN ('purchased', 'gifted') THEN 'sold'
    ELSE NULL
  END;

  RETURN jsonb_build_object(
    'room', to_jsonb(v_room),
    'round', to_jsonb(v_round) || jsonb_build_object(
      'last_resolution', v_last_resolution,
      'group_skips_remaining', coalesce(v_round.group_skips_remaining, 2),
      'group_skips_total', 2
    ),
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
      'display_price', v_display_price,
      'next_bid', v_next_bid,
      'min_next_bid', v_min_next,
      'waiting_for_first_bid', v_auction.status = 'open' AND v_auction.current_bid IS NULL,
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
        'image_verified', v_item.image_verified,
        'image_review_status', v_item.image_review_status,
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
      'has_passed', v_me_passed,
      'is_leading', v_auction.highest_bidder_id = v_me.id,
      'is_opener', v_auction.opener_room_player_id = v_me.id,
      'auction_status', v_me_status,
      'cannot_afford_next_bid', v_me_status = 'cannot_afford',
      'can_bid', v_auction.status = 'open'
        AND coalesce(v_state.picks_count, 0) < 5
        AND NOT v_me_passed
        AND v_auction.highest_bidder_id IS DISTINCT FROM v_me.id
        AND now() < v_auction.ends_at
        AND v_min_next IS NOT NULL
        AND coalesce(v_state.budget_remaining, 0) >= v_min_next,
      'can_pass', v_auction.status = 'open'
        AND coalesce(v_state.picks_count, 0) < 5
        AND v_auction.highest_bidder_id IS DISTINCT FROM v_me.id
        AND NOT v_me_passed,
      'can_give', false
    ),
    'squads', coalesce(v_squads, '[]'::jsonb),
    'give_targets', '[]'::jsonb,
    'last_outcome', coalesce(v_round.last_auction_outcome, '{}'::jsonb),
    'last_resolution', v_last_resolution,
    'players', v_players,
    'server_time', now(),
    'keep_reserve', public.auction_room_setting_bool(v_room, 'keep_reserve', false),
    'arena_version', 'v3.15'
  );
END;
$$;

CREATE INDEX IF NOT EXISTS auction_passes_auction_room_player_idx
  ON public.auction_passes (auction_id, room_player_id);

CREATE OR REPLACE FUNCTION public.gameplay_rules_version()
RETURNS text LANGUAGE sql STABLE AS $$ SELECT 'v3.15'::text; $$;
CREATE OR REPLACE FUNCTION public.pass_rules_version()
RETURNS text LANGUAGE sql STABLE AS $$ SELECT 'v3.15'::text; $$;
CREATE OR REPLACE FUNCTION public.arena_rules_version()
RETURNS text LANGUAGE sql STABLE AS $$ SELECT 'v3.15'::text; $$;

COMMIT;