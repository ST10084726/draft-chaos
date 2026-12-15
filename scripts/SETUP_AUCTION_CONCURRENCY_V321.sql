/*
# Draft Chaos V3.21 — Auction concurrency (bid critical path)

Root cause (confirmed):
- place_auction_bid held auctions+rounds FOR UPDATE through apply_room_presence_stale
  → sync_auction_connection_pause (rooms+auction FOR UPDATE) → full get_auction_state
  (which again ran presence/pause). Concurrent bidders waited on locks past the client
  soft-timeout while the winning bid had often already committed.

Changes:
1. Presence stale sweep no longer runs pause sync (pause only from heartbeat /
   mark_disconnected / finalize / open_next).
2. get_auction_state is read-only — no presence/pause writes.
3. place_auction_bid / pass_auction skip presence; check paused_at + is_connected only.
4. auction_try_close_early skips presence re-entry.
5. finalize_auction uses a single-flight claim so N clients do not stampede award.
6. Targeted indexes for open-auction + client_action_id lookups.

Apply manually after V3.19. Safe to re-run.
Do NOT increase client timeouts as the primary fix.
*/

BEGIN;

-- ---------------------------------------------------------------------------
-- Indexes (justified by bid/pass/finalize hot paths)
-- ---------------------------------------------------------------------------

CREATE INDEX IF NOT EXISTS auctions_room_status_seq_idx
  ON public.auctions (room_id, status, sequence_index DESC);

CREATE INDEX IF NOT EXISTS auctions_open_ends_at_idx
  ON public.auctions (ends_at)
  WHERE status = 'open';

CREATE INDEX IF NOT EXISTS room_players_room_user_active_idx
  ON public.room_players (room_id, user_id)
  WHERE is_removed = false;

-- ---------------------------------------------------------------------------
-- Presence: stale mark only — pause sync is separate (not on every read)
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
      prepared_attempt_id = NULL,
      grace_until = coalesce(grace_until, now() + v_grace)
  WHERE room_id = p_room_id
    AND is_removed = false
    AND intentionally_left = false
    AND is_connected = true
    AND last_seen_at < now() - v_grace;

  UPDATE room_players
  SET grace_until = NULL
  WHERE room_id = p_room_id
    AND grace_until IS NOT NULL
    AND grace_until <= now();
END;
$$;

-- ---------------------------------------------------------------------------
-- get_auction_state: read path must not take write locks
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

  -- Intentionally NO apply_room_presence_stale / sync_auction_connection_pause here.
  -- Those write under lock and blocked concurrent bids (V3.19 regression).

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

  SELECT coalesce(jsonb_agg(s.squad ORDER BY s.ord), '[]'::jsonb)
  INTO v_squads
  FROM (
    SELECT
      rp.joined_at AS ord,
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
      'paused', v_auction.paused_at IS NOT NULL,
      'paused_at', v_auction.paused_at,
      'pause_remaining_ms', v_auction.pause_remaining_ms,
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
        AND v_auction.paused_at IS NULL
        AND coalesce(v_state.picks_count, 0) < 5
        AND NOT v_me_passed
        AND v_auction.highest_bidder_id IS DISTINCT FROM v_me.id
        AND now() < v_auction.ends_at
        AND v_min_next IS NOT NULL
        AND coalesce(v_state.budget_remaining, 0) >= v_min_next,
      'can_pass', v_auction.status = 'open'
        AND v_auction.paused_at IS NULL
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
    'arena_version', 'v3.21'
  );
END;
$$;

-- ---------------------------------------------------------------------------
-- Early close: no presence re-entry (caller already validated open lot)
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
  IF v_auction.paused_at IS NOT NULL THEN RETURN false; END IF;
  IF public.auction_hard_connected_count(v_auction.room_id) < 2 THEN RETURN false; END IF;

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

