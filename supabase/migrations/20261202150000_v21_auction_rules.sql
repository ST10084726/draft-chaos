/*
# Draft Chaos V2.1 — auction rules, timer, give/force, $0 allocations

Additive. Requires live auction + simplify start migrations.
Free-tier: expired lots still closed via idempotent finalize_auction (any client).
*/

-- Allow $0 gifted/forced picks; raise bid ceiling for bid-to-zero
ALTER TABLE draft_picks DROP CONSTRAINT IF EXISTS draft_picks_price_paid_check;
ALTER TABLE draft_picks ADD CONSTRAINT draft_picks_price_paid_check
  CHECK (price_paid >= 0 AND price_paid <= 20);

ALTER TABLE draft_picks
  ADD COLUMN IF NOT EXISTS allocation_kind text NOT NULL DEFAULT 'purchased'
    CHECK (allocation_kind IN ('purchased', 'forced', 'gifted'));

-- Round auction deck (hidden shuffle) + opener rotation
ALTER TABLE rounds
  ADD COLUMN IF NOT EXISTS auction_deck uuid[] NOT NULL DEFAULT '{}',
  ADD COLUMN IF NOT EXISTS auction_deck_cursor integer NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS opener_index integer NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS last_auction_outcome jsonb NOT NULL DEFAULT '{}'::jsonb;

ALTER TABLE player_round_states
  ADD COLUMN IF NOT EXISTS gives_remaining integer NOT NULL DEFAULT 2
    CHECK (gives_remaining >= 0 AND gives_remaining <= 10);

ALTER TABLE auctions
  ADD COLUMN IF NOT EXISTS opener_room_player_id uuid REFERENCES room_players(id),
  ADD COLUMN IF NOT EXISTS allocation_kind text
    CHECK (allocation_kind IS NULL OR allocation_kind IN ('purchased', 'forced', 'gifted'));

-- Image verification metadata (additive)
ALTER TABLE category_items
  ADD COLUMN IF NOT EXISTS image_source_url text,
  ADD COLUMN IF NOT EXISTS image_author text,
  ADD COLUMN IF NOT EXISTS image_licence text,
  ADD COLUMN IF NOT EXISTS image_verified boolean NOT NULL DEFAULT false;

-- ---------------------------------------------------------------------------
-- Helpers
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.auction_room_setting_bool(
  p_room rooms,
  p_key text,
  p_default boolean DEFAULT false
)
RETURNS boolean
LANGUAGE sql
STABLE
AS $$
  SELECT CASE
    WHEN p_room.settings ? p_key THEN coalesce((p_room.settings ->> p_key)::boolean, p_default)
    ELSE p_default
  END;
$$;

CREATE OR REPLACE FUNCTION public.auction_duration_seconds(p_room rooms)
RETURNS integer
LANGUAGE sql
STABLE
AS $$
  SELECT GREATEST(10, LEAST(30, coalesce((p_room.settings ->> 'auction_seconds')::integer, 15)));
$$;

CREATE OR REPLACE FUNCTION public.auction_gives_default(p_room rooms)
RETURNS integer
LANGUAGE sql
STABLE
AS $$
  SELECT GREATEST(0, LEAST(5, coalesce((p_room.settings ->> 'gives_each')::integer, 2)));
$$;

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
  ORDER BY rp.joined_at ASC;
$$;

CREATE OR REPLACE FUNCTION public.auction_can_afford_bid(
  p_round_id uuid,
  p_room_player_id uuid,
  p_bid integer,
  p_category_id uuid,
  p_exclude_item_id uuid DEFAULT NULL
)
RETURNS boolean
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_budget integer;
  v_picks integer;
  v_room rooms%ROWTYPE;
  v_round rounds%ROWTYPE;
  v_slots_after integer;
  v_owned uuid[];
  v_reserve boolean;
