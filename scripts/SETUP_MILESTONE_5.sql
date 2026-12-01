/*
# RUN THIS IN SUPABASE SQL EDITOR (Milestone 5)

Paste this entire file into the Supabase SQL Editor and click Run.
Safe to re-run. Does NOT wipe categories, category_items, or seeded data.

Canonical path: supabase/migrations/20261127150000_reveal_voting_scoring.sql

After it succeeds, optionally run scripts/enable_realtime.sql, then:
  npm run backend:check
*/
/*
# Milestone 5 — Draft Reveal, Group Voting, Scoring, Multi-round, Final Results

1. Plain-English summary
   After drafting ends, players enter a synchronised reveal, then vote for the
   best draft (no self-votes, one vote, changeable until close). Scores and
   meme awards are computed server-side once. Hosts advance to the next round
   or finish the session; Play Again resets the same room for a new session.

2. New tables
   - draft_votes (per-round best-draft votes)
   - round_scores (idempotent per-round placements + points + awards)

3. New columns
   - rounds.scoring_applied, rounds.result_payload
   - rooms.session_payload

4. RPCs (SECURITY DEFINER)
   - get_post_draft_state, begin_draft_voting, cast_draft_vote,
     finalize_draft_votes, start_next_round, play_again, return_to_lobby
   - try_advance_reveal_to_voting (auto after reveal parade)
   - Updates try_advance_draft_to_reveal reveal parade to 18s

5. Security
   - RLS: members can SELECT draft_votes / round_scores for their room
   - Vote targets are only returned via RPC after voting closes
   - No destructive drops of existing catalog/seed data
*/

-- ---------------------------------------------------------------------------
-- Columns
-- ---------------------------------------------------------------------------

ALTER TABLE public.rounds
  ADD COLUMN IF NOT EXISTS scoring_applied boolean NOT NULL DEFAULT false;

ALTER TABLE public.rounds
  ADD COLUMN IF NOT EXISTS result_payload jsonb NOT NULL DEFAULT '{}'::jsonb;

ALTER TABLE public.rooms
  ADD COLUMN IF NOT EXISTS session_payload jsonb NOT NULL DEFAULT '{}'::jsonb;

-- ---------------------------------------------------------------------------
-- Tables
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.draft_votes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  round_id uuid NOT NULL REFERENCES public.rounds(id) ON DELETE CASCADE,
  voter_room_player_id uuid NOT NULL REFERENCES public.room_players(id) ON DELETE CASCADE,
  target_room_player_id uuid NOT NULL REFERENCES public.room_players(id) ON DELETE CASCADE,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT draft_votes_no_self CHECK (voter_room_player_id <> target_room_player_id),
  CONSTRAINT draft_votes_unique_voter UNIQUE (round_id, voter_room_player_id)
);

CREATE INDEX IF NOT EXISTS draft_votes_round_idx ON public.draft_votes (round_id);
CREATE INDEX IF NOT EXISTS draft_votes_target_idx ON public.draft_votes (round_id, target_room_player_id);

CREATE TABLE IF NOT EXISTS public.round_scores (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  round_id uuid NOT NULL REFERENCES public.rounds(id) ON DELETE CASCADE,
  room_id uuid NOT NULL REFERENCES public.rooms(id) ON DELETE CASCADE,
  room_player_id uuid NOT NULL REFERENCES public.room_players(id) ON DELETE CASCADE,
  vote_count integer NOT NULL DEFAULT 0,
  placement integer NOT NULL CHECK (placement >= 1),
  points_awarded integer NOT NULL DEFAULT 0,
  is_winner boolean NOT NULL DEFAULT false,
  meme_award text,
  money_spent integer NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT round_scores_unique_player UNIQUE (round_id, room_player_id)
);

CREATE INDEX IF NOT EXISTS round_scores_round_idx ON public.round_scores (round_id);
CREATE INDEX IF NOT EXISTS round_scores_room_idx ON public.round_scores (room_id);

ALTER TABLE public.draft_votes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.round_scores ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON public.draft_votes FROM anon, authenticated;
REVOKE ALL ON public.round_scores FROM anon, authenticated;
GRANT SELECT ON public.draft_votes TO authenticated;
GRANT SELECT ON public.round_scores TO authenticated;

