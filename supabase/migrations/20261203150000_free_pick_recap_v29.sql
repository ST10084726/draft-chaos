/*
 # SETUP_FREE_PICK_AND_RECAP_V2_9.sql
 # Draft Chaos V2.9 — free allocation budget integrity + shareable recap snapshots
 #
 # Apply AFTER Pass System V2.7 (and ideally after catalog image V2.8 updates).
 # Safe to re-run. Additive only. Does NOT rewrite historical draft_picks.
 # Does NOT delete rooms, rounds, bids, picks, votes, or catalog rows.
 #
 # Root cause addressed:
 # - Free / forced / autofill paths must never charge catalog or starting auction price.
 # - assign_auction_item now clamps non-purchased kinds to price_paid = 0.
 # - auto_fill_player_draft always allocates FREE ($0).
 # - Optional acquisition_type metadata for clarity.
*/

-- ---------------------------------------------------------------------------
-- Schema: acquisition_type + expanded allocation kinds
-- ---------------------------------------------------------------------------

ALTER TABLE public.draft_picks
  ADD COLUMN IF NOT EXISTS acquisition_type text;

ALTER TABLE public.auctions
  ADD COLUMN IF NOT EXISTS acquisition_type text;

DO $$
BEGIN
  ALTER TABLE public.draft_picks DROP CONSTRAINT IF EXISTS draft_picks_allocation_kind_check;
EXCEPTION WHEN undefined_object THEN NULL;
END $$;

ALTER TABLE public.draft_picks
  ADD CONSTRAINT draft_picks_allocation_kind_check
  CHECK (allocation_kind IN (
    'purchased', 'forced', 'gifted',
    'free_pass', 'free_timeout', 'free_autofill'
  ));

DO $$
BEGIN
  ALTER TABLE public.auctions DROP CONSTRAINT IF EXISTS auctions_allocation_kind_check;
EXCEPTION WHEN undefined_object THEN NULL;
END $$;

ALTER TABLE public.auctions
  ADD CONSTRAINT auctions_allocation_kind_check
  CHECK (
    allocation_kind IS NULL OR allocation_kind IN (
      'purchased', 'forced', 'gifted',
      'free_pass', 'free_timeout', 'free_autofill'
    )
  );

-- ---------------------------------------------------------------------------
-- assign_auction_item — harden free allocations to $0
-- ---------------------------------------------------------------------------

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
  v_price integer;
  v_kind text;
  v_acq text;
BEGIN
  SELECT * INTO v_auction FROM auctions WHERE id = p_auction_id FOR UPDATE;
  IF v_auction.status <> 'open' THEN RETURN; END IF;

  v_kind := coalesce(nullif(trim(p_kind), ''), 'purchased');
  -- Authoritative: only purchased bids may charge; everything else is FREE ($0).
  IF v_kind = 'purchased' THEN
    v_price := greatest(0, coalesce(p_price, 0));
    v_acq := 'PAID_BID';
  ELSE
    v_price := 0;
    v_acq := CASE v_kind
      WHEN 'free_timeout' THEN 'FREE_TIMEOUT'
      WHEN 'free_autofill' THEN 'FREE_AUTOFILL'
      WHEN 'gifted' THEN 'FREE_PASS'
      WHEN 'free_pass' THEN 'FREE_PASS'
      ELSE 'FREE_PASS'
    END;
    -- Normalise legacy forced/gifted into free_* where helpful
    IF v_kind = 'forced' THEN v_kind := 'free_pass'; END IF;
    IF v_kind = 'gifted' THEN v_kind := 'free_pass'; END IF;
  END IF;

  SELECT * INTO v_state FROM player_round_states
  WHERE round_id = v_auction.round_id AND room_player_id = p_room_player_id
  FOR UPDATE;
  IF NOT FOUND OR v_state.picks_count >= 5 THEN
    RAISE EXCEPTION 'DRAFT_FULL';
  END IF;
  IF v_price > v_state.budget_remaining THEN
    RAISE EXCEPTION 'INSUFFICIENT_FUNDS';
  END IF;

  SELECT * INTO v_item FROM category_items WHERE id = v_auction.category_item_id;
  v_slot := v_state.picks_count;

  INSERT INTO draft_picks (
    round_id, room_player_id, category_item_id, slot_index,
    price_paid, item_name, item_family, is_auto_filled, allocation_kind, acquisition_type
  ) VALUES (
    v_auction.round_id, p_room_player_id, v_item.id, v_slot,
    v_price, v_item.name, v_item.family,
    v_kind <> 'purchased',
    v_kind,
    v_acq
  )
  ON CONFLICT (round_id, room_player_id, slot_index) DO NOTHING;

  UPDATE player_round_states SET
    budget_remaining = budget_remaining - v_price,
    picks_count = picks_count + 1,
    draft_status = CASE WHEN picks_count + 1 >= 5 THEN 'completed' ELSE 'drafting' END,
    draft_title = CASE
      WHEN picks_count + 1 >= 5 THEN public.draft_pick_title(budget_remaining - v_price, v_kind <> 'purchased')
      ELSE draft_title
    END,
    completed_at = CASE WHEN picks_count + 1 >= 5 THEN now() ELSE completed_at END,
    updated_at = now()
  WHERE id = v_state.id;

  UPDATE auctions SET
    status = 'awarded',
    highest_bidder_id = p_room_player_id,
    current_bid = CASE WHEN v_kind = 'purchased' THEN v_price ELSE current_bid END,
    winning_price = v_price,
    allocation_kind = v_kind,
    acquisition_type = v_acq,
    finalized_at = now()
  WHERE id = p_auction_id;

  UPDATE rounds SET
    last_auction_outcome = jsonb_build_object(
      'kind', CASE WHEN v_kind = 'purchased' THEN 'purchased' ELSE 'forced' END,
      'allocation_kind', v_kind,
      'acquisition_type', v_acq,
      'item_name', v_item.name,
      'price', v_price,
      'room_player_id', p_room_player_id,
      'at', now()
    )
  WHERE id = v_auction.round_id;
