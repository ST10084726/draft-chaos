/*
# Milestone 3 — Category nominations, Wheel of Brainrot, group voting

1. Plain-English summary
   Adds rounds + nomination/vote tables and server-authoritative RPCs that build
   wheel segments, pick winners (including Mystery Slice), and transition rooms
   into drafting. Category selection uses category slugs so play works even when
   item rows are not seeded yet; category metadata is upserted for the library.

2. Apply manually after Milestone 2 migration. Do not auto-apply from the app.
*/

-- ---------------------------------------------------------------------------
-- Extend rooms
-- ---------------------------------------------------------------------------

ALTER TABLE rooms DROP CONSTRAINT IF EXISTS rooms_status_check;
ALTER TABLE rooms ADD CONSTRAINT rooms_status_check
  CHECK (status IN (
    'lobby', 'nominating', 'category_vote', 'wheel', 'category_reveal',
    'drafting', 'reveal', 'voting', 'round_results', 'finished'
  ));

ALTER TABLE rooms
  ADD COLUMN IF NOT EXISTS no_repeat_categories boolean NOT NULL DEFAULT true,
  ADD COLUMN IF NOT EXISTS used_category_slugs text[] NOT NULL DEFAULT '{}',
  ADD COLUMN IF NOT EXISTS nomination_seconds integer NOT NULL DEFAULT 20
    CHECK (nomination_seconds BETWEEN 10 AND 120);

-- ---------------------------------------------------------------------------
-- Category metadata upsert (library labels for wheel / nominations)
-- ---------------------------------------------------------------------------

INSERT INTO categories (slug, name, description, objective, emoji, group_name, accent, sort_order)
VALUES
  ('premier-league-players', 'Premier League Players', 'Build the ultimate EPL starting XI on a McDonald''s wage.', 'Build the ultimate Premier League starting XI.', '🏴󠁧󠁢󠁥󠁮󠁧󠁿', 'Football', 'lime', 0),
  ('greatest-footballers', 'Greatest Footballers of All Time', 'The GOAT debate, settled by whoever has $20 and no shame.', 'Assemble the greatest team in football history.', '🐐', 'Football', 'grape', 1),
  ('barclays-legends', 'Barclays Legends', 'Where were you when the Barclays men were hitting worldies?', 'Build the greatest Golden Era squad.', '🇬🇧', 'Football', 'punch', 2),
  ('female-celebrities', 'Female Celebrities', 'Actors, icons and internet royalty across every generation.', 'Build the ultimate celebrity dinner party.', '🌟', 'Celebrities', 'punch', 3),
  ('male-celebrities', 'Male Celebrities', 'A-listers, icons and the internet''s favourite personalities.', 'Build the most iconic celebrity squad.', '🎬', 'Celebrities', 'grape', 4),
  ('marvel-villains', 'Marvel Villains', 'Infinity gauntlets, Doctor Doom and multiverse menace on a budget.', 'Assemble the ultimate Marvel supervillain alliance.', '😈', 'Entertainment', 'grape', 5),
  ('disney-characters', 'Disney Characters', 'Disney and Pixar legends, from brassiere debates to the feels.', 'Build the ultimate Disney crossover squad.', '🏰', 'Disney', 'grape', 6),
  ('disney-shows', 'Disney Shows', 'After-school Disney Channel royalty, exactly as you remember it.', 'Build the greatest nostalgic Disney television lineup.', '📺', 'Nostalgia', 'punch', 7),
  ('childhood-crushes', 'Childhood Crushes', 'Adult fictional characters and celebrities from the nostalgic hall of fame.', 'Build the ultimate nostalgic crush lineup.', '💘', 'Nostalgia', 'punch', 8),
  ('fictional-villains', 'Fictional Villains', 'Movie, TV, anime and gaming villains assembled for maximum menace.', 'Assemble a villain squad capable of taking over the fictional universe.', '🃏', 'Entertainment', 'lime', 9),
  ('cartoon-characters', 'Cartoon Characters', 'Cartoon Network, Nickelodeon, Disney and DreamWorks crossover icons.', 'Create the greatest cartoon crossover squad.', '🎨', 'Animation', 'grape', 10),
  ('anime-characters', 'Anime Characters', 'Power-scaling arguments guaranteed to ruin at least one friendship.', 'Recruit the strongest anime squad.', '⚡', 'Anime', 'grape', 11),
  ('waifus', 'Waifus', 'Adult anime and gaming heroines for the certified men of culture.', 'Build your ultimate anime dream team.', '🌸', 'Anime', 'punch', 12),
  ('dragon-ball-z-characters', 'Dragon Ball Z Characters', 'Heroes, villains and transformations. Charging up takes five episodes.', 'Assemble a team to save the universe.', '🐉', 'Anime', 'lime', 13),
  ('video-game-characters', 'Video Game Characters', 'Press start on the most cracked roster your friends allow.', 'Build the ultimate crossover gaming squad.', '🎮', 'Gaming', 'lime', 14),
  ('gta-women', 'GTA Women', 'Los Santos ladies across the whole Grand Theft Auto saga.', 'Assemble the ultimate Los Santos heist crew.', '🌴', 'Gaming', 'grape', 15),
  ('tekken-characters', 'Tekken Characters', 'Kazama drama, Mishima chaos and one very angry bear.', 'Build an unbeatable fighting squad.', '🥊', 'Gaming', 'lime', 16),
  ('wwe-wrestlers', 'WWE Wrestlers', 'Legends and modern main-eventers. Steel chair sold separately.', 'Build the greatest wrestling faction.', '🪑', 'Wrestling', 'punch', 17),
  ('singers-artists', 'Famous Singers & Artists', 'Global icons and African stars for the ultimate festival lineup.', 'Create the ultimate music festival lineup.', '🎤', 'Music', 'grape', 18),
  ('fast-food', 'Fast Food', 'Build a cheat day that would concern a cardiologist.', 'Order the most legendary cheat meal.', '🍔', 'Food', 'punch', 19),
  ('snacks', 'Snacks', 'The 3am pantry raid starter pack.', 'Build the ultimate movie-night snack table.', '🍿', 'Food', 'lime', 20),
  ('internet-memes', 'Internet Memes', 'The hall of fame of content that raised a generation.', 'Curate the funniest meme hall of fame.', '🧠', 'Memes & Brainrot', 'grape', 21),
  ('tiktok-brainrot', 'TikTok Brainrot', 'Your attention span called. It is not coming back.', 'Assemble the most unhinged brainrot lineup.', '📱', 'Memes & Brainrot', 'punch', 22),
  ('italian-brainrot', 'Italian Brainrot', 'Tralalero, Bombardiro and the whole absurd Italian AI menagerie.', 'Assemble the most unhinged Italian brainrot zoo.', '🇮🇹', 'Memes & Brainrot', 'lime', 23),
  ('superpowers', 'Superpowers', 'You get $20 and one shot to become a god.', 'Assemble the most overpowered ability loadout.', '✨', 'Random & Chaotic', 'grape', 24),
  ('dream-garage', 'Dream Garage', 'Five parking bays, $20, and absolutely terrible decision making.', 'Fill the ultimate five-bay dream garage.', '🏎️', 'Random & Chaotic', 'lime', 25),
  ('south-african-food', 'South African Food', 'From kota to braai — build the ultimate local plate.', 'Build the ultimate South African feast.', '🇿🇦', 'South African', 'lime', 26),
  ('psl-legends', 'PSL Legends', 'Premier Soccer League icons for the true local ball knowledge.', 'Assemble the greatest PSL XI of all time.', '⚽', 'South African', 'punch', 27),
  ('south-african-slang', 'South African Slang', 'Howzit sharp sharp build the most lekker lineup.', 'Compile the most lekker slang dictionary.', '🗣️', 'South African', 'grape', 28)
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  objective = EXCLUDED.objective,
  emoji = EXCLUDED.emoji,
  group_name = EXCLUDED.group_name,
  accent = EXCLUDED.accent,
  sort_order = EXCLUDED.sort_order,
  is_active = true;