BEGIN
  SELECT * INTO v_round FROM rounds WHERE id = p_round_id;
  SELECT * INTO v_room FROM rooms WHERE id = v_round.room_id;
  SELECT budget_remaining, picks_count INTO v_budget, v_picks
  FROM player_round_states
  WHERE round_id = p_round_id AND room_player_id = p_room_player_id;
  IF NOT FOUND THEN RETURN false; END IF;
  IF p_bid > v_budget THEN RETURN false; END IF;
  IF v_picks >= 5 THEN RETURN false; END IF;

  -- Default: bid-to-zero (no reserve). Optional keep_reserve in rooms.settings.
  v_reserve := public.auction_room_setting_bool(v_room, 'keep_reserve', false);
  IF NOT v_reserve THEN
    RETURN true;
  END IF;

  v_slots_after := 5 - (v_picks + 1);
  IF v_slots_after <= 0 THEN RETURN true; END IF;
  v_owned := public.auction_owned_item_ids(p_round_id);

  RETURN (
    SELECT coalesce(sum(price), 0) <= (v_budget - p_bid)
    FROM (
      SELECT ci.price
      FROM category_items ci
      WHERE ci.category_id = p_category_id
        AND ci.is_active = true
        AND NOT (ci.id = ANY (v_owned))
        AND (p_exclude_item_id IS NULL OR ci.id <> p_exclude_item_id)
      ORDER BY ci.price ASC, ci.name ASC
      LIMIT v_slots_after
    ) cheap
  ) AND (
    SELECT count(*)::integer >= v_slots_after
    FROM (
      SELECT 1
      FROM category_items ci
      WHERE ci.category_id = p_category_id
        AND ci.is_active = true
        AND NOT (ci.id = ANY (v_owned))
        AND (p_exclude_item_id IS NULL OR ci.id <> p_exclude_item_id)
      LIMIT v_slots_after
    ) x
  );
END;
$$;