-- ---------------------------------------------------------------------------
-- place_auction_bid: short critical section
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.place_auction_bid(
  p_auction_id uuid,
  p_amount integer,
  p_client_action_id uuid DEFAULT NULL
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
  v_min integer;
  v_budget integer;
  v_secs integer;
  v_existing auction_bids%ROWTYPE;
  v_round_id uuid;
BEGIN
  SET LOCAL statement_timeout = '5s';
  SET LOCAL lock_timeout = '2s';

  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;

  IF p_client_action_id IS NOT NULL THEN
    SELECT * INTO v_existing FROM auction_bids WHERE client_action_id = p_client_action_id LIMIT 1;
    IF FOUND THEN
      SELECT round_id INTO v_round_id FROM auctions WHERE id = v_existing.auction_id;
      RETURN public.get_auction_state(coalesce(v_round_id, (SELECT round_id FROM auctions WHERE id = p_auction_id)));
    END IF;
  END IF;

  -- Lock order: auction → round (never rooms / presence writes here)
  SELECT * INTO v_auction FROM auctions WHERE id = p_auction_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'AUCTION_NOT_FOUND'; END IF;
  IF v_auction.status <> 'open' THEN RAISE EXCEPTION 'AUCTION_CLOSED'; END IF;
  IF v_auction.paused_at IS NOT NULL THEN RAISE EXCEPTION 'AUCTION_PAUSED'; END IF;
  IF now() >= v_auction.ends_at THEN RAISE EXCEPTION 'TIMER_EXPIRED'; END IF;

  SELECT * INTO v_round FROM rounds WHERE id = v_auction.round_id FOR UPDATE;
  SELECT * INTO v_room FROM rooms WHERE id = v_auction.room_id;

  SELECT * INTO v_me FROM room_players
  WHERE room_id = v_auction.room_id AND user_id = v_uid AND is_removed = false LIMIT 1;
  IF NOT FOUND THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;
  IF NOT coalesce(v_me.is_connected, false) THEN RAISE EXCEPTION 'AUCTION_PAUSED'; END IF;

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
  IF p_amount < v_min THEN RAISE EXCEPTION 'OUTBID'; END IF;

  SELECT budget_remaining INTO v_budget FROM player_round_states
  WHERE round_id = v_auction.round_id AND room_player_id = v_me.id;
  IF p_amount > coalesce(v_budget, 0) THEN RAISE EXCEPTION 'INSUFFICIENT_FUNDS'; END IF;

  IF NOT public.auction_can_afford_bid(
    v_auction.round_id, v_me.id, p_amount, v_round.selected_category_id, v_auction.category_item_id
  ) THEN RAISE EXCEPTION 'FEASIBILITY_BLOCK'; END IF;

  v_secs := public.auction_duration_seconds(v_room);

  BEGIN
    INSERT INTO auction_bids (auction_id, room_player_id, amount, client_action_id)
    VALUES (p_auction_id, v_me.id, p_amount, p_client_action_id);
  EXCEPTION WHEN unique_violation THEN
    RETURN public.get_auction_state(v_auction.round_id);
  END;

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

CREATE OR REPLACE FUNCTION public.pass_auction(
  p_auction_id uuid,
  p_client_action_id uuid DEFAULT NULL
)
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
  SET LOCAL statement_timeout = '5s';
  SET LOCAL lock_timeout = '2s';

  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;
  PERFORM p_client_action_id;

  SELECT * INTO v_auction FROM auctions WHERE id = p_auction_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'AUCTION_NOT_FOUND'; END IF;
  IF v_auction.status <> 'open' THEN RAISE EXCEPTION 'AUCTION_CLOSED'; END IF;
  IF v_auction.paused_at IS NOT NULL THEN RAISE EXCEPTION 'AUCTION_PAUSED'; END IF;

  SELECT * INTO v_me FROM room_players
  WHERE room_id = v_auction.room_id AND user_id = v_uid AND is_removed = false LIMIT 1;
  IF NOT FOUND THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;
  IF NOT coalesce(v_me.is_connected, false) THEN RAISE EXCEPTION 'AUCTION_PAUSED'; END IF;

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

-- ---------------------------------------------------------------------------
-- finalize: single-flight claim + presence once
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.finalize_auction(p_auction_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_auction auctions%ROWTYPE;
  v_claimed boolean := false;
BEGIN
  SET LOCAL statement_timeout = '6s';
  SET LOCAL lock_timeout = '2s';

  SELECT * INTO v_auction FROM auctions WHERE id = p_auction_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'AUCTION_NOT_FOUND'; END IF;

  IF v_auction.status <> 'open' THEN
    RETURN public.get_auction_state(v_auction.round_id);
  END IF;

  -- Soft presence + pause (outside of bid hot path). Safe for settlement.
  PERFORM public.apply_room_presence_stale(v_auction.room_id);
  PERFORM public.sync_auction_connection_pause(v_auction.room_id);

  SELECT * INTO v_auction FROM auctions WHERE id = p_auction_id;
  IF v_auction.status <> 'open' THEN
    RETURN public.get_auction_state(v_auction.round_id);
  END IF;
  IF v_auction.paused_at IS NOT NULL THEN
    RETURN public.get_auction_state(v_auction.round_id);
  END IF;

  IF now() < v_auction.ends_at THEN
    RAISE EXCEPTION 'TIMER_NOT_EXPIRED';
  END IF;

  -- Claim: stamp extended=false as settle marker while still open (idempotent award).
  UPDATE auctions
  SET extended = false
  WHERE id = p_auction_id
    AND status = 'open'
    AND ends_at <= now()
    AND paused_at IS NULL
  RETURNING * INTO v_auction;
  IF NOT FOUND THEN
    -- Another settler won the race or state changed.
    RETURN public.get_auction_state((SELECT round_id FROM auctions WHERE id = p_auction_id));
  END IF;
  v_claimed := true;

  PERFORM public.award_auction(p_auction_id);
  RETURN public.open_next_auction(v_auction.round_id);
END;
$$;

-- Heartbeat / disconnect still drive pause sync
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
  v_status text;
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
      grace_until = NULL,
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

  SELECT status INTO v_status FROM rooms WHERE id = p_room_id;
  IF v_status IS NOT NULL AND v_status NOT IN ('lobby', 'finished') THEN
    PERFORM public.apply_room_presence_stale(p_room_id);
    PERFORM public.sync_auction_connection_pause(p_room_id);
  END IF;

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
  v_grace interval;
  v_room rooms%ROWTYPE;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;
  v_grace := make_interval(secs => public.room_presence_grace_seconds());

  SELECT * INTO v_room FROM rooms WHERE id = p_room_id;

  UPDATE room_players
  SET is_connected = false,
      is_ready = false,
      prepared_attempt_id = NULL,
      last_seen_at = now(),
      grace_until = CASE
        WHEN v_room.status IN ('lobby', 'finished') THEN NULL
        ELSE coalesce(grace_until, now() + v_grace)
      END
  WHERE room_id = p_room_id
    AND user_id = v_uid
    AND intentionally_left = false
    AND is_removed = false;

  IF v_room.status IS NOT NULL AND v_room.status NOT IN ('lobby', 'finished') THEN
    PERFORM public.sync_auction_connection_pause(p_room_id);
  END IF;

  RETURN jsonb_build_object('ok', true);
END;
$$;

-- open_next still runs presence + pause (settlement path, not bid hot path)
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
  v_connected integer;
  v_pause jsonb;
BEGIN
  SELECT * INTO v_round FROM rounds WHERE id = p_round_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROUND_NOT_FOUND'; END IF;
  SELECT * INTO v_room FROM rooms WHERE id = v_round.room_id FOR UPDATE;

  IF EXISTS (SELECT 1 FROM auctions WHERE round_id = p_round_id AND status = 'open') THEN
    RETURN public.get_auction_state(p_round_id);
  END IF;

  PERFORM public.apply_room_presence_stale(v_room.id);
  PERFORM public.sync_auction_connection_pause(v_room.id);
  SELECT * INTO v_room FROM rooms WHERE id = v_round.room_id;

  v_connected := public.auction_hard_connected_count(v_room.id);
  IF v_connected < 2 THEN
    v_pause := jsonb_build_object(
      'active', true,
      'reason', CASE WHEN v_connected = 0 THEN 'EVERYONE_DISCONNECTED' ELSE 'INSUFFICIENT_PLAYERS' END,
      'connected_count', v_connected,
      'blocked_open_next', true,
      'paused_at', now()
    );
    UPDATE rooms SET
      settings = coalesce(settings, '{}'::jsonb) || jsonb_build_object('auction_pause', v_pause),
      updated_at = now()
    WHERE id = v_room.id;
    RETURN public.get_auction_state(p_round_id);
  END IF;

  SELECT count(*)::integer INTO v_incomplete FROM public.auction_incomplete_players(p_round_id);
  IF v_incomplete = 0 THEN RETURN public.auction_finish_round(p_round_id); END IF;

  IF v_incomplete = 1 AND v_connected >= 2 THEN
    SELECT room_player_id INTO v_only FROM public.auction_incomplete_players(p_round_id) LIMIT 1;
    PERFORM public.auction_fill_remaining_free(p_round_id, v_only);
    UPDATE rounds SET last_auction_outcome = jsonb_build_object(
      'kind', 'forced', 'item_name', 'Squad auto-completed', 'price', 0,
      'room_player_id', v_only, 'at', now()) WHERE id = p_round_id;
    RETURN public.auction_finish_round(p_round_id);
  END IF;

  IF v_incomplete = 1 AND v_connected < 2 THEN
    RETURN public.get_auction_state(p_round_id);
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
  UPDATE rooms SET
    status = 'auctioning',
    settings = coalesce(settings, '{}'::jsonb) - 'auction_pause',
    updated_at = now()
  WHERE id = v_room.id;

  RETURN public.get_auction_state(p_round_id);
END;
$$;

REVOKE ALL ON FUNCTION public.place_auction_bid(uuid, integer, uuid) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.pass_auction(uuid, uuid) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.finalize_auction(uuid) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.get_auction_state(uuid) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.open_next_auction(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.place_auction_bid(uuid, integer, uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.pass_auction(uuid, uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.finalize_auction(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_auction_state(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.open_next_auction(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.apply_room_presence_stale(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.heartbeat(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.mark_disconnected(uuid) TO authenticated;

COMMIT;
