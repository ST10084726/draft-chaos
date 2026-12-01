/*
# Seed category catalog with all playable categories and items

1. Plain-English summary
   Populates the categories and category_items tables with the full Draft Chaos
   library (including Italian Brainrot). Prices are balanced $1–$10 so every
   category supports a valid five-item draft within a $20 budget.

2. Idempotency
   Categories are matched on slug; items on (category_id, name). Re-running this
   seed updates category metadata and inserts only missing items.
   No existing rows are deleted.

3. Images
   image_url / image_attribution are left NULL for now. The app uses deterministic
   SVG emoji/gradient fallbacks when artwork is missing or fails to load.

4. Security
   No policy changes. Table RLS and grants unchanged from schema migration.

5. Apply manually
   Do not auto-apply against remote environments. Review this file, then run it
   in the Supabase SQL editor or via an authenticated CLI migration workflow.
*/

-- Premier League Players
INSERT INTO categories (slug, name, description, objective, emoji, group_name, accent, memes, sort_order)
VALUES ('premier-league-players', 'Premier League Players', 'Build the ultimate EPL starting XI on a McDonald''s wage.', 'Build the ultimate Premier League starting XI.', '🏴󠁧󠁢󠁥󠁮󠁧󠁿', 'Football', 'lime', '["Bro is NOT cooking.","Let him cook.","Generational aura.","The group chat is investigating.","Absolute cinema."]'::jsonb, 0)
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  objective = EXCLUDED.objective,
  emoji = EXCLUDED.emoji,
  group_name = EXCLUDED.group_name,
  accent = EXCLUDED.accent,
  memes = EXCLUDED.memes,
  sort_order = EXCLUDED.sort_order;

-- Greatest Footballers of All Time
INSERT INTO categories (slug, name, description, objective, emoji, group_name, accent, memes, sort_order)
VALUES ('greatest-footballers', 'Greatest Footballers of All Time', 'The GOAT debate, settled by whoever has $20 and no shame.', 'Assemble the greatest team in football history.', '🐐', 'Football', 'grape', '["Bro is NOT cooking.","Let him cook.","Generational aura.","The group chat is investigating.","Absolute cinema."]'::jsonb, 1)
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  objective = EXCLUDED.objective,
  emoji = EXCLUDED.emoji,
  group_name = EXCLUDED.group_name,
  accent = EXCLUDED.accent,
  memes = EXCLUDED.memes,
  sort_order = EXCLUDED.sort_order;

-- Barclays Legends
INSERT INTO categories (slug, name, description, objective, emoji, group_name, accent, memes, sort_order)
VALUES ('barclays-legends', 'Barclays Legends', 'Where were you when the Barclays men were hitting worldies?', 'Build the greatest Golden Era squad.', '🇬🇧', 'Football', 'punch', '["Bro is NOT cooking.","Let him cook.","Generational aura.","The group chat is investigating.","Absolute cinema."]'::jsonb, 2)
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  objective = EXCLUDED.objective,
  emoji = EXCLUDED.emoji,
  group_name = EXCLUDED.group_name,
  accent = EXCLUDED.accent,
  memes = EXCLUDED.memes,
  sort_order = EXCLUDED.sort_order;

-- Female Celebrities
INSERT INTO categories (slug, name, description, objective, emoji, group_name, accent, memes, sort_order)
VALUES ('female-celebrities', 'Female Celebrities', 'Actors, icons and internet royalty across every generation.', 'Build the ultimate celebrity dinner party.', '🌟', 'Celebrities', 'punch', '["Bro has expensive taste.","The group chat is investigating.","Hollywood budget on minimum wage.","Generational aura.","Bro is living in a Netflix original."]'::jsonb, 3)
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  objective = EXCLUDED.objective,
  emoji = EXCLUDED.emoji,
  group_name = EXCLUDED.group_name,
  accent = EXCLUDED.accent,
  memes = EXCLUDED.memes,
  sort_order = EXCLUDED.sort_order;

-- Male Celebrities
INSERT INTO categories (slug, name, description, objective, emoji, group_name, accent, memes, sort_order)
VALUES ('male-celebrities', 'Male Celebrities', 'A-listers, icons and the internet''s favourite personalities.', 'Build the most iconic celebrity squad.', '🎬', 'Celebrities', 'grape', '["Bro has expensive taste.","The group chat is investigating.","Hollywood budget on minimum wage.","Generational aura.","Bro is living in a Netflix original."]'::jsonb, 4)
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  objective = EXCLUDED.objective,
  emoji = EXCLUDED.emoji,
  group_name = EXCLUDED.group_name,
  accent = EXCLUDED.accent,
  memes = EXCLUDED.memes,
  sort_order = EXCLUDED.sort_order;

-- Marvel Villains
INSERT INTO categories (slug, name, description, objective, emoji, group_name, accent, memes, sort_order)
VALUES ('marvel-villains', 'Marvel Villains', 'Infinity gauntlets, Doctor Doom and multiverse menace on a budget.', 'Assemble the ultimate Marvel supervillain alliance.', '😈', 'Entertainment', 'grape', '["Bro collected all the Infinity Stones.","The Avengers are unemployed.","Generational villain arc.","Thanos on a budget.","The multiverse is cooked."]'::jsonb, 5)
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  objective = EXCLUDED.objective,
  emoji = EXCLUDED.emoji,
  group_name = EXCLUDED.group_name,
  accent = EXCLUDED.accent,
  memes = EXCLUDED.memes,
  sort_order = EXCLUDED.sort_order;

-- Disney Characters
INSERT INTO categories (slug, name, description, objective, emoji, group_name, accent, memes, sort_order)
VALUES ('disney-characters', 'Disney Characters', 'Disney and Pixar legends, from brassiere debates to the feels.', 'Build the ultimate Disney crossover squad.', '🏰', 'Disney', 'grape', '["Childhood unlocked.","Disney adults have entered the chat.","Hakuna Matata, but financially.","Bro bought the entire Magic Kingdom.","Pixar-level emotional damage."]'::jsonb, 6)
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  objective = EXCLUDED.objective,
  emoji = EXCLUDED.emoji,
  group_name = EXCLUDED.group_name,
  accent = EXCLUDED.accent,
  memes = EXCLUDED.memes,
  sort_order = EXCLUDED.sort_order;

-- Disney Shows
INSERT INTO categories (slug, name, description, objective, emoji, group_name, accent, memes, sort_order)
VALUES ('disney-shows', 'Disney Shows', 'After-school Disney Channel royalty, exactly as you remember it.', 'Build the greatest nostalgic Disney television lineup.', '📺', 'Nostalgia', 'punch', '["Childhood memory unlocked.","Bro grew up with elite television.","Disney Channel after school was undefeated.","The nostalgia is carrying.","They don''t make shows like this anymore."]'::jsonb, 7)
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  objective = EXCLUDED.objective,
  emoji = EXCLUDED.emoji,
  group_name = EXCLUDED.group_name,
  accent = EXCLUDED.accent,
  memes = EXCLUDED.memes,
  sort_order = EXCLUDED.sort_order;

-- Childhood Crushes
INSERT INTO categories (slug, name, description, objective, emoji, group_name, accent, memes, sort_order)
VALUES ('childhood-crushes', 'Childhood Crushes', 'Adult fictional characters and celebrities from the nostalgic hall of fame.', 'Build the ultimate nostalgic crush lineup.', '💘', 'Nostalgia', 'punch', '["The childhood lore has been revealed.","Bro has a type.","The group chat is taking notes.","This explains everything.","Generational nostalgia.","Bro never moved on."]'::jsonb, 8)
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  objective = EXCLUDED.objective,
  emoji = EXCLUDED.emoji,
  group_name = EXCLUDED.group_name,
  accent = EXCLUDED.accent,
  memes = EXCLUDED.memes,
  sort_order = EXCLUDED.sort_order;

-- Fictional Villains
INSERT INTO categories (slug, name, description, objective, emoji, group_name, accent, memes, sort_order)
VALUES ('fictional-villains', 'Fictional Villains', 'Movie, TV, anime and gaming villains assembled for maximum menace.', 'Assemble a villain squad capable of taking over the fictional universe.', '🃏', 'Entertainment', 'lime', '["Bro is assembling the final bosses.","The villain arc is complete.","Humanity is cooked.","Morally questionable draft.","The heroes are filing for unemployment."]'::jsonb, 9)
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  objective = EXCLUDED.objective,
  emoji = EXCLUDED.emoji,
  group_name = EXCLUDED.group_name,
  accent = EXCLUDED.accent,
  memes = EXCLUDED.memes,
  sort_order = EXCLUDED.sort_order;

-- Cartoon Characters
INSERT INTO categories (slug, name, description, objective, emoji, group_name, accent, memes, sort_order)
VALUES ('cartoon-characters', 'Cartoon Characters', 'Cartoon Network, Nickelodeon, Disney and DreamWorks crossover icons.', 'Create the greatest cartoon crossover squad.', '🎨', 'Animation', 'grape', '["Saturday morning nostalgia.","Cartoon Network carried childhood.","Bro has elite cartoon knowledge.","The crossover nobody asked for.","Absolute animated cinema."]'::jsonb, 10)
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  objective = EXCLUDED.objective,
  emoji = EXCLUDED.emoji,
  group_name = EXCLUDED.group_name,
  accent = EXCLUDED.accent,
  memes = EXCLUDED.memes,
  sort_order = EXCLUDED.sort_order;

-- Anime Characters
INSERT INTO categories (slug, name, description, objective, emoji, group_name, accent, memes, sort_order)
VALUES ('anime-characters', 'Anime Characters', 'Power-scaling arguments guaranteed to ruin at least one friendship.', 'Recruit the strongest anime squad.', '⚡', 'Anime', 'grape', '["Bro is NOT cooking.","Let him cook.","Generational aura.","The group chat is investigating.","Absolute cinema."]'::jsonb, 11)
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  objective = EXCLUDED.objective,
  emoji = EXCLUDED.emoji,
  group_name = EXCLUDED.group_name,
  accent = EXCLUDED.accent,
  memes = EXCLUDED.memes,
  sort_order = EXCLUDED.sort_order;

-- Waifus
INSERT INTO categories (slug, name, description, objective, emoji, group_name, accent, memes, sort_order)
VALUES ('waifus', 'Waifus', 'Adult anime and gaming heroines for the certified men of culture.', 'Build your ultimate anime dream team.', '🌸', 'Anime', 'punch', '["The Discord moderator has spoken.","Bro has watched every season.","Certified anime protagonist.","The anime arc begins.","Delusion level: maximum."]'::jsonb, 12)
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  objective = EXCLUDED.objective,
  emoji = EXCLUDED.emoji,
  group_name = EXCLUDED.group_name,
  accent = EXCLUDED.accent,
  memes = EXCLUDED.memes,
  sort_order = EXCLUDED.sort_order;

-- Dragon Ball Z Characters
INSERT INTO categories (slug, name, description, objective, emoji, group_name, accent, memes, sort_order)
VALUES ('dragon-ball-z-characters', 'Dragon Ball Z Characters', 'Heroes, villains and transformations. Charging up takes five episodes.', 'Assemble a team to save the universe.', '🐉', 'Anime', 'lime', '["It''s over 9000!","Bro needs another transformation.","The power scaling is criminal.","Yamcha catching strays again.","Five episodes of charging incoming."]'::jsonb, 13)
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  objective = EXCLUDED.objective,
  emoji = EXCLUDED.emoji,
  group_name = EXCLUDED.group_name,
  accent = EXCLUDED.accent,
  memes = EXCLUDED.memes,
  sort_order = EXCLUDED.sort_order;

-- Video Game Characters
INSERT INTO categories (slug, name, description, objective, emoji, group_name, accent, memes, sort_order)
VALUES ('video-game-characters', 'Video Game Characters', 'Press start on the most cracked roster your friends allow.', 'Build the ultimate crossover gaming squad.', '🎮', 'Gaming', 'lime', '["Bro is NOT cooking.","Let him cook.","Generational aura.","The group chat is investigating.","Absolute cinema."]'::jsonb, 14)
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  objective = EXCLUDED.objective,
  emoji = EXCLUDED.emoji,
  group_name = EXCLUDED.group_name,
  accent = EXCLUDED.accent,
  memes = EXCLUDED.memes,
  sort_order = EXCLUDED.sort_order;

-- GTA Women
INSERT INTO categories (slug, name, description, objective, emoji, group_name, accent, memes, sort_order)
VALUES ('gta-women', 'GTA Women', 'Los Santos ladies across the whole Grand Theft Auto saga.', 'Assemble the ultimate Los Santos heist crew.', '🌴', 'Gaming', 'grape', '["Wasted.","Five-star wanted level.","Lester is calling.","Most financially responsible GTA player.","Bro is planning the next heist."]'::jsonb, 15)
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  objective = EXCLUDED.objective,
  emoji = EXCLUDED.emoji,
  group_name = EXCLUDED.group_name,
  accent = EXCLUDED.accent,
  memes = EXCLUDED.memes,
  sort_order = EXCLUDED.sort_order;

-- Tekken Characters
INSERT INTO categories (slug, name, description, objective, emoji, group_name, accent, memes, sort_order)
VALUES ('tekken-characters', 'Tekken Characters', 'Kazama drama, Mishima chaos and one very angry bear.', 'Build an unbeatable fighting squad.', '🥊', 'Gaming', 'lime', '["Bro only knows one combo.","EWGF merchant.","Button mashing detected.","Ranked anxiety activated.","The Mishima family drama continues."]'::jsonb, 16)
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  objective = EXCLUDED.objective,
  emoji = EXCLUDED.emoji,
  group_name = EXCLUDED.group_name,
  accent = EXCLUDED.accent,
  memes = EXCLUDED.memes,
  sort_order = EXCLUDED.sort_order;

-- WWE Wrestlers
INSERT INTO categories (slug, name, description, objective, emoji, group_name, accent, memes, sort_order)
VALUES ('wwe-wrestlers', 'WWE Wrestlers', 'Legends and modern main-eventers. Steel chair sold separately.', 'Build the greatest wrestling faction.', '🪑', 'Wrestling', 'punch', '["You can''t see me.","Bro booked WrestleMania.","The Tribal Chief has arrived.","Absolute wrestling cinema.","This draft needs a steel chair."]'::jsonb, 17)
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  objective = EXCLUDED.objective,
  emoji = EXCLUDED.emoji,
  group_name = EXCLUDED.group_name,
  accent = EXCLUDED.accent,
  memes = EXCLUDED.memes,
  sort_order = EXCLUDED.sort_order;