END;
$$;

-- ---------------------------------------------------------------------------
-- resolve_no_bid_auction — force allocate with free_pass / $0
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
    SELECT room_player_id INTO v_target
    FROM public.auction_incomplete_players(v_auction.round_id)
    LIMIT 1;
  END IF;

  -- Never charge starting_price / current_bid / catalog price
  PERFORM public.assign_auction_item(p_auction_id, v_target, 0, 'free_pass');
  UPDATE rounds SET opener_index = opener_index + 1 WHERE id = v_round.id;
END;
$$;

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
-- auto_fill_player_draft — ALWAYS free ($0); never charge catalog price
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.auto_fill_player_draft(
  p_state player_round_states,
  p_as_timeout boolean DEFAULT true
)
RETURNS player_round_states
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_state player_round_states := p_state;
  v_card jsonb;
  v_owned_names text[];
  v_owned_families text[];
  v_idx integer;
  v_len integer;
  v_candidate_idx integer;
  v_name text;
  v_family text;
  v_item_id uuid;
  v_inserted integer;
  v_alloc text;
  v_acq text;
BEGIN
  IF v_state.draft_status <> 'drafting' THEN
    RETURN v_state;
  END IF;

  v_len := jsonb_array_length(COALESCE(v_state.deck, '[]'::jsonb));
  v_alloc := CASE WHEN p_as_timeout THEN 'free_timeout' ELSE 'free_autofill' END;
  v_acq := CASE WHEN p_as_timeout THEN 'FREE_TIMEOUT' ELSE 'FREE_AUTOFILL' END;

  WHILE v_state.picks_count < 5 LOOP
    v_owned_names := public.draft_owned_names(v_state.round_id, v_state.room_player_id);
    v_owned_families := public.draft_owned_families(v_state.round_id, v_state.room_player_id);
    v_candidate_idx := NULL;

    FOR v_idx IN v_state.current_card_index .. (v_len - 1) LOOP
      v_card := v_state.deck -> v_idx;
      v_name := v_card ->> 'name';
      v_family := NULLIF(v_card ->> 'family', '');
      IF v_name = ANY (v_owned_names) THEN CONTINUE; END IF;
      IF v_family IS NOT NULL AND v_family = ANY (v_owned_families) THEN CONTINUE; END IF;

      IF v_candidate_idx IS NULL
         OR (v_card ->> 'name') < (v_state.deck -> v_candidate_idx ->> 'name') THEN
        v_candidate_idx := v_idx;
      END IF;
    END LOOP;

    IF v_candidate_idx IS NULL THEN
      EXIT;
    END IF;

    v_card := v_state.deck -> v_candidate_idx;
    v_item_id := (v_card ->> 'item_id')::uuid;
    v_name := v_card ->> 'name';
    v_family := NULLIF(v_card ->> 'family', '');

    INSERT INTO draft_picks (
      round_id, room_player_id, category_item_id, slot_index,
      price_paid, item_name, item_family, is_auto_filled, allocation_kind, acquisition_type
    ) VALUES (
      v_state.round_id, v_state.room_player_id, v_item_id, v_state.picks_count,
      0, v_name, v_family, true, v_alloc, v_acq
    )
    ON CONFLICT DO NOTHING;

    GET DIAGNOSTICS v_inserted = ROW_COUNT;

    IF v_inserted > 0 THEN
      v_state.picks_count := v_state.picks_count + 1;
      -- budget_remaining unchanged
      v_state.current_card_index := v_candidate_idx + 1;
    ELSE
      SELECT count(*)::integer INTO v_state.picks_count
      FROM draft_picks
      WHERE round_id = v_state.round_id AND room_player_id = v_state.room_player_id;
      v_state.current_card_index := greatest(v_state.current_card_index, v_candidate_idx + 1);
    END IF;
  END LOOP;

  IF v_state.picks_count >= 5 THEN
    v_state.draft_status := CASE WHEN p_as_timeout THEN 'timeout_completed' ELSE 'completed' END;
    v_state.completed_at := coalesce(v_state.completed_at, now());
    v_state.draft_title := coalesce(
      v_state.draft_title,
      public.draft_pick_title(v_state.budget_remaining, true)
    );
  END IF;

  RETURN v_state;
