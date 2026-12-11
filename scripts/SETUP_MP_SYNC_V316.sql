/*
# Draft Chaos V3.16 — multiplayer sync + concurrent bid/pass safety

Fixes:
- open_next_auction is idempotent (no AUCTION_ALREADY_OPEN races when 6 clients finalize)
- get_auction_state returns state_version for ordered client sync
- place/pass reopen next lot safely after early close
- indexes for bid lookups under concurrent load

Safe to re-run. Apply in Supabase SQL Editor before/with frontend V3.16.
*/

BEGIN;

-- ---------------------------------------------------------------------------
-- Monotonic-ish sync token so clients reject stale full-state payloads
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.auction_state_version(p_round_id uuid)
RETURNS bigint
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT
    coalesce((SELECT max(sequence_index) FROM auctions WHERE round_id = p_round_id), 0)::bigint * 1000000000
    + CASE
        WHEN (SELECT status FROM auctions WHERE round_id = p_round_id ORDER BY sequence_index DESC LIMIT 1) = 'open'
          THEN 0
        ELSE 500000000
      END
    + coalesce(
        (SELECT current_bid FROM auctions WHERE round_id = p_round_id ORDER BY sequence_index DESC LIMIT 1),
        0
      )::bigint * 1000000
    + coalesce(
        (
          SELECT count(*)::bigint
          FROM auction_passes ap
          JOIN auctions a ON a.id = ap.auction_id
          WHERE a.round_id = p_round_id
            AND a.status = 'open'
        ),
        0
      ) * 1000
    + coalesce(
        (SELECT sum(picks_count)::bigint FROM player_round_states WHERE round_id = p_round_id),
        0
      );
$$;

REVOKE ALL ON FUNCTION public.auction_state_version(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.auction_state_version(uuid) TO authenticated;

-- ---------------------------------------------------------------------------
-- open_next_auction — idempotent if a lot is already open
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
BEGIN
  SELECT * INTO v_round FROM rounds WHERE id = p_round_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROUND_NOT_FOUND'; END IF;
  SELECT * INTO v_room FROM rooms WHERE id = v_round.room_id FOR UPDATE;

  -- Concurrent finalize/bid paths: return live state instead of erroring.
  IF EXISTS (SELECT 1 FROM auctions WHERE round_id = p_round_id AND status = 'open') THEN
    RETURN public.get_auction_state(p_round_id);
  END IF;

  PERFORM public.apply_room_presence_stale(v_room.id);

  SELECT count(*)::integer INTO v_incomplete FROM public.auction_incomplete_players(p_round_id);
  IF v_incomplete = 0 THEN RETURN public.auction_finish_round(p_round_id); END IF;

  IF v_incomplete = 1 THEN
    SELECT room_player_id INTO v_only FROM public.auction_incomplete_players(p_round_id) LIMIT 1;
    PERFORM public.auction_fill_remaining_free(p_round_id, v_only);
    UPDATE rounds SET last_auction_outcome = jsonb_build_object(
      'kind', 'forced', 'item_name', 'Squad auto-completed', 'price', 0,
      'room_player_id', v_only, 'at', now()) WHERE id = p_round_id;
    RETURN public.auction_finish_round(p_round_id);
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
  UPDATE rooms SET status = 'auctioning', updated_at = now() WHERE id = v_room.id;

  RETURN public.get_auction_state(p_round_id);
END;
$$;

-- ---------------------------------------------------------------------------
-- place_auction_bid — lock, validate against latest min, safe next lot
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

  SELECT * INTO v_round FROM rounds WHERE id = v_auction.round_id FOR UPDATE;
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

  -- Recompute after lock so simultaneous $N bids serialize correctly.
  v_min := public.auction_min_next_bid(v_auction);
  IF p_amount < v_min THEN RAISE EXCEPTION 'OUTBID'; END IF;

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
-- get_auction_state — include state_version (keeps V3.15 image fields)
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
  v_min_next integer;
  v_last_kind text;
  v_last_resolution text;
  v_display_price integer;
  v_me_status text;
  v_me_passed boolean;
  v_version bigint;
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
  v_version := public.auction_state_version(p_round_id);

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
    'state_version', v_version,
    'keep_reserve', public.auction_room_setting_bool(v_room, 'keep_reserve', false),
    'arena_version', 'v3.16'
  );
END;
$$;

CREATE INDEX IF NOT EXISTS auction_bids_auction_room_player_idx
  ON public.auction_bids (auction_id, room_player_id);

CREATE INDEX IF NOT EXISTS auctions_round_sequence_idx
  ON public.auctions (round_id, sequence_index DESC);

CREATE OR REPLACE FUNCTION public.gameplay_rules_version()
RETURNS text LANGUAGE sql STABLE AS $$ SELECT 'v3.16'::text; $$;
CREATE OR REPLACE FUNCTION public.pass_rules_version()
RETURNS text LANGUAGE sql STABLE AS $$ SELECT 'v3.16'::text; $$;
CREATE OR REPLACE FUNCTION public.arena_rules_version()
RETURNS text LANGUAGE sql STABLE AS $$ SELECT 'v3.16'::text; $$;

COMMIT;