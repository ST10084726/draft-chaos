/*
 # Draft Chaos — Group shared skips V3.11 (replaces per-player shields in gameplay)

 Apply AFTER SETUP_AUCTION_RESTORE_V3_10.sql. Idempotent. Preserves historical rows.
*/

BEGIN;

ALTER TABLE public.rounds
  ADD COLUMN IF NOT EXISTS group_skips_remaining integer NOT NULL DEFAULT 2
  CHECK (group_skips_remaining BETWEEN 0 AND 2);

COMMENT ON COLUMN public.rounds.group_skips_remaining IS
  'V3.11: shared item skips for the whole table (2 per draft round). Decremented only on unanimous pass with no bid.';

-- ---------------------------------------------------------------------------
-- $1 starting bids (legacy rows may keep starting_price = 0)
-- ---------------------------------------------------------------------------

-- Legacy rows may include $0 bids from V2.8 zero-start auctions; RPC enforces >= 1 on new bids.
ALTER TABLE public.auction_bids DROP CONSTRAINT IF EXISTS auction_bids_amount_check;
ALTER TABLE public.auction_bids
  ADD CONSTRAINT auction_bids_amount_check CHECK (amount >= 0);
COMMENT ON CONSTRAINT auction_bids_amount_check ON public.auction_bids IS
  'V3.10: historical $0 bid rows remain valid; place_auction_bid rejects amount < 1.';

CREATE OR REPLACE FUNCTION public.auctions_normalize_one_dollar_start()
RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  IF NEW.starting_price IS NULL OR NEW.starting_price < 1 THEN
    NEW.starting_price := 1;
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS auctions_enforce_zero_start_ins ON public.auctions;
DROP TRIGGER IF EXISTS auctions_enforce_one_dollar_start_ins ON public.auctions;
CREATE TRIGGER auctions_enforce_one_dollar_start_ins
  BEFORE INSERT ON public.auctions
  FOR EACH ROW EXECUTE FUNCTION public.auctions_normalize_one_dollar_start();

CREATE OR REPLACE FUNCTION public.auction_min_next_bid(p_auction auctions)
RETURNS integer LANGUAGE sql STABLE AS $$
  SELECT CASE
    WHEN p_auction.status <> 'open' THEN NULL::integer
    WHEN p_auction.current_bid IS NULL THEN GREATEST(coalesce(p_auction.starting_price, 1), 1)
    ELSE p_auction.current_bid + 1
  END;
$$;

-- ---------------------------------------------------------------------------
-- Live status (no "no_passes" — shields shown separately)
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.auction_player_live_status(
  p_auction auctions,
  p_room_player_id uuid,
  p_round_id uuid,
  p_budget integer,
  p_picks integer,
  p_connected boolean,
  p_passed boolean,
  p_has_bid_this_auction boolean DEFAULT false
)
RETURNS text LANGUAGE plpgsql STABLE AS $$
DECLARE v_min integer;
BEGIN
  IF coalesce(p_picks, 0) >= 5 THEN RETURN 'squad_full'; END IF;
  IF NOT coalesce(p_connected, false) THEN RETURN 'disconnected'; END IF;
  IF p_auction.highest_bidder_id = p_room_player_id AND p_auction.current_bid IS NOT NULL THEN
    RETURN 'leading';
  END IF;
  IF p_passed THEN RETURN 'passed'; END IF;
  IF coalesce(p_has_bid_this_auction, false)
     AND p_auction.highest_bidder_id IS DISTINCT FROM p_room_player_id THEN
    RETURN 'outbid';
  END IF;
  v_min := public.auction_min_next_bid(p_auction);
  IF v_min IS NOT NULL AND coalesce(p_budget, 0) < v_min THEN
    RETURN 'cannot_afford';
  END IF;
  RETURN 'ready';
END;
$$;

-- ---------------------------------------------------------------------------
-- Early close when no remaining competitors (passed or cannot afford)
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.auction_competitors_remaining(p_auction auctions)
RETURNS integer LANGUAGE sql STABLE AS $$
  SELECT count(*)::integer
  FROM public.auction_incomplete_players(p_auction.round_id) p
  JOIN player_round_states prs
    ON prs.round_id = p_auction.round_id AND prs.room_player_id = p.room_player_id
  WHERE NOT EXISTS (
      SELECT 1 FROM auction_passes ap
      WHERE ap.auction_id = p_auction.id AND ap.room_player_id = p.room_player_id
    )
    AND (
      p_auction.highest_bidder_id IS NULL
      OR p.room_player_id IS DISTINCT FROM p_auction.highest_bidder_id
    )
    AND coalesce(prs.budget_remaining, 0) >= coalesce(public.auction_min_next_bid(p_auction), 1);
$$;

CREATE OR REPLACE FUNCTION public.auction_unanimous_pass(p_auction auctions)
RETURNS boolean LANGUAGE sql STABLE AS $$
  SELECT NOT EXISTS (
    SELECT 1
    FROM public.auction_incomplete_players(p_auction.round_id) p
    WHERE NOT EXISTS (
      SELECT 1 FROM auction_passes ap
      WHERE ap.auction_id = p_auction.id AND ap.room_player_id = p.room_player_id
    )
  );
