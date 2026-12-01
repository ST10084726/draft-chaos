/*
# Draft Chaos — run once after M1–M4 migrations (empty category_items fix)

Paste this entire file into the Supabase SQL Editor and Run.

What it does:
1. Enables Realtime publication + REPLICA IDENTITY FULL on game tables
2. Creates upsert_category_items_batch RPC so the app can push the item catalog

After this succeeds, in your project folder run:

  npm run seed:push
  npm run backend:check

Expect backend:check summary.items ≈ 1194 and playable_categories = 29.
*/

-- ---------------------------------------------------------------------------
-- Realtime
-- ---------------------------------------------------------------------------

DO $$
BEGIN
  BEGIN ALTER PUBLICATION supabase_realtime ADD TABLE rooms; EXCEPTION WHEN duplicate_object THEN NULL; END;
  BEGIN ALTER PUBLICATION supabase_realtime ADD TABLE room_players; EXCEPTION WHEN duplicate_object THEN NULL; END;
  BEGIN ALTER PUBLICATION supabase_realtime ADD TABLE rounds; EXCEPTION WHEN duplicate_object THEN NULL; END;
  BEGIN ALTER PUBLICATION supabase_realtime ADD TABLE category_nominations; EXCEPTION WHEN duplicate_object THEN NULL; END;
  BEGIN ALTER PUBLICATION supabase_realtime ADD TABLE category_votes; EXCEPTION WHEN duplicate_object THEN NULL; END;
  BEGIN ALTER PUBLICATION supabase_realtime ADD TABLE player_round_states; EXCEPTION WHEN duplicate_object THEN NULL; END;
  BEGIN ALTER PUBLICATION supabase_realtime ADD TABLE draft_picks; EXCEPTION WHEN duplicate_object THEN NULL; END;
  BEGIN ALTER PUBLICATION supabase_realtime ADD TABLE room_reactions; EXCEPTION WHEN duplicate_object THEN NULL; END;
END $$;

ALTER TABLE rooms REPLICA IDENTITY FULL;
ALTER TABLE room_players REPLICA IDENTITY FULL;
ALTER TABLE rounds REPLICA IDENTITY FULL;
ALTER TABLE category_nominations REPLICA IDENTITY FULL;
ALTER TABLE category_votes REPLICA IDENTITY FULL;
ALTER TABLE player_round_states REPLICA IDENTITY FULL;
ALTER TABLE draft_picks REPLICA IDENTITY FULL;
ALTER TABLE room_reactions REPLICA IDENTITY FULL;

-- ---------------------------------------------------------------------------
-- Catalog seed helper RPC (anon/authenticated clients call this via seed:push)
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.upsert_category_items_batch(p_rows jsonb)
RETURNS integer
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_count integer := 0;
BEGIN
  IF auth.uid() IS NULL THEN
    RAISE EXCEPTION 'NOT_AUTHENTICATED';
  END IF;

  INSERT INTO category_items (category_id, name, price, description, meme_tag, family)
  SELECT c.id,
         r->>'name',
         (r->>'price')::integer,
         coalesce(r->>'description', ''),
         r->>'meme_tag',
         NULLIF(r->>'family', '')
  FROM jsonb_array_elements(p_rows) r
  JOIN categories c ON c.slug = r->>'slug'
  ON CONFLICT (category_id, name) DO UPDATE SET
    price = EXCLUDED.price,
    description = EXCLUDED.description,
    meme_tag = EXCLUDED.meme_tag,
    family = EXCLUDED.family,
    is_active = true;

  GET DIAGNOSTICS v_count = ROW_COUNT;
  RETURN v_count;
END;
$$;

GRANT EXECUTE ON FUNCTION public.upsert_category_items_batch(jsonb) TO authenticated;

-- Verify realtime tables
SELECT tablename
FROM pg_publication_tables
WHERE pubname = 'supabase_realtime'
  AND tablename IN (
    'rooms', 'room_players', 'rounds',
    'category_nominations', 'category_votes',
    'player_round_states', 'draft_picks', 'room_reactions'
  )
ORDER BY tablename;