-- Famous Singers & Artists
INSERT INTO categories (slug, name, description, objective, emoji, group_name, accent, memes, sort_order)
VALUES ('singers-artists', 'Famous Singers & Artists', 'Global icons and African stars for the ultimate festival lineup.', 'Create the ultimate music festival lineup.', '🎤', 'Music', 'grape', '["Spotify Wrapped is looking suspicious.","Bro booked the entire festival.","Grammy-level cooking.","Certified aux cord privileges.","The world tour has been cancelled."]'::jsonb, 18)
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  objective = EXCLUDED.objective,
  emoji = EXCLUDED.emoji,
  group_name = EXCLUDED.group_name,
  accent = EXCLUDED.accent,
  memes = EXCLUDED.memes,
  sort_order = EXCLUDED.sort_order;

-- Fast Food
INSERT INTO categories (slug, name, description, objective, emoji, group_name, accent, memes, sort_order)
VALUES ('fast-food', 'Fast Food', 'Build a cheat day that would concern a cardiologist.', 'Order the most legendary cheat meal.', '🍔', 'Food', 'punch', '["Bro is NOT cooking.","Let him cook.","Generational aura.","The group chat is investigating.","Absolute cinema."]'::jsonb, 19)
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  objective = EXCLUDED.objective,
  emoji = EXCLUDED.emoji,
  group_name = EXCLUDED.group_name,
  accent = EXCLUDED.accent,
  memes = EXCLUDED.memes,
  sort_order = EXCLUDED.sort_order;

-- Snacks
INSERT INTO categories (slug, name, description, objective, emoji, group_name, accent, memes, sort_order)
VALUES ('snacks', 'Snacks', 'The 3am pantry raid starter pack.', 'Build the ultimate movie-night snack table.', '🍿', 'Food', 'lime', '["Bro is NOT cooking.","Let him cook.","Generational aura.","The group chat is investigating.","Absolute cinema."]'::jsonb, 20)
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  objective = EXCLUDED.objective,
  emoji = EXCLUDED.emoji,
  group_name = EXCLUDED.group_name,
  accent = EXCLUDED.accent,
  memes = EXCLUDED.memes,
  sort_order = EXCLUDED.sort_order;

-- Internet Memes
INSERT INTO categories (slug, name, description, objective, emoji, group_name, accent, memes, sort_order)
VALUES ('internet-memes', 'Internet Memes', 'The hall of fame of content that raised a generation.', 'Curate the funniest meme hall of fame.', '🧠', 'Memes & Brainrot', 'grape', '["Bro is NOT cooking.","Let him cook.","Generational aura.","The group chat is investigating.","Absolute cinema."]'::jsonb, 21)
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  objective = EXCLUDED.objective,
  emoji = EXCLUDED.emoji,
  group_name = EXCLUDED.group_name,
  accent = EXCLUDED.accent,
  memes = EXCLUDED.memes,
  sort_order = EXCLUDED.sort_order;

-- TikTok Brainrot
INSERT INTO categories (slug, name, description, objective, emoji, group_name, accent, memes, sort_order)
VALUES ('tiktok-brainrot', 'TikTok Brainrot', 'Your attention span called. It is not coming back.', 'Assemble the most unhinged brainrot lineup.', '📱', 'Memes & Brainrot', 'punch', '["Bro is NOT cooking.","Let him cook.","Generational aura.","The group chat is investigating.","Absolute cinema."]'::jsonb, 22)
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  objective = EXCLUDED.objective,
  emoji = EXCLUDED.emoji,
  group_name = EXCLUDED.group_name,
  accent = EXCLUDED.accent,
  memes = EXCLUDED.memes,
  sort_order = EXCLUDED.sort_order;

-- Italian Brainrot
INSERT INTO categories (slug, name, description, objective, emoji, group_name, accent, memes, sort_order)
VALUES ('italian-brainrot', 'Italian Brainrot', 'Tralalero, Bombardiro and the whole absurd Italian AI menagerie.', 'Assemble the most unhinged Italian brainrot zoo.', '🇮🇹', 'Memes & Brainrot', 'lime', '["Tralalero Tralala.","Bombardiro has entered the chat.","This draft speaks fluent nonsense.","Certified Italian brainrot merchant.","The zoo is cooked."]'::jsonb, 23)
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  objective = EXCLUDED.objective,
  emoji = EXCLUDED.emoji,
  group_name = EXCLUDED.group_name,
  accent = EXCLUDED.accent,
  memes = EXCLUDED.memes,
  sort_order = EXCLUDED.sort_order;

-- Superpowers
INSERT INTO categories (slug, name, description, objective, emoji, group_name, accent, memes, sort_order)
VALUES ('superpowers', 'Superpowers', 'You get $20 and one shot to become a god.', 'Assemble the most overpowered ability loadout.', '✨', 'Random & Chaotic', 'grape', '["Bro is NOT cooking.","Let him cook.","Generational aura.","The group chat is investigating.","Absolute cinema."]'::jsonb, 24)
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  objective = EXCLUDED.objective,
  emoji = EXCLUDED.emoji,
  group_name = EXCLUDED.group_name,
  accent = EXCLUDED.accent,
  memes = EXCLUDED.memes,
  sort_order = EXCLUDED.sort_order;

-- Dream Garage
INSERT INTO categories (slug, name, description, objective, emoji, group_name, accent, memes, sort_order)
VALUES ('dream-garage', 'Dream Garage', 'Five parking bays, $20, and absolutely terrible decision making.', 'Fill the ultimate five-bay dream garage.', '🏎️', 'Random & Chaotic', 'lime', '["Bro is NOT cooking.","Let him cook.","Generational aura.","The group chat is investigating.","Absolute cinema."]'::jsonb, 25)
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  objective = EXCLUDED.objective,
  emoji = EXCLUDED.emoji,
  group_name = EXCLUDED.group_name,
  accent = EXCLUDED.accent,
  memes = EXCLUDED.memes,
  sort_order = EXCLUDED.sort_order;

-- South African Food
INSERT INTO categories (slug, name, description, objective, emoji, group_name, accent, memes, sort_order)
VALUES ('south-african-food', 'South African Food', 'From kota to braai — build the ultimate local plate.', 'Build the ultimate South African feast.', '🇿🇦', 'South African', 'lime', '["Bro is NOT cooking.","Let him cook.","Generational aura.","The group chat is investigating.","Absolute cinema."]'::jsonb, 26)
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  objective = EXCLUDED.objective,
  emoji = EXCLUDED.emoji,
  group_name = EXCLUDED.group_name,
  accent = EXCLUDED.accent,
  memes = EXCLUDED.memes,
  sort_order = EXCLUDED.sort_order;

-- PSL Legends
INSERT INTO categories (slug, name, description, objective, emoji, group_name, accent, memes, sort_order)
VALUES ('psl-legends', 'PSL Legends', 'Premier Soccer League icons for the true local ball knowledge.', 'Assemble the greatest PSL XI of all time.', '⚽', 'South African', 'punch', '["Bro is NOT cooking.","Let him cook.","Generational aura.","The group chat is investigating.","Absolute cinema."]'::jsonb, 27)
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  objective = EXCLUDED.objective,
  emoji = EXCLUDED.emoji,
  group_name = EXCLUDED.group_name,
  accent = EXCLUDED.accent,
  memes = EXCLUDED.memes,
  sort_order = EXCLUDED.sort_order;

-- South African Slang
INSERT INTO categories (slug, name, description, objective, emoji, group_name, accent, memes, sort_order)
VALUES ('south-african-slang', 'South African Slang', 'Howzit sharp sharp build the most lekker lineup.', 'Compile the most lekker slang dictionary.', '🗣️', 'South African', 'grape', '["Bro is NOT cooking.","Let him cook.","Generational aura.","The group chat is investigating.","Absolute cinema."]'::jsonb, 28)
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  objective = EXCLUDED.objective,
  emoji = EXCLUDED.emoji,
  group_name = EXCLUDED.group_name,
  accent = EXCLUDED.accent,
  memes = EXCLUDED.memes,
  sort_order = EXCLUDED.sort_order;


/*
# Seed category items (part 1 of 2)

Idempotent continuation: upserts category_items rows.
Matches on (category_id, name).
*/