-- ---------------------------------------------------------------------------
-- Rounds + nominations + votes
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS rounds (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  room_id uuid NOT NULL REFERENCES rooms(id) ON DELETE CASCADE,
  round_number integer NOT NULL CHECK (round_number >= 1),
  status text NOT NULL DEFAULT 'nominating'
    CHECK (status IN (
      'nominating', 'category_vote', 'wheel', 'category_reveal',
      'drafting', 'reveal', 'voting', 'complete'
    )),
  selected_category_id uuid REFERENCES categories(id),
  selected_category_slug text,
  was_mystery_slice boolean NOT NULL DEFAULT false,
  wheel_payload jsonb NOT NULL DEFAULT '{}'::jsonb,
  vote_options jsonb NOT NULL DEFAULT '[]'::jsonb,
  nomination_ends_at timestamptz,
  phase_started_at timestamptz NOT NULL DEFAULT now(),
  phase_ends_at timestamptz,
  spin_started_at timestamptz,
  spin_duration_ms integer DEFAULT 6000,
  target_rotation_deg numeric,
  winning_segment_index integer,
  reveal_ends_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (room_id, round_number)
);

CREATE INDEX IF NOT EXISTS rounds_room_id_idx ON rounds (room_id);

CREATE TABLE IF NOT EXISTS category_nominations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  round_id uuid NOT NULL REFERENCES rounds(id) ON DELETE CASCADE,
  room_player_id uuid NOT NULL REFERENCES room_players(id) ON DELETE CASCADE,
  category_slug text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (round_id, room_player_id)
);

CREATE INDEX IF NOT EXISTS category_nominations_round_idx ON category_nominations (round_id);
CREATE INDEX IF NOT EXISTS category_nominations_slug_idx ON category_nominations (round_id, category_slug);

CREATE TABLE IF NOT EXISTS category_votes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  round_id uuid NOT NULL REFERENCES rounds(id) ON DELETE CASCADE,
  room_player_id uuid NOT NULL REFERENCES room_players(id) ON DELETE CASCADE,
  category_slug text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (round_id, room_player_id)
);