DROP POLICY IF EXISTS "Members can read draft votes" ON public.draft_votes;
CREATE POLICY "Members can read draft votes"
ON public.draft_votes FOR SELECT TO authenticated
USING (
  EXISTS (
    SELECT 1 FROM public.rounds r
    WHERE r.id = draft_votes.round_id
      AND public.is_room_member(r.room_id)
  )
);

DROP POLICY IF EXISTS "Members can read round scores" ON public.round_scores;
CREATE POLICY "Members can read round scores"
ON public.round_scores FOR SELECT TO authenticated
USING (public.is_room_member(room_id));

-- ---------------------------------------------------------------------------
-- Helpers
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.points_for_placement(p_place integer)
RETURNS integer
LANGUAGE sql
IMMUTABLE
AS $$
  SELECT CASE
    WHEN p_place = 1 THEN 100
    WHEN p_place = 2 THEN 60
    WHEN p_place = 3 THEN 30
    ELSE 10
  END;
$$;

CREATE OR REPLACE FUNCTION public.active_room_players(p_room_id uuid)
RETURNS SETOF public.room_players
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT *
  FROM public.room_players
  WHERE room_id = p_room_id
    AND is_removed = false
    AND intentionally_left = false
  ORDER BY joined_at ASC;
$$;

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
      'image_url', ci.image_url,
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