CREATE OR REPLACE FUNCTION public.assign_auction_item(
  p_auction_id uuid,
  p_room_player_id uuid,
  p_price integer,
  p_kind text
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_auction auctions%ROWTYPE;
  v_item category_items%ROWTYPE;
  v_state player_round_states%ROWTYPE;
  v_slot integer;
BEGIN
  SELECT * INTO v_auction FROM auctions WHERE id = p_auction_id FOR UPDATE;
  IF v_auction.status <> 'open' THEN RETURN; END IF;

  SELECT * INTO v_state FROM player_round_states
  WHERE round_id = v_auction.round_id AND room_player_id = p_room_player_id
  FOR UPDATE;
  IF NOT FOUND OR v_state.picks_count >= 5 THEN
    RAISE EXCEPTION 'DRAFT_FULL';
  END IF;
  IF p_price > v_state.budget_remaining THEN
    RAISE EXCEPTION 'INSUFFICIENT_FUNDS';
  END IF;

  SELECT * INTO v_item FROM category_items WHERE id = v_auction.category_item_id;
  v_slot := v_state.picks_count;

  INSERT INTO draft_picks (
    round_id, room_player_id, category_item_id, slot_index,
    price_paid, item_name, item_family, is_auto_filled, allocation_kind
  ) VALUES (
    v_auction.round_id, p_room_player_id, v_item.id, v_slot,
    p_price, v_item.name, v_item.family,
    p_kind IN ('forced', 'gifted'),
    p_kind
  )
  ON CONFLICT (round_id, room_player_id, slot_index) DO NOTHING;

  UPDATE player_round_states SET
    budget_remaining = budget_remaining - p_price,
    picks_count = picks_count + 1,
    draft_status = CASE WHEN picks_count + 1 >= 5 THEN 'completed' ELSE 'drafting' END,
    draft_title = CASE
      WHEN picks_count + 1 >= 5 THEN public.draft_pick_title(budget_remaining - p_price, p_kind <> 'purchased')
      ELSE draft_title
    END,
    completed_at = CASE WHEN picks_count + 1 >= 5 THEN now() ELSE completed_at END,
    updated_at = now()
  WHERE id = v_state.id;

  UPDATE auctions SET
    status = 'awarded',
    highest_bidder_id = p_room_player_id,
    current_bid = p_price,
    winning_price = p_price,
    allocation_kind = p_kind,
    finalized_at = now()
  WHERE id = p_auction_id;

  UPDATE rounds SET
    last_auction_outcome = jsonb_build_object(
      'kind', p_kind,
      'item_name', v_item.name,
      'price', p_price,
      'room_player_id', p_room_player_id,
      'at', now()
    )
  WHERE id = v_auction.round_id;
END;
$$;

CREATE OR REPLACE FUNCTION public.force_allocate_auction(p_auction_id uuid)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_auction auctions%ROWTYPE;
  v_round rounds%ROWTYPE;
  v_target uuid;
  v_count integer;
BEGIN
  SELECT * INTO v_auction FROM auctions WHERE id = p_auction_id FOR UPDATE;
  IF v_auction.status <> 'open' THEN RETURN; END IF;
  SELECT * INTO v_round FROM rounds WHERE id = v_auction.round_id FOR UPDATE;

  SELECT count(*)::integer INTO v_count FROM public.auction_incomplete_players(v_auction.round_id);
  IF v_count = 0 THEN
    UPDATE auctions SET status = 'skipped', finalized_at = now() WHERE id = p_auction_id;
    RETURN;
  END IF;

  SELECT room_player_id INTO v_target
  FROM public.auction_incomplete_players(v_auction.round_id) p
  WHERE p.ord = (v_round.opener_index % v_count)
  LIMIT 1;

  IF v_target IS NULL THEN
    SELECT room_player_id INTO v_target
    FROM public.auction_incomplete_players(v_auction.round_id)
    LIMIT 1;
  END IF;

  PERFORM public.assign_auction_item(p_auction_id, v_target, 0, 'forced');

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

  -- No bids → forced $0 allocation (never discard)
  PERFORM public.force_allocate_auction(p_auction_id);
END;
$$;

CREATE OR REPLACE FUNCTION public.build_auction_deck(p_round_id uuid)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_round rounds%ROWTYPE;
  v_deck uuid[];
BEGIN
  SELECT * INTO v_round FROM rounds WHERE id = p_round_id FOR UPDATE;
  SELECT coalesce(array_agg(ci.id ORDER BY random()), ARRAY[]::uuid[])
  INTO v_deck
  FROM category_items ci
  WHERE ci.category_id = v_round.selected_category_id
    AND ci.is_active = true;

  UPDATE rounds SET
    auction_deck = v_deck,
    auction_deck_cursor = 0
  WHERE id = p_round_id;
END;
$$;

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
  v_start integer;
  v_auction auctions%ROWTYPE;
  v_incomplete integer;
  v_secs integer;
  v_opener uuid;
  v_count integer;
  v_cursor integer;
BEGIN
  SELECT * INTO v_round FROM rounds WHERE id = p_round_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROUND_NOT_FOUND'; END IF;
  SELECT * INTO v_room FROM rooms WHERE id = v_round.room_id FOR UPDATE;

  IF EXISTS (SELECT 1 FROM auctions WHERE round_id = p_round_id AND status = 'open') THEN
    RAISE EXCEPTION 'AUCTION_ALREADY_OPEN';
  END IF;

  SELECT count(*)::integer INTO v_incomplete
  FROM public.auction_incomplete_players(p_round_id);
  IF v_incomplete = 0 THEN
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
    v_item_id := v_round.auction_deck[v_cursor + 1]; -- 1-based
    v_cursor := v_cursor + 1;
    IF v_item_id IS NOT NULL AND NOT (v_item_id = ANY (v_owned)) THEN
      EXIT;
    END IF;
    v_item_id := NULL;
  END LOOP;

  UPDATE rounds SET auction_deck_cursor = v_cursor WHERE id = p_round_id;

  IF v_item_id IS NULL THEN
    RETURN public.auction_autofill_incomplete(p_round_id);
  END IF;

  SELECT * INTO v_item FROM category_items WHERE id = v_item_id;
  SELECT count(*)::integer INTO v_count FROM public.auction_incomplete_players(p_round_id);
  SELECT room_player_id INTO v_opener
  FROM public.auction_incomplete_players(p_round_id) p
  WHERE p.ord = (v_round.opener_index % GREATEST(v_count, 1))
  LIMIT 1;

  SELECT coalesce(max(sequence_index), 0) + 1 INTO v_seq FROM auctions WHERE round_id = p_round_id;
  v_start := 1 + floor(random() * 5)::integer;
  v_secs := public.auction_duration_seconds(v_room);

  INSERT INTO auctions (
    round_id, room_id, category_item_id, sequence_index,
    starting_price, current_bid, status, opens_at, ends_at,
    opener_room_player_id
  ) VALUES (
    p_round_id, v_room.id, v_item.id, v_seq,
    v_start, NULL, 'open', now(), now() + make_interval(secs => v_secs),
    v_opener
  )
  RETURNING * INTO v_auction;

  UPDATE rounds SET
    status = 'auctioning',
    phase_started_at = now(),
    phase_ends_at = v_auction.ends_at
  WHERE id = p_round_id;

  UPDATE rooms SET status = 'auctioning', updated_at = now() WHERE id = v_room.id;

  RETURN public.get_auction_state(p_round_id);
END;
$$;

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
      current_card_index, picks_count, draft_status, gives_remaining
    ) VALUES (
      p_round_id, v_player.id, 20, '[]'::jsonb, ARRAY[]::uuid[],
      0, 0, 'drafting', v_gives
    )
    ON CONFLICT (round_id, room_player_id) DO UPDATE SET
      budget_remaining = 20,
      picks_count = 0,
      draft_status = 'drafting',
      deck = '[]'::jsonb,
      gives_remaining = v_gives,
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
      'auction_seconds', coalesce((settings ->> 'auction_seconds')::integer, 15),
      'gives_each', v_gives
    ),
    updated_at = now()
  WHERE id = v_room.id;

  RETURN public.open_next_auction(p_round_id);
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
    -- Everyone passed with no bid → forced allocate (do not discard)
    IF v_passed >= v_eligible THEN
      PERFORM public.force_allocate_auction(p_auction_id);
      RETURN public.open_next_auction(v_auction.round_id);
    END IF;
  END IF;

  RETURN public.get_auction_state(v_auction.round_id);
