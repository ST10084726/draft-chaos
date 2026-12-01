/*
# Enable Realtime publication for Draft Chaos tables

Run once in the Supabase SQL Editor if lobby/draft UIs do not live-update.
Safe to re-run (duplicate_object is ignored).
*/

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
  BEGIN ALTER PUBLICATION supabase_realtime ADD TABLE draft_votes; EXCEPTION WHEN duplicate_object THEN NULL; END;
  BEGIN ALTER PUBLICATION supabase_realtime ADD TABLE round_scores; EXCEPTION WHEN duplicate_object THEN NULL; END;
END $$;

-- Replica identity FULL helps filtered postgres_changes payloads
ALTER TABLE rooms REPLICA IDENTITY FULL;
ALTER TABLE room_players REPLICA IDENTITY FULL;
ALTER TABLE rounds REPLICA IDENTITY FULL;
ALTER TABLE category_nominations REPLICA IDENTITY FULL;
ALTER TABLE category_votes REPLICA IDENTITY FULL;
ALTER TABLE player_round_states REPLICA IDENTITY FULL;
ALTER TABLE draft_picks REPLICA IDENTITY FULL;
ALTER TABLE room_reactions REPLICA IDENTITY FULL;
ALTER TABLE draft_votes REPLICA IDENTITY FULL;
ALTER TABLE round_scores REPLICA IDENTITY FULL;

-- Verify
SELECT tablename
FROM pg_publication_tables
WHERE pubname = 'supabase_realtime'
  AND tablename IN (
    'rooms', 'room_players', 'rounds',
    'category_nominations', 'category_votes',
    'player_round_states', 'draft_picks', 'room_reactions',
    'draft_votes', 'round_scores'
  )
ORDER BY tablename;