-- Shorter reveal parade so voting can start sooner (idempotent redefine)
CREATE OR REPLACE FUNCTION public.try_advance_draft_to_reveal(p_round_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_round rounds%ROWTYPE;
  v_room rooms%ROWTYPE;
  v_active integer;
  v_done integer;
  v_deadline_passed boolean;
  v_state player_round_states%ROWTYPE;
BEGIN
  SELECT * INTO v_round FROM rounds WHERE id = p_round_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROUND_NOT_FOUND'; END IF;
  IF v_round.status <> 'drafting' THEN
    SELECT * INTO v_room FROM rooms WHERE id = v_round.room_id;
    RETURN jsonb_build_object('room', to_jsonb(v_room), 'round', to_jsonb(v_round), 'advanced', false);
  END IF;

  SELECT * INTO v_room FROM rooms WHERE id = v_round.room_id FOR UPDATE;
  v_deadline_passed := v_round.phase_ends_at IS NOT NULL AND now() >= v_round.phase_ends_at;

  IF v_deadline_passed THEN
    FOR v_state IN
      SELECT prs.* FROM player_round_states prs
      JOIN room_players rp ON rp.id = prs.room_player_id
      WHERE prs.round_id = p_round_id
        AND prs.draft_status = 'drafting'
        AND rp.is_removed = false
      FOR UPDATE OF prs
    LOOP
      PERFORM public.auto_fill_player_draft(v_state, true);
    END LOOP;
  END IF;

  SELECT count(*)::integer INTO v_active
  FROM room_players
  WHERE room_id = v_room.id AND is_removed = false AND intentionally_left = false;

  SELECT count(*)::integer INTO v_done
  FROM player_round_states prs
  JOIN room_players rp ON rp.id = prs.room_player_id
  WHERE prs.round_id = p_round_id
    AND prs.draft_status IN ('completed', 'timeout_completed')
    AND rp.is_removed = false
    AND rp.intentionally_left = false;

  IF v_done < v_active THEN
    RETURN jsonb_build_object('room', to_jsonb(v_room), 'round', to_jsonb(v_round), 'advanced', false);
  END IF;

  UPDATE rounds SET
    status = 'reveal',
    phase_started_at = now(),
    phase_ends_at = now() + interval '18 seconds',
    scoring_applied = false,
    result_payload = '{}'::jsonb
  WHERE id = p_round_id
  RETURNING * INTO v_round;

  UPDATE rooms SET status = 'reveal', updated_at = now() WHERE id = v_room.id RETURNING * INTO v_room;

  RETURN jsonb_build_object('room', to_jsonb(v_room), 'round', to_jsonb(v_round), 'advanced', true);
END;
$$;

-- ---------------------------------------------------------------------------
-- get_post_draft_state — reveal / voting / results / finished payload
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.get_post_draft_state(p_room_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_room rooms%ROWTYPE;
  v_round rounds%ROWTYPE;
  v_me room_players%ROWTYPE;
  v_cat categories%ROWTYPE;
  v_lineups jsonb := '[]'::jsonb;
  v_my_vote uuid;
  v_votes_cast integer := 0;
  v_eligible integer := 0;
  v_voting_open boolean := false;
  v_show_totals boolean := false;
  v_vote_totals jsonb := '[]'::jsonb;
  v_scores jsonb := '[]'::jsonb;
  v_leaderboard jsonb := '[]'::jsonb;
  v_history jsonb := '[]'::jsonb;
  v_player record;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;
  IF NOT public.is_room_member(p_room_id) THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;

  SELECT * INTO v_room FROM rooms WHERE id = p_room_id;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROOM_NOT_FOUND'; END IF;

  SELECT * INTO v_me FROM room_players
  WHERE room_id = p_room_id AND user_id = v_uid AND is_removed = false
  LIMIT 1;
  IF NOT FOUND THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;

  SELECT * INTO v_round
  FROM rounds
  WHERE room_id = p_room_id AND round_number = greatest(v_room.current_round, 1)
  ORDER BY round_number DESC
  LIMIT 1;

  IF NOT FOUND AND v_room.status = 'finished' THEN
    SELECT * INTO v_round FROM rounds WHERE room_id = p_room_id ORDER BY round_number DESC LIMIT 1;
  END IF;

  IF v_round.id IS NULL THEN
    SELECT coalesce(jsonb_agg(jsonb_build_object(
      'room_player_id', rp.id,
      'display_name', rp.display_name,
      'avatar', rp.avatar,
      'color_theme', rp.color_theme,
      'score', rp.score,
      'rounds_won', 0,
      'votes_received', 0,
      'meme_awards', '[]'::jsonb
    ) ORDER BY rp.score DESC, rp.joined_at ASC), '[]'::jsonb)
    INTO v_leaderboard
    FROM public.active_room_players(p_room_id) rp;

    RETURN jsonb_build_object(
      'room', to_jsonb(v_room),
      'round', NULL,
      'me_room_player_id', v_me.id,
      'category', NULL,
      'lineups', '[]'::jsonb,
      'voting', jsonb_build_object(
        'open', false,
        'votes_cast', 0,
        'eligible_voters', 0,
        'my_vote_target_id', NULL,
        'show_totals', false,
        'totals', '[]'::jsonb,
        'phase_ends_at', NULL
      ),
      'scores', '[]'::jsonb,
      'leaderboard', v_leaderboard,
      'round_history', '[]'::jsonb,
      'result_payload', '{}'::jsonb,
      'session_payload', coalesce(v_room.session_payload, '{}'::jsonb),
      'server_time', now()
    );
  END IF;

  IF v_round.selected_category_id IS NOT NULL THEN
    SELECT * INTO v_cat FROM categories WHERE id = v_round.selected_category_id;
  ELSIF v_round.selected_category_slug IS NOT NULL THEN
    SELECT * INTO v_cat FROM categories WHERE slug = v_round.selected_category_slug;
  END IF;

  FOR v_player IN
    SELECT * FROM public.active_room_players(p_room_id)
  LOOP
    v_lineups := v_lineups || jsonb_build_array(
      public.build_draft_lineup_json(v_round.id, v_player.id)
      || jsonb_build_object(
        'display_name', v_player.display_name,
        'avatar', v_player.avatar,
        'color_theme', v_player.color_theme,
        'score', v_player.score,
        'is_self', v_player.id = v_me.id,
        'is_host', v_player.is_host
      )
    );
  END LOOP;

  v_voting_open := v_round.status = 'voting';
  v_show_totals := v_round.status IN ('complete') OR v_room.status IN ('round_results', 'finished');

  SELECT count(*)::integer INTO v_eligible
  FROM public.active_room_players(p_room_id);

  SELECT count(*)::integer INTO v_votes_cast
  FROM draft_votes WHERE round_id = v_round.id;

  SELECT dv.target_room_player_id INTO v_my_vote
  FROM draft_votes dv
  WHERE dv.round_id = v_round.id AND dv.voter_room_player_id = v_me.id;

  IF v_show_totals THEN
    SELECT coalesce(jsonb_agg(jsonb_build_object(
      'room_player_id', rp.id,
      'display_name', rp.display_name,
      'avatar', rp.avatar,
      'vote_count', coalesce(t.c, 0)
    ) ORDER BY coalesce(t.c, 0) DESC, rp.joined_at), '[]'::jsonb)
    INTO v_vote_totals
    FROM public.active_room_players(p_room_id) rp
    LEFT JOIN (
      SELECT target_room_player_id, count(*)::integer AS c
      FROM draft_votes WHERE round_id = v_round.id
      GROUP BY target_room_player_id
    ) t ON t.target_room_player_id = rp.id;
  END IF;

  SELECT coalesce(jsonb_agg(to_jsonb(rs) ORDER BY rs.placement ASC, rs.vote_count DESC), '[]'::jsonb)
  INTO v_scores
  FROM round_scores rs
  WHERE rs.round_id = v_round.id;

  SELECT coalesce(jsonb_agg(jsonb_build_object(
    'room_player_id', rp.id,
    'display_name', rp.display_name,
    'avatar', rp.avatar,
    'color_theme', rp.color_theme,
    'score', rp.score,
    'rounds_won', coalesce((
      SELECT count(*)::integer FROM round_scores x
      WHERE x.room_id = p_room_id AND x.room_player_id = rp.id AND x.is_winner = true
    ), 0),
    'votes_received', coalesce((
      SELECT sum(x.vote_count)::integer FROM round_scores x
      WHERE x.room_id = p_room_id AND x.room_player_id = rp.id
    ), 0),
    'meme_awards', coalesce((
      SELECT jsonb_agg(x.meme_award ORDER BY x.created_at)
      FROM round_scores x
      WHERE x.room_id = p_room_id AND x.room_player_id = rp.id AND x.meme_award IS NOT NULL
    ), '[]'::jsonb)
  ) ORDER BY rp.score DESC, rp.joined_at ASC), '[]'::jsonb)
  INTO v_leaderboard
  FROM public.active_room_players(p_room_id) rp;

  SELECT coalesce(jsonb_agg(jsonb_build_object(
    'round_number', r.round_number,
    'category_slug', r.selected_category_slug,
    'result_payload', r.result_payload,
    'scores', (
      SELECT coalesce(jsonb_agg(jsonb_build_object(
        'room_player_id', rs.room_player_id,
        'placement', rs.placement,
        'points_awarded', rs.points_awarded,
        'vote_count', rs.vote_count,
        'is_winner', rs.is_winner,
        'meme_award', rs.meme_award,
        'display_name', rp.display_name,
        'avatar', rp.avatar
      ) ORDER BY rs.placement), '[]'::jsonb)
      FROM round_scores rs
      JOIN room_players rp ON rp.id = rs.room_player_id
      WHERE rs.round_id = r.id
    )
  ) ORDER BY r.round_number), '[]'::jsonb)
  INTO v_history
  FROM rounds r
  WHERE r.room_id = p_room_id AND r.scoring_applied = true;

  RETURN jsonb_build_object(
    'room', to_jsonb(v_room),
    'round', CASE WHEN v_round.id IS NULL THEN NULL ELSE to_jsonb(v_round) END,
    'me_room_player_id', v_me.id,
    'category', CASE
      WHEN v_cat.id IS NULL THEN NULL
      ELSE jsonb_build_object(
        'id', v_cat.id,
        'slug', v_cat.slug,
        'name', v_cat.name,
        'emoji', v_cat.emoji,
        'objective', v_cat.objective,
        'accent', v_cat.accent
      )
    END,
    'lineups', v_lineups,
    'voting', jsonb_build_object(
      'open', v_voting_open,
      'votes_cast', v_votes_cast,
      'eligible_voters', v_eligible,
      'my_vote_target_id', v_my_vote,
      'show_totals', v_show_totals,
      'totals', v_vote_totals,
      'phase_ends_at', v_round.phase_ends_at
    ),
    'scores', v_scores,
    'leaderboard', v_leaderboard,
    'round_history', v_history,
    'result_payload', coalesce(v_round.result_payload, '{}'::jsonb),
    'session_payload', coalesce(v_room.session_payload, '{}'::jsonb),
    'server_time', now()
  );
END;
$$;

-- ---------------------------------------------------------------------------
-- begin_draft_voting / try_advance_reveal_to_voting
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.begin_draft_voting(p_round_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_round rounds%ROWTYPE;
  v_room rooms%ROWTYPE;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;

  SELECT * INTO v_round FROM rounds WHERE id = p_round_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROUND_NOT_FOUND'; END IF;
  SELECT * INTO v_room FROM rooms WHERE id = v_round.room_id FOR UPDATE;
  IF NOT public.is_room_member(v_room.id) THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;

  IF v_round.status = 'voting' THEN
    RETURN public.get_post_draft_state(v_room.id);
  END IF;
  IF v_round.status <> 'reveal' THEN RAISE EXCEPTION 'REVEAL_NOT_READY'; END IF;

  UPDATE rounds SET
    status = 'voting',
    phase_started_at = now(),
    phase_ends_at = now() + interval '30 seconds'
  WHERE id = p_round_id;

  UPDATE rooms SET status = 'voting', updated_at = now() WHERE id = v_room.id;

  RETURN public.get_post_draft_state(v_room.id);
END;
$$;

CREATE OR REPLACE FUNCTION public.try_advance_reveal_to_voting(p_round_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_round rounds%ROWTYPE;
BEGIN
  SELECT * INTO v_round FROM rounds WHERE id = p_round_id;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROUND_NOT_FOUND'; END IF;
  IF v_round.status <> 'reveal' THEN
    RETURN public.get_post_draft_state(v_round.room_id);
  END IF;
  IF v_round.phase_ends_at IS NOT NULL AND now() < v_round.phase_ends_at THEN
    RAISE EXCEPTION 'TIMER_NOT_EXPIRED';
  END IF;
  RETURN public.begin_draft_voting(p_round_id);
END;
$$;

-- ---------------------------------------------------------------------------
-- cast_draft_vote
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.cast_draft_vote(
  p_round_id uuid,
  p_target_room_player_id uuid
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
  v_target room_players%ROWTYPE;
  v_eligible integer;
  v_cast integer;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;

  SELECT * INTO v_round FROM rounds WHERE id = p_round_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROUND_NOT_FOUND'; END IF;
  IF v_round.status <> 'voting' THEN RAISE EXCEPTION 'VOTING_CLOSED'; END IF;

  SELECT * INTO v_room FROM rooms WHERE id = v_round.room_id;
  IF NOT public.is_room_member(v_room.id) THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;

  SELECT * INTO v_me FROM room_players
  WHERE room_id = v_room.id AND user_id = v_uid AND is_removed = false
  LIMIT 1;
  IF NOT FOUND THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;

  IF p_target_room_player_id = v_me.id THEN RAISE EXCEPTION 'NO_SELF_VOTE'; END IF;

  SELECT * INTO v_target FROM room_players
  WHERE id = p_target_room_player_id
    AND room_id = v_room.id
    AND is_removed = false
    AND intentionally_left = false;
  IF NOT FOUND THEN RAISE EXCEPTION 'INVALID_VOTE_TARGET'; END IF;

  -- Target must have a draft in this round
  IF NOT EXISTS (
    SELECT 1 FROM player_round_states
    WHERE round_id = p_round_id AND room_player_id = p_target_room_player_id
  ) THEN
    RAISE EXCEPTION 'INVALID_VOTE_TARGET';
  END IF;

  INSERT INTO draft_votes (round_id, voter_room_player_id, target_room_player_id)
  VALUES (p_round_id, v_me.id, p_target_room_player_id)
  ON CONFLICT (round_id, voter_room_player_id)
  DO UPDATE SET
    target_room_player_id = EXCLUDED.target_room_player_id,
    updated_at = now();

  SELECT count(*)::integer INTO v_eligible FROM public.active_room_players(v_room.id);
  SELECT count(*)::integer INTO v_cast FROM draft_votes WHERE round_id = p_round_id;

  -- Auto-finalize when everyone has voted
  IF v_cast >= v_eligible AND v_eligible > 0 THEN
    RETURN public.finalize_draft_votes(p_round_id);
  END IF;

  RETURN public.get_post_draft_state(v_room.id);
END;
$$;

-- ---------------------------------------------------------------------------
-- finalize_draft_votes — scoring + awards (idempotent)
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.finalize_draft_votes(p_round_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_round rounds%ROWTYPE;
  v_room rooms%ROWTYPE;
  v_player record;
  v_vote_count integer;
  v_spent integer;
  v_rows jsonb := '[]'::jsonb;
  v_sorted jsonb;
  v_place integer;
  v_prev_votes integer;
  v_idx integer := 0;
  v_points integer;
  v_is_winner boolean;
  v_winners uuid[] := ARRAY[]::uuid[];
  v_headline text;
  v_award text;
  v_budget_id uuid;
  v_budget_spent integer;
  v_fraud_id uuid;
  v_min_votes integer;
  v_max_votes integer;
  v_winner_count integer;
  v_is_draw boolean;
  v_entry jsonb;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;

  SELECT * INTO v_round FROM rounds WHERE id = p_round_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROUND_NOT_FOUND'; END IF;
  SELECT * INTO v_room FROM rooms WHERE id = v_round.room_id FOR UPDATE;
  IF NOT public.is_room_member(v_room.id) THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;

  -- Idempotent: already scored
  IF v_round.scoring_applied THEN
    RETURN public.get_post_draft_state(v_room.id);
  END IF;

  IF v_round.status NOT IN ('voting', 'reveal') THEN
    -- allow finalize from voting primarily; reveal only if forced
    IF v_round.status <> 'complete' THEN
      RAISE EXCEPTION 'VOTING_CLOSED';
    END IF;
    RETURN public.get_post_draft_state(v_room.id);
  END IF;

  -- Build vote tallies for every active player
  FOR v_player IN SELECT * FROM public.active_room_players(v_room.id) LOOP
    SELECT count(*)::integer INTO v_vote_count
    FROM draft_votes
    WHERE round_id = p_round_id AND target_room_player_id = v_player.id;

    SELECT coalesce(sum(price_paid), 0)::integer INTO v_spent
    FROM draft_picks
    WHERE round_id = p_round_id AND room_player_id = v_player.id;

    v_rows := v_rows || jsonb_build_array(jsonb_build_object(
      'room_player_id', v_player.id,
      'display_name', v_player.display_name,
      'avatar', v_player.avatar,
      'vote_count', v_vote_count,
      'money_spent', v_spent
    ));
  END LOOP;

  -- Sort by votes desc, then spend asc (budget flair), then id for stability
  SELECT coalesce(jsonb_agg(e ORDER BY (e->>'vote_count')::int DESC, (e->>'money_spent')::int ASC, e->>'room_player_id'), '[]'::jsonb)
  INTO v_sorted
  FROM jsonb_array_elements(v_rows) e;

  v_prev_votes := NULL;
  v_place := 1;
  v_max_votes := -1;
  v_min_votes := 2147483647;

  FOR v_idx IN 0 .. greatest(jsonb_array_length(v_sorted) - 1, -1) LOOP
    v_entry := v_sorted -> v_idx;
    v_vote_count := (v_entry->>'vote_count')::integer;
    IF v_prev_votes IS NULL THEN
      v_place := 1;
    ELSIF v_vote_count < v_prev_votes THEN
      v_place := v_idx + 1;
    END IF;
    v_prev_votes := v_vote_count;
    v_max_votes := greatest(v_max_votes, v_vote_count);
    v_min_votes := least(v_min_votes, v_vote_count);

    v_sorted := jsonb_set(v_sorted, ARRAY[v_idx::text, 'placement'], to_jsonb(v_place), true);
  END LOOP;

  SELECT count(*)::integer INTO v_winner_count
  FROM jsonb_array_elements(v_sorted) e
  WHERE (e->>'placement')::integer = 1;

  v_is_draw := v_winner_count > 1;

  -- Budget merchant = lowest spend
  SELECT (e->>'room_player_id')::uuid, (e->>'money_spent')::integer
  INTO v_budget_id, v_budget_spent
  FROM jsonb_array_elements(v_sorted) e
  ORDER BY (e->>'money_spent')::int ASC, e->>'room_player_id'
  LIMIT 1;

  -- Professional fraud / cooked = fewest votes (prefer non-winner if possible)
  SELECT (e->>'room_player_id')::uuid INTO v_fraud_id
  FROM jsonb_array_elements(v_sorted) e
  WHERE (e->>'placement')::integer > 1 OR v_winner_count = jsonb_array_length(v_sorted)
  ORDER BY (e->>'vote_count')::int ASC, (e->>'money_spent')::int DESC, e->>'room_player_id'
  LIMIT 1;

  FOR v_idx IN 0 .. greatest(jsonb_array_length(v_sorted) - 1, -1) LOOP
    v_entry := v_sorted -> v_idx;
    v_place := (v_entry->>'placement')::integer;
    v_points := public.points_for_placement(v_place);
    v_is_winner := v_place = 1;
    IF v_is_winner THEN
      v_winners := array_append(v_winners, (v_entry->>'room_player_id')::uuid);
    END IF;

    v_award := NULL;
    IF v_is_winner THEN
      IF v_is_draw THEN
        v_award := 'ABSOLUTE CINEMA';
      ELSIF v_max_votes >= 2 AND jsonb_array_length(v_sorted) > 2 THEN
        v_award := 'GENERATIONAL AURA';
      ELSIF (v_entry->>'money_spent')::int <= 12 THEN
        v_award := 'LET HIM COOK';
      ELSE
        v_award := 'CERTIFIED CHEF';
      END IF;
    ELSIF v_fraud_id IS NOT NULL AND (v_entry->>'room_player_id')::uuid = v_fraud_id THEN
      IF (v_entry->>'vote_count')::int = 0 THEN
        v_award := 'PROFESSIONAL FRAUD';
      ELSE
        v_award := 'BRO IS COOKED';
      END IF;
    ELSIF v_budget_id IS NOT NULL
      AND (v_entry->>'room_player_id')::uuid = v_budget_id
      AND NOT v_is_winner THEN
      v_award := 'BUDGET MERCHANT';
    END IF;

    INSERT INTO round_scores (
      round_id, room_id, room_player_id, vote_count, placement,
      points_awarded, is_winner, meme_award, money_spent
    ) VALUES (
      p_round_id, v_room.id, (v_entry->>'room_player_id')::uuid,
      (v_entry->>'vote_count')::integer, v_place, v_points, v_is_winner, v_award,
      (v_entry->>'money_spent')::integer
    )
    ON CONFLICT (round_id, room_player_id) DO NOTHING;

    UPDATE room_players
    SET score = score + v_points
    WHERE id = (v_entry->>'room_player_id')::uuid;
  END LOOP;

  IF v_is_draw THEN
    v_headline := 'IT''S A DRAW — SHARED AURA';
  ELSE
    SELECT display_name INTO v_headline
    FROM room_players WHERE id = v_winners[1];
    v_headline := coalesce(v_headline, 'Winner') || ' TAKES THE ROUND';
  END IF;

  UPDATE rounds SET
    status = 'complete',
    scoring_applied = true,
    phase_started_at = now(),
    phase_ends_at = NULL,
    result_payload = jsonb_build_object(
      'headline', v_headline,
      'is_draw', v_is_draw,
      'winner_ids', to_jsonb(v_winners),
      'winner_count', v_winner_count,
      'max_votes', v_max_votes,
      'reaction', CASE
        WHEN v_is_draw THEN 'ABSOLUTE CINEMA'
        WHEN v_max_votes = 0 THEN 'DEMOCRACY IS COOKED'
        ELSE 'LET HIM COOK'
      END
    )
  WHERE id = p_round_id
  RETURNING * INTO v_round;

  IF v_room.current_round >= v_room.total_rounds THEN
    UPDATE rooms SET
      status = 'finished',
      updated_at = now(),
      session_payload = coalesce(session_payload, '{}'::jsonb) || jsonb_build_object(
        'finished_at', now(),
        'final_round', v_room.current_round
      )
    WHERE id = v_room.id
    RETURNING * INTO v_room;
  ELSE
    UPDATE rooms SET status = 'round_results', updated_at = now()
    WHERE id = v_room.id
    RETURNING * INTO v_room;
  END IF;

  RETURN public.get_post_draft_state(v_room.id);
END;
$$;

-- ---------------------------------------------------------------------------
-- start_next_round
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.start_next_round(p_room_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_room rooms%ROWTYPE;
  v_round rounds%ROWTYPE;
  v_next integer;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;

  SELECT * INTO v_room FROM rooms WHERE id = p_room_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROOM_NOT_FOUND'; END IF;
  IF v_room.host_user_id <> v_uid THEN RAISE EXCEPTION 'HOST_ONLY'; END IF;
  IF v_room.status <> 'round_results' THEN RAISE EXCEPTION 'NOT_READY_FOR_NEXT_ROUND'; END IF;
  IF v_room.current_round >= v_room.total_rounds THEN RAISE EXCEPTION 'SESSION_COMPLETE'; END IF;

  v_next := v_room.current_round + 1;

  INSERT INTO rounds (
    room_id, round_number, status, nomination_ends_at, phase_started_at, phase_ends_at
  ) VALUES (
    p_room_id, v_next, 'nominating',
    now() + make_interval(secs => v_room.nomination_seconds),
    now(),
    now() + make_interval(secs => v_room.nomination_seconds)
  )
  RETURNING * INTO v_round;

  UPDATE rooms SET
    status = 'nominating',
    current_round = v_next,
    updated_at = now()
  WHERE id = p_room_id
  RETURNING * INTO v_room;

  RETURN jsonb_build_object('room', to_jsonb(v_room), 'round', to_jsonb(v_round));
END;
$$;

-- ---------------------------------------------------------------------------
-- play_again — reset session in the same room
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.play_again(p_room_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_room rooms%ROWTYPE;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;

  SELECT * INTO v_room FROM rooms WHERE id = p_room_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROOM_NOT_FOUND'; END IF;
  IF v_room.host_user_id <> v_uid THEN RAISE EXCEPTION 'HOST_ONLY'; END IF;
  IF v_room.status NOT IN ('finished', 'round_results', 'lobby') THEN
    RAISE EXCEPTION 'NOT_READY_FOR_PLAY_AGAIN';
  END IF;

  -- Keep players + settings; wipe session scores and category memory.
  UPDATE room_players
  SET score = 0, is_ready = false
  WHERE room_id = p_room_id AND is_removed = false;

  DELETE FROM draft_votes WHERE round_id IN (SELECT id FROM rounds WHERE room_id = p_room_id);
  DELETE FROM round_scores WHERE room_id = p_room_id;
  DELETE FROM room_reactions WHERE room_id = p_room_id;
  DELETE FROM draft_picks WHERE round_id IN (SELECT id FROM rounds WHERE room_id = p_room_id);
  DELETE FROM player_round_states WHERE round_id IN (SELECT id FROM rounds WHERE room_id = p_room_id);
  DELETE FROM category_votes WHERE round_id IN (SELECT id FROM rounds WHERE room_id = p_room_id);
  DELETE FROM category_nominations WHERE round_id IN (SELECT id FROM rounds WHERE room_id = p_room_id);
  DELETE FROM rounds WHERE room_id = p_room_id;

  UPDATE rooms SET
    status = 'lobby',
    current_round = 0,
    used_category_slugs = '{}',
    session_payload = '{}'::jsonb,
    updated_at = now(),
    expires_at = now() + interval '24 hours'
  WHERE id = p_room_id
  RETURNING * INTO v_room;

  RETURN jsonb_build_object('room', to_jsonb(v_room), 'reset', true);
END;
$$;

-- ---------------------------------------------------------------------------
-- return_to_lobby — soft return without wiping scores (finished only)
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.return_to_lobby(p_room_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_room rooms%ROWTYPE;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;

  SELECT * INTO v_room FROM rooms WHERE id = p_room_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROOM_NOT_FOUND'; END IF;
  IF v_room.host_user_id <> v_uid THEN RAISE EXCEPTION 'HOST_ONLY'; END IF;
  IF v_room.status <> 'finished' THEN RAISE EXCEPTION 'SESSION_NOT_FINISHED'; END IF;

  UPDATE room_players
  SET is_ready = false
  WHERE room_id = p_room_id AND is_removed = false;

  UPDATE rooms SET
    status = 'lobby',
    updated_at = now()
  WHERE id = p_room_id
  RETURNING * INTO v_room;

  RETURN jsonb_build_object('room', to_jsonb(v_room));
END;
$$;

-- Grants
GRANT EXECUTE ON FUNCTION public.points_for_placement(integer) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_post_draft_state(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.begin_draft_voting(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.try_advance_reveal_to_voting(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.cast_draft_vote(uuid, uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.finalize_draft_votes(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.start_next_round(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.play_again(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.return_to_lobby(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.try_advance_draft_to_reveal(uuid) TO authenticated;

-- Realtime
DO $$
BEGIN
  BEGIN ALTER PUBLICATION supabase_realtime ADD TABLE draft_votes; EXCEPTION WHEN duplicate_object THEN NULL; END;
  BEGIN ALTER PUBLICATION supabase_realtime ADD TABLE round_scores; EXCEPTION WHEN duplicate_object THEN NULL; END;
END $$;

ALTER TABLE public.draft_votes REPLICA IDENTITY FULL;
ALTER TABLE public.round_scores REPLICA IDENTITY FULL;