CREATE INDEX IF NOT EXISTS category_votes_round_idx ON category_votes (round_id);

ALTER TABLE rounds ENABLE ROW LEVEL SECURITY;
ALTER TABLE category_nominations ENABLE ROW LEVEL SECURITY;
ALTER TABLE category_votes ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON rounds FROM anon, authenticated;
REVOKE ALL ON category_nominations FROM anon, authenticated;
REVOKE ALL ON category_votes FROM anon, authenticated;
GRANT SELECT ON rounds TO authenticated;
GRANT SELECT ON category_nominations TO authenticated;
GRANT SELECT ON category_votes TO authenticated;

DROP POLICY IF EXISTS "Members can read rounds" ON rounds;
CREATE POLICY "Members can read rounds"
ON rounds FOR SELECT TO authenticated
USING (public.is_room_member(room_id));

DROP POLICY IF EXISTS "Members can read nominations" ON category_nominations;
CREATE POLICY "Members can read nominations"
ON category_nominations FOR SELECT TO authenticated
USING (
  EXISTS (
    SELECT 1 FROM rounds r
    WHERE r.id = round_id AND public.is_room_member(r.room_id)
  )
);

DROP POLICY IF EXISTS "Members can read category votes" ON category_votes;
CREATE POLICY "Members can read category votes"
ON category_votes FOR SELECT TO authenticated
USING (
  EXISTS (
    SELECT 1 FROM rounds r
    WHERE r.id = round_id AND public.is_room_member(r.room_id)
  )
);

-- ---------------------------------------------------------------------------
-- Helpers
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.active_player_count(p_room_id uuid)
RETURNS integer
LANGUAGE sql
STABLE
AS $$
  SELECT count(*)::integer
  FROM room_players
  WHERE room_id = p_room_id
    AND is_removed = false
    AND intentionally_left = false;
$$;

CREATE OR REPLACE FUNCTION public.eligible_category_rows(p_room_id uuid)
RETURNS TABLE (
  slug text,
  name text,
  emoji text,
  accent text,
  objective text,
  group_name text,
  description text
)
LANGUAGE plpgsql
STABLE
AS $$
DECLARE
  v_room rooms%ROWTYPE;
BEGIN
  SELECT * INTO v_room FROM rooms WHERE id = p_room_id;
  RETURN QUERY
  SELECT c.slug, c.name, c.emoji, c.accent, c.objective, c.group_name, c.description
  FROM categories c
  WHERE c.is_active = true
    AND (
      NOT coalesce(v_room.no_repeat_categories, true)
      OR NOT (c.slug = ANY (coalesce(v_room.used_category_slugs, '{}'::text[])))
    )
  ORDER BY c.sort_order ASC, c.name ASC;
END;
$$;

CREATE OR REPLACE FUNCTION public.weighted_pick(weights numeric[])
RETURNS integer
LANGUAGE plpgsql
AS $$
DECLARE
  total numeric := 0;
  cursor numeric := 0;
  roll numeric;
  i integer;
BEGIN
  FOREACH roll IN ARRAY weights LOOP
    total := total + GREATEST(roll, 0);
  END LOOP;
  IF total <= 0 THEN
    RETURN 0;
  END IF;
  roll := random() * total;
  FOR i IN 1..array_length(weights, 1) LOOP
    cursor := cursor + GREATEST(weights[i], 0);
    IF roll <= cursor THEN
      RETURN i - 1;
    END IF;
  END LOOP;
  RETURN coalesce(array_length(weights, 1), 1) - 1;
END;
$$;