INSERT INTO category_items (category_id, name, price, description, meme_tag, family)
SELECT c.id, v.name, v.price, v.description, v.meme_tag, v.family
FROM (VALUES
  ('premier-league-players', 'Erling Haaland', 10, 'Erling Haaland — a draft-board staple from the Premier League Players pool.', 'main-character', NULL),
  ('premier-league-players', 'Mohamed Salah', 9, 'Mohamed Salah — a draft-board staple from the Premier League Players pool.', 'certified', NULL),
  ('premier-league-players', 'Kevin De Bruyne', 9, 'Kevin De Bruyne — a draft-board staple from the Premier League Players pool.', 'certified', NULL),
  ('premier-league-players', 'Bukayo Saka', 1, 'Bukayo Saka — a draft-board staple from the Premier League Players pool.', 'thief', NULL),
  ('premier-league-players', 'Martin Ødegaard', 1, 'Martin Ødegaard — a draft-board staple from the Premier League Players pool.', 'thief', NULL),
  ('premier-league-players', 'Cole Palmer', 3, 'Cole Palmer — a draft-board staple from the Premier League Players pool.', 'chaotic', NULL),
  ('premier-league-players', 'Virgil van Dijk', 1, 'Virgil van Dijk — a draft-board staple from the Premier League Players pool.', 'thief', NULL),
  ('premier-league-players', 'Rodri', 3, 'Rodri — a draft-board staple from the Premier League Players pool.', 'chaotic', NULL),
  ('premier-league-players', 'Phil Foden', 1, 'Phil Foden — a draft-board staple from the Premier League Players pool.', 'thief', NULL),
  ('premier-league-players', 'Declan Rice', 4, 'Declan Rice — a draft-board staple from the Premier League Players pool.', 'solid-value', NULL),
  ('premier-league-players', 'Bruno Fernandes', 1, 'Bruno Fernandes — a draft-board staple from the Premier League Players pool.', 'thief', NULL),
  ('premier-league-players', 'Marcus Rashford', 8, 'Marcus Rashford — a draft-board staple from the Premier League Players pool.', 'fan-favourite', NULL),
  ('premier-league-players', 'Son Heung-min', 5, 'Son Heung-min — a draft-board staple from the Premier League Players pool.', 'wildcard', NULL),
  ('premier-league-players', 'James Maddison', 7, 'James Maddison — a draft-board staple from the Premier League Players pool.', 'sleeper', NULL),
  ('premier-league-players', 'Alexander Isak', 5, 'Alexander Isak — a draft-board staple from the Premier League Players pool.', 'wildcard', NULL),
  ('premier-league-players', 'Anthony Gordon', 6, 'Anthony Gordon — a draft-board staple from the Premier League Players pool.', 'underrated', NULL),
  ('premier-league-players', 'William Saliba', 1, 'William Saliba — a draft-board staple from the Premier League Players pool.', 'thief', NULL),
  ('premier-league-players', 'Gabriel Magalhães', 4, 'Gabriel Magalhães — a draft-board staple from the Premier League Players pool.', 'solid-value', NULL),
  ('premier-league-players', 'Alisson Becker', 4, 'Alisson Becker — a draft-board staple from the Premier League Players pool.', 'solid-value', NULL),
  ('premier-league-players', 'Bernd Leno', 2, 'Bernd Leno — a draft-board staple from the Premier League Players pool.', 'snipe', NULL),
  ('premier-league-players', 'Ollie Watkins', 3, 'Ollie Watkins — a draft-board staple from the Premier League Players pool.', 'chaotic', NULL),
  ('premier-league-players', 'Dominic Solanke', 5, 'Dominic Solanke — a draft-board staple from the Premier League Players pool.', 'wildcard', NULL),
  ('premier-league-players', 'Chris Wood', 10, 'Chris Wood — a draft-board staple from the Premier League Players pool.', 'main-character', NULL),
  ('premier-league-players', 'Morgan Gibbs-White', 2, 'Morgan Gibbs-White — a draft-board staple from the Premier League Players pool.', 'snipe', NULL),
  ('premier-league-players', 'Antoine Semenyo', 3, 'Antoine Semenyo — a draft-board staple from the Premier League Players pool.', 'chaotic', NULL),
  ('premier-league-players', 'Bryan Mbeumo', 7, 'Bryan Mbeumo — a draft-board staple from the Premier League Players pool.', 'sleeper', NULL),
  ('premier-league-players', 'João Pedro', 1, 'João Pedro — a draft-board staple from the Premier League Players pool.', 'thief', NULL),
  ('premier-league-players', 'Kaoru Mitoma', 6, 'Kaoru Mitoma — a draft-board staple from the Premier League Players pool.', 'underrated', NULL),
  ('premier-league-players', 'Antonee Robinson', 3, 'Antonee Robinson — a draft-board staple from the Premier League Players pool.', 'chaotic', NULL),
  ('premier-league-players', 'Daniel Muñoz', 1, 'Daniel Muñoz — a draft-board staple from the Premier League Players pool.', 'thief', NULL),
  ('premier-league-players', 'Ezri Konsa', 5, 'Ezri Konsa — a draft-board staple from the Premier League Players pool.', 'wildcard', NULL),
  ('premier-league-players', 'Adam Wharton', 8, 'Adam Wharton — a draft-board staple from the Premier League Players pool.', 'fan-favourite', NULL),
  ('premier-league-players', 'Andrey Santos', 7, 'Andrey Santos — a draft-board staple from the Premier League Players pool.', 'sleeper', NULL),
  ('premier-league-players', 'Elliot Anderson', 7, 'Elliot Anderson — a draft-board staple from the Premier League Players pool.', 'sleeper', NULL),
  ('premier-league-players', 'Dean Huijsen', 6, 'Dean Huijsen — a draft-board staple from the Premier League Players pool.', 'underrated', NULL),
  ('greatest-footballers', 'Lionel Messi', 10, 'Lionel Messi — a draft-board staple from the Greatest Footballers of All Time pool.', 'main-character', NULL),
  ('greatest-footballers', 'Cristiano Ronaldo', 10, 'Cristiano Ronaldo — a draft-board staple from the Greatest Footballers of All Time pool.', 'main-character', NULL),
  ('greatest-footballers', 'Pelé', 10, 'Pelé — a draft-board staple from the Greatest Footballers of All Time pool.', 'main-character', NULL),
  ('greatest-footballers', 'Diego Maradona', 9, 'Diego Maradona — a draft-board staple from the Greatest Footballers of All Time pool.', 'certified', NULL),
  ('greatest-footballers', 'Johan Cruyff', 6, 'Johan Cruyff — a draft-board staple from the Greatest Footballers of All Time pool.', 'underrated', NULL),
  ('greatest-footballers', 'Franz Beckenbauer', 1, 'Franz Beckenbauer — a draft-board staple from the Greatest Footballers of All Time pool.', 'thief', NULL),
  ('greatest-footballers', 'Zinedine Zidane', 1, 'Zinedine Zidane — a draft-board staple from the Greatest Footballers of All Time pool.', 'thief', NULL),
  ('greatest-footballers', 'Ronaldo Nazário', 1, 'Ronaldo Nazário — a draft-board staple from the Greatest Footballers of All Time pool.', 'thief', NULL),
  ('greatest-footballers', 'Ronaldinho', 8, 'Ronaldinho — a draft-board staple from the Greatest Footballers of All Time pool.', 'fan-favourite', NULL),
  ('greatest-footballers', 'Michel Platini', 1, 'Michel Platini — a draft-board staple from the Greatest Footballers of All Time pool.', 'thief', NULL),
  ('greatest-footballers', 'Alfredo Di Stéfano', 6, 'Alfredo Di Stéfano — a draft-board staple from the Greatest Footballers of All Time pool.', 'underrated', NULL),
  ('greatest-footballers', 'Garrincha', 4, 'Garrincha — a draft-board staple from the Greatest Footballers of All Time pool.', 'solid-value', NULL),
  ('greatest-footballers', 'Ferenc Puskás', 8, 'Ferenc Puskás — a draft-board staple from the Greatest Footballers of All Time pool.', 'fan-favourite', NULL),
  ('greatest-footballers', 'Eusébio', 8, 'Eusébio — a draft-board staple from the Greatest Footballers of All Time pool.', 'fan-favourite', NULL),
  ('greatest-footballers', 'Paolo Maldini', 2, 'Paolo Maldini — a draft-board staple from the Greatest Footballers of All Time pool.', 'snipe', NULL),
  ('greatest-footballers', 'Franco Baresi', 1, 'Franco Baresi — a draft-board staple from the Greatest Footballers of All Time pool.', 'thief', NULL),
  ('greatest-footballers', 'Cafu', 9, 'Cafu — a draft-board staple from the Greatest Footballers of All Time pool.', 'certified', NULL),
  ('greatest-footballers', 'Roberto Carlos', 7, 'Roberto Carlos — a draft-board staple from the Greatest Footballers of All Time pool.', 'sleeper', NULL),
  ('greatest-footballers', 'Marco van Basten', 1, 'Marco van Basten — a draft-board staple from the Greatest Footballers of All Time pool.', 'thief', NULL),
  ('greatest-footballers', 'George Best', 5, 'George Best — a draft-board staple from the Greatest Footballers of All Time pool.', 'wildcard', NULL),
  ('greatest-footballers', 'Bobby Charlton', 2, 'Bobby Charlton — a draft-board staple from the Greatest Footballers of All Time pool.', 'snipe', NULL),
  ('greatest-footballers', 'Xavi', 1, 'Xavi — a draft-board staple from the Greatest Footballers of All Time pool.', 'thief', NULL),
  ('greatest-footballers', 'Andrés Iniesta', 5, 'Andrés Iniesta — a draft-board staple from the Greatest Footballers of All Time pool.', 'wildcard', NULL),
  ('greatest-footballers', 'Sergio Ramos', 5, 'Sergio Ramos — a draft-board staple from the Greatest Footballers of All Time pool.', 'wildcard', NULL),
  ('greatest-footballers', 'Fabio Cannavaro', 5, 'Fabio Cannavaro — a draft-board staple from the Greatest Footballers of All Time pool.', 'wildcard', NULL),
  ('greatest-footballers', 'Gianluigi Buffon', 2, 'Gianluigi Buffon — a draft-board staple from the Greatest Footballers of All Time pool.', 'snipe', NULL),
  ('greatest-footballers', 'Iker Casillas', 7, 'Iker Casillas — a draft-board staple from the Greatest Footballers of All Time pool.', 'sleeper', NULL),
  ('greatest-footballers', 'Lev Yashin', 4, 'Lev Yashin — a draft-board staple from the Greatest Footballers of All Time pool.', 'solid-value', NULL),
  ('greatest-footballers', 'Thierry Henry', 5, 'Thierry Henry — a draft-board staple from the Greatest Footballers of All Time pool.', 'wildcard', NULL),
  ('greatest-footballers', 'Rivaldo', 2, 'Rivaldo — a draft-board staple from the Greatest Footballers of All Time pool.', 'snipe', NULL),
  ('greatest-footballers', 'Kaká', 3, 'Kaká — a draft-board staple from the Greatest Footballers of All Time pool.', 'chaotic', NULL),
  ('greatest-footballers', 'Luka Modrić', 5, 'Luka Modrić — a draft-board staple from the Greatest Footballers of All Time pool.', 'wildcard', NULL),
  ('greatest-footballers', 'Karim Benzema', 3, 'Karim Benzema — a draft-board staple from the Greatest Footballers of All Time pool.', 'chaotic', NULL),
  ('greatest-footballers', 'Robert Lewandowski', 1, 'Robert Lewandowski — a draft-board staple from the Greatest Footballers of All Time pool.', 'thief', NULL),
  ('greatest-footballers', 'Neymar Jr', 3, 'Neymar Jr — a draft-board staple from the Greatest Footballers of All Time pool.', 'chaotic', NULL),
  ('barclays-legends', 'Didier Drogba', 5, 'Didier Drogba — a draft-board staple from the Barclays Legends pool.', 'wildcard', NULL),
  ('barclays-legends', 'Frank Lampard', 4, 'Frank Lampard — a draft-board staple from the Barclays Legends pool.', 'solid-value', NULL),
  ('barclays-legends', 'Steven Gerrard', 1, 'Steven Gerrard — a draft-board staple from the Barclays Legends pool.', 'thief', NULL),
  ('barclays-legends', 'Thierry Henry', 7, 'Thierry Henry — a draft-board staple from the Barclays Legends pool.', 'sleeper', NULL),
  ('barclays-legends', 'Wayne Rooney', 6, 'Wayne Rooney — a draft-board staple from the Barclays Legends pool.', 'underrated', NULL),
  ('barclays-legends', 'Cristiano Ronaldo (Man United)', 1, 'Cristiano Ronaldo (Man United) — a draft-board staple from the Barclays Legends pool.', 'thief', NULL),
  ('barclays-legends', 'Carlos Tevez', 3, 'Carlos Tevez — a draft-board staple from the Barclays Legends pool.', 'chaotic', NULL),
  ('barclays-legends', 'Emmanuel Adebayor', 1, 'Emmanuel Adebayor — a draft-board staple from the Barclays Legends pool.', 'thief', NULL),
  ('barclays-legends', 'Sergio Agüero', 4, 'Sergio Agüero — a draft-board staple from the Barclays Legends pool.', 'solid-value', NULL),
  ('barclays-legends', 'Yaya Touré', 4, 'Yaya Touré — a draft-board staple from the Barclays Legends pool.', 'solid-value', NULL),
  ('barclays-legends', 'David Silva', 6, 'David Silva — a draft-board staple from the Barclays Legends pool.', 'underrated', NULL),
  ('barclays-legends', 'Eden Hazard', 1, 'Eden Hazard — a draft-board staple from the Barclays Legends pool.', 'thief', NULL),
  ('barclays-legends', 'Luis Suárez', 2, 'Luis Suárez — a draft-board staple from the Barclays Legends pool.', 'snipe', NULL),
  ('barclays-legends', 'Robin van Persie', 1, 'Robin van Persie — a draft-board staple from the Barclays Legends pool.', 'thief', NULL),
  ('barclays-legends', 'Juan Mata', 7, 'Juan Mata — a draft-board staple from the Barclays Legends pool.', 'sleeper', NULL),
  ('barclays-legends', 'David Beckham', 5, 'David Beckham — a draft-board staple from the Barclays Legends pool.', 'wildcard', NULL),
  ('barclays-legends', 'Dennis Bergkamp', 10, 'Dennis Bergkamp — a draft-board staple from the Barclays Legends pool.', 'main-character', NULL),
  ('barclays-legends', 'Patrick Vieira', 1, 'Patrick Vieira — a draft-board staple from the Barclays Legends pool.', 'thief', NULL),
  ('barclays-legends', 'Ruud van Nistelrooy', 5, 'Ruud van Nistelrooy — a draft-board staple from the Barclays Legends pool.', 'wildcard', NULL),
  ('barclays-legends', 'Michael Essien', 3, 'Michael Essien — a draft-board staple from the Barclays Legends pool.', 'chaotic', NULL),
  ('barclays-legends', 'Claude Makélélé', 8, 'Claude Makélélé — a draft-board staple from the Barclays Legends pool.', 'fan-favourite', NULL),
  ('barclays-legends', 'Petr Čech', 2, 'Petr Čech — a draft-board staple from the Barclays Legends pool.', 'snipe', NULL),
  ('barclays-legends', 'Edwin van der Sar', 1, 'Edwin van der Sar — a draft-board staple from the Barclays Legends pool.', 'thief', NULL),
  ('barclays-legends', 'Nemanja Vidić', 2, 'Nemanja Vidić — a draft-board staple from the Barclays Legends pool.', 'snipe', NULL),
  ('barclays-legends', 'Rio Ferdinand', 7, 'Rio Ferdinand — a draft-board staple from the Barclays Legends pool.', 'sleeper', NULL),
  ('barclays-legends', 'John Terry', 9, 'John Terry — a draft-board staple from the Barclays Legends pool.', 'certified', NULL),
  ('barclays-legends', 'Ashley Cole', 9, 'Ashley Cole — a draft-board staple from the Barclays Legends pool.', 'certified', NULL),
  ('barclays-legends', 'Gary Neville', 5, 'Gary Neville — a draft-board staple from the Barclays Legends pool.', 'wildcard', NULL),
  ('barclays-legends', 'Jamie Carragher', 2, 'Jamie Carragher — a draft-board staple from the Barclays Legends pool.', 'snipe', NULL),
  ('barclays-legends', 'Sol Campbell', 1, 'Sol Campbell — a draft-board staple from the Barclays Legends pool.', 'thief', NULL),
  ('barclays-legends', 'Peter Crouch', 8, 'Peter Crouch — a draft-board staple from the Barclays Legends pool.', 'fan-favourite', NULL),
  ('barclays-legends', 'Emile Heskey', 7, 'Emile Heskey — a draft-board staple from the Barclays Legends pool.', 'sleeper', NULL),
  ('barclays-legends', 'Djibril Cissé', 5, 'Djibril Cissé — a draft-board staple from the Barclays Legends pool.', 'wildcard', NULL),
  ('barclays-legends', 'Benni McCarthy', 8, 'Benni McCarthy — a draft-board staple from the Barclays Legends pool.', 'fan-favourite', NULL),
  ('barclays-legends', 'Andy Carroll', 2, 'Andy Carroll — a draft-board staple from the Barclays Legends pool.', 'snipe', NULL),
  ('female-celebrities', 'Zendaya', 9, 'Zendaya — a draft-board staple from the Female Celebrities pool.', 'certified', NULL),
  ('female-celebrities', 'Sydney Sweeney', 3, 'Sydney Sweeney — a draft-board staple from the Female Celebrities pool.', 'chaotic', NULL),
  ('female-celebrities', 'Margot Robbie', 8, 'Margot Robbie — a draft-board staple from the Female Celebrities pool.', 'fan-favourite', NULL),
  ('female-celebrities', 'Ana de Armas', 1, 'Ana de Armas — a draft-board staple from the Female Celebrities pool.', 'thief', NULL),
  ('female-celebrities', 'Jenna Ortega', 8, 'Jenna Ortega — a draft-board staple from the Female Celebrities pool.', 'fan-favourite', NULL),
  ('female-celebrities', 'Megan Fox', 4, 'Megan Fox — a draft-board staple from the Female Celebrities pool.', 'solid-value', NULL),
  ('female-celebrities', 'Scarlett Johansson', 6, 'Scarlett Johansson — a draft-board staple from the Female Celebrities pool.', 'underrated', NULL),
  ('female-celebrities', 'Emma Watson', 1, 'Emma Watson — a draft-board staple from the Female Celebrities pool.', 'thief', NULL),
  ('female-celebrities', 'Gal Gadot', 7, 'Gal Gadot — a draft-board staple from the Female Celebrities pool.', 'sleeper', NULL),
  ('female-celebrities', 'Rihanna', 2, 'Rihanna — a draft-board staple from the Female Celebrities pool.', 'snipe', NULL),
  ('female-celebrities', 'Beyoncé', 9, 'Beyoncé — a draft-board staple from the Female Celebrities pool.', 'certified', NULL),
  ('female-celebrities', 'Jennifer Lawrence', 8, 'Jennifer Lawrence — a draft-board staple from the Female Celebrities pool.', 'fan-favourite', NULL),
  ('female-celebrities', 'Alexandra Daddario', 3, 'Alexandra Daddario — a draft-board staple from the Female Celebrities pool.', 'chaotic', NULL),
  ('female-celebrities', 'Elizabeth Olsen', 4, 'Elizabeth Olsen — a draft-board staple from the Female Celebrities pool.', 'solid-value', NULL),
  ('female-celebrities', 'Florence Pugh', 8, 'Florence Pugh — a draft-board staple from the Female Celebrities pool.', 'fan-favourite', NULL),
  ('female-celebrities', 'Anya Taylor-Joy', 9, 'Anya Taylor-Joy — a draft-board staple from the Female Celebrities pool.', 'certified', NULL),
  ('female-celebrities', 'Millie Bobby Brown', 1, 'Millie Bobby Brown — a draft-board staple from the Female Celebrities pool.', 'thief', NULL),
  ('female-celebrities', 'Anne Hathaway', 1, 'Anne Hathaway — a draft-board staple from the Female Celebrities pool.', 'thief', NULL),
  ('female-celebrities', 'Natalie Portman', 5, 'Natalie Portman — a draft-board staple from the Female Celebrities pool.', 'wildcard', NULL),
  ('female-celebrities', 'Angelina Jolie', 1, 'Angelina Jolie — a draft-board staple from the Female Celebrities pool.', 'thief', NULL),
  ('female-celebrities', 'Jennifer Aniston', 2, 'Jennifer Aniston — a draft-board staple from the Female Celebrities pool.', 'snipe', NULL),
  ('female-celebrities', 'Sandra Bullock', 6, 'Sandra Bullock — a draft-board staple from the Female Celebrities pool.', 'underrated', NULL),
  ('female-celebrities', 'Charlize Theron', 8, 'Charlize Theron — a draft-board staple from the Female Celebrities pool.', 'fan-favourite', NULL),
  ('female-celebrities', 'Keke Palmer', 4, 'Keke Palmer — a draft-board staple from the Female Celebrities pool.', 'solid-value', NULL),
  ('female-celebrities', 'Halle Bailey', 8, 'Halle Bailey — a draft-board staple from the Female Celebrities pool.', 'fan-favourite', NULL),
  ('female-celebrities', 'Lupita Nyong''o', 4, 'Lupita Nyong''o — a draft-board staple from the Female Celebrities pool.', 'solid-value', NULL),
  ('female-celebrities', 'Zoe Saldaña', 2, 'Zoe Saldaña — a draft-board staple from the Female Celebrities pool.', 'snipe', NULL),
  ('female-celebrities', 'Aubrey Plaza', 10, 'Aubrey Plaza — a draft-board staple from the Female Celebrities pool.', 'main-character', NULL),
  ('female-celebrities', 'Salma Hayek', 1, 'Salma Hayek — a draft-board staple from the Female Celebrities pool.', 'thief', NULL),
  ('female-celebrities', 'Penélope Cruz', 4, 'Penélope Cruz — a draft-board staple from the Female Celebrities pool.', 'solid-value', NULL),
  ('female-celebrities', 'Sofía Vergara', 1, 'Sofía Vergara — a draft-board staple from the Female Celebrities pool.', 'thief', NULL),
  ('female-celebrities', 'Emilia Clarke', 7, 'Emilia Clarke — a draft-board staple from the Female Celebrities pool.', 'sleeper', NULL),
  ('female-celebrities', 'Sophie Turner', 3, 'Sophie Turner — a draft-board staple from the Female Celebrities pool.', 'chaotic', NULL),
  ('female-celebrities', 'Kim Kardashian', 6, 'Kim Kardashian — a draft-board staple from the Female Celebrities pool.', 'underrated', NULL),
  ('female-celebrities', 'Kylie Jenner', 4, 'Kylie Jenner — a draft-board staple from the Female Celebrities pool.', 'solid-value', NULL),
  ('female-celebrities', 'Tyla', 5, 'Tyla — a draft-board staple from the Female Celebrities pool.', 'wildcard', NULL),
  ('female-celebrities', 'Thuso Mbedu', 3, 'Thuso Mbedu — a draft-board staple from the Female Celebrities pool.', 'chaotic', NULL),
  ('female-celebrities', 'Emma Stone', 2, 'Emma Stone — a draft-board staple from the Female Celebrities pool.', 'snipe', NULL),
  ('female-celebrities', 'Saoirse Ronan', 1, 'Saoirse Ronan — a draft-board staple from the Female Celebrities pool.', 'thief', NULL),
  ('female-celebrities', 'Hailee Steinfeld', 5, 'Hailee Steinfeld — a draft-board staple from the Female Celebrities pool.', 'wildcard', NULL),
  ('male-celebrities', 'Henry Cavill', 8, 'Henry Cavill — a draft-board staple from the Male Celebrities pool.', 'fan-favourite', NULL),
  ('male-celebrities', 'Ryan Gosling', 2, 'Ryan Gosling — a draft-board staple from the Male Celebrities pool.', 'snipe', NULL),
  ('male-celebrities', 'Ryan Reynolds', 8, 'Ryan Reynolds — a draft-board staple from the Male Celebrities pool.', 'fan-favourite', NULL),
  ('male-celebrities', 'Michael B. Jordan', 2, 'Michael B. Jordan — a draft-board staple from the Male Celebrities pool.', 'snipe', NULL),
  ('male-celebrities', 'Chris Hemsworth', 1, 'Chris Hemsworth — a draft-board staple from the Male Celebrities pool.', 'thief', NULL),
  ('male-celebrities', 'Chris Evans', 5, 'Chris Evans — a draft-board staple from the Male Celebrities pool.', 'wildcard', NULL),
  ('male-celebrities', 'Pedro Pascal', 1, 'Pedro Pascal — a draft-board staple from the Male Celebrities pool.', 'thief', NULL),
  ('male-celebrities', 'Brad Pitt', 10, 'Brad Pitt — a draft-board staple from the Male Celebrities pool.', 'main-character', NULL),
  ('male-celebrities', 'Leonardo DiCaprio', 5, 'Leonardo DiCaprio — a draft-board staple from the Male Celebrities pool.', 'wildcard', NULL),
  ('male-celebrities', 'Tom Hardy', 1, 'Tom Hardy — a draft-board staple from the Male Celebrities pool.', 'thief', NULL),
  ('male-celebrities', 'Cillian Murphy', 4, 'Cillian Murphy — a draft-board staple from the Male Celebrities pool.', 'solid-value', NULL),
  ('male-celebrities', 'Keanu Reeves', 8, 'Keanu Reeves — a draft-board staple from the Male Celebrities pool.', 'fan-favourite', NULL),
  ('male-celebrities', 'Idris Elba', 9, 'Idris Elba — a draft-board staple from the Male Celebrities pool.', 'certified', NULL),
  ('male-celebrities', 'Timothée Chalamet', 6, 'Timothée Chalamet — a draft-board staple from the Male Celebrities pool.', 'underrated', NULL),
  ('male-celebrities', 'Tom Holland', 8, 'Tom Holland — a draft-board staple from the Male Celebrities pool.', 'fan-favourite', NULL),
  ('male-celebrities', 'Jacob Elordi', 8, 'Jacob Elordi — a draft-board staple from the Male Celebrities pool.', 'fan-favourite', NULL),
  ('male-celebrities', 'Glen Powell', 5, 'Glen Powell — a draft-board staple from the Male Celebrities pool.', 'wildcard', NULL),
  ('male-celebrities', 'Austin Butler', 5, 'Austin Butler — a draft-board staple from the Male Celebrities pool.', 'wildcard', NULL),
  ('male-celebrities', 'Paul Mescal', 1, 'Paul Mescal — a draft-board staple from the Male Celebrities pool.', 'thief', NULL),
  ('male-celebrities', 'Dev Patel', 2, 'Dev Patel — a draft-board staple from the Male Celebrities pool.', 'snipe', NULL),
  ('male-celebrities', 'John Boyega', 8, 'John Boyega — a draft-board staple from the Male Celebrities pool.', 'fan-favourite', NULL),
  ('male-celebrities', 'Daniel Kaluuya', 6, 'Daniel Kaluuya — a draft-board staple from the Male Celebrities pool.', 'underrated', NULL),
  ('male-celebrities', 'LaKeith Stanfield', 8, 'LaKeith Stanfield — a draft-board staple from the Male Celebrities pool.', 'fan-favourite', NULL),
  ('male-celebrities', 'Donald Glover', 5, 'Donald Glover — a draft-board staple from the Male Celebrities pool.', 'wildcard', NULL),
  ('male-celebrities', 'Denzel Washington', 5, 'Denzel Washington — a draft-board staple from the Male Celebrities pool.', 'wildcard', NULL),
  ('male-celebrities', 'Will Smith', 1, 'Will Smith — a draft-board staple from the Male Celebrities pool.', 'thief', NULL),
  ('male-celebrities', 'Dwayne Johnson', 1, 'Dwayne Johnson — a draft-board staple from the Male Celebrities pool.', 'thief', NULL),
  ('male-celebrities', 'Jason Momoa', 1, 'Jason Momoa — a draft-board staple from the Male Celebrities pool.', 'thief', NULL),
  ('male-celebrities', 'Jackie Chan', 9, 'Jackie Chan — a draft-board staple from the Male Celebrities pool.', 'certified', NULL),
  ('male-celebrities', 'Kevin Hart', 6, 'Kevin Hart — a draft-board staple from the Male Celebrities pool.', 'underrated', NULL),
  ('male-celebrities', 'Trevor Noah', 1, 'Trevor Noah — a draft-board staple from the Male Celebrities pool.', 'thief', NULL),
  ('male-celebrities', 'KSI', 2, 'KSI — a draft-board staple from the Male Celebrities pool.', 'snipe', NULL),
  ('male-celebrities', 'MrBeast', 3, 'MrBeast — a draft-board staple from the Male Celebrities pool.', 'chaotic', NULL),
  ('male-celebrities', 'IShowSpeed', 5, 'IShowSpeed — a draft-board staple from the Male Celebrities pool.', 'wildcard', NULL),
  ('male-celebrities', 'Kai Cenat', 3, 'Kai Cenat — a draft-board staple from the Male Celebrities pool.', 'chaotic', NULL),
  ('male-celebrities', 'Druski', 3, 'Druski — a draft-board staple from the Male Celebrities pool.', 'chaotic', NULL),
  ('male-celebrities', 'Snoop Dogg', 8, 'Snoop Dogg — a draft-board staple from the Male Celebrities pool.', 'fan-favourite', NULL),
  ('male-celebrities', 'Matthew McConaughey', 6, 'Matthew McConaughey — a draft-board staple from the Male Celebrities pool.', 'underrated', NULL),
  ('male-celebrities', 'Oscar Isaac', 4, 'Oscar Isaac — a draft-board staple from the Male Celebrities pool.', 'solid-value', NULL),
  ('male-celebrities', 'Diego Luna', 3, 'Diego Luna — a draft-board staple from the Male Celebrities pool.', 'chaotic', NULL),
  ('marvel-villains', 'Thanos', 10, 'Thanos — a draft-board staple from the Marvel Villains pool.', 'main-character', NULL),
  ('marvel-villains', 'Doctor Doom', 9, 'Doctor Doom — a draft-board staple from the Marvel Villains pool.', 'certified', NULL),
  ('marvel-villains', 'Loki', 8, 'Loki — a draft-board staple from the Marvel Villains pool.', 'fan-favourite', NULL),
  ('marvel-villains', 'Ultron', 3, 'Ultron — a draft-board staple from the Marvel Villains pool.', 'chaotic', NULL),
  ('marvel-villains', 'Green Goblin', 6, 'Green Goblin — a draft-board staple from the Marvel Villains pool.', 'underrated', NULL),
  ('marvel-villains', 'Magneto', 4, 'Magneto — a draft-board staple from the Marvel Villains pool.', 'solid-value', NULL),
  ('marvel-villains', 'Kingpin', 3, 'Kingpin — a draft-board staple from the Marvel Villains pool.', 'chaotic', NULL),
  ('marvel-villains', 'Red Skull', 3, 'Red Skull — a draft-board staple from the Marvel Villains pool.', 'chaotic', NULL),
  ('marvel-villains', 'Hela', 5, 'Hela — a draft-board staple from the Marvel Villains pool.', 'wildcard', NULL),
  ('marvel-villains', 'Kang the Conqueror', 1, 'Kang the Conqueror — a draft-board staple from the Marvel Villains pool.', 'thief', NULL),
  ('marvel-villains', 'Apocalypse', 2, 'Apocalypse — a draft-board staple from the Marvel Villains pool.', 'snipe', NULL),
  ('marvel-villains', 'Galactus', 6, 'Galactus — a draft-board staple from the Marvel Villains pool.', 'underrated', NULL),
  ('marvel-villains', 'Mysterio', 8, 'Mysterio — a draft-board staple from the Marvel Villains pool.', 'fan-favourite', NULL),
  ('marvel-villains', 'Carnage', 2, 'Carnage — a draft-board staple from the Marvel Villains pool.', 'snipe', NULL),
  ('marvel-villains', 'Killmonger', 5, 'Killmonger — a draft-board staple from the Marvel Villains pool.', 'wildcard', NULL),
  ('marvel-villains', 'Dormammu', 8, 'Dormammu — a draft-board staple from the Marvel Villains pool.', 'fan-favourite', NULL),
  ('marvel-villains', 'Abomination', 2, 'Abomination — a draft-board staple from the Marvel Villains pool.', 'snipe', NULL),
  ('marvel-villains', 'Bullseye', 7, 'Bullseye — a draft-board staple from the Marvel Villains pool.', 'sleeper', NULL),
  ('marvel-villains', 'Taskmaster', 1, 'Taskmaster — a draft-board staple from the Marvel Villains pool.', 'thief', NULL),
  ('marvel-villains', 'Ronan the Accuser', 1, 'Ronan the Accuser — a draft-board staple from the Marvel Villains pool.', 'thief', NULL),
  ('marvel-villains', 'Venom', 5, 'Venom — a draft-board staple from the Marvel Villains pool.', 'wildcard', NULL),
  ('marvel-villains', 'Doctor Octopus', 1, 'Doctor Octopus — a draft-board staple from the Marvel Villains pool.', 'thief', NULL),
  ('marvel-villains', 'Sandman', 8, 'Sandman — a draft-board staple from the Marvel Villains pool.', 'fan-favourite', NULL),
  ('marvel-villains', 'Electro', 5, 'Electro — a draft-board staple from the Marvel Villains pool.', 'wildcard', NULL),
  ('marvel-villains', 'The Vulture', 1, 'The Vulture — a draft-board staple from the Marvel Villains pool.', 'thief', NULL),
  ('marvel-villains', 'Rhino', 1, 'Rhino — a draft-board staple from the Marvel Villains pool.', 'thief', NULL),
  ('marvel-villains', 'Scorpion', 2, 'Scorpion — a draft-board staple from the Marvel Villains pool.', 'snipe', NULL),
  ('marvel-villains', 'Jigsaw', 9, 'Jigsaw — a draft-board staple from the Marvel Villains pool.', 'certified', NULL),
  ('marvel-villains', 'Crossbones', 9, 'Crossbones — a draft-board staple from the Marvel Villains pool.', 'certified', NULL),
  ('marvel-villains', 'Baron Zemo', 7, 'Baron Zemo — a draft-board staple from the Marvel Villains pool.', 'sleeper', NULL),
  ('marvel-villains', 'Ghost (Marvel)', 5, 'Ghost (Marvel) — a draft-board staple from the Marvel Villains pool.', 'wildcard', NULL),
  ('marvel-villains', 'The Mandarin', 1, 'The Mandarin — a draft-board staple from the Marvel Villains pool.', 'thief', NULL),
  ('marvel-villains', 'Leader', 9, 'Leader — a draft-board staple from the Marvel Villains pool.', 'certified', NULL),
  ('marvel-villains', 'Modok', 3, 'Modok — a draft-board staple from the Marvel Villains pool.', 'chaotic', NULL),
  ('marvel-villains', 'Mystique', 4, 'Mystique — a draft-board staple from the Marvel Villains pool.', 'solid-value', NULL),
  ('marvel-villains', 'Juggernaut', 4, 'Juggernaut — a draft-board staple from the Marvel Villains pool.', 'solid-value', NULL),
  ('marvel-villains', 'Sabretooth', 7, 'Sabretooth — a draft-board staple from the Marvel Villains pool.', 'sleeper', NULL),
  ('marvel-villains', 'Lady Deathstrike', 4, 'Lady Deathstrike — a draft-board staple from the Marvel Villains pool.', 'solid-value', NULL),
  ('marvel-villains', 'Mr. Sinister', 1, 'Mr. Sinister — a draft-board staple from the Marvel Villains pool.', 'thief', NULL),
  ('marvel-villains', 'Super-Skrull', 6, 'Super-Skrull — a draft-board staple from the Marvel Villains pool.', 'underrated', NULL),
  ('marvel-villains', 'Gorr the God Butcher', 1, 'Gorr the God Butcher — a draft-board staple from the Marvel Villains pool.', 'thief', NULL),
  ('marvel-villains', 'Arishem', 5, 'Arishem — a draft-board staple from the Marvel Villains pool.', 'wildcard', NULL),
  ('marvel-villains', 'Yellowjacket', 3, 'Yellowjacket — a draft-board staple from the Marvel Villains pool.', 'chaotic', NULL),
  ('marvel-villains', 'Whiplash', 8, 'Whiplash — a draft-board staple from the Marvel Villains pool.', 'fan-favourite', NULL),
  ('marvel-villains', 'Ebony Maw', 8, 'Ebony Maw — a draft-board staple from the Marvel Villains pool.', 'fan-favourite', NULL),
  ('disney-characters', 'Mickey Mouse', 8, 'Mickey Mouse — a draft-board staple from the Disney Characters pool.', 'fan-favourite', NULL),
  ('disney-characters', 'Donald Duck', 7, 'Donald Duck — a draft-board staple from the Disney Characters pool.', 'sleeper', NULL),
  ('disney-characters', 'Goofy', 3, 'Goofy — a draft-board staple from the Disney Characters pool.', 'chaotic', NULL),
  ('disney-characters', 'Stitch', 7, 'Stitch — a draft-board staple from the Disney Characters pool.', 'sleeper', NULL),
  ('disney-characters', 'Simba', 1, 'Simba — a draft-board staple from the Disney Characters pool.', 'thief', NULL),
  ('disney-characters', 'Mufasa', 1, 'Mufasa — a draft-board staple from the Disney Characters pool.', 'thief', NULL),
  ('disney-characters', 'Genie', 3, 'Genie — a draft-board staple from the Disney Characters pool.', 'chaotic', NULL),
  ('disney-characters', 'Aladdin', 2, 'Aladdin — a draft-board staple from the Disney Characters pool.', 'snipe', NULL),
  ('disney-characters', 'Elsa', 8, 'Elsa — a draft-board staple from the Disney Characters pool.', 'fan-favourite', NULL),
  ('disney-characters', 'Anna', 6, 'Anna — a draft-board staple from the Disney Characters pool.', 'underrated', NULL),
  ('disney-characters', 'Olaf', 3, 'Olaf — a draft-board staple from the Disney Characters pool.', 'chaotic', NULL),
  ('disney-characters', 'Mushu', 10, 'Mushu — a draft-board staple from the Disney Characters pool.', 'main-character', NULL),
  ('disney-characters', 'Woody', 4, 'Woody — a draft-board staple from the Disney Characters pool.', 'solid-value', NULL),
  ('disney-characters', 'Buzz Lightyear', 3, 'Buzz Lightyear — a draft-board staple from the Disney Characters pool.', 'chaotic', NULL),
  ('disney-characters', 'Lightning McQueen', 3, 'Lightning McQueen — a draft-board staple from the Disney Characters pool.', 'chaotic', NULL),
  ('disney-characters', 'WALL-E', 8, 'WALL-E — a draft-board staple from the Disney Characters pool.', 'fan-favourite', NULL),
  ('disney-characters', 'Sulley', 8, 'Sulley — a draft-board staple from the Disney Characters pool.', 'fan-favourite', NULL),
  ('disney-characters', 'Mike Wazowski', 5, 'Mike Wazowski — a draft-board staple from the Disney Characters pool.', 'wildcard', NULL),
  ('disney-characters', 'Baymax', 10, 'Baymax — a draft-board staple from the Disney Characters pool.', 'main-character', NULL),
  ('disney-characters', 'Rapunzel', 4, 'Rapunzel — a draft-board staple from the Disney Characters pool.', 'solid-value', NULL),
  ('disney-characters', 'Cinderella', 4, 'Cinderella — a draft-board staple from the Disney Characters pool.', 'solid-value', NULL),
  ('disney-characters', 'Ariel', 9, 'Ariel — a draft-board staple from the Disney Characters pool.', 'certified', NULL),
  ('disney-characters', 'Belle', 5, 'Belle — a draft-board staple from the Disney Characters pool.', 'wildcard', NULL),
  ('disney-characters', 'Moana', 3, 'Moana — a draft-board staple from the Disney Characters pool.', 'chaotic', NULL),
  ('disney-characters', 'Maui', 5, 'Maui — a draft-board staple from the Disney Characters pool.', 'wildcard', NULL),
  ('disney-characters', 'Hercules', 9, 'Hercules — a draft-board staple from the Disney Characters pool.', 'certified', NULL),
  ('disney-characters', 'Mulan', 2, 'Mulan — a draft-board staple from the Disney Characters pool.', 'snipe', NULL),
  ('disney-characters', 'Tarzan', 1, 'Tarzan — a draft-board staple from the Disney Characters pool.', 'thief', NULL),
  ('disney-characters', 'Peter Pan', 1, 'Peter Pan — a draft-board staple from the Disney Characters pool.', 'thief', NULL),
  ('disney-characters', 'Tinker Bell', 1, 'Tinker Bell — a draft-board staple from the Disney Characters pool.', 'thief', NULL),
  ('disney-characters', 'Maleficent', 3, 'Maleficent — a draft-board staple from the Disney Characters pool.', 'chaotic', NULL),
  ('disney-characters', 'Scar', 1, 'Scar — a draft-board staple from the Disney Characters pool.', 'thief', NULL),
  ('disney-characters', 'Ursula', 8, 'Ursula — a draft-board staple from the Disney Characters pool.', 'fan-favourite', NULL),
  ('disney-characters', 'Jafar', 10, 'Jafar — a draft-board staple from the Disney Characters pool.', 'main-character', NULL),
  ('disney-characters', 'Hades', 9, 'Hades — a draft-board staple from the Disney Characters pool.', 'certified', NULL),
  ('disney-characters', 'Pinocchio', 1, 'Pinocchio — a draft-board staple from the Disney Characters pool.', 'thief', NULL),
  ('disney-characters', 'Dumbo', 5, 'Dumbo — a draft-board staple from the Disney Characters pool.', 'wildcard', NULL),
  ('disney-characters', 'Bambi', 4, 'Bambi — a draft-board staple from the Disney Characters pool.', 'solid-value', NULL),
  ('disney-characters', 'Baloo', 6, 'Baloo — a draft-board staple from the Disney Characters pool.', 'underrated', NULL),
  ('disney-characters', 'Timon', 7, 'Timon — a draft-board staple from the Disney Characters pool.', 'sleeper', NULL),
  ('disney-characters', 'Pumbaa', 6, 'Pumbaa — a draft-board staple from the Disney Characters pool.', 'underrated', NULL),
  ('disney-characters', 'Remy (Ratatouille)', 1, 'Remy (Ratatouille) — a draft-board staple from the Disney Characters pool.', 'thief', NULL),
  ('disney-characters', 'Joy', 3, 'Joy — a draft-board staple from the Disney Characters pool.', 'chaotic', NULL),
  ('disney-characters', 'Sadness', 5, 'Sadness — a draft-board staple from the Disney Characters pool.', 'wildcard', NULL),
  ('disney-characters', 'Anger', 4, 'Anger — a draft-board staple from the Disney Characters pool.', 'solid-value', NULL),
  ('disney-characters', 'Dory', 6, 'Dory — a draft-board staple from the Disney Characters pool.', 'underrated', NULL),
  ('disney-characters', 'Marlin', 2, 'Marlin — a draft-board staple from the Disney Characters pool.', 'snipe', NULL),
  ('disney-characters', 'Nemo', 7, 'Nemo — a draft-board staple from the Disney Characters pool.', 'sleeper', NULL),
  ('disney-characters', 'Mr. Incredible', 4, 'Mr. Incredible — a draft-board staple from the Disney Characters pool.', 'solid-value', NULL),
  ('disney-characters', 'Elastigirl', 5, 'Elastigirl — a draft-board staple from the Disney Characters pool.', 'wildcard', NULL),
  ('disney-characters', 'Robin Hood (Disney)', 2, 'Robin Hood (Disney) — a draft-board staple from the Disney Characters pool.', 'snipe', NULL),
  ('disney-characters', 'Rafiki', 1, 'Rafiki — a draft-board staple from the Disney Characters pool.', 'thief', NULL),
  ('disney-characters', 'Bruno Madrigal', 4, 'Bruno Madrigal — a draft-board staple from the Disney Characters pool.', 'solid-value', NULL),
  ('disney-characters', 'Mirabel Madrigal', 1, 'Mirabel Madrigal — a draft-board staple from the Disney Characters pool.', 'thief', NULL),
  ('disney-characters', 'Pascal', 1, 'Pascal — a draft-board staple from the Disney Characters pool.', 'thief', NULL),
  ('disney-shows', 'Hannah Montana', 8, 'Hannah Montana — a draft-board staple from the Disney Shows pool.', 'fan-favourite', NULL),
  ('disney-shows', 'Wizards of Waverly Place', 1, 'Wizards of Waverly Place — a draft-board staple from the Disney Shows pool.', 'thief', NULL),
  ('disney-shows', 'The Suite Life of Zack & Cody', 5, 'The Suite Life of Zack & Cody — a draft-board staple from the Disney Shows pool.', 'wildcard', NULL),
  ('disney-shows', 'The Suite Life on Deck', 1, 'The Suite Life on Deck — a draft-board staple from the Disney Shows pool.', 'thief', NULL),
  ('disney-shows', 'Jessie', 4, 'Jessie — a draft-board staple from the Disney Shows pool.', 'solid-value', NULL),
  ('disney-shows', 'Good Luck Charlie', 8, 'Good Luck Charlie — a draft-board staple from the Disney Shows pool.', 'fan-favourite', NULL),
  ('disney-shows', 'That''s So Raven', 5, 'That''s So Raven — a draft-board staple from the Disney Shows pool.', 'wildcard', NULL),
  ('disney-shows', 'Lizzie McGuire', 7, 'Lizzie McGuire — a draft-board staple from the Disney Shows pool.', 'sleeper', NULL),
  ('disney-shows', 'Kim Possible', 10, 'Kim Possible — a draft-board staple from the Disney Shows pool.', 'main-character', NULL),
  ('disney-shows', 'Phineas and Ferb', 3, 'Phineas and Ferb — a draft-board staple from the Disney Shows pool.', 'chaotic', NULL),
  ('disney-shows', 'Gravity Falls', 10, 'Gravity Falls — a draft-board staple from the Disney Shows pool.', 'main-character', NULL),
  ('disney-shows', 'Austin & Ally', 1, 'Austin & Ally — a draft-board staple from the Disney Shows pool.', 'thief', NULL),
  ('disney-shows', 'Shake It Up', 1, 'Shake It Up — a draft-board staple from the Disney Shows pool.', 'thief', NULL),
  ('disney-shows', 'Sonny with a Chance', 6, 'Sonny with a Chance — a draft-board staple from the Disney Shows pool.', 'underrated', NULL),
  ('disney-shows', 'The Proud Family', 4, 'The Proud Family — a draft-board staple from the Disney Shows pool.', 'solid-value', NULL),
  ('disney-shows', 'American Dragon: Jake Long', 4, 'American Dragon: Jake Long — a draft-board staple from the Disney Shows pool.', 'solid-value', NULL),
  ('disney-shows', 'Recess', 6, 'Recess — a draft-board staple from the Disney Shows pool.', 'underrated', NULL),
  ('disney-shows', 'Lab Rats', 4, 'Lab Rats — a draft-board staple from the Disney Shows pool.', 'solid-value', NULL),
  ('disney-shows', 'Kickin'' It', 7, 'Kickin'' It — a draft-board staple from the Disney Shows pool.', 'sleeper', NULL),
  ('disney-shows', 'Even Stevens', 8, 'Even Stevens — a draft-board staple from the Disney Shows pool.', 'fan-favourite', NULL),
  ('disney-shows', 'Phil of the Future', 4, 'Phil of the Future — a draft-board staple from the Disney Shows pool.', 'solid-value', NULL),
  ('disney-shows', 'The Emperor''s New School', 2, 'The Emperor''s New School — a draft-board staple from the Disney Shows pool.', 'snipe', NULL),
  ('disney-shows', 'Brandy & Mr. Whiskers', 1, 'Brandy & Mr. Whiskers — a draft-board staple from the Disney Shows pool.', 'thief', NULL),
  ('disney-shows', 'The Replacements', 6, 'The Replacements — a draft-board staple from the Disney Shows pool.', 'underrated', NULL),
  ('disney-shows', 'Fish Hooks', 6, 'Fish Hooks — a draft-board staple from the Disney Shows pool.', 'underrated', NULL),
  ('disney-shows', 'A.N.T. Farm', 2, 'A.N.T. Farm — a draft-board staple from the Disney Shows pool.', 'snipe', NULL),
  ('disney-shows', 'Dog with a Blog', 4, 'Dog with a Blog — a draft-board staple from the Disney Shows pool.', 'solid-value', NULL),
  ('disney-shows', 'Liv and Maddie', 3, 'Liv and Maddie — a draft-board staple from the Disney Shows pool.', 'chaotic', NULL),
  ('disney-shows', 'Girl Meets World', 1, 'Girl Meets World — a draft-board staple from the Disney Shows pool.', 'thief', NULL),
  ('disney-shows', 'K.C. Undercover', 2, 'K.C. Undercover — a draft-board staple from the Disney Shows pool.', 'snipe', NULL),
  ('disney-shows', 'Andi Mack', 8, 'Andi Mack — a draft-board staple from the Disney Shows pool.', 'fan-favourite', NULL),
  ('disney-shows', 'Best Friends Whenever', 1, 'Best Friends Whenever — a draft-board staple from the Disney Shows pool.', 'thief', NULL),
  ('disney-shows', 'Bunk''d', 9, 'Bunk''d — a draft-board staple from the Disney Shows pool.', 'certified', NULL),
  ('disney-shows', 'Bizaardvark', 9, 'Bizaardvark — a draft-board staple from the Disney Shows pool.', 'certified', NULL),
  ('disney-shows', 'Sydney to the Max', 1, 'Sydney to the Max — a draft-board staple from the Disney Shows pool.', 'thief', NULL),
  ('disney-shows', 'Pair of Kings', 1, 'Pair of Kings — a draft-board staple from the Disney Shows pool.', 'thief', NULL),
  ('disney-shows', 'Jonas', 6, 'Jonas — a draft-board staple from the Disney Shows pool.', 'underrated', NULL),
  ('disney-shows', 'My Babysitter''s a Vampire', 1, 'My Babysitter''s a Vampire — a draft-board staple from the Disney Shows pool.', 'thief', NULL),
  ('disney-shows', 'Zeke and Luther', 3, 'Zeke and Luther — a draft-board staple from the Disney Shows pool.', 'chaotic', NULL),
  ('disney-shows', 'Jonas L.A.', 3, 'Jonas L.A. — a draft-board staple from the Disney Shows pool.', 'chaotic', NULL),
  ('disney-shows', 'PrankStars', 9, 'PrankStars — a draft-board staple from the Disney Shows pool.', 'certified', NULL),
  ('disney-shows', 'So Random!', 3, 'So Random! — a draft-board staple from the Disney Shows pool.', 'chaotic', NULL),
  ('disney-shows', 'Mighty Med', 8, 'Mighty Med — a draft-board staple from the Disney Shows pool.', 'fan-favourite', NULL),
  ('disney-shows', 'I''m in the Band', 8, 'I''m in the Band — a draft-board staple from the Disney Shows pool.', 'fan-favourite', NULL),
  ('disney-shows', 'Cory in the House', 2, 'Cory in the House — a draft-board staple from the Disney Shows pool.', 'snipe', NULL),
  ('disney-shows', 'The Buzz on Maggie', 2, 'The Buzz on Maggie — a draft-board staple from the Disney Shows pool.', 'snipe', NULL),
  ('disney-shows', 'Dave the Barbarian', 2, 'Dave the Barbarian — a draft-board staple from the Disney Shows pool.', 'snipe', NULL),
  ('disney-shows', 'Fillmore!', 9, 'Fillmore! — a draft-board staple from the Disney Shows pool.', 'certified', NULL),
  ('disney-shows', 'Pepper Ann', 7, 'Pepper Ann — a draft-board staple from the Disney Shows pool.', 'sleeper', NULL),
  ('disney-shows', 'Teacher''s Pet', 4, 'Teacher''s Pet — a draft-board staple from the Disney Shows pool.', 'solid-value', NULL),
  ('childhood-crushes', 'Shego', 4, 'Shego — a draft-board staple from the Childhood Crushes pool.', 'solid-value', NULL),
  ('childhood-crushes', 'Jessica Rabbit', 3, 'Jessica Rabbit — a draft-board staple from the Childhood Crushes pool.', 'chaotic', NULL),
  ('childhood-crushes', 'Megara', 7, 'Megara — a draft-board staple from the Childhood Crushes pool.', 'sleeper', NULL),
  ('childhood-crushes', 'Esmeralda', 8, 'Esmeralda — a draft-board staple from the Childhood Crushes pool.', 'fan-favourite', NULL),
  ('childhood-crushes', 'Flynn Rider', 1, 'Flynn Rider — a draft-board staple from the Childhood Crushes pool.', 'thief', NULL),
  ('childhood-crushes', 'Li Shang', 3, 'Li Shang — a draft-board staple from the Childhood Crushes pool.', 'chaotic', NULL),
  ('childhood-crushes', 'Lara Croft', 5, 'Lara Croft — a draft-board staple from the Childhood Crushes pool.', 'wildcard', NULL),
  ('childhood-crushes', 'Catwoman', 5, 'Catwoman — a draft-board staple from the Childhood Crushes pool.', 'wildcard', NULL),
  ('childhood-crushes', 'Kim Possible', 8, 'Kim Possible — a draft-board staple from the Childhood Crushes pool.', 'fan-favourite', NULL),
  ('childhood-crushes', 'Prince Naveen', 5, 'Prince Naveen — a draft-board staple from the Childhood Crushes pool.', 'wildcard', NULL),
  ('childhood-crushes', 'Chel', 10, 'Chel — a draft-board staple from the Childhood Crushes pool.', 'main-character', NULL),
  ('childhood-crushes', 'Robin Hood (Disney)', 2, 'Robin Hood (Disney) — a draft-board staple from the Childhood Crushes pool.', 'snipe', NULL),
  ('childhood-crushes', 'Aladdin', 2, 'Aladdin — a draft-board staple from the Childhood Crushes pool.', 'snipe', NULL),
  ('childhood-crushes', 'Jasmine', 5, 'Jasmine — a draft-board staple from the Childhood Crushes pool.', 'wildcard', NULL),
  ('childhood-crushes', 'Belle', 5, 'Belle — a draft-board staple from the Childhood Crushes pool.', 'wildcard', NULL),
  ('childhood-crushes', 'Gaston', 6, 'Gaston — a draft-board staple from the Childhood Crushes pool.', 'underrated', NULL),
  ('childhood-crushes', 'Beast', 4, 'Beast — a draft-board staple from the Childhood Crushes pool.', 'solid-value', NULL),
  ('childhood-crushes', 'Prince Eric', 4, 'Prince Eric — a draft-board staple from the Childhood Crushes pool.', 'solid-value', NULL),
  ('childhood-crushes', 'Aurora', 6, 'Aurora — a draft-board staple from the Childhood Crushes pool.', 'underrated', NULL),
  ('childhood-crushes', 'Hercules', 9, 'Hercules — a draft-board staple from the Childhood Crushes pool.', 'certified', NULL),
  ('childhood-crushes', 'Mulan', 2, 'Mulan — a draft-board staple from the Childhood Crushes pool.', 'snipe', NULL),
  ('childhood-crushes', 'Tarzan', 1, 'Tarzan — a draft-board staple from the Childhood Crushes pool.', 'thief', NULL),
  ('childhood-crushes', 'Jane Porter', 8, 'Jane Porter — a draft-board staple from the Childhood Crushes pool.', 'fan-favourite', NULL),
  ('childhood-crushes', 'Anastasia', 9, 'Anastasia — a draft-board staple from the Childhood Crushes pool.', 'certified', NULL),
  ('childhood-crushes', 'Dimitri', 4, 'Dimitri — a draft-board staple from the Childhood Crushes pool.', 'solid-value', NULL),
  ('childhood-crushes', 'Jack Frost', 7, 'Jack Frost — a draft-board staple from the Childhood Crushes pool.', 'sleeper', NULL),
  ('childhood-crushes', 'Princess Fiona', 5, 'Princess Fiona — a draft-board staple from the Childhood Crushes pool.', 'wildcard', NULL),
  ('childhood-crushes', 'Roxanne (A Goofy Movie)', 1, 'Roxanne (A Goofy Movie) — a draft-board staple from the Childhood Crushes pool.', 'thief', NULL),
  ('childhood-crushes', 'Powerline', 1, 'Powerline — a draft-board staple from the Childhood Crushes pool.', 'thief', NULL),
  ('childhood-crushes', 'Max Goof', 7, 'Max Goof — a draft-board staple from the Childhood Crushes pool.', 'sleeper', NULL),
  ('childhood-crushes', 'Roxanne Ritchi', 1, 'Roxanne Ritchi — a draft-board staple from the Childhood Crushes pool.', 'thief', NULL),
  ('childhood-crushes', 'Metro Man', 1, 'Metro Man — a draft-board staple from the Childhood Crushes pool.', 'thief', NULL),
  ('childhood-crushes', 'Danny Zuko', 7, 'Danny Zuko — a draft-board staple from the Childhood Crushes pool.', 'sleeper', NULL),
  ('childhood-crushes', 'Sandy Olsson', 2, 'Sandy Olsson — a draft-board staple from the Childhood Crushes pool.', 'snipe', NULL),
  ('childhood-crushes', 'Ferris Bueller', 6, 'Ferris Bueller — a draft-board staple from the Childhood Crushes pool.', 'underrated', NULL),
  ('childhood-crushes', 'Sloan Peterson', 2, 'Sloan Peterson — a draft-board staple from the Childhood Crushes pool.', 'snipe', NULL),
  ('childhood-crushes', 'Sam Spade', 5, 'Sam Spade — a draft-board staple from the Childhood Crushes pool.', 'wildcard', NULL),
  ('childhood-crushes', 'Indiana Jones', 1, 'Indiana Jones — a draft-board staple from the Childhood Crushes pool.', 'thief', NULL),
  ('childhood-crushes', 'James Bond', 2, 'James Bond — a draft-board staple from the Childhood Crushes pool.', 'snipe', NULL),
  ('childhood-crushes', 'Ellen Ripley', 7, 'Ellen Ripley — a draft-board staple from the Childhood Crushes pool.', 'sleeper', NULL),
  ('childhood-crushes', 'Sarah Connor', 3, 'Sarah Connor — a draft-board staple from the Childhood Crushes pool.', 'chaotic', NULL),
  ('childhood-crushes', 'Trinity', 1, 'Trinity — a draft-board staple from the Childhood Crushes pool.', 'thief', NULL),
  ('childhood-crushes', 'Neo', 10, 'Neo — a draft-board staple from the Childhood Crushes pool.', 'main-character', NULL),
  ('childhood-crushes', 'Furiosa', 9, 'Furiosa — a draft-board staple from the Childhood Crushes pool.', 'certified', NULL),
  ('childhood-crushes', 'Wonder Woman', 1, 'Wonder Woman — a draft-board staple from the Childhood Crushes pool.', 'thief', NULL),
  ('fictional-villains', 'Darth Vader', 10, 'Darth Vader — a draft-board staple from the Fictional Villains pool.', 'main-character', NULL),
  ('fictional-villains', 'Joker', 9, 'Joker — a draft-board staple from the Fictional Villains pool.', 'certified', NULL),
  ('fictional-villains', 'Voldemort', 8, 'Voldemort — a draft-board staple from the Fictional Villains pool.', 'fan-favourite', NULL),
  ('fictional-villains', 'Sauron', 6, 'Sauron — a draft-board staple from the Fictional Villains pool.', 'underrated', NULL),
  ('fictional-villains', 'Homelander', 7, 'Homelander — a draft-board staple from the Fictional Villains pool.', 'sleeper', NULL),
  ('fictional-villains', 'Lord Farquaad', 3, 'Lord Farquaad — a draft-board staple from the Fictional Villains pool.', 'chaotic', NULL),
  ('fictional-villains', 'Scar', 1, 'Scar — a draft-board staple from the Fictional Villains pool.', 'thief', NULL),
  ('fictional-villains', 'Jafar', 10, 'Jafar — a draft-board staple from the Fictional Villains pool.', 'main-character', NULL),
  ('fictional-villains', 'Ursula', 8, 'Ursula — a draft-board staple from the Fictional Villains pool.', 'fan-favourite', NULL),
  ('fictional-villains', 'Maleficent', 3, 'Maleficent — a draft-board staple from the Fictional Villains pool.', 'chaotic', NULL),
  ('fictional-villains', 'Bowser', 6, 'Bowser — a draft-board staple from the Fictional Villains pool.', 'underrated', NULL),
  ('fictional-villains', 'Ganondorf', 8, 'Ganondorf — a draft-board staple from the Fictional Villains pool.', 'fan-favourite', NULL),
  ('fictional-villains', 'Sephiroth', 3, 'Sephiroth — a draft-board staple from the Fictional Villains pool.', 'chaotic', NULL),
  ('fictional-villains', 'Agent Smith', 6, 'Agent Smith — a draft-board staple from the Fictional Villains pool.', 'underrated', NULL),
  ('fictional-villains', 'Megatron', 2, 'Megatron — a draft-board staple from the Fictional Villains pool.', 'snipe', NULL),
  ('fictional-villains', 'Emperor Palpatine', 8, 'Emperor Palpatine — a draft-board staple from the Fictional Villains pool.', 'fan-favourite', NULL),
  ('fictional-villains', 'Davy Jones', 5, 'Davy Jones — a draft-board staple from the Fictional Villains pool.', 'wildcard', NULL),
  ('fictional-villains', 'Aku', 7, 'Aku — a draft-board staple from the Fictional Villains pool.', 'sleeper', NULL),
  ('fictional-villains', 'Handsome Jack', 3, 'Handsome Jack — a draft-board staple from the Fictional Villains pool.', 'chaotic', NULL),
  ('fictional-villains', 'Saruman', 2, 'Saruman — a draft-board staple from the Fictional Villains pool.', 'snipe', NULL),
  ('fictional-villains', 'Witch-king of Angmar', 1, 'Witch-king of Angmar — a draft-board staple from the Fictional Villains pool.', 'thief', NULL),
  ('fictional-villains', 'Bane', 8, 'Bane — a draft-board staple from the Fictional Villains pool.', 'fan-favourite', NULL),
  ('fictional-villains', 'Two-Face', 6, 'Two-Face — a draft-board staple from the Fictional Villains pool.', 'underrated', NULL),
  ('fictional-villains', 'Harley Quinn', 8, 'Harley Quinn — a draft-board staple from the Fictional Villains pool.', 'fan-favourite', NULL),
  ('fictional-villains', 'Deadshot', 3, 'Deadshot — a draft-board staple from the Fictional Villains pool.', 'chaotic', NULL),
  ('fictional-villains', 'General Zod', 5, 'General Zod — a draft-board staple from the Fictional Villains pool.', 'wildcard', NULL),
  ('fictional-villains', 'Steppenwolf', 5, 'Steppenwolf — a draft-board staple from the Fictional Villains pool.', 'wildcard', NULL),
  ('fictional-villains', 'Reverse-Flash', 1, 'Reverse-Flash — a draft-board staple from the Fictional Villains pool.', 'thief', NULL),
  ('fictional-villains', 'Lex Luthor', 1, 'Lex Luthor — a draft-board staple from the Fictional Villains pool.', 'thief', NULL),
  ('fictional-villains', 'Darkseid', 5, 'Darkseid — a draft-board staple from the Fictional Villains pool.', 'wildcard', NULL),
  ('fictional-villains', 'Loki (MCU)', 1, 'Loki (MCU) — a draft-board staple from the Fictional Villains pool.', 'thief', NULL),
  ('fictional-villains', 'Hela', 5, 'Hela — a draft-board staple from the Fictional Villains pool.', 'wildcard', NULL),
  ('fictional-villains', 'Ultron', 3, 'Ultron — a draft-board staple from the Fictional Villains pool.', 'chaotic', NULL),
  ('fictional-villains', 'Kingpin', 3, 'Kingpin — a draft-board staple from the Fictional Villains pool.', 'chaotic', NULL),
  ('fictional-villains', 'Green Goblin', 8, 'Green Goblin — a draft-board staple from the Fictional Villains pool.', 'fan-favourite', NULL),
  ('fictional-villains', 'Doctor Doom', 9, 'Doctor Doom — a draft-board staple from the Fictional Villains pool.', 'certified', NULL),
  ('fictional-villains', 'Magneto', 7, 'Magneto — a draft-board staple from the Fictional Villains pool.', 'sleeper', NULL),
  ('fictional-villains', 'Thanos', 10, 'Thanos — a draft-board staple from the Fictional Villains pool.', 'main-character', NULL),
  ('fictional-villains', 'Kang the Conqueror', 1, 'Kang the Conqueror — a draft-board staple from the Fictional Villains pool.', 'thief', NULL),
  ('fictional-villains', 'Galactus', 6, 'Galactus — a draft-board staple from the Fictional Villains pool.', 'underrated', NULL),
  ('fictional-villains', 'Frieza', 6, 'Frieza — a draft-board staple from the Fictional Villains pool.', 'underrated', 'Frieza'),
  ('fictional-villains', 'Cell', 10, 'Cell — a draft-board staple from the Fictional Villains pool.', 'main-character', 'Cell'),
  ('fictional-villains', 'Majin Buu', 4, 'Majin Buu — a draft-board staple from the Fictional Villains pool.', 'solid-value', 'Majin Buu'),
  ('fictional-villains', 'Madara Uchiha', 1, 'Madara Uchiha — a draft-board staple from the Fictional Villains pool.', 'thief', NULL),
  ('fictional-villains', 'Aizen', 4, 'Aizen — a draft-board staple from the Fictional Villains pool.', 'solid-value', NULL),
  ('fictional-villains', 'Light Yagami', 3, 'Light Yagami — a draft-board staple from the Fictional Villains pool.', 'chaotic', NULL),
  ('fictional-villains', 'Ryuk', 1, 'Ryuk — a draft-board staple from the Fictional Villains pool.', 'thief', NULL),
  ('fictional-villains', 'Johan Liebert', 2, 'Johan Liebert — a draft-board staple from the Fictional Villains pool.', 'snipe', NULL),
  ('fictional-villains', 'The Lich', 1, 'The Lich — a draft-board staple from the Fictional Villains pool.', 'thief', NULL),
  ('fictional-villains', 'HIM', 6, 'HIM — a draft-board staple from the Fictional Villains pool.', 'underrated', NULL),
  ('fictional-villains', 'Mojo Jojo', 1, 'Mojo Jojo — a draft-board staple from the Fictional Villains pool.', 'thief', NULL),
  ('fictional-villains', 'Plankton', 5, 'Plankton — a draft-board staple from the Fictional Villains pool.', 'wildcard', NULL),
  ('fictional-villains', 'Dr. Doofenshmirtz', 3, 'Dr. Doofenshmirtz — a draft-board staple from the Fictional Villains pool.', 'chaotic', NULL),
  ('fictional-villains', 'Uka Uka', 1, 'Uka Uka — a draft-board staple from the Fictional Villains pool.', 'thief', NULL),
  ('fictional-villains', 'Kefka Palazzo', 6, 'Kefka Palazzo — a draft-board staple from the Fictional Villains pool.', 'underrated', NULL),
  ('cartoon-characters', 'SpongeBob SquarePants', 8, 'SpongeBob SquarePants — a draft-board staple from the Cartoon Characters pool.', 'fan-favourite', NULL),
  ('cartoon-characters', 'Patrick Star', 5, 'Patrick Star — a draft-board staple from the Cartoon Characters pool.', 'wildcard', NULL),
  ('cartoon-characters', 'Squidward Tentacles', 7, 'Squidward Tentacles — a draft-board staple from the Cartoon Characters pool.', 'sleeper', NULL),
  ('cartoon-characters', 'Ben Tennyson', 2, 'Ben Tennyson — a draft-board staple from the Cartoon Characters pool.', 'snipe', NULL),
  ('cartoon-characters', 'Johnny Bravo', 6, 'Johnny Bravo — a draft-board staple from the Cartoon Characters pool.', 'underrated', NULL),
  ('cartoon-characters', 'Courage the Cowardly Dog', 3, 'Courage the Cowardly Dog — a draft-board staple from the Cartoon Characters pool.', 'chaotic', NULL),
  ('cartoon-characters', 'Dexter', 10, 'Dexter — a draft-board staple from the Cartoon Characters pool.', 'main-character', NULL),
  ('cartoon-characters', 'Gumball Watterson', 2, 'Gumball Watterson — a draft-board staple from the Cartoon Characters pool.', 'snipe', NULL),
  ('cartoon-characters', 'Darwin Watterson', 5, 'Darwin Watterson — a draft-board staple from the Cartoon Characters pool.', 'wildcard', NULL),
  ('cartoon-characters', 'Finn the Human', 1, 'Finn the Human — a draft-board staple from the Cartoon Characters pool.', 'thief', NULL),
  ('cartoon-characters', 'Jake the Dog', 1, 'Jake the Dog — a draft-board staple from the Cartoon Characters pool.', 'thief', NULL),
  ('cartoon-characters', 'Mordecai', 8, 'Mordecai — a draft-board staple from the Cartoon Characters pool.', 'fan-favourite', NULL),
  ('cartoon-characters', 'Rigby', 6, 'Rigby — a draft-board staple from the Cartoon Characters pool.', 'underrated', NULL),
  ('cartoon-characters', 'Scooby-Doo', 10, 'Scooby-Doo — a draft-board staple from the Cartoon Characters pool.', 'main-character', NULL),
  ('cartoon-characters', 'Shaggy Rogers', 6, 'Shaggy Rogers — a draft-board staple from the Cartoon Characters pool.', 'underrated', NULL),
  ('cartoon-characters', 'Bugs Bunny', 1, 'Bugs Bunny — a draft-board staple from the Cartoon Characters pool.', 'thief', NULL),
  ('cartoon-characters', 'Daffy Duck', 1, 'Daffy Duck — a draft-board staple from the Cartoon Characters pool.', 'thief', NULL),
  ('cartoon-characters', 'Tom Cat', 1, 'Tom Cat — a draft-board staple from the Cartoon Characters pool.', 'thief', NULL),
  ('cartoon-characters', 'Jerry Mouse', 7, 'Jerry Mouse — a draft-board staple from the Cartoon Characters pool.', 'sleeper', NULL),
  ('cartoon-characters', 'Samurai Jack', 1, 'Samurai Jack — a draft-board staple from the Cartoon Characters pool.', 'thief', NULL),
  ('cartoon-characters', 'Ed (Ed, Edd n Eddy)', 1, 'Ed (Ed, Edd n Eddy) — a draft-board staple from the Cartoon Characters pool.', 'thief', NULL),
  ('cartoon-characters', 'Edd (Double D)', 2, 'Edd (Double D) — a draft-board staple from the Cartoon Characters pool.', 'snipe', NULL),
  ('cartoon-characters', 'Eddy', 10, 'Eddy — a draft-board staple from the Cartoon Characters pool.', 'main-character', NULL),
  ('cartoon-characters', 'Blossom (PPG)', 6, 'Blossom (PPG) — a draft-board staple from the Cartoon Characters pool.', 'underrated', 'Blossom'),
  ('cartoon-characters', 'Bubbles (PPG)', 5, 'Bubbles (PPG) — a draft-board staple from the Cartoon Characters pool.', 'wildcard', 'Bubbles'),
  ('cartoon-characters', 'Buttercup (PPG)', 4, 'Buttercup (PPG) — a draft-board staple from the Cartoon Characters pool.', 'solid-value', 'Buttercup'),
  ('cartoon-characters', 'Professor Utonium', 5, 'Professor Utonium — a draft-board staple from the Cartoon Characters pool.', 'wildcard', NULL),
  ('cartoon-characters', 'Mojo Jojo', 2, 'Mojo Jojo — a draft-board staple from the Cartoon Characters pool.', 'snipe', NULL),
  ('cartoon-characters', 'Him', 10, 'Him — a draft-board staple from the Cartoon Characters pool.', 'main-character', NULL),
  ('cartoon-characters', 'The Rowdyruff Boys', 6, 'The Rowdyruff Boys — a draft-board staple from the Cartoon Characters pool.', 'underrated', NULL),
  ('cartoon-characters', 'Numbuh 1', 1, 'Numbuh 1 — a draft-board staple from the Cartoon Characters pool.', 'thief', NULL),
  ('cartoon-characters', 'Numbuh 2', 7, 'Numbuh 2 — a draft-board staple from the Cartoon Characters pool.', 'sleeper', NULL),
  ('cartoon-characters', 'Numbuh 3', 6, 'Numbuh 3 — a draft-board staple from the Cartoon Characters pool.', 'underrated', NULL),
  ('cartoon-characters', 'Numbuh 4', 4, 'Numbuh 4 — a draft-board staple from the Cartoon Characters pool.', 'solid-value', NULL),
  ('cartoon-characters', 'Numbuh 5', 3, 'Numbuh 5 — a draft-board staple from the Cartoon Characters pool.', 'chaotic', NULL),
  ('cartoon-characters', 'Father (KND)', 8, 'Father (KND) — a draft-board staple from the Cartoon Characters pool.', 'fan-favourite', NULL),
  ('cartoon-characters', 'Jimmy Neutron', 1, 'Jimmy Neutron — a draft-board staple from the Cartoon Characters pool.', 'thief', NULL),
  ('cartoon-characters', 'Timmy Turner', 3, 'Timmy Turner — a draft-board staple from the Cartoon Characters pool.', 'chaotic', NULL),
  ('cartoon-characters', 'Cosmo', 2, 'Cosmo — a draft-board staple from the Cartoon Characters pool.', 'snipe', NULL),
  ('cartoon-characters', 'Wanda', 6, 'Wanda — a draft-board staple from the Cartoon Characters pool.', 'underrated', NULL),
  ('cartoon-characters', 'Danny Phantom', 2, 'Danny Phantom — a draft-board staple from the Cartoon Characters pool.', 'snipe', NULL),
  ('cartoon-characters', 'Jimmy Two-Shoes', 7, 'Jimmy Two-Shoes — a draft-board staple from the Cartoon Characters pool.', 'sleeper', NULL),
  ('cartoon-characters', 'Harvey Beaks', 7, 'Harvey Beaks — a draft-board staple from the Cartoon Characters pool.', 'sleeper', NULL),
  ('cartoon-characters', 'Star Butterfly', 1, 'Star Butterfly — a draft-board staple from the Cartoon Characters pool.', 'thief', NULL),
  ('cartoon-characters', 'Marco Diaz', 10, 'Marco Diaz — a draft-board staple from the Cartoon Characters pool.', 'main-character', NULL),
  ('cartoon-characters', 'Arnold Shortman', 6, 'Arnold Shortman — a draft-board staple from the Cartoon Characters pool.', 'underrated', NULL),
  ('cartoon-characters', 'Helga Pataki', 2, 'Helga Pataki — a draft-board staple from the Cartoon Characters pool.', 'snipe', NULL),
  ('cartoon-characters', 'Rocko', 6, 'Rocko — a draft-board staple from the Cartoon Characters pool.', 'underrated', NULL),
  ('cartoon-characters', 'Heffer Wolfe', 2, 'Heffer Wolfe — a draft-board staple from the Cartoon Characters pool.', 'snipe', NULL),
  ('cartoon-characters', 'Ickis', 4, 'Ickis — a draft-board staple from the Cartoon Characters pool.', 'solid-value', NULL),
  ('cartoon-characters', 'Zim', 1, 'Zim — a draft-board staple from the Cartoon Characters pool.', 'thief', NULL),
  ('cartoon-characters', 'GIR', 3, 'GIR — a draft-board staple from the Cartoon Characters pool.', 'chaotic', NULL),
  ('cartoon-characters', 'Johnny Test', 10, 'Johnny Test — a draft-board staple from the Cartoon Characters pool.', 'main-character', NULL),
  ('cartoon-characters', 'Lazlo', 5, 'Lazlo — a draft-board staple from the Cartoon Characters pool.', 'wildcard', NULL),
  ('cartoon-characters', 'Chowder', 8, 'Chowder — a draft-board staple from the Cartoon Characters pool.', 'fan-favourite', NULL),
  ('anime-characters', 'Goku', 10, 'Goku — a draft-board staple from the Anime Characters pool.', 'main-character', 'Goku'),
  ('anime-characters', 'Saitama', 9, 'Saitama — a draft-board staple from the Anime Characters pool.', 'certified', NULL),
  ('anime-characters', 'Naruto Uzumaki', 8, 'Naruto Uzumaki — a draft-board staple from the Anime Characters pool.', 'fan-favourite', NULL),
  ('anime-characters', 'Luffy', 9, 'Luffy — a draft-board staple from the Anime Characters pool.', 'certified', NULL),
  ('anime-characters', 'Levi Ackerman', 8, 'Levi Ackerman — a draft-board staple from the Anime Characters pool.', 'fan-favourite', NULL),
  ('anime-characters', 'Itachi Uchiha', 4, 'Itachi Uchiha — a draft-board staple from the Anime Characters pool.', 'solid-value', NULL),
  ('anime-characters', 'Gojo Satoru', 4, 'Gojo Satoru — a draft-board staple from the Anime Characters pool.', 'solid-value', NULL),
  ('anime-characters', 'Eren Yeager', 5, 'Eren Yeager — a draft-board staple from the Anime Characters pool.', 'wildcard', NULL),
  ('anime-characters', 'Light Yagami', 3, 'Light Yagami — a draft-board staple from the Anime Characters pool.', 'chaotic', NULL),
  ('anime-characters', 'L', 5, 'L — a draft-board staple from the Anime Characters pool.', 'wildcard', NULL),
  ('anime-characters', 'Vegeta', 9, 'Vegeta — a draft-board staple from the Anime Characters pool.', 'certified', 'Vegeta'),
  ('anime-characters', 'Ichigo Kurosaki', 8, 'Ichigo Kurosaki — a draft-board staple from the Anime Characters pool.', 'fan-favourite', NULL),
  ('anime-characters', 'Edward Elric', 3, 'Edward Elric — a draft-board staple from the Anime Characters pool.', 'chaotic', NULL),
  ('anime-characters', 'Zoro', 8, 'Zoro — a draft-board staple from the Anime Characters pool.', 'fan-favourite', NULL),
  ('anime-characters', 'Madara Uchiha', 1, 'Madara Uchiha — a draft-board staple from the Anime Characters pool.', 'thief', NULL),
  ('anime-characters', 'Sasuke Uchiha', 5, 'Sasuke Uchiha — a draft-board staple from the Anime Characters pool.', 'wildcard', NULL),
  ('anime-characters', 'Killua Zoldyck', 3, 'Killua Zoldyck — a draft-board staple from the Anime Characters pool.', 'chaotic', NULL),
  ('anime-characters', 'Gon Freecss', 6, 'Gon Freecss — a draft-board staple from the Anime Characters pool.', 'underrated', NULL),
  ('anime-characters', 'Kaneki', 1, 'Kaneki — a draft-board staple from the Anime Characters pool.', 'thief', NULL),
  ('anime-characters', 'Ryomen Sukuna', 1, 'Ryomen Sukuna — a draft-board staple from the Anime Characters pool.', 'thief', NULL),
  ('anime-characters', 'Anos Voldigoad', 3, 'Anos Voldigoad — a draft-board staple from the Anime Characters pool.', 'chaotic', NULL),
  ('anime-characters', 'Rimuru Tempest', 1, 'Rimuru Tempest — a draft-board staple from the Anime Characters pool.', 'thief', NULL),
  ('anime-characters', 'Ainz Ooal Gown', 1, 'Ainz Ooal Gown — a draft-board staple from the Anime Characters pool.', 'thief', NULL),
  ('anime-characters', 'Tanjiro Kamado', 1, 'Tanjiro Kamado — a draft-board staple from the Anime Characters pool.', 'thief', NULL),
  ('anime-characters', 'Rengoku', 2, 'Rengoku — a draft-board staple from the Anime Characters pool.', 'snipe', NULL),
  ('anime-characters', 'Alucard (Hellsing)', 7, 'Alucard (Hellsing) — a draft-board staple from the Anime Characters pool.', 'sleeper', NULL),
  ('anime-characters', 'Guts', 4, 'Guts — a draft-board staple from the Anime Characters pool.', 'solid-value', NULL),
  ('anime-characters', 'Thorfinn', 3, 'Thorfinn — a draft-board staple from the Anime Characters pool.', 'chaotic', NULL),
  ('anime-characters', 'Senku Ishigami', 1, 'Senku Ishigami — a draft-board staple from the Anime Characters pool.', 'thief', NULL),
  ('anime-characters', 'Yusuke Urameshi', 3, 'Yusuke Urameshi — a draft-board staple from the Anime Characters pool.', 'chaotic', NULL),
  ('anime-characters', 'Kaguya Otsutsuki', 5, 'Kaguya Otsutsuki — a draft-board staple from the Anime Characters pool.', 'wildcard', NULL),
  ('anime-characters', 'Broly', 5, 'Broly — a draft-board staple from the Anime Characters pool.', 'wildcard', NULL),
  ('anime-characters', 'Jiren', 10, 'Jiren — a draft-board staple from the Anime Characters pool.', 'main-character', NULL),
  ('anime-characters', 'Beerus', 5, 'Beerus — a draft-board staple from the Anime Characters pool.', 'wildcard', NULL),
  ('anime-characters', 'Whis', 1, 'Whis — a draft-board staple from the Anime Characters pool.', 'thief', NULL),
  ('waifus', 'Yor Forger', 4, 'Yor Forger — a draft-board staple from the Waifus pool.', 'solid-value', NULL),
  ('waifus', 'Nico Robin', 7, 'Nico Robin — a draft-board staple from the Waifus pool.', 'sleeper', NULL),
  ('waifus', 'Boa Hancock', 6, 'Boa Hancock — a draft-board staple from the Waifus pool.', 'underrated', NULL),
  ('waifus', 'Tsunade', 10, 'Tsunade — a draft-board staple from the Waifus pool.', 'main-character', NULL),
  ('waifus', 'Yoruichi Shihouin', 7, 'Yoruichi Shihouin — a draft-board staple from the Waifus pool.', 'sleeper', NULL),
  ('waifus', 'Faye Valentine', 1, 'Faye Valentine — a draft-board staple from the Waifus pool.', 'thief', NULL),
  ('waifus', 'Riza Hawkeye', 3, 'Riza Hawkeye — a draft-board staple from the Waifus pool.', 'chaotic', NULL),
  ('waifus', 'Android 18', 5, 'Android 18 — a draft-board staple from the Waifus pool.', 'wildcard', NULL),
  ('waifus', 'Rangiku Matsumoto', 5, 'Rangiku Matsumoto — a draft-board staple from the Waifus pool.', 'wildcard', NULL),
  ('waifus', 'Esdeath', 10, 'Esdeath — a draft-board staple from the Waifus pool.', 'main-character', NULL),
  ('waifus', 'Nami', 7, 'Nami — a draft-board staple from the Waifus pool.', 'sleeper', NULL),
  ('waifus', 'Makima', 3, 'Makima — a draft-board staple from the Waifus pool.', 'chaotic', NULL),
  ('waifus', 'Power', 5, 'Power — a draft-board staple from the Waifus pool.', 'wildcard', NULL),
  ('waifus', 'Himeno', 3, 'Himeno — a draft-board staple from the Waifus pool.', 'chaotic', NULL),
  ('waifus', 'Erza Scarlet', 8, 'Erza Scarlet — a draft-board staple from the Waifus pool.', 'fan-favourite', NULL),
  ('waifus', 'Lucy Heartfilia', 3, 'Lucy Heartfilia — a draft-board staple from the Waifus pool.', 'chaotic', NULL),
  ('waifus', 'Bulma', 7, 'Bulma — a draft-board staple from the Waifus pool.', 'sleeper', NULL),
  ('waifus', 'Chi-Chi', 4, 'Chi-Chi — a draft-board staple from the Waifus pool.', 'solid-value', NULL),
  ('waifus', 'Videl', 8, 'Videl — a draft-board staple from the Waifus pool.', 'fan-favourite', NULL),
  ('waifus', 'Android 21', 1, 'Android 21 — a draft-board staple from the Waifus pool.', 'thief', NULL),
  ('waifus', 'Mai Shiranui', 1, 'Mai Shiranui — a draft-board staple from the Waifus pool.', 'thief', NULL),
  ('waifus', 'Juri Han', 5, 'Juri Han — a draft-board staple from the Waifus pool.', 'wildcard', NULL),
  ('waifus', 'Cammy White', 1, 'Cammy White — a draft-board staple from the Waifus pool.', 'thief', NULL),
  ('waifus', 'Chun-Li', 5, 'Chun-Li — a draft-board staple from the Waifus pool.', 'wildcard', NULL),
  ('waifus', '2B', 4, '2B — a draft-board staple from the Waifus pool.', 'solid-value', NULL),
  ('waifus', 'Tifa Lockhart', 1, 'Tifa Lockhart — a draft-board staple from the Waifus pool.', 'thief', NULL),
  ('waifus', 'Aerith Gainsborough', 9, 'Aerith Gainsborough — a draft-board staple from the Waifus pool.', 'certified', NULL),
  ('waifus', 'Yennefer of Vengerberg', 1, 'Yennefer of Vengerberg — a draft-board staple from the Waifus pool.', 'thief', NULL),
  ('waifus', 'Triss Merigold', 3, 'Triss Merigold — a draft-board staple from the Waifus pool.', 'chaotic', NULL),
  ('waifus', 'Ciri', 5, 'Ciri — a draft-board staple from the Waifus pool.', 'wildcard', NULL),
  ('waifus', 'Samus Aran', 1, 'Samus Aran — a draft-board staple from the Waifus pool.', 'thief', NULL),
  ('waifus', 'Bayonetta', 6, 'Bayonetta — a draft-board staple from the Waifus pool.', 'underrated', NULL),
  ('waifus', 'Elizabeth (BioShock)', 4, 'Elizabeth (BioShock) — a draft-board staple from the Waifus pool.', 'solid-value', NULL),
  ('waifus', 'Kitana', 3, 'Kitana — a draft-board staple from the Waifus pool.', 'chaotic', NULL),
  ('waifus', 'Mileena', 9, 'Mileena — a draft-board staple from the Waifus pool.', 'certified', NULL),
  ('waifus', 'Motoko Kusanagi', 3, 'Motoko Kusanagi — a draft-board staple from the Waifus pool.', 'chaotic', NULL),
  ('waifus', 'Revy', 8, 'Revy — a draft-board staple from the Waifus pool.', 'fan-favourite', NULL),
  ('waifus', 'Konan', 2, 'Konan — a draft-board staple from the Waifus pool.', 'snipe', NULL),
  ('waifus', 'Mei Terumi', 1, 'Mei Terumi — a draft-board staple from the Waifus pool.', 'thief', NULL),
  ('waifus', 'Albedo (Overlord)', 5, 'Albedo (Overlord) — a draft-board staple from the Waifus pool.', 'wildcard', NULL),
  ('dragon-ball-z-characters', 'Goku', 10, 'Goku — a draft-board staple from the Dragon Ball Z Characters pool.', 'main-character', 'Goku'),
  ('dragon-ball-z-characters', 'Vegeta', 9, 'Vegeta — a draft-board staple from the Dragon Ball Z Characters pool.', 'certified', 'Vegeta'),
  ('dragon-ball-z-characters', 'Gohan', 9, 'Gohan — a draft-board staple from the Dragon Ball Z Characters pool.', 'certified', 'Gohan'),
  ('dragon-ball-z-characters', 'Piccolo', 9, 'Piccolo — a draft-board staple from the Dragon Ball Z Characters pool.', 'certified', NULL),
  ('dragon-ball-z-characters', 'Future Trunks', 8, 'Future Trunks — a draft-board staple from the Dragon Ball Z Characters pool.', 'fan-favourite', NULL),
  ('dragon-ball-z-characters', 'Krillin', 7, 'Krillin — a draft-board staple from the Dragon Ball Z Characters pool.', 'sleeper', NULL),
  ('dragon-ball-z-characters', 'Frieza', 6, 'Frieza — a draft-board staple from the Dragon Ball Z Characters pool.', 'underrated', 'Frieza'),
  ('dragon-ball-z-characters', 'Cell', 10, 'Cell — a draft-board staple from the Dragon Ball Z Characters pool.', 'main-character', 'Cell'),
  ('dragon-ball-z-characters', 'Majin Buu', 7, 'Majin Buu — a draft-board staple from the Dragon Ball Z Characters pool.', 'sleeper', 'Majin Buu'),
  ('dragon-ball-z-characters', 'Android 17', 2, 'Android 17 — a draft-board staple from the Dragon Ball Z Characters pool.', 'snipe', NULL),
  ('dragon-ball-z-characters', 'Android 18', 5, 'Android 18 — a draft-board staple from the Dragon Ball Z Characters pool.', 'wildcard', NULL),
  ('dragon-ball-z-characters', 'Tien', 3, 'Tien — a draft-board staple from the Dragon Ball Z Characters pool.', 'chaotic', NULL),
  ('dragon-ball-z-characters', 'Yamcha', 5, 'Yamcha — a draft-board staple from the Dragon Ball Z Characters pool.', 'wildcard', NULL),
  ('dragon-ball-z-characters', 'Captain Ginyu', 8, 'Captain Ginyu — a draft-board staple from the Dragon Ball Z Characters pool.', 'fan-favourite', NULL),
  ('dragon-ball-z-characters', 'Bardock', 8, 'Bardock — a draft-board staple from the Dragon Ball Z Characters pool.', 'fan-favourite', NULL),
  ('dragon-ball-z-characters', 'Raditz', 5, 'Raditz — a draft-board staple from the Dragon Ball Z Characters pool.', 'wildcard', NULL),
  ('dragon-ball-z-characters', 'Nappa', 6, 'Nappa — a draft-board staple from the Dragon Ball Z Characters pool.', 'underrated', NULL),
  ('dragon-ball-z-characters', 'Mr. Satan', 3, 'Mr. Satan — a draft-board staple from the Dragon Ball Z Characters pool.', 'chaotic', NULL),
  ('dragon-ball-z-characters', 'Master Roshi', 1, 'Master Roshi — a draft-board staple from the Dragon Ball Z Characters pool.', 'thief', NULL),
  ('dragon-ball-z-characters', 'Chi-Chi', 4, 'Chi-Chi — a draft-board staple from the Dragon Ball Z Characters pool.', 'solid-value', NULL),
  ('dragon-ball-z-characters', 'Bulma', 7, 'Bulma — a draft-board staple from the Dragon Ball Z Characters pool.', 'sleeper', NULL),
  ('dragon-ball-z-characters', 'Videl', 5, 'Videl — a draft-board staple from the Dragon Ball Z Characters pool.', 'wildcard', NULL),
  ('dragon-ball-z-characters', 'Dende', 1, 'Dende — a draft-board staple from the Dragon Ball Z Characters pool.', 'thief', NULL),
  ('dragon-ball-z-characters', 'Mr. Popo', 1, 'Mr. Popo — a draft-board staple from the Dragon Ball Z Characters pool.', 'thief', NULL),
  ('dragon-ball-z-characters', 'Supreme Kai', 1, 'Supreme Kai — a draft-board staple from the Dragon Ball Z Characters pool.', 'thief', NULL),
  ('dragon-ball-z-characters', 'Goten', 6, 'Goten — a draft-board staple from the Dragon Ball Z Characters pool.', 'underrated', NULL),
  ('dragon-ball-z-characters', 'Kid Trunks', 1, 'Kid Trunks — a draft-board staple from the Dragon Ball Z Characters pool.', 'thief', NULL),
  ('dragon-ball-z-characters', 'Gotenks', 7, 'Gotenks — a draft-board staple from the Dragon Ball Z Characters pool.', 'sleeper', NULL),
  ('dragon-ball-z-characters', 'Vegito', 1, 'Vegito — a draft-board staple from the Dragon Ball Z Characters pool.', 'thief', NULL),
  ('dragon-ball-z-characters', 'Gogeta', 7, 'Gogeta — a draft-board staple from the Dragon Ball Z Characters pool.', 'sleeper', NULL),
  ('dragon-ball-z-characters', 'Super Saiyan Goku', 1, 'Super Saiyan Goku — a draft-board staple from the Dragon Ball Z Characters pool.', 'thief', 'Goku'),
  ('dragon-ball-z-characters', 'Super Saiyan 2 Gohan', 2, 'Super Saiyan 2 Gohan — a draft-board staple from the Dragon Ball Z Characters pool.', 'snipe', 'Gohan')
) AS v(slug, name, price, description, meme_tag, family)
JOIN categories c ON c.slug = v.slug
ON CONFLICT (category_id, name) DO UPDATE SET
  price = EXCLUDED.price,
  description = EXCLUDED.description,
  meme_tag = EXCLUDED.meme_tag,
  family = EXCLUDED.family;