$$;

CREATE OR REPLACE FUNCTION public.auction_try_close_early(p_auction_id uuid)
RETURNS boolean LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_auction auctions%ROWTYPE;
  v_left integer;
BEGIN
  SELECT * INTO v_auction FROM auctions WHERE id = p_auction_id FOR UPDATE;
  IF NOT FOUND OR v_auction.status <> 'open' THEN RETURN false; END IF;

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
-- open_next_auction — $1 starting_price, no current_bid
-- ---------------------------------------------------------------------------

-- resolve_no_bid_auction — shared group skips (not per-player shields)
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
  v_skips integer;
  v_target uuid;
BEGIN
  SELECT * INTO v_auction FROM auctions WHERE id = p_auction_id FOR UPDATE;
  IF NOT FOUND OR v_auction.status <> 'open' THEN RETURN; END IF;

  SELECT * INTO v_round FROM rounds WHERE id = v_auction.round_id FOR UPDATE;
  SELECT * INTO v_item FROM category_items WHERE id = v_auction.category_item_id;

  SELECT count(*)::integer INTO v_incomplete
  FROM public.auction_incomplete_players(v_auction.round_id);

  IF v_incomplete = 0 THEN
    UPDATE auctions SET status = 'skipped', allocation_kind = NULL, finalized_at = now()
    WHERE id = p_auction_id;
    UPDATE rounds SET
      last_auction_outcome = jsonb_build_object(
        'kind', 'skipped', 'item_name', v_item.name, 'price', NULL, 'room_player_id', NULL, 'at', now()
      ),
      opener_index = opener_index + 1
    WHERE id = v_round.id;
    RETURN;
  END IF;

  v_skips := coalesce(v_round.group_skips_remaining, 2);

  IF v_skips > 0 THEN
    UPDATE rounds SET
      group_skips_remaining = GREATEST(0, v_skips - 1),
      last_auction_outcome = jsonb_build_object(
        'kind', 'skipped', 'item_name', v_item.name, 'price', NULL, 'room_player_id', NULL, 'at', now()
      ),
      opener_index = opener_index + 1
    WHERE id = v_round.id;

    UPDATE auctions SET status = 'skipped', allocation_kind = NULL, finalized_at = now()
    WHERE id = p_auction_id;
    RETURN;
  END IF;

  SELECT p.room_player_id INTO v_target
  FROM (
    SELECT
      up.room_player_id,
      (row_number() OVER (ORDER BY up.joined_at ASC))::integer - 1 AS uord
    FROM public.auction_incomplete_players(v_auction.round_id) up
  ) p
  WHERE p.uord = (v_round.opener_index % GREATEST(v_incomplete, 1))
  LIMIT 1;

  IF v_target IS NULL THEN
    SELECT room_player_id INTO v_target
    FROM public.auction_incomplete_players(v_auction.round_id)
    ORDER BY joined_at ASC
    LIMIT 1;
  END IF;

  PERFORM public.assign_auction_item(p_auction_id, v_target, 0, 'free_pass');
  UPDATE rounds SET opener_index = opener_index + 1 WHERE id = v_round.id;
END;
$$;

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


CREATE OR REPLACE FUNCTION public.start_auction_round(p_round_id uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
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
    group_skips_remaining = 2,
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

CREATE OR REPLACE FUNCTION public.open_next_auction(p_round_id uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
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

  IF EXISTS (SELECT 1 FROM auctions WHERE round_id = p_round_id AND status = 'open') THEN
    RAISE EXCEPTION 'AUCTION_ALREADY_OPEN';
  END IF;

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
-- place_auction_bid
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.place_auction_bid(p_auction_id uuid, p_amount integer)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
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

-- ---------------------------------------------------------------------------
-- pass_auction — record pass only; no shields, no group-skip consumption
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.pass_auction(p_auction_id uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_auction auctions%ROWTYPE;
  v_me room_players%ROWTYPE;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;
  SELECT * INTO v_auction FROM auctions WHERE id = p_auction_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'AUCTION_NOT_FOUND'; END IF;
  IF v_auction.status <> 'open' THEN RAISE EXCEPTION 'AUCTION_CLOSED'; END IF;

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
    'arena_version', 'v3.11'
  );
END;
$$;


CREATE OR REPLACE FUNCTION public.gameplay_rules_version()
RETURNS text LANGUAGE sql STABLE AS $$ SELECT 'v3.11'::text; $$;
CREATE OR REPLACE FUNCTION public.pass_rules_version()
RETURNS text LANGUAGE sql STABLE AS $$ SELECT 'v3.11'::text; $$;
CREATE OR REPLACE FUNCTION public.arena_rules_version()
RETURNS text LANGUAGE sql STABLE AS $$ SELECT 'v3.11'::text; $$;

COMMIT;