-- ---------------------------------------------------------------------------
-- Replace start_game to open nomination round
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.start_game(p_room_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_room rooms%ROWTYPE;
  v_active_count integer;
  v_ready_count integer;
  v_round rounds%ROWTYPE;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;

  SELECT * INTO v_room FROM rooms WHERE id = p_room_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROOM_NOT_FOUND'; END IF;
  IF v_room.host_user_id <> v_uid THEN RAISE EXCEPTION 'HOST_ONLY'; END IF;
  IF v_room.status <> 'lobby' THEN RAISE EXCEPTION 'GAME_ALREADY_STARTED'; END IF;

  SELECT
    count(*) FILTER (WHERE is_removed = false AND intentionally_left = false),
    count(*) FILTER (WHERE is_removed = false AND intentionally_left = false AND is_ready = true AND is_connected = true)
  INTO v_active_count, v_ready_count
  FROM room_players
  WHERE room_id = p_room_id;

  IF v_active_count < 2 THEN RAISE EXCEPTION 'NEED_MORE_PLAYERS'; END IF;
  IF v_ready_count < v_active_count THEN RAISE EXCEPTION 'PLAYERS_NOT_READY'; END IF;

  INSERT INTO rounds (
    room_id, round_number, status, nomination_ends_at, phase_started_at, phase_ends_at
  ) VALUES (
    p_room_id, 1, 'nominating',
    now() + make_interval(secs => v_room.nomination_seconds),
    now(),
    now() + make_interval(secs => v_room.nomination_seconds)
  )
  RETURNING * INTO v_round;

  UPDATE rooms
  SET status = 'nominating',
      current_round = 1
  WHERE id = p_room_id
  RETURNING * INTO v_room;

  RETURN jsonb_build_object('room', to_jsonb(v_room), 'round', to_jsonb(v_round));
END;
$$;

CREATE OR REPLACE FUNCTION public.get_round_state(p_room_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_room rooms%ROWTYPE;
  v_round rounds%ROWTYPE;
  v_noms jsonb;
  v_votes jsonb;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;
  IF NOT public.is_room_member(p_room_id) THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;

  SELECT * INTO v_room FROM rooms WHERE id = p_room_id;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROOM_NOT_FOUND'; END IF;

  SELECT * INTO v_round
  FROM rounds
  WHERE room_id = p_room_id AND round_number = v_room.current_round;

  IF NOT FOUND THEN
    RETURN jsonb_build_object('room', to_jsonb(v_room), 'round', NULL, 'nominations', '[]'::jsonb, 'votes', '[]'::jsonb);
  END IF;

  SELECT coalesce(jsonb_agg(to_jsonb(n) ORDER BY n.updated_at ASC), '[]'::jsonb)
  INTO v_noms FROM category_nominations n WHERE n.round_id = v_round.id;

  SELECT coalesce(jsonb_agg(to_jsonb(v) ORDER BY v.updated_at ASC), '[]'::jsonb)
  INTO v_votes FROM category_votes v WHERE v.round_id = v_round.id;

  RETURN jsonb_build_object(
    'room', to_jsonb(v_room),
    'round', to_jsonb(v_round),
    'nominations', v_noms,
    'votes', v_votes,
    'server_time', now()
  );
END;
$$;

CREATE OR REPLACE FUNCTION public.nominate_category(p_round_id uuid, p_category_slug text)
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
  v_slug text;
  v_nom category_nominations%ROWTYPE;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;
  v_slug := trim(lower(coalesce(p_category_slug, '')));
  IF v_slug = '' THEN RAISE EXCEPTION 'INVALID_CATEGORY'; END IF;

  SELECT * INTO v_round FROM rounds WHERE id = p_round_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROUND_NOT_FOUND'; END IF;
  IF v_round.status <> 'nominating' THEN RAISE EXCEPTION 'NOMINATIONS_CLOSED'; END IF;
  IF v_round.nomination_ends_at IS NOT NULL AND now() > v_round.nomination_ends_at THEN
    RAISE EXCEPTION 'NOMINATIONS_CLOSED';
  END IF;

  SELECT * INTO v_room FROM rooms WHERE id = v_round.room_id;
  IF NOT EXISTS (
    SELECT 1 FROM public.eligible_category_rows(v_room.id) e WHERE e.slug = v_slug
  ) THEN
    RAISE EXCEPTION 'INVALID_CATEGORY';
  END IF;

  SELECT * INTO v_player
  FROM room_players
  WHERE room_id = v_room.id AND user_id = v_uid
    AND is_removed = false AND intentionally_left = false;
  IF NOT FOUND THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;

  INSERT INTO category_nominations (round_id, room_player_id, category_slug)
  VALUES (p_round_id, v_player.id, v_slug)
  ON CONFLICT (round_id, room_player_id) DO UPDATE
    SET category_slug = EXCLUDED.category_slug,
        updated_at = now()
  RETURNING * INTO v_nom;

  RETURN jsonb_build_object('nomination', to_jsonb(v_nom));
END;
$$;

CREATE OR REPLACE FUNCTION public.build_wheel_payload(p_room rooms, p_round rounds)
RETURNS jsonb
LANGUAGE plpgsql
AS $$
DECLARE
  v_counts jsonb := '{}'::jsonb;
  v_row record;
  v_segments jsonb := '[]'::jsonb;
  v_slug text;
  v_weight numeric;
  v_target_count integer;
  v_eligible text[];
  v_filler text;
  v_mystery boolean := false;
  v_out jsonb := '[]'::jsonb;
  v_cat record;
  v_idx integer := 0;
  v_leftover integer := 0;
BEGIN
  FOR v_row IN
    SELECT category_slug, count(*)::int AS c
    FROM category_nominations
    WHERE round_id = p_round.id
    GROUP BY category_slug
  LOOP
    v_counts := v_counts || jsonb_build_object(v_row.category_slug, v_row.c);
  END LOOP;

  SELECT array_agg(slug ORDER BY sort_order) INTO v_eligible
  FROM (
    SELECT slug, row_number() OVER () AS sort_order
    FROM public.eligible_category_rows(p_room.id)
  ) e;

  v_eligible := coalesce(v_eligible, '{}'::text[]);
  IF array_length(v_eligible, 1) IS NULL THEN
    RAISE EXCEPTION 'NO_ELIGIBLE_CATEGORIES';
  END IF;

  IF p_room.wheel_mode = 'absolute_brainrot' THEN
    SELECT jsonb_agg(slug) INTO v_segments
    FROM (
      SELECT unnest(v_eligible) AS slug
      ORDER BY random()
      LIMIT LEAST(10, GREATEST(4, array_length(v_eligible, 1)))
    ) s;
  ELSE
    FOR v_row IN
      SELECT key AS slug, value::int AS c
      FROM jsonb_each_text(v_counts)
      ORDER BY value::int DESC, key ASC
    LOOP
      IF v_row.slug = ANY (v_eligible) THEN
        v_segments := v_segments || jsonb_build_array(v_row.slug);
      END IF;
    END LOOP;
  END IF;

  v_target_count := LEAST(10, GREATEST(4, array_length(v_eligible, 1)));
  IF coalesce(jsonb_array_length(v_segments), 0) > v_target_count THEN
    SELECT jsonb_agg(value) INTO v_segments
    FROM (
      SELECT value FROM jsonb_array_elements_text(v_segments) WITH ORDINALITY AS t(value, ord)
      ORDER BY ord
      LIMIT v_target_count
    ) s;
  END IF;

  WHILE coalesce(jsonb_array_length(v_segments), 0) < v_target_count LOOP
    SELECT e INTO v_filler
    FROM unnest(v_eligible) AS e
    WHERE NOT (e IN (SELECT jsonb_array_elements_text(v_segments)))
    ORDER BY random()
    LIMIT 1;
    EXIT WHEN v_filler IS NULL;
    v_segments := v_segments || jsonb_build_array(v_filler);
  END LOOP;

  IF coalesce(jsonb_array_length(v_segments), 0) < 1 THEN
    RAISE EXCEPTION 'NO_ELIGIBLE_CATEGORIES';
  END IF;

  IF p_room.mystery_slice_enabled THEN
    SELECT count(*)::int INTO v_leftover
    FROM unnest(v_eligible) e
    WHERE NOT (e IN (SELECT jsonb_array_elements_text(v_segments)));
    v_mystery := v_leftover > 0;
  END IF;

  FOR v_slug IN SELECT jsonb_array_elements_text(v_segments) LOOP
    SELECT * INTO v_cat FROM public.eligible_category_rows(p_room.id) e WHERE e.slug = v_slug LIMIT 1;
    IF p_room.wheel_mode = 'democracy_chaos' THEN
      v_weight := GREATEST(1, coalesce((v_counts ->> v_slug)::numeric, 0) + 1);
    ELSE
      v_weight := 1;
    END IF;
    v_out := v_out || jsonb_build_array(jsonb_build_object(
      'index', v_idx,
      'slug', v_slug,
      'name', coalesce(v_cat.name, v_slug),
      'emoji', coalesce(v_cat.emoji, '🎲'),
      'accent', coalesce(v_cat.accent, 'lime'),
      'objective', coalesce(v_cat.objective, ''),
      'weight', v_weight,
      'is_mystery', false
    ));
    v_idx := v_idx + 1;
  END LOOP;

  IF v_mystery THEN
    v_out := v_out || jsonb_build_array(jsonb_build_object(
      'index', v_idx,
      'slug', '__mystery__',
      'name', 'Mystery Slice',
      'emoji', '❓',
      'accent', 'punch',
      'objective', 'A surprise category outside the wheel.',
      'weight', CASE WHEN p_room.wheel_mode = 'democracy_chaos' THEN 1.25 ELSE 1 END,
      'is_mystery', true
    ));
  END IF;

  RETURN jsonb_build_object(
    'mode', p_room.wheel_mode,
    'segments', v_out,
    'built_at', now()
  );
END;
$$;

CREATE OR REPLACE FUNCTION public.close_nominations(p_round_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_round rounds%ROWTYPE;
  v_room rooms%ROWTYPE;
  v_payload jsonb;
  v_options jsonb := '[]'::jsonb;
  v_row record;
  v_slug text;
  v_count integer := 0;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;

  SELECT * INTO v_round FROM rounds WHERE id = p_round_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROUND_NOT_FOUND'; END IF;
  IF v_round.status <> 'nominating' THEN
    RETURN jsonb_build_object('room', NULL, 'round', to_jsonb(v_round), 'already_closed', true);
  END IF;

  SELECT * INTO v_room FROM rooms WHERE id = v_round.room_id FOR UPDATE;
  IF v_room.host_user_id <> v_uid
     AND (v_round.nomination_ends_at IS NULL OR now() < v_round.nomination_ends_at) THEN
    RAISE EXCEPTION 'HOST_ONLY';
  END IF;

  IF v_room.category_selection_mode = 'wheel_of_brainrot' THEN
    v_payload := public.build_wheel_payload(v_room, v_round);
    UPDATE rounds SET
      status = 'wheel',
      wheel_payload = v_payload,
      phase_started_at = now(),
      phase_ends_at = NULL
    WHERE id = p_round_id
    RETURNING * INTO v_round;
    UPDATE rooms SET status = 'wheel' WHERE id = v_room.id RETURNING * INTO v_room;

  ELSIF v_room.category_selection_mode = 'group_vote' THEN
    DECLARE
      v_slugs jsonb := '[]'::jsonb;
      v_materialized jsonb := '[]'::jsonb;
    BEGIN
      FOR v_row IN
        SELECT cn.category_slug AS slug, count(*)::int AS c
        FROM category_nominations cn
        WHERE cn.round_id = p_round_id
        GROUP BY cn.category_slug
        ORDER BY count(*) DESC, cn.category_slug ASC
        LIMIT 5
      LOOP
        v_slugs := v_slugs || jsonb_build_array(v_row.slug);
        v_count := v_count + 1;
      END LOOP;
      WHILE v_count < LEAST(5, (SELECT count(*) FROM public.eligible_category_rows(v_room.id))) LOOP
        SELECT e.slug INTO v_slug
        FROM public.eligible_category_rows(v_room.id) e
        WHERE NOT (e.slug IN (SELECT jsonb_array_elements_text(v_slugs)))
        ORDER BY random() LIMIT 1;
        EXIT WHEN v_slug IS NULL;
        v_slugs := v_slugs || jsonb_build_array(v_slug);
        v_count := v_count + 1;
      END LOOP;

      SELECT coalesce(jsonb_agg(jsonb_build_object(
        'slug', e.slug, 'name', e.name, 'emoji', e.emoji, 'accent', e.accent, 'objective', e.objective
      )), '[]'::jsonb)
      INTO v_materialized
      FROM public.eligible_category_rows(v_room.id) e
      WHERE e.slug IN (SELECT jsonb_array_elements_text(v_slugs));

      v_options := v_materialized;
    END;

    UPDATE rounds SET
      status = 'category_vote',
      vote_options = v_options,
      phase_started_at = now(),
      phase_ends_at = now() + interval '20 seconds'
    WHERE id = p_round_id
    RETURNING * INTO v_round;
    UPDATE rooms SET status = 'category_vote' WHERE id = v_room.id RETURNING * INTO v_room;

  ELSE
    -- host_pick: keep nominations visible; host chooses next
    UPDATE rounds SET
      status = 'category_vote',
      vote_options = (
        SELECT coalesce(jsonb_agg(jsonb_build_object(
          'slug', e.slug, 'name', e.name, 'emoji', e.emoji, 'accent', e.accent, 'objective', e.objective
        )), '[]'::jsonb)
        FROM public.eligible_category_rows(v_room.id) e
      ),
      phase_started_at = now(),
      phase_ends_at = NULL
    WHERE id = p_round_id
    RETURNING * INTO v_round;
    UPDATE rooms SET status = 'category_vote' WHERE id = v_room.id RETURNING * INTO v_room;
  END IF;

  RETURN jsonb_build_object('room', to_jsonb(v_room), 'round', to_jsonb(v_round));
END;
$$;

CREATE OR REPLACE FUNCTION public.spin_wheel(p_round_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_round rounds%ROWTYPE;
  v_room rooms%ROWTYPE;
  v_segments jsonb;
  v_weights numeric[] := '{}';
  v_seg jsonb;
  v_idx integer;
  v_winner jsonb;
  v_mystery_slug text;
  v_rotation numeric;
  v_duration integer := 6000;
  v_seg_count integer;
  v_slice_deg numeric;
  i integer;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;

  SELECT * INTO v_round FROM rounds WHERE id = p_round_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROUND_NOT_FOUND'; END IF;
  IF v_round.status <> 'wheel' THEN RAISE EXCEPTION 'WHEEL_NOT_READY'; END IF;
  IF v_round.spin_started_at IS NOT NULL THEN RAISE EXCEPTION 'SPIN_ALREADY_STARTED'; END IF;

  SELECT * INTO v_room FROM rooms WHERE id = v_round.room_id FOR UPDATE;
  IF v_room.host_user_id <> v_uid THEN RAISE EXCEPTION 'HOST_ONLY'; END IF;

  v_segments := coalesce(v_round.wheel_payload -> 'segments', '[]'::jsonb);
  v_seg_count := jsonb_array_length(v_segments);
  IF v_seg_count < 1 THEN RAISE EXCEPTION 'WHEEL_NOT_READY'; END IF;

  FOR i IN 0..v_seg_count - 1 LOOP
    v_seg := v_segments -> i;
    v_weights := v_weights || ARRAY[coalesce((v_seg ->> 'weight')::numeric, 1)];
  END LOOP;

  v_idx := public.weighted_pick(v_weights);
  v_winner := v_segments -> v_idx;

  IF coalesce((v_winner ->> 'is_mystery')::boolean, false) THEN
    SELECT e.slug INTO v_mystery_slug
    FROM public.eligible_category_rows(v_room.id) e
    WHERE NOT (
      e.slug IN (
        SELECT (s ->> 'slug')
        FROM jsonb_array_elements(v_segments) s
        WHERE coalesce((s ->> 'is_mystery')::boolean, false) = false
      )
    )
    ORDER BY random()
    LIMIT 1;

    IF v_mystery_slug IS NULL THEN
      -- fallback: pick any eligible
      SELECT e.slug INTO v_mystery_slug FROM public.eligible_category_rows(v_room.id) e ORDER BY random() LIMIT 1;
    END IF;

    SELECT jsonb_build_object(
      'index', v_idx,
      'slug', e.slug,
      'name', e.name,
      'emoji', e.emoji,
      'accent', e.accent,
      'objective', e.objective,
      'is_mystery', true
    ) INTO v_winner
    FROM public.eligible_category_rows(v_room.id) e
    WHERE e.slug = v_mystery_slug;
  END IF;

  v_slice_deg := 360.0 / v_seg_count;
  -- Pointer at top; rotate so segment center lands under pointer.
  v_rotation := (360 * 6) + (360 - ((v_idx + 0.5) * v_slice_deg));

  UPDATE rounds SET
    spin_started_at = now(),
    spin_duration_ms = v_duration,
    target_rotation_deg = v_rotation,
    winning_segment_index = v_idx,
    selected_category_slug = v_winner ->> 'slug',
    selected_category_id = (SELECT id FROM categories WHERE slug = v_winner ->> 'slug' LIMIT 1),
    was_mystery_slice = coalesce((v_winner ->> 'is_mystery')::boolean, false),
    wheel_payload = wheel_payload || jsonb_build_object('winner', v_winner)
  WHERE id = p_round_id
  RETURNING * INTO v_round;

  RETURN jsonb_build_object('round', to_jsonb(v_round), 'winner', v_winner);
END;
$$;

CREATE OR REPLACE FUNCTION public.finalize_wheel_reveal(p_round_id uuid)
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
  IF v_round.status <> 'wheel' THEN RAISE EXCEPTION 'WHEEL_NOT_READY'; END IF;
  IF v_round.spin_started_at IS NULL THEN RAISE EXCEPTION 'SPIN_NOT_STARTED'; END IF;
  IF now() < v_round.spin_started_at + make_interval(secs => ceil(coalesce(v_round.spin_duration_ms, 6000) / 1000.0)::int) THEN
    -- allow host slightly early after 90% of duration
    IF auth.uid() IS DISTINCT FROM (SELECT host_user_id FROM rooms WHERE id = v_round.room_id)
       OR now() < v_round.spin_started_at + make_interval(secs => 5) THEN
      RAISE EXCEPTION 'SPIN_IN_PROGRESS';
    END IF;
  END IF;

  SELECT * INTO v_room FROM rooms WHERE id = v_round.room_id FOR UPDATE;

  UPDATE rounds SET
    status = 'category_reveal',
    reveal_ends_at = now() + interval '3 seconds',
    phase_started_at = now(),
    phase_ends_at = now() + interval '3 seconds'
  WHERE id = p_round_id
  RETURNING * INTO v_round;

  UPDATE rooms SET status = 'category_reveal' WHERE id = v_room.id RETURNING * INTO v_room;

  RETURN jsonb_build_object('room', to_jsonb(v_room), 'round', to_jsonb(v_round));
END;
$$;

CREATE OR REPLACE FUNCTION public.cast_category_vote(p_round_id uuid, p_category_slug text)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_round rounds%ROWTYPE;
  v_player room_players%ROWTYPE;
  v_slug text;
  v_vote category_votes%ROWTYPE;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;
  v_slug := trim(lower(coalesce(p_category_slug, '')));

  SELECT * INTO v_round FROM rounds WHERE id = p_round_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROUND_NOT_FOUND'; END IF;
  IF v_round.status <> 'category_vote' THEN RAISE EXCEPTION 'VOTING_CLOSED'; END IF;

  IF NOT EXISTS (
    SELECT 1 FROM jsonb_array_elements(v_round.vote_options) o
    WHERE lower(o ->> 'slug') = v_slug
  ) AND (SELECT category_selection_mode FROM rooms WHERE id = v_round.room_id) = 'group_vote' THEN
    RAISE EXCEPTION 'INVALID_CATEGORY';
  END IF;

  SELECT * INTO v_player FROM room_players
  WHERE room_id = v_round.room_id AND user_id = v_uid
    AND is_removed = false AND intentionally_left = false;
  IF NOT FOUND THEN RAISE EXCEPTION 'NOT_A_MEMBER'; END IF;

  -- host_pick: only host may cast (acts as selection)
  IF (SELECT category_selection_mode FROM rooms WHERE id = v_round.room_id) = 'host_pick'
     AND (SELECT host_user_id FROM rooms WHERE id = v_round.room_id) <> v_uid THEN
    RAISE EXCEPTION 'HOST_ONLY';
  END IF;

  INSERT INTO category_votes (round_id, room_player_id, category_slug)
  VALUES (p_round_id, v_player.id, v_slug)
  ON CONFLICT (round_id, room_player_id) DO UPDATE
    SET category_slug = EXCLUDED.category_slug, updated_at = now()
  RETURNING * INTO v_vote;

  RETURN jsonb_build_object('vote', to_jsonb(v_vote));
END;
$$;

CREATE OR REPLACE FUNCTION public.finalize_category_votes(p_round_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_round rounds%ROWTYPE;
  v_room rooms%ROWTYPE;
  v_slug text;
  v_top_count integer;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'NOT_AUTHENTICATED'; END IF;
  SELECT * INTO v_round FROM rounds WHERE id = p_round_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ROUND_NOT_FOUND'; END IF;
  IF v_round.status <> 'category_vote' THEN RAISE EXCEPTION 'VOTING_CLOSED'; END IF;

  SELECT * INTO v_room FROM rooms WHERE id = v_round.room_id FOR UPDATE;
  IF v_room.host_user_id <> v_uid
     AND (v_round.phase_ends_at IS NULL OR now() < v_round.phase_ends_at) THEN
    RAISE EXCEPTION 'HOST_ONLY';
  END IF;

  IF v_room.category_selection_mode = 'host_pick' THEN
    SELECT category_slug INTO v_slug
    FROM category_votes
    WHERE round_id = p_round_id
    ORDER BY updated_at DESC
    LIMIT 1;
  ELSE
    SELECT max(c) INTO v_top_count FROM (
      SELECT count(*)::int AS c FROM category_votes WHERE round_id = p_round_id GROUP BY category_slug
    ) t;
    SELECT category_slug INTO v_slug
    FROM category_votes
    WHERE round_id = p_round_id
    GROUP BY category_slug
    HAVING count(*) = coalesce(v_top_count, 0)
    ORDER BY random()
    LIMIT 1;
  END IF;

  IF v_slug IS NULL THEN
    SELECT o ->> 'slug' INTO v_slug
    FROM jsonb_array_elements(v_round.vote_options) o
    ORDER BY random() LIMIT 1;
  END IF;
  IF v_slug IS NULL THEN RAISE EXCEPTION 'NO_ELIGIBLE_CATEGORIES'; END IF;

  UPDATE rounds SET
    selected_category_slug = v_slug,
    selected_category_id = (SELECT id FROM categories WHERE slug = v_slug LIMIT 1),
    was_mystery_slice = false,
    status = 'category_reveal',
    reveal_ends_at = now() + interval '3 seconds',
    phase_started_at = now(),
    phase_ends_at = now() + interval '3 seconds'
  WHERE id = p_round_id
  RETURNING * INTO v_round;

  UPDATE rooms SET status = 'category_reveal' WHERE id = v_room.id RETURNING * INTO v_room;
  RETURN jsonb_build_object('room', to_jsonb(v_room), 'round', to_jsonb(v_round));
END;
$$;

CREATE OR REPLACE FUNCTION public.begin_drafting(p_round_id uuid)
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
  IF v_round.status <> 'category_reveal' THEN RAISE EXCEPTION 'REVEAL_NOT_READY'; END IF;
  IF v_round.selected_category_slug IS NULL THEN RAISE EXCEPTION 'NO_CATEGORY_SELECTED'; END IF;

  SELECT * INTO v_room FROM rooms WHERE id = v_round.room_id FOR UPDATE;
  IF v_room.host_user_id <> v_uid
     AND (v_round.reveal_ends_at IS NULL OR now() < v_round.reveal_ends_at) THEN
    RAISE EXCEPTION 'HOST_ONLY';
  END IF;

  IF v_room.no_repeat_categories THEN
    UPDATE rooms SET
      used_category_slugs = array_append(used_category_slugs, v_round.selected_category_slug)
    WHERE id = v_room.id
      AND NOT (v_round.selected_category_slug = ANY (used_category_slugs));
  END IF;

  UPDATE rounds SET
    status = 'drafting',
    phase_started_at = now(),
    phase_ends_at = now() + make_interval(secs => v_room.draft_timer_seconds)
  WHERE id = p_round_id
  RETURNING * INTO v_round;

  UPDATE rooms SET status = 'drafting' WHERE id = v_room.id RETURNING * INTO v_room;

  RETURN jsonb_build_object(
    'room', to_jsonb(v_room),
    'round', to_jsonb(v_round),
    'draft_engine_ready', false,
    'message', 'Drafting state reached. Milestone 4 implements the $20 draft engine.'
  );
END;
$$;

GRANT EXECUTE ON FUNCTION public.get_round_state(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.nominate_category(uuid, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.close_nominations(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.spin_wheel(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.finalize_wheel_reveal(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.cast_category_vote(uuid, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.finalize_category_votes(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.begin_drafting(uuid) TO authenticated;

DO $$
BEGIN
  BEGIN ALTER PUBLICATION supabase_realtime ADD TABLE rounds; EXCEPTION WHEN duplicate_object THEN NULL; END;
  BEGIN ALTER PUBLICATION supabase_realtime ADD TABLE category_nominations; EXCEPTION WHEN duplicate_object THEN NULL; END;
  BEGIN ALTER PUBLICATION supabase_realtime ADD TABLE category_votes; EXCEPTION WHEN duplicate_object THEN NULL; END;
END $$;