END;
$$;

CREATE OR REPLACE FUNCTION public.give_auction(
  p_auction_id uuid,
  p_target_room_player_id uuid DEFAULT NULL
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
  v_state player_round_states%ROWTYPE;
  v_target uuid;
  v_incomplete integer;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;
  SELECT * INTO v_auction FROM auctions WHERE id = p_auction_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'AUCTION_NOT_FOUND'; END IF;
  IF v_auction.status <> 'open' THEN RAISE EXCEPTION 'AUCTION_CLOSED'; END IF;
  IF v_auction.current_bid IS NOT NULL THEN RAISE EXCEPTION 'GIVE_AFTER_BID'; END IF;
  IF now() >= v_auction.ends_at THEN RAISE EXCEPTION 'TIMER_EXPIRED'; END IF;

  SELECT * INTO v_me FROM room_players
  WHERE room_id = v_auction.room_id AND user_id = v_uid AND is_removed = false
  LIMIT 1;
  IF NOT FOUND THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;

  -- Only opener (or any incomplete if opener finished) may give before bids
  IF v_auction.opener_room_player_id IS DISTINCT FROM v_me.id THEN
    RAISE EXCEPTION 'NOT_OPENER';
  END IF;

  SELECT * INTO v_state FROM player_round_states
  WHERE round_id = v_auction.round_id AND room_player_id = v_me.id FOR UPDATE;
  IF v_state.gives_remaining <= 0 THEN RAISE EXCEPTION 'NO_GIVES_LEFT'; END IF;

  SELECT count(*)::integer INTO v_incomplete
  FROM public.auction_incomplete_players(v_auction.round_id)
  WHERE room_player_id <> v_me.id;

  IF v_incomplete = 0 THEN RAISE EXCEPTION 'NO_GIVE_TARGET'; END IF;

  IF p_target_room_player_id IS NOT NULL THEN
    v_target := p_target_room_player_id;
    IF v_target = v_me.id THEN RAISE EXCEPTION 'NO_SELF_GIVE'; END IF;
    IF NOT EXISTS (
      SELECT 1 FROM public.auction_incomplete_players(v_auction.round_id)
      WHERE room_player_id = v_target
    ) THEN
      RAISE EXCEPTION 'INVALID_GIVE_TARGET';
    END IF;
  ELSE
    -- 2-player / default: first other incomplete by join order
    SELECT room_player_id INTO v_target
    FROM public.auction_incomplete_players(v_auction.round_id)
    WHERE room_player_id <> v_me.id
    ORDER BY joined_at
    LIMIT 1;
  END IF;

  UPDATE player_round_states SET
    gives_remaining = gives_remaining - 1,
    updated_at = now()
  WHERE id = v_state.id;

  PERFORM public.assign_auction_item(p_auction_id, v_target, 0, 'gifted');
  UPDATE rounds SET opener_index = opener_index + 1 WHERE id = v_auction.round_id;

  RETURN public.open_next_auction(v_auction.round_id);
END;
$$;

CREATE OR REPLACE FUNCTION public.place_auction_bid(
  p_auction_id uuid,
  p_amount integer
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
  v_expected integer;
  v_budget integer;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;

  SELECT * INTO v_auction FROM auctions WHERE id = p_auction_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'AUCTION_NOT_FOUND'; END IF;
  IF v_auction.status <> 'open' THEN RAISE EXCEPTION 'AUCTION_CLOSED'; END IF;
  IF now() >= v_auction.ends_at THEN RAISE EXCEPTION 'TIMER_EXPIRED'; END IF;

  SELECT * INTO v_round FROM rounds WHERE id = v_auction.round_id;
  SELECT * INTO v_room FROM rooms WHERE id = v_auction.room_id;
  SELECT * INTO v_me FROM room_players
  WHERE room_id = v_auction.room_id AND user_id = v_uid AND is_removed = false
  LIMIT 1;
  IF NOT FOUND THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;

  IF EXISTS (
    SELECT 1 FROM player_round_states
    WHERE round_id = v_auction.round_id AND room_player_id = v_me.id AND picks_count >= 5
  ) THEN
    RAISE EXCEPTION 'DRAFT_FULL';
  END IF;

  IF EXISTS (
    SELECT 1 FROM auction_passes WHERE auction_id = p_auction_id AND room_player_id = v_me.id
  ) THEN
    RAISE EXCEPTION 'ALREADY_PASSED';
  END IF;

  IF v_auction.current_bid IS NULL THEN
    v_expected := v_auction.starting_price;
  ELSE
    v_expected := v_auction.current_bid + 1;
  END IF;
  IF p_amount <> v_expected THEN RAISE EXCEPTION 'INVALID_BID'; END IF;

  SELECT budget_remaining INTO v_budget FROM player_round_states
  WHERE round_id = v_auction.round_id AND room_player_id = v_me.id;
  IF p_amount > v_budget THEN RAISE EXCEPTION 'INSUFFICIENT_FUNDS'; END IF;

  IF NOT public.auction_can_afford_bid(
    v_auction.round_id, v_me.id, p_amount, v_round.selected_category_id, v_auction.category_item_id
  ) THEN
    RAISE EXCEPTION 'FEASIBILITY_BLOCK';
  END IF;

  INSERT INTO auction_bids (auction_id, room_player_id, amount)
  VALUES (p_auction_id, v_me.id, p_amount);

  UPDATE auctions SET
    current_bid = p_amount,
    highest_bidder_id = v_me.id,
    ends_at = CASE
      WHEN ends_at - now() < interval '3 seconds' THEN now() + interval '3 seconds'
      ELSE ends_at
    END,
    extended = CASE
      WHEN ends_at - now() < interval '3 seconds' THEN true
      ELSE extended
    END
  WHERE id = p_auction_id
  RETURNING * INTO v_auction;

  UPDATE rounds SET phase_ends_at = v_auction.ends_at WHERE id = v_auction.round_id;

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
  v_passes uuid[];
  v_next_bid integer;
  v_give_targets jsonb;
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

  SELECT coalesce(jsonb_agg(to_jsonb(dp) ORDER BY dp.slot_index), '[]'::jsonb)
  INTO v_picks FROM draft_picks dp
  WHERE dp.round_id = p_round_id AND dp.room_player_id = v_me.id;

  SELECT coalesce(array_agg(room_player_id), ARRAY[]::uuid[])
  INTO v_passes FROM auction_passes WHERE auction_id = v_auction.id;

  SELECT coalesce(jsonb_agg(jsonb_build_object(
    'room_player_id', rp.id,
    'display_name', rp.display_name,
    'avatar', rp.avatar,
    'budget_remaining', coalesce(prs.budget_remaining, 20),
    'picks_count', coalesce(prs.picks_count, 0),
    'gives_remaining', coalesce(prs.gives_remaining, 2),
    'is_self', rp.id = v_me.id,
    'is_spectator', coalesce(prs.picks_count, 0) >= 5,
    'is_connected', rp.is_connected,
    'is_opener', v_auction.opener_room_player_id = rp.id
  ) ORDER BY rp.joined_at), '[]'::jsonb)
  INTO v_players
  FROM public.auction_active_players(v_room.id) rp
  LEFT JOIN player_round_states prs ON prs.room_player_id = rp.id AND prs.round_id = p_round_id;

  IF v_auction.status = 'open' THEN
    IF v_auction.current_bid IS NULL THEN
      v_next_bid := v_auction.starting_price;
    ELSE
      v_next_bid := v_auction.current_bid + 1;
    END IF;
  END IF;

  SELECT coalesce(jsonb_agg(jsonb_build_object(
    'room_player_id', p.room_player_id,
    'display_name', rp.display_name,
    'avatar', rp.avatar
  )), '[]'::jsonb)
  INTO v_give_targets
  FROM public.auction_incomplete_players(p_round_id) p
  JOIN room_players rp ON rp.id = p.room_player_id
  WHERE p.room_player_id <> v_me.id;

  RETURN jsonb_build_object(
    'room', to_jsonb(v_room),
    'round', to_jsonb(v_round),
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
      'gives_remaining', coalesce(v_state.gives_remaining, 2),
      'draft_status', coalesce(v_state.draft_status, 'drafting'),
      'picks', coalesce(v_picks, '[]'::jsonb),
      'is_spectator', coalesce(v_state.picks_count, 0) >= 5,
      'has_passed', v_me.id = ANY (v_passes),
      'is_leading', v_auction.highest_bidder_id = v_me.id,
      'is_opener', v_auction.opener_room_player_id = v_me.id,
      'can_bid', v_auction.status = 'open'
        AND coalesce(v_state.picks_count, 0) < 5
        AND NOT (v_me.id = ANY (v_passes))
        AND now() < v_auction.ends_at
        AND coalesce(v_state.budget_remaining, 0) >= coalesce(v_next_bid, 999),
      'can_pass', v_auction.status = 'open'
        AND coalesce(v_state.picks_count, 0) < 5
        AND v_auction.highest_bidder_id IS DISTINCT FROM v_me.id
        AND NOT (v_me.id = ANY (v_passes)),
      'can_give', v_auction.status = 'open'
        AND v_auction.current_bid IS NULL
        AND v_auction.opener_room_player_id = v_me.id
        AND coalesce(v_state.gives_remaining, 0) > 0
        AND coalesce(v_state.picks_count, 0) < 5
        AND now() < v_auction.ends_at
        AND jsonb_array_length(coalesce(v_give_targets, '[]'::jsonb)) > 0
    ),
    'give_targets', coalesce(v_give_targets, '[]'::jsonb),
    'last_outcome', coalesce(v_round.last_auction_outcome, '{}'::jsonb),
    'players', v_players,
    'server_time', now(),
    'keep_reserve', public.auction_room_setting_bool(v_room, 'keep_reserve', false)
  );
END;
$$;

CREATE OR REPLACE FUNCTION public.set_auction_preferences(
  p_room_id uuid,
  p_keep_reserve boolean DEFAULT NULL,
  p_auction_seconds integer DEFAULT NULL,
  p_gives_each integer DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_room rooms%ROWTYPE;
  v_settings jsonb;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;
  SELECT * INTO v_room FROM rooms WHERE id = p_room_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROOM_NOT_FOUND'; END IF;
  IF v_room.host_user_id <> v_uid THEN RAISE EXCEPTION 'HOST_ONLY'; END IF;
  IF v_room.status <> 'lobby' THEN RAISE EXCEPTION 'GAME_ALREADY_STARTED'; END IF;

  v_settings := coalesce(v_room.settings, '{}'::jsonb);
  IF p_keep_reserve IS NOT NULL THEN
    v_settings := v_settings || jsonb_build_object('keep_reserve', p_keep_reserve);
  END IF;
  IF p_auction_seconds IS NOT NULL THEN
    IF p_auction_seconds NOT IN (10, 15, 20, 30) THEN RAISE EXCEPTION 'INVALID_DRAFT_TIMER'; END IF;
    v_settings := v_settings || jsonb_build_object('auction_seconds', p_auction_seconds);
  END IF;
  IF p_gives_each IS NOT NULL THEN
    IF p_gives_each < 0 OR p_gives_each > 5 THEN RAISE EXCEPTION 'INVALID_ACTION'; END IF;
    v_settings := v_settings || jsonb_build_object('gives_each', p_gives_each);
  END IF;

  UPDATE rooms SET settings = v_settings, updated_at = now()
  WHERE id = p_room_id
  RETURNING * INTO v_room;

  RETURN jsonb_build_object('room', to_jsonb(v_room));
END;
$$;

GRANT EXECUTE ON FUNCTION public.give_auction(uuid, uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.set_auction_preferences(uuid, boolean, integer, integer) TO authenticated;
REVOKE EXECUTE ON FUNCTION public.assign_auction_item(uuid, uuid, integer, text) FROM authenticated, anon;
REVOKE EXECUTE ON FUNCTION public.force_allocate_auction(uuid) FROM authenticated, anon;
REVOKE EXECUTE ON FUNCTION public.build_auction_deck(uuid) FROM authenticated, anon;