END;
$$;

-- Keep Arena free fill helper at $0
CREATE OR REPLACE FUNCTION public.auction_fill_remaining_free(
  p_round_id uuid,
  p_room_player_id uuid
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_round rounds%ROWTYPE;
  v_state player_round_states%ROWTYPE;
  v_item category_items%ROWTYPE;
  v_owned uuid[];
BEGIN
  SELECT * INTO v_round FROM rounds WHERE id = p_round_id FOR UPDATE;
  LOOP
    SELECT * INTO v_state FROM player_round_states
    WHERE round_id = p_round_id AND room_player_id = p_room_player_id
    FOR UPDATE;
    EXIT WHEN NOT FOUND OR v_state.picks_count >= 5;

    v_owned := public.auction_owned_item_ids(p_round_id);
    SELECT * INTO v_item
    FROM category_items ci
    WHERE ci.category_id = v_round.selected_category_id
      AND ci.is_active = true
      AND NOT (ci.id = ANY (v_owned))
    ORDER BY ci.price ASC, ci.name ASC
    LIMIT 1;
    EXIT WHEN NOT FOUND;

    INSERT INTO draft_picks (
      round_id, room_player_id, category_item_id, slot_index,
      price_paid, item_name, item_family, is_auto_filled, allocation_kind, acquisition_type
    ) VALUES (
      p_round_id, p_room_player_id, v_item.id, v_state.picks_count,
      0, v_item.name, v_item.family, true, 'free_autofill', 'FREE_AUTOFILL'
    )
    ON CONFLICT (round_id, room_player_id, slot_index) DO NOTHING;

    UPDATE player_round_states SET
      picks_count = picks_count + 1,
      draft_status = CASE WHEN picks_count + 1 >= 5 THEN 'completed' ELSE draft_status END,
      draft_title = CASE WHEN picks_count + 1 >= 5 THEN public.draft_pick_title(budget_remaining, true) ELSE draft_title END,
      completed_at = CASE WHEN picks_count + 1 >= 5 THEN now() ELSE completed_at END,
      updated_at = now()
    WHERE id = v_state.id;
  END LOOP;
END;
$$;

-- ---------------------------------------------------------------------------
-- Historical discrepancy report (read-only; does not rewrite)
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.audit_free_pick_price_anomalies()
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_forced_nonzero integer;
  v_autofill_paid integer;
  v_sample jsonb;
BEGIN
  SELECT count(*)::integer INTO v_forced_nonzero
  FROM draft_picks
  WHERE allocation_kind IN ('forced', 'gifted', 'free_pass', 'free_timeout', 'free_autofill')
    AND price_paid > 0;

  SELECT count(*)::integer INTO v_autofill_paid
  FROM draft_picks
  WHERE is_auto_filled = true
    AND price_paid > 0;

  SELECT coalesce(jsonb_agg(row_to_json(s)), '[]'::jsonb) INTO v_sample
  FROM (
    SELECT id, item_name, price_paid, allocation_kind, is_auto_filled, created_at
    FROM draft_picks
    WHERE (
      allocation_kind IN ('forced', 'gifted', 'free_pass', 'free_timeout', 'free_autofill')
      OR is_auto_filled = true
    )
      AND price_paid > 0
    ORDER BY created_at DESC
    LIMIT 25
  ) s;

  RETURN jsonb_build_object(
    'forced_or_free_nonzero', v_forced_nonzero,
    'autofill_paid', v_autofill_paid,
    'sample', v_sample,
    'note', 'Read-only audit. Historical rows are not rewritten automatically.'
  );
END;
$$;

-- ---------------------------------------------------------------------------
-- Shareable recap snapshots (opaque token; read-only public view)
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.game_recap_shares (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  share_token text NOT NULL UNIQUE,
  room_id uuid REFERENCES public.rooms(id) ON DELETE SET NULL,
  round_id uuid REFERENCES public.rounds(id) ON DELETE SET NULL,
  created_by uuid,
  payload jsonb NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  expires_at timestamptz
);

CREATE INDEX IF NOT EXISTS game_recap_shares_token_idx ON public.game_recap_shares (share_token);

ALTER TABLE public.game_recap_shares ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS game_recap_shares_select_public ON public.game_recap_shares;
CREATE POLICY game_recap_shares_select_public
  ON public.game_recap_shares
  FOR SELECT
  TO anon, authenticated
  USING (true);

CREATE OR REPLACE FUNCTION public.create_game_recap_share(
  p_round_id uuid,
  p_payload jsonb
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_round rounds%ROWTYPE;
  v_token text;
  v_row public.game_recap_shares%ROWTYPE;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;
  SELECT * INTO v_round FROM rounds WHERE id = p_round_id;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROUND_NOT_FOUND'; END IF;
  IF v_round.status NOT IN ('reveal', 'voting', 'results', 'completed', 'finished')
     AND NOT EXISTS (
       SELECT 1 FROM player_round_states
       WHERE round_id = p_round_id AND draft_status IN ('completed', 'timeout_completed')
     ) THEN
    -- Allow once squads are complete even mid-transition
    NULL;
  END IF;

  v_token := encode(gen_random_bytes(18), 'hex');

  INSERT INTO public.game_recap_shares (share_token, room_id, round_id, created_by, payload, expires_at)
  VALUES (
    v_token,
    v_round.room_id,
    p_round_id,
    v_uid,
    coalesce(p_payload, '{}'::jsonb) || jsonb_build_object(
      'round_id', p_round_id,
      'created_at', now()
    ),
    now() + interval '90 days'
  )
  RETURNING * INTO v_row;

  RETURN jsonb_build_object(
    'share_token', v_row.share_token,
    'path', '/recap/' || v_row.share_token,
    'expires_at', v_row.expires_at
  );
END;
$$;

CREATE OR REPLACE FUNCTION public.get_game_recap_share(p_token text)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_row public.game_recap_shares%ROWTYPE;
BEGIN
  SELECT * INTO v_row
  FROM public.game_recap_shares
  WHERE share_token = p_token
  LIMIT 1;
  IF NOT FOUND THEN RAISE EXCEPTION 'RECAP_NOT_FOUND'; END IF;
  IF v_row.expires_at IS NOT NULL AND v_row.expires_at < now() THEN
    RAISE EXCEPTION 'RECAP_EXPIRED';
  END IF;
  -- Public payload only — never room auth material
  RETURN jsonb_build_object(
    'share_token', v_row.share_token,
    'payload', v_row.payload,
    'created_at', v_row.created_at,
    'expires_at', v_row.expires_at
  );
END;
$$;

-- ---------------------------------------------------------------------------
-- Version probes
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.gameplay_rules_version()
RETURNS text LANGUAGE sql STABLE AS $$ SELECT 'v2.9'::text; $$;

CREATE OR REPLACE FUNCTION public.pass_rules_version()
RETURNS text LANGUAGE sql STABLE AS $$ SELECT 'v2.9'::text; $$;

CREATE OR REPLACE FUNCTION public.arena_rules_version()
RETURNS text LANGUAGE sql STABLE AS $$ SELECT 'v2.9'::text; $$;

CREATE OR REPLACE FUNCTION public.free_pick_rules_version()
RETURNS text LANGUAGE sql STABLE AS $$ SELECT 'v2.9'::text; $$;

GRANT EXECUTE ON FUNCTION public.gameplay_rules_version() TO authenticated, anon;
GRANT EXECUTE ON FUNCTION public.pass_rules_version() TO authenticated, anon;
GRANT EXECUTE ON FUNCTION public.arena_rules_version() TO authenticated, anon;
GRANT EXECUTE ON FUNCTION public.free_pick_rules_version() TO authenticated, anon;
GRANT EXECUTE ON FUNCTION public.audit_free_pick_price_anomalies() TO authenticated;
GRANT EXECUTE ON FUNCTION public.create_game_recap_share(uuid, jsonb) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_game_recap_share(text) TO authenticated, anon;

REVOKE EXECUTE ON FUNCTION public.assign_auction_item(uuid, uuid, integer, text) FROM authenticated, anon;
REVOKE EXECUTE ON FUNCTION public.resolve_no_bid_auction(uuid) FROM authenticated, anon;
REVOKE EXECUTE ON FUNCTION public.force_allocate_auction(uuid) FROM authenticated, anon;
REVOKE EXECUTE ON FUNCTION public.award_auction(uuid) FROM authenticated, anon;
REVOKE EXECUTE ON FUNCTION public.auto_fill_player_draft(player_round_states, boolean) FROM authenticated, anon;
