/*
 # SETUP_NEW_CATEGORIES_V2_5.sql
 # Adds Marvel, DC, Marvel vs DC, Westeros, Star Wars categories + items.
 # Idempotent upserts. Does not touch existing categories (incl. marvel-villains).
 # Execution: 1) this file  2) UPDATE_NEW_CATEGORY_IMAGES_V2_5.sql
 # Generated: 2026-12-03T09:44:26.772Z
 */

-- Category: marvel-characters
INSERT INTO categories (slug, name, description, objective, emoji, group_name, accent, memes, sort_order, is_active)
VALUES (
  'marvel-characters',
  'Marvel Characters',
  'Avengers, X-Men, Guardians and multiverse menace on a $20 budget.',
  'Build the ultimate Marvel team.',
  '🦸',
  'Comics & Superheroes',
  'grape',
  '["Bro assembled the Avengers.","Infinity Stones on a budget.","The multiverse is cooked.","Generational hero arc.","Absolute cinema."]'::jsonb,
  29,
  true
)
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  objective = EXCLUDED.objective,
  emoji = EXCLUDED.emoji,
  group_name = EXCLUDED.group_name,
  accent = EXCLUDED.accent,
  memes = EXCLUDED.memes,
  sort_order = EXCLUDED.sort_order,
  is_active = true;

INSERT INTO category_items (category_id, name, price, description, meme_tag, family)
SELECT c.id, v.name, v.price, v.description, v.meme_tag, v.family
FROM (VALUES
  ('marvel-characters', 'Iron Man', 1, 'Iron Man — a draft-board staple from the Marvel Characters pool. [role=hero]', 'thief', 'iron-man'),
  ('marvel-characters', 'Captain America', 1, 'Captain America — a draft-board staple from the Marvel Characters pool. [role=hero]', 'thief', 'captain-america'),
  ('marvel-characters', 'Thor', 1, 'Thor — a draft-board staple from the Marvel Characters pool. [role=hero]', 'thief', 'thor'),
  ('marvel-characters', 'Hulk', 1, 'Hulk — a draft-board staple from the Marvel Characters pool. [role=hero]', 'thief', 'hulk'),
  ('marvel-characters', 'Black Widow', 5, 'Black Widow — a draft-board staple from the Marvel Characters pool. [role=hero]', 'wildcard', 'black-widow'),
  ('marvel-characters', 'Hawkeye', 2, 'Hawkeye — a draft-board staple from the Marvel Characters pool. [role=hero]', 'snipe', 'hawkeye'),
  ('marvel-characters', 'Spider-Man', 2, 'Spider-Man — a draft-board staple from the Marvel Characters pool. [role=hero]', 'snipe', 'spider-man'),
  ('marvel-characters', 'Doctor Strange', 1, 'Doctor Strange — a draft-board staple from the Marvel Characters pool. [role=hero]', 'thief', 'doctor-strange'),
  ('marvel-characters', 'Scarlet Witch', 4, 'Scarlet Witch — a draft-board staple from the Marvel Characters pool. [role=antihero]', 'chaotic', 'scarlet-witch'),
  ('marvel-characters', 'Vision', 4, 'Vision — a draft-board staple from the Marvel Characters pool. [role=hero]', 'chaotic', 'vision'),
  ('marvel-characters', 'Falcon', 9, 'Falcon — a draft-board staple from the Marvel Characters pool. [role=hero]', 'main-character', 'falcon'),
  ('marvel-characters', 'Winter Soldier', 1, 'Winter Soldier — a draft-board staple from the Marvel Characters pool. [role=antihero]', 'thief', 'winter-soldier'),
  ('marvel-characters', 'Black Panther', 4, 'Black Panther — a draft-board staple from the Marvel Characters pool. [role=hero]', 'chaotic', 'black-panther'),
  ('marvel-characters', 'Shuri', 7, 'Shuri — a draft-board staple from the Marvel Characters pool. [role=hero]', 'certified', 'shuri'),
  ('marvel-characters', 'Okoye', 2, 'Okoye — a draft-board staple from the Marvel Characters pool. [role=hero]', 'snipe', 'okoye'),
  ('marvel-characters', 'Ant-Man', 1, 'Ant-Man — a draft-board staple from the Marvel Characters pool. [role=hero]', 'thief', 'ant-man'),
  ('marvel-characters', 'Wasp', 4, 'Wasp — a draft-board staple from the Marvel Characters pool. [role=hero]', 'chaotic', 'wasp'),
  ('marvel-characters', 'Captain Marvel', 3, 'Captain Marvel — a draft-board staple from the Marvel Characters pool. [role=hero]', 'chaotic', 'captain-marvel'),
  ('marvel-characters', 'Nick Fury', 2, 'Nick Fury — a draft-board staple from the Marvel Characters pool. [role=hero]', 'snipe', 'nick-fury'),
  ('marvel-characters', 'War Machine', 3, 'War Machine — a draft-board staple from the Marvel Characters pool. [role=hero]', 'chaotic', 'war-machine'),
  ('marvel-characters', 'Star-Lord', 1, 'Star-Lord — a draft-board staple from the Marvel Characters pool. [role=hero]', 'thief', 'star-lord'),
  ('marvel-characters', 'Gamora', 4, 'Gamora — a draft-board staple from the Marvel Characters pool. [role=antihero]', 'chaotic', 'gamora'),
  ('marvel-characters', 'Drax', 1, 'Drax — a draft-board staple from the Marvel Characters pool. [role=hero]', 'thief', 'drax'),
  ('marvel-characters', 'Rocket Raccoon', 1, 'Rocket Raccoon — a draft-board staple from the Marvel Characters pool. [role=hero]', 'thief', 'rocket'),
  ('marvel-characters', 'Groot', 3, 'Groot — a draft-board staple from the Marvel Characters pool. [role=hero]', 'chaotic', 'groot'),
  ('marvel-characters', 'Nebula', 4, 'Nebula — a draft-board staple from the Marvel Characters pool. [role=antihero]', 'chaotic', 'nebula'),
  ('marvel-characters', 'Mantis', 2, 'Mantis — a draft-board staple from the Marvel Characters pool. [role=hero]', 'snipe', 'mantis'),
  ('marvel-characters', 'Wolverine', 3, 'Wolverine — a draft-board staple from the Marvel Characters pool. [role=antihero]', 'chaotic', 'wolverine'),
  ('marvel-characters', 'Deadpool', 5, 'Deadpool — a draft-board staple from the Marvel Characters pool. [role=antihero]', 'wildcard', 'deadpool'),
  ('marvel-characters', 'Storm', 5, 'Storm — a draft-board staple from the Marvel Characters pool. [role=hero]', 'wildcard', 'storm'),
  ('marvel-characters', 'Jean Grey', 3, 'Jean Grey — a draft-board staple from the Marvel Characters pool. [role=hero]', 'chaotic', 'jean-grey'),
  ('marvel-characters', 'Cyclops', 3, 'Cyclops — a draft-board staple from the Marvel Characters pool. [role=hero]', 'chaotic', 'cyclops'),
  ('marvel-characters', 'Professor X', 1, 'Professor X — a draft-board staple from the Marvel Characters pool. [role=hero]', 'thief', 'professor-x'),
  ('marvel-characters', 'Beast', 1, 'Beast — a draft-board staple from the Marvel Characters pool. [role=hero]', 'thief', 'beast'),
  ('marvel-characters', 'Nightcrawler', 1, 'Nightcrawler — a draft-board staple from the Marvel Characters pool. [role=hero]', 'thief', 'nightcrawler'),
  ('marvel-characters', 'Rogue', 1, 'Rogue — a draft-board staple from the Marvel Characters pool. [role=hero]', 'thief', 'rogue'),
  ('marvel-characters', 'Gambit', 9, 'Gambit — a draft-board staple from the Marvel Characters pool. [role=antihero]', 'main-character', 'gambit'),
  ('marvel-characters', 'Iceman', 1, 'Iceman — a draft-board staple from the Marvel Characters pool. [role=hero]', 'thief', 'iceman'),
  ('marvel-characters', 'Colossus', 1, 'Colossus — a draft-board staple from the Marvel Characters pool. [role=hero]', 'thief', 'colossus'),
  ('marvel-characters', 'Psylocke', 9, 'Psylocke — a draft-board staple from the Marvel Characters pool. [role=hero]', 'main-character', 'psylocke'),
  ('marvel-characters', 'Mr. Fantastic', 2, 'Mr. Fantastic — a draft-board staple from the Marvel Characters pool. [role=hero]', 'snipe', 'mr-fantastic'),
  ('marvel-characters', 'Invisible Woman', 3, 'Invisible Woman — a draft-board staple from the Marvel Characters pool. [role=hero]', 'chaotic', 'invisible-woman'),
  ('marvel-characters', 'Human Torch', 4, 'Human Torch — a draft-board staple from the Marvel Characters pool. [role=hero]', 'chaotic', 'human-torch'),
  ('marvel-characters', 'The Thing', 1, 'The Thing — a draft-board staple from the Marvel Characters pool. [role=hero]', 'thief', 'the-thing'),
  ('marvel-characters', 'Silver Surfer', 5, 'Silver Surfer — a draft-board staple from the Marvel Characters pool. [role=antihero]', 'wildcard', 'silver-surfer'),
  ('marvel-characters', 'Sentry', 4, 'Sentry — a draft-board staple from the Marvel Characters pool. [role=antihero]', 'chaotic', 'sentry'),
  ('marvel-characters', 'Ghost Rider', 2, 'Ghost Rider — a draft-board staple from the Marvel Characters pool. [role=antihero]', 'snipe', 'ghost-rider'),
  ('marvel-characters', 'Moon Knight', 1, 'Moon Knight — a draft-board staple from the Marvel Characters pool. [role=antihero]', 'thief', 'moon-knight'),
  ('marvel-characters', 'Daredevil', 1, 'Daredevil — a draft-board staple from the Marvel Characters pool. [role=hero]', 'thief', 'daredevil'),
  ('marvel-characters', 'Punisher', 1, 'Punisher — a draft-board staple from the Marvel Characters pool. [role=antihero]', 'thief', 'punisher'),
  ('marvel-characters', 'Elektra', 2, 'Elektra — a draft-board staple from the Marvel Characters pool. [role=antihero]', 'snipe', 'elektra'),
  ('marvel-characters', 'Jessica Jones', 3, 'Jessica Jones — a draft-board staple from the Marvel Characters pool. [role=antihero]', 'chaotic', 'jessica-jones'),
  ('marvel-characters', 'Luke Cage', 2, 'Luke Cage — a draft-board staple from the Marvel Characters pool. [role=hero]', 'snipe', 'luke-cage'),
  ('marvel-characters', 'Iron Fist', 1, 'Iron Fist — a draft-board staple from the Marvel Characters pool. [role=hero]', 'thief', 'iron-fist'),
  ('marvel-characters', 'Shang-Chi', 3, 'Shang-Chi — a draft-board staple from the Marvel Characters pool. [role=hero]', 'chaotic', 'shang-chi'),
  ('marvel-characters', 'Ms. Marvel', 2, 'Ms. Marvel — a draft-board staple from the Marvel Characters pool. [role=hero]', 'snipe', 'ms-marvel'),
  ('marvel-characters', 'She-Hulk', 7, 'She-Hulk — a draft-board staple from the Marvel Characters pool. [role=hero]', 'certified', 'she-hulk'),
  ('marvel-characters', 'Thanos', 7, 'Thanos — a draft-board staple from the Marvel Characters pool. [role=villain]', 'certified', 'thanos'),
  ('marvel-characters', 'Doctor Doom', 3, 'Doctor Doom — a draft-board staple from the Marvel Characters pool. [role=villain]', 'chaotic', 'doctor-doom'),
  ('marvel-characters', 'Magneto', 1, 'Magneto — a draft-board staple from the Marvel Characters pool. [role=villain]', 'thief', 'magneto'),
  ('marvel-characters', 'Loki', 7, 'Loki — a draft-board staple from the Marvel Characters pool. [role=antihero]', 'certified', 'loki'),
  ('marvel-characters', 'Venom', 2, 'Venom — a draft-board staple from the Marvel Characters pool. [role=antihero]', 'snipe', 'venom'),
  ('marvel-characters', 'Galactus', 2, 'Galactus — a draft-board staple from the Marvel Characters pool. [role=villain]', 'snipe', 'galactus'),
  ('marvel-characters', 'Ultron', 4, 'Ultron — a draft-board staple from the Marvel Characters pool. [role=villain]', 'chaotic', 'ultron'),
  ('marvel-characters', 'Green Goblin', 5, 'Green Goblin — a draft-board staple from the Marvel Characters pool. [role=villain]', 'wildcard', 'green-goblin'),
  ('marvel-characters', 'Kingpin', 2, 'Kingpin — a draft-board staple from the Marvel Characters pool. [role=villain]', 'snipe', 'kingpin'),
  ('marvel-characters', 'Killmonger', 1, 'Killmonger — a draft-board staple from the Marvel Characters pool. [role=villain]', 'thief', 'killmonger'),
  ('marvel-characters', 'Hela', 2, 'Hela — a draft-board staple from the Marvel Characters pool. [role=villain]', 'snipe', 'hela'),
  ('marvel-characters', 'Kang the Conqueror', 1, 'Kang the Conqueror — a draft-board staple from the Marvel Characters pool. [role=villain]', 'thief', 'kang'),
  ('marvel-characters', 'Mystique', 1, 'Mystique — a draft-board staple from the Marvel Characters pool. [role=villain]', 'thief', 'mystique')
) AS v(slug, name, price, description, meme_tag, family)
JOIN categories c ON c.slug = v.slug
ON CONFLICT (category_id, name) DO UPDATE SET
  price = EXCLUDED.price,
  description = EXCLUDED.description,
  meme_tag = EXCLUDED.meme_tag,
  family = EXCLUDED.family,
  is_active = true;

-- Category: dc-characters
INSERT INTO categories (slug, name, description, objective, emoji, group_name, accent, memes, sort_order, is_active)
VALUES (
  'dc-characters',
  'DC Characters',
  'Justice League icons and Gotham nightmares on a tight budget.',
  'Build the ultimate DC team.',
  '🦇',
  'Comics & Superheroes',
  'punch',
  '["Bro built the Justice League.","Gotham is cooked.","Absolute cinema.","Generational aura.","The Batcave is empty."]'::jsonb,
  30,
  true
)
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  objective = EXCLUDED.objective,
  emoji = EXCLUDED.emoji,
  group_name = EXCLUDED.group_name,
  accent = EXCLUDED.accent,
  memes = EXCLUDED.memes,
  sort_order = EXCLUDED.sort_order,
  is_active = true;

INSERT INTO category_items (category_id, name, price, description, meme_tag, family)
SELECT c.id, v.name, v.price, v.description, v.meme_tag, v.family
FROM (VALUES
  ('dc-characters', 'Batman', 1, 'Batman — a draft-board staple from the DC Characters pool. [role=hero]', 'thief', 'batman'),
  ('dc-characters', 'Superman', 3, 'Superman — a draft-board staple from the DC Characters pool. [role=hero]', 'chaotic', 'superman'),
  ('dc-characters', 'Wonder Woman', 2, 'Wonder Woman — a draft-board staple from the DC Characters pool. [role=hero]', 'snipe', 'wonder-woman'),
  ('dc-characters', 'The Flash', 1, 'The Flash — a draft-board staple from the DC Characters pool. [role=hero]', 'thief', 'the-flash'),
  ('dc-characters', 'Aquaman', 1, 'Aquaman — a draft-board staple from the DC Characters pool. [role=hero]', 'thief', 'aquaman'),
  ('dc-characters', 'Green Lantern', 5, 'Green Lantern — a draft-board staple from the DC Characters pool. [role=hero]', 'wildcard', 'green-lantern'),
  ('dc-characters', 'Cyborg', 1, 'Cyborg — a draft-board staple from the DC Characters pool. [role=hero]', 'thief', 'cyborg'),
  ('dc-characters', 'Martian Manhunter', 7, 'Martian Manhunter — a draft-board staple from the DC Characters pool. [role=hero]', 'certified', 'martian-manhunter'),
  ('dc-characters', 'Nightwing', 9, 'Nightwing — a draft-board staple from the DC Characters pool. [role=hero]', 'main-character', 'nightwing'),
  ('dc-characters', 'Red Hood', 1, 'Red Hood — a draft-board staple from the DC Characters pool. [role=antihero]', 'thief', 'red-hood'),
  ('dc-characters', 'Robin (Damian Wayne)', 3, 'Robin (Damian Wayne) — a draft-board staple from the DC Characters pool. [role=hero]', 'chaotic', 'robin-damian'),
  ('dc-characters', 'Batgirl', 9, 'Batgirl — a draft-board staple from the DC Characters pool. [role=hero]', 'main-character', 'batgirl'),
  ('dc-characters', 'Oracle', 1, 'Oracle — a draft-board staple from the DC Characters pool. [role=hero]', 'thief', 'oracle'),
  ('dc-characters', 'Catwoman', 3, 'Catwoman — a draft-board staple from the DC Characters pool. [role=antihero]', 'chaotic', 'catwoman'),
  ('dc-characters', 'Huntress', 1, 'Huntress — a draft-board staple from the DC Characters pool. [role=hero]', 'thief', 'huntress'),
  ('dc-characters', 'Shazam', 3, 'Shazam — a draft-board staple from the DC Characters pool. [role=hero]', 'chaotic', 'shazam'),
  ('dc-characters', 'Doctor Fate', 1, 'Doctor Fate — a draft-board staple from the DC Characters pool. [role=hero]', 'thief', 'doctor-fate'),
  ('dc-characters', 'Constantine', 3, 'Constantine — a draft-board staple from the DC Characters pool. [role=antihero]', 'chaotic', 'constantine'),
  ('dc-characters', 'Zatanna', 2, 'Zatanna — a draft-board staple from the DC Characters pool. [role=hero]', 'snipe', 'zatanna'),
  ('dc-characters', 'Hawkman', 2, 'Hawkman — a draft-board staple from the DC Characters pool. [role=hero]', 'snipe', 'hawkman'),
  ('dc-characters', 'Hawkgirl', 4, 'Hawkgirl — a draft-board staple from the DC Characters pool. [role=hero]', 'chaotic', 'hawkgirl'),
  ('dc-characters', 'Green Arrow', 9, 'Green Arrow — a draft-board staple from the DC Characters pool. [role=hero]', 'main-character', 'green-arrow'),
  ('dc-characters', 'Black Canary', 2, 'Black Canary — a draft-board staple from the DC Characters pool. [role=hero]', 'snipe', 'black-canary'),
  ('dc-characters', 'Supergirl', 4, 'Supergirl — a draft-board staple from the DC Characters pool. [role=hero]', 'chaotic', 'supergirl'),
  ('dc-characters', 'Superboy', 5, 'Superboy — a draft-board staple from the DC Characters pool. [role=hero]', 'wildcard', 'superboy'),
  ('dc-characters', 'Raven', 4, 'Raven — a draft-board staple from the DC Characters pool. [role=hero]', 'chaotic', 'raven'),
  ('dc-characters', 'Starfire', 4, 'Starfire — a draft-board staple from the DC Characters pool. [role=hero]', 'chaotic', 'starfire'),
  ('dc-characters', 'Beast Boy', 2, 'Beast Boy — a draft-board staple from the DC Characters pool. [role=hero]', 'snipe', 'beast-boy'),
  ('dc-characters', 'Cyborg (Teen Titans)', 3, 'Cyborg (Teen Titans) — a draft-board staple from the DC Characters pool. [role=hero]', 'chaotic', 'cyborg-titans'),
  ('dc-characters', 'Static', 1, 'Static — a draft-board staple from the DC Characters pool. [role=hero]', 'thief', 'static'),
  ('dc-characters', 'Blue Beetle', 2, 'Blue Beetle — a draft-board staple from the DC Characters pool. [role=hero]', 'snipe', 'blue-beetle'),
  ('dc-characters', 'Booster Gold', 1, 'Booster Gold — a draft-board staple from the DC Characters pool. [role=hero]', 'thief', 'booster-gold'),
  ('dc-characters', 'Plastic Man', 5, 'Plastic Man — a draft-board staple from the DC Characters pool. [role=hero]', 'wildcard', 'plastic-man'),
  ('dc-characters', 'Atom', 7, 'Atom — a draft-board staple from the DC Characters pool. [role=hero]', 'certified', 'atom'),
  ('dc-characters', 'Firestorm', 1, 'Firestorm — a draft-board staple from the DC Characters pool. [role=hero]', 'thief', 'firestorm'),
  ('dc-characters', 'Vixen', 2, 'Vixen — a draft-board staple from the DC Characters pool. [role=hero]', 'snipe', 'vixen'),
  ('dc-characters', 'Swamp Thing', 7, 'Swamp Thing — a draft-board staple from the DC Characters pool. [role=antihero]', 'certified', 'swamp-thing'),
  ('dc-characters', 'Spectre', 4, 'Spectre — a draft-board staple from the DC Characters pool. [role=antihero]', 'chaotic', 'spectre'),
  ('dc-characters', 'Joker', 4, 'Joker — a draft-board staple from the DC Characters pool. [role=villain]', 'chaotic', 'joker'),
  ('dc-characters', 'Harley Quinn', 3, 'Harley Quinn — a draft-board staple from the DC Characters pool. [role=antihero]', 'chaotic', 'harley-quinn'),
  ('dc-characters', 'Deathstroke', 1, 'Deathstroke — a draft-board staple from the DC Characters pool. [role=antihero]', 'thief', 'deathstroke'),
  ('dc-characters', 'Darkseid', 1, 'Darkseid — a draft-board staple from the DC Characters pool. [role=villain]', 'thief', 'darkseid'),
  ('dc-characters', 'Doomsday', 1, 'Doomsday — a draft-board staple from the DC Characters pool. [role=villain]', 'thief', 'doomsday'),
  ('dc-characters', 'Lex Luthor', 2, 'Lex Luthor — a draft-board staple from the DC Characters pool. [role=villain]', 'snipe', 'lex-luthor'),
  ('dc-characters', 'Black Adam', 2, 'Black Adam — a draft-board staple from the DC Characters pool. [role=antihero]', 'snipe', 'black-adam'),
  ('dc-characters', 'Reverse Flash', 5, 'Reverse Flash — a draft-board staple from the DC Characters pool. [role=villain]', 'wildcard', 'reverse-flash'),
  ('dc-characters', 'Bane', 2, 'Bane — a draft-board staple from the DC Characters pool. [role=villain]', 'snipe', 'bane'),
  ('dc-characters', 'Scarecrow', 1, 'Scarecrow — a draft-board staple from the DC Characters pool. [role=villain]', 'thief', 'scarecrow'),
  ('dc-characters', 'Two-Face', 2, 'Two-Face — a draft-board staple from the DC Characters pool. [role=villain]', 'snipe', 'two-face'),
  ('dc-characters', 'Penguin', 1, 'Penguin — a draft-board staple from the DC Characters pool. [role=villain]', 'thief', 'penguin'),
  ('dc-characters', 'Riddler', 5, 'Riddler — a draft-board staple from the DC Characters pool. [role=villain]', 'wildcard', 'riddler'),
  ('dc-characters', 'Ra''s al Ghul', 1, 'Ra''s al Ghul — a draft-board staple from the DC Characters pool. [role=villain]', 'thief', 'ras-al-ghul'),
  ('dc-characters', 'Talia al Ghul', 3, 'Talia al Ghul — a draft-board staple from the DC Characters pool. [role=villain]', 'chaotic', 'talia-al-ghul'),
  ('dc-characters', 'Poison Ivy', 4, 'Poison Ivy — a draft-board staple from the DC Characters pool. [role=antihero]', 'chaotic', 'poison-ivy'),
  ('dc-characters', 'Mr. Freeze', 3, 'Mr. Freeze — a draft-board staple from the DC Characters pool. [role=villain]', 'chaotic', 'mr-freeze'),
  ('dc-characters', 'Sinestro', 4, 'Sinestro — a draft-board staple from the DC Characters pool. [role=villain]', 'chaotic', 'sinestro'),
  ('dc-characters', 'Cheetah', 1, 'Cheetah — a draft-board staple from the DC Characters pool. [role=villain]', 'thief', 'cheetah'),
  ('dc-characters', 'Ares', 3, 'Ares — a draft-board staple from the DC Characters pool. [role=villain]', 'chaotic', 'ares-dc'),
  ('dc-characters', 'Brainiac', 1, 'Brainiac — a draft-board staple from the DC Characters pool. [role=villain]', 'thief', 'brainiac'),
  ('dc-characters', 'General Zod', 2, 'General Zod — a draft-board staple from the DC Characters pool. [role=villain]', 'snipe', 'general-zod'),
  ('dc-characters', 'Steppenwolf', 1, 'Steppenwolf — a draft-board staple from the DC Characters pool. [role=villain]', 'thief', 'steppenwolf'),
  ('dc-characters', 'Amanda Waller', 1, 'Amanda Waller — a draft-board staple from the DC Characters pool. [role=antihero]', 'thief', 'amanda-waller'),
  ('dc-characters', 'Peacemaker', 1, 'Peacemaker — a draft-board staple from the DC Characters pool. [role=antihero]', 'thief', 'peacemaker'),
  ('dc-characters', 'Bloodsport', 1, 'Bloodsport — a draft-board staple from the DC Characters pool. [role=antihero]', 'thief', 'bloodsport'),
  ('dc-characters', 'King Shark', 2, 'King Shark — a draft-board staple from the DC Characters pool. [role=antihero]', 'snipe', 'king-shark')
) AS v(slug, name, price, description, meme_tag, family)
JOIN categories c ON c.slug = v.slug
ON CONFLICT (category_id, name) DO UPDATE SET
  price = EXCLUDED.price,
  description = EXCLUDED.description,
  meme_tag = EXCLUDED.meme_tag,
  family = EXCLUDED.family,
  is_active = true;

-- Category: marvel-vs-dc-superheroes
INSERT INTO categories (slug, name, description, objective, emoji, group_name, accent, memes, sort_order, is_active)
VALUES (
  'marvel-vs-dc-superheroes',
  'Superheroes: Marvel vs DC',
  'Heroes only. Marvel and DC share one auction floor.',
  'Assemble the strongest superhero team across both universes.',
  '⚡',
  'Comics & Superheroes',
  'lime',
  '["Crossover event incoming.","Who wins the draft?","Generational aura.","Absolute cinema.","The multiverse is cooking."]'::jsonb,
  31,
  true
)
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  objective = EXCLUDED.objective,
  emoji = EXCLUDED.emoji,
  group_name = EXCLUDED.group_name,
  accent = EXCLUDED.accent,
  memes = EXCLUDED.memes,
  sort_order = EXCLUDED.sort_order,
  is_active = true;

INSERT INTO category_items (category_id, name, price, description, meme_tag, family)
SELECT c.id, v.name, v.price, v.description, v.meme_tag, v.family
FROM (VALUES
  ('marvel-vs-dc-superheroes', 'Iron Man', 3, 'Iron Man — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=marvel]', 'chaotic', 'iron-man'),
  ('marvel-vs-dc-superheroes', 'Captain America', 1, 'Captain America — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=marvel]', 'thief', 'captain-america'),
  ('marvel-vs-dc-superheroes', 'Thor', 1, 'Thor — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=marvel]', 'thief', 'thor'),
  ('marvel-vs-dc-superheroes', 'Hulk', 3, 'Hulk — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=marvel]', 'chaotic', 'hulk'),
  ('marvel-vs-dc-superheroes', 'Spider-Man', 4, 'Spider-Man — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=marvel]', 'chaotic', 'spider-man'),
  ('marvel-vs-dc-superheroes', 'Doctor Strange', 4, 'Doctor Strange — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=marvel]', 'chaotic', 'doctor-strange'),
  ('marvel-vs-dc-superheroes', 'Black Panther', 2, 'Black Panther — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=marvel]', 'snipe', 'black-panther'),
  ('marvel-vs-dc-superheroes', 'Captain Marvel', 5, 'Captain Marvel — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=marvel]', 'wildcard', 'captain-marvel'),
  ('marvel-vs-dc-superheroes', 'Wolverine', 2, 'Wolverine — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=antihero, universe=marvel]', 'snipe', 'wolverine'),
  ('marvel-vs-dc-superheroes', 'Storm', 1, 'Storm — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=marvel]', 'thief', 'storm'),
  ('marvel-vs-dc-superheroes', 'Jean Grey', 4, 'Jean Grey — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=marvel]', 'chaotic', 'jean-grey'),
  ('marvel-vs-dc-superheroes', 'Professor X', 5, 'Professor X — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=marvel]', 'wildcard', 'professor-x'),
  ('marvel-vs-dc-superheroes', 'Deadpool', 7, 'Deadpool — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=antihero, universe=marvel]', 'certified', 'deadpool'),
  ('marvel-vs-dc-superheroes', 'Star-Lord', 1, 'Star-Lord — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=marvel]', 'thief', 'star-lord'),
  ('marvel-vs-dc-superheroes', 'Gamora', 4, 'Gamora — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=antihero, universe=marvel]', 'chaotic', 'gamora'),
  ('marvel-vs-dc-superheroes', 'Groot', 1, 'Groot — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=marvel]', 'thief', 'groot'),
  ('marvel-vs-dc-superheroes', 'Rocket Raccoon', 1, 'Rocket Raccoon — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=marvel]', 'thief', 'rocket'),
  ('marvel-vs-dc-superheroes', 'Ant-Man', 4, 'Ant-Man — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=marvel]', 'chaotic', 'ant-man'),
  ('marvel-vs-dc-superheroes', 'Wasp', 1, 'Wasp — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=marvel]', 'thief', 'wasp'),
  ('marvel-vs-dc-superheroes', 'Scarlet Witch', 4, 'Scarlet Witch — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=antihero, universe=marvel]', 'chaotic', 'scarlet-witch'),
  ('marvel-vs-dc-superheroes', 'Vision', 2, 'Vision — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=marvel]', 'snipe', 'vision'),
  ('marvel-vs-dc-superheroes', 'Black Widow', 3, 'Black Widow — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=marvel]', 'chaotic', 'black-widow'),
  ('marvel-vs-dc-superheroes', 'Hawkeye', 2, 'Hawkeye — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=marvel]', 'snipe', 'hawkeye'),
  ('marvel-vs-dc-superheroes', 'Shang-Chi', 3, 'Shang-Chi — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=marvel]', 'chaotic', 'shang-chi'),
  ('marvel-vs-dc-superheroes', 'Ms. Marvel', 1, 'Ms. Marvel — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=marvel]', 'thief', 'ms-marvel'),
  ('marvel-vs-dc-superheroes', 'She-Hulk', 1, 'She-Hulk — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=marvel]', 'thief', 'she-hulk'),
  ('marvel-vs-dc-superheroes', 'Daredevil', 1, 'Daredevil — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=marvel]', 'thief', 'daredevil'),
  ('marvel-vs-dc-superheroes', 'Ghost Rider', 1, 'Ghost Rider — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=antihero, universe=marvel]', 'thief', 'ghost-rider'),
  ('marvel-vs-dc-superheroes', 'Silver Surfer', 1, 'Silver Surfer — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=antihero, universe=marvel]', 'thief', 'silver-surfer'),
  ('marvel-vs-dc-superheroes', 'Mr. Fantastic', 1, 'Mr. Fantastic — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=marvel]', 'thief', 'mr-fantastic'),
  ('marvel-vs-dc-superheroes', 'Invisible Woman', 1, 'Invisible Woman — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=marvel]', 'thief', 'invisible-woman'),
  ('marvel-vs-dc-superheroes', 'The Thing', 1, 'The Thing — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=marvel]', 'thief', 'the-thing'),
  ('marvel-vs-dc-superheroes', 'Batman', 2, 'Batman — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=dc]', 'snipe', 'batman'),
  ('marvel-vs-dc-superheroes', 'Superman', 4, 'Superman — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=dc]', 'chaotic', 'superman'),
  ('marvel-vs-dc-superheroes', 'Wonder Woman', 1, 'Wonder Woman — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=dc]', 'thief', 'wonder-woman'),
  ('marvel-vs-dc-superheroes', 'The Flash', 1, 'The Flash — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=dc]', 'thief', 'the-flash'),
  ('marvel-vs-dc-superheroes', 'Aquaman', 1, 'Aquaman — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=dc]', 'thief', 'aquaman'),
  ('marvel-vs-dc-superheroes', 'Green Lantern', 5, 'Green Lantern — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=dc]', 'wildcard', 'green-lantern'),
  ('marvel-vs-dc-superheroes', 'Cyborg', 9, 'Cyborg — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=dc]', 'main-character', 'cyborg'),
  ('marvel-vs-dc-superheroes', 'Nightwing', 4, 'Nightwing — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=dc]', 'chaotic', 'nightwing'),
  ('marvel-vs-dc-superheroes', 'Batgirl', 2, 'Batgirl — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=dc]', 'snipe', 'batgirl'),
  ('marvel-vs-dc-superheroes', 'Shazam', 2, 'Shazam — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=dc]', 'snipe', 'shazam'),
  ('marvel-vs-dc-superheroes', 'Doctor Fate', 7, 'Doctor Fate — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=dc]', 'certified', 'doctor-fate'),
  ('marvel-vs-dc-superheroes', 'Zatanna', 5, 'Zatanna — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=dc]', 'wildcard', 'zatanna'),
  ('marvel-vs-dc-superheroes', 'Green Arrow', 5, 'Green Arrow — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=dc]', 'wildcard', 'green-arrow'),
  ('marvel-vs-dc-superheroes', 'Black Canary', 3, 'Black Canary — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=dc]', 'chaotic', 'black-canary'),
  ('marvel-vs-dc-superheroes', 'Supergirl', 3, 'Supergirl — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=dc]', 'chaotic', 'supergirl'),
  ('marvel-vs-dc-superheroes', 'Martian Manhunter', 2, 'Martian Manhunter — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=dc]', 'snipe', 'martian-manhunter'),
  ('marvel-vs-dc-superheroes', 'Hawkman', 2, 'Hawkman — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=dc]', 'snipe', 'hawkman'),
  ('marvel-vs-dc-superheroes', 'Hawkgirl', 1, 'Hawkgirl — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=dc]', 'thief', 'hawkgirl'),
  ('marvel-vs-dc-superheroes', 'Raven', 2, 'Raven — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=dc]', 'snipe', 'raven'),
  ('marvel-vs-dc-superheroes', 'Starfire', 9, 'Starfire — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=dc]', 'main-character', 'starfire'),
  ('marvel-vs-dc-superheroes', 'Beast Boy', 3, 'Beast Boy — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=dc]', 'chaotic', 'beast-boy'),
  ('marvel-vs-dc-superheroes', 'Blue Beetle', 2, 'Blue Beetle — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=dc]', 'snipe', 'blue-beetle'),
  ('marvel-vs-dc-superheroes', 'Static', 7, 'Static — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=dc]', 'certified', 'static'),
  ('marvel-vs-dc-superheroes', 'Constantine', 1, 'Constantine — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=antihero, universe=dc]', 'thief', 'constantine'),
  ('marvel-vs-dc-superheroes', 'Red Hood', 9, 'Red Hood — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=antihero, universe=dc]', 'main-character', 'red-hood'),
  ('marvel-vs-dc-superheroes', 'Catwoman', 3, 'Catwoman — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=antihero, universe=dc]', 'chaotic', 'catwoman'),
  ('marvel-vs-dc-superheroes', 'Swamp Thing', 3, 'Swamp Thing — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=antihero, universe=dc]', 'chaotic', 'swamp-thing'),
  ('marvel-vs-dc-superheroes', 'Booster Gold', 1, 'Booster Gold — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=dc]', 'thief', 'booster-gold'),
  ('marvel-vs-dc-superheroes', 'Plastic Man', 2, 'Plastic Man — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=dc]', 'snipe', 'plastic-man'),
  ('marvel-vs-dc-superheroes', 'Vixen', 1, 'Vixen — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=dc]', 'thief', 'vixen'),
  ('marvel-vs-dc-superheroes', 'Firestorm', 2, 'Firestorm — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=dc]', 'snipe', 'firestorm'),
  ('marvel-vs-dc-superheroes', 'Atom', 1, 'Atom — a draft-board staple from the Superheroes: Marvel vs DC pool. [role=hero, universe=dc]', 'thief', 'atom')
) AS v(slug, name, price, description, meme_tag, family)
JOIN categories c ON c.slug = v.slug
ON CONFLICT (category_id, name) DO UPDATE SET
  price = EXCLUDED.price,
  description = EXCLUDED.description,
  meme_tag = EXCLUDED.meme_tag,
  family = EXCLUDED.family,
  is_active = true;

-- Category: world-of-westeros
INSERT INTO categories (slug, name, description, objective, emoji, group_name, accent, memes, sort_order, is_active)
VALUES (
  'world-of-westeros',
  'The World of Westeros',
  'Game of Thrones, House of the Dragon and Dunk & Egg collide.',
  'Assemble a team capable of conquering the Seven Kingdoms.',
  '🐉',
  'Fantasy & Sci-Fi',
  'punch',
  '["Winter is coming for your budget.","Dracarys.","The Iron Throne is empty.","Generational scheming.","Chaos is a ladder."]'::jsonb,
  32,
  true
)
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  objective = EXCLUDED.objective,
  emoji = EXCLUDED.emoji,
  group_name = EXCLUDED.group_name,
  accent = EXCLUDED.accent,
  memes = EXCLUDED.memes,
  sort_order = EXCLUDED.sort_order,
  is_active = true;

INSERT INTO category_items (category_id, name, price, description, meme_tag, family)
SELECT c.id, v.name, v.price, v.description, v.meme_tag, v.family
FROM (VALUES
  ('world-of-westeros', 'Jon Snow', 1, 'Jon Snow — a draft-board staple from the The World of Westeros pool. [series=got]', 'thief', 'jon-snow'),
  ('world-of-westeros', 'Daenerys Targaryen', 3, 'Daenerys Targaryen — a draft-board staple from the The World of Westeros pool. [series=got]', 'chaotic', 'daenerys-targaryen'),
  ('world-of-westeros', 'Tyrion Lannister', 1, 'Tyrion Lannister — a draft-board staple from the The World of Westeros pool. [series=got]', 'thief', 'tyrion-lannister'),
  ('world-of-westeros', 'Jaime Lannister', 3, 'Jaime Lannister — a draft-board staple from the The World of Westeros pool. [series=got]', 'chaotic', 'jaime-lannister'),
  ('world-of-westeros', 'Cersei Lannister', 1, 'Cersei Lannister — a draft-board staple from the The World of Westeros pool. [series=got]', 'thief', 'cersei-lannister'),
  ('world-of-westeros', 'Arya Stark', 1, 'Arya Stark — a draft-board staple from the The World of Westeros pool. [series=got]', 'thief', 'arya-stark'),
  ('world-of-westeros', 'Sansa Stark', 1, 'Sansa Stark — a draft-board staple from the The World of Westeros pool. [series=got]', 'thief', 'sansa-stark'),
  ('world-of-westeros', 'Ned Stark', 1, 'Ned Stark — a draft-board staple from the The World of Westeros pool. [series=got]', 'thief', 'ned-stark'),
  ('world-of-westeros', 'Robb Stark', 9, 'Robb Stark — a draft-board staple from the The World of Westeros pool. [series=got]', 'main-character', 'robb-stark'),
  ('world-of-westeros', 'Catelyn Stark', 2, 'Catelyn Stark — a draft-board staple from the The World of Westeros pool. [series=got]', 'snipe', 'catelyn-stark'),
  ('world-of-westeros', 'Bran Stark', 1, 'Bran Stark — a draft-board staple from the The World of Westeros pool. [series=got]', 'thief', 'bran-stark'),
  ('world-of-westeros', 'Robert Baratheon', 1, 'Robert Baratheon — a draft-board staple from the The World of Westeros pool. [series=got]', 'thief', 'robert-baratheon'),
  ('world-of-westeros', 'Stannis Baratheon', 2, 'Stannis Baratheon — a draft-board staple from the The World of Westeros pool. [series=got]', 'snipe', 'stannis-baratheon'),
  ('world-of-westeros', 'Renly Baratheon', 2, 'Renly Baratheon — a draft-board staple from the The World of Westeros pool. [series=got]', 'snipe', 'renly-baratheon'),
  ('world-of-westeros', 'Oberyn Martell', 2, 'Oberyn Martell — a draft-board staple from the The World of Westeros pool. [series=got]', 'snipe', 'oberyn-martell'),
  ('world-of-westeros', 'Tywin Lannister', 2, 'Tywin Lannister — a draft-board staple from the The World of Westeros pool. [series=got]', 'snipe', 'tywin-lannister'),
  ('world-of-westeros', 'The Hound', 3, 'The Hound — a draft-board staple from the The World of Westeros pool. [series=got]', 'chaotic', 'the-hound'),
  ('world-of-westeros', 'The Mountain', 1, 'The Mountain — a draft-board staple from the The World of Westeros pool. [series=got]', 'thief', 'the-mountain'),
  ('world-of-westeros', 'Brienne of Tarth', 9, 'Brienne of Tarth — a draft-board staple from the The World of Westeros pool. [series=got]', 'main-character', 'brienne'),
  ('world-of-westeros', 'The Night King', 1, 'The Night King — a draft-board staple from the The World of Westeros pool. [series=got]', 'thief', 'night-king'),
  ('world-of-westeros', 'Khal Drogo', 1, 'Khal Drogo — a draft-board staple from the The World of Westeros pool. [series=got]', 'thief', 'khal-drogo'),
  ('world-of-westeros', 'Barristan Selmy', 4, 'Barristan Selmy — a draft-board staple from the The World of Westeros pool. [series=got]', 'chaotic', 'barristan-selmy'),
  ('world-of-westeros', 'Bronn', 2, 'Bronn — a draft-board staple from the The World of Westeros pool. [series=got]', 'snipe', 'bronn'),
  ('world-of-westeros', 'Jorah Mormont', 1, 'Jorah Mormont — a draft-board staple from the The World of Westeros pool. [series=got]', 'thief', 'jorah-mormont'),
  ('world-of-westeros', 'Samwell Tarly', 2, 'Samwell Tarly — a draft-board staple from the The World of Westeros pool. [series=got]', 'snipe', 'samwell-tarly'),
  ('world-of-westeros', 'Margaery Tyrell', 2, 'Margaery Tyrell — a draft-board staple from the The World of Westeros pool. [series=got]', 'snipe', 'margaery-tyrell'),
  ('world-of-westeros', 'Olenna Tyrell', 5, 'Olenna Tyrell — a draft-board staple from the The World of Westeros pool. [series=got]', 'wildcard', 'olenna-tyrell'),
  ('world-of-westeros', 'Petyr Baelish', 4, 'Petyr Baelish — a draft-board staple from the The World of Westeros pool. [series=got]', 'chaotic', 'petyr-baelish'),
  ('world-of-westeros', 'Varys', 1, 'Varys — a draft-board staple from the The World of Westeros pool. [series=got]', 'thief', 'varys'),
  ('world-of-westeros', 'Melisandre', 1, 'Melisandre — a draft-board staple from the The World of Westeros pool. [series=got]', 'thief', 'melisandre'),
  ('world-of-westeros', 'Davos Seaworth', 1, 'Davos Seaworth — a draft-board staple from the The World of Westeros pool. [series=got]', 'thief', 'davos-seaworth'),
  ('world-of-westeros', 'Tormund Giantsbane', 7, 'Tormund Giantsbane — a draft-board staple from the The World of Westeros pool. [series=got]', 'certified', 'tormund'),
  ('world-of-westeros', 'Ygritte', 4, 'Ygritte — a draft-board staple from the The World of Westeros pool. [series=got]', 'chaotic', 'ygritte'),
  ('world-of-westeros', 'Grey Worm', 1, 'Grey Worm — a draft-board staple from the The World of Westeros pool. [series=got]', 'thief', 'grey-worm'),
  ('world-of-westeros', 'Missandei', 3, 'Missandei — a draft-board staple from the The World of Westeros pool. [series=got]', 'chaotic', 'missandei'),
  ('world-of-westeros', 'Theon Greyjoy', 3, 'Theon Greyjoy — a draft-board staple from the The World of Westeros pool. [series=got]', 'chaotic', 'theon-greyjoy'),
  ('world-of-westeros', 'Yara Greyjoy', 4, 'Yara Greyjoy — a draft-board staple from the The World of Westeros pool. [series=got]', 'chaotic', 'yara-greyjoy'),
  ('world-of-westeros', 'Joffrey Baratheon', 2, 'Joffrey Baratheon — a draft-board staple from the The World of Westeros pool. [series=got]', 'snipe', 'joffrey'),
  ('world-of-westeros', 'Daemon Targaryen', 5, 'Daemon Targaryen — a draft-board staple from the The World of Westeros pool. [series=hotd]', 'wildcard', 'daemon-targaryen-hotd'),
  ('world-of-westeros', 'Rhaenyra Targaryen', 1, 'Rhaenyra Targaryen — a draft-board staple from the The World of Westeros pool. [series=hotd]', 'thief', 'rhaenyra-targaryen'),
  ('world-of-westeros', 'Aemond Targaryen', 5, 'Aemond Targaryen — a draft-board staple from the The World of Westeros pool. [series=hotd]', 'wildcard', 'aemond-targaryen'),
  ('world-of-westeros', 'Aegon II Targaryen', 2, 'Aegon II Targaryen — a draft-board staple from the The World of Westeros pool. [series=hotd]', 'snipe', 'aegon-ii-targaryen'),
  ('world-of-westeros', 'Alicent Hightower', 1, 'Alicent Hightower — a draft-board staple from the The World of Westeros pool. [series=hotd]', 'thief', 'alicent-hightower'),
  ('world-of-westeros', 'Viserys I Targaryen', 3, 'Viserys I Targaryen — a draft-board staple from the The World of Westeros pool. [series=hotd]', 'chaotic', 'viserys-i-targaryen'),
  ('world-of-westeros', 'Otto Hightower', 1, 'Otto Hightower — a draft-board staple from the The World of Westeros pool. [series=hotd]', 'thief', 'otto-hightower'),
  ('world-of-westeros', 'Criston Cole', 4, 'Criston Cole — a draft-board staple from the The World of Westeros pool. [series=hotd]', 'chaotic', 'criston-cole'),
  ('world-of-westeros', 'Corlys Velaryon', 1, 'Corlys Velaryon — a draft-board staple from the The World of Westeros pool. [series=hotd]', 'thief', 'corlys-velaryon'),
  ('world-of-westeros', 'Rhaenys Targaryen (The Queen Who Never Was)', 1, 'Rhaenys Targaryen (The Queen Who Never Was) — a draft-board staple from the The World of Westeros pool. [series=hotd]', 'thief', 'rhaenys-queen-who-never-was'),
  ('world-of-westeros', 'Helaena Targaryen', 4, 'Helaena Targaryen — a draft-board staple from the The World of Westeros pool. [series=hotd]', 'chaotic', 'helaena-targaryen'),
  ('world-of-westeros', 'Jacaerys Velaryon', 2, 'Jacaerys Velaryon — a draft-board staple from the The World of Westeros pool. [series=hotd]', 'snipe', 'jacaerys-velaryon'),
  ('world-of-westeros', 'Harwin Strong', 7, 'Harwin Strong — a draft-board staple from the The World of Westeros pool. [series=hotd]', 'certified', 'harwin-strong'),
  ('world-of-westeros', 'Larys Strong', 4, 'Larys Strong — a draft-board staple from the The World of Westeros pool. [series=hotd]', 'chaotic', 'larys-strong'),
  ('world-of-westeros', 'Baela Targaryen', 3, 'Baela Targaryen — a draft-board staple from the The World of Westeros pool. [series=hotd]', 'chaotic', 'baela-targaryen'),
  ('world-of-westeros', 'Rhaena Targaryen (HOTD)', 5, 'Rhaena Targaryen (HOTD) — a draft-board staple from the The World of Westeros pool. [series=hotd]', 'wildcard', 'rhaena-targaryen-hotd'),
  ('world-of-westeros', 'Mysaria', 3, 'Mysaria — a draft-board staple from the The World of Westeros pool. [series=hotd]', 'chaotic', 'mysaria'),
  ('world-of-westeros', 'Hugh Hammer', 1, 'Hugh Hammer — a draft-board staple from the The World of Westeros pool. [series=hotd]', 'thief', 'hugh-hammer'),
  ('world-of-westeros', 'Ulf the White', 3, 'Ulf the White — a draft-board staple from the The World of Westeros pool. [series=hotd]', 'chaotic', 'ulf-the-white'),
  ('world-of-westeros', 'Duncan the Tall', 5, 'Duncan the Tall — a draft-board staple from the The World of Westeros pool. [series=akotsk]', 'wildcard', 'duncan-the-tall'),
  ('world-of-westeros', 'Egg (Aegon V Targaryen)', 9, 'Egg (Aegon V Targaryen) — a draft-board staple from the The World of Westeros pool. [series=akotsk]', 'main-character', 'egg-aegon-v'),
  ('world-of-westeros', 'Baelor Breakspear', 7, 'Baelor Breakspear — a draft-board staple from the The World of Westeros pool. [series=akotsk]', 'certified', 'baelor-breakspear'),
  ('world-of-westeros', 'Aerion Brightflame', 4, 'Aerion Brightflame — a draft-board staple from the The World of Westeros pool. [series=akotsk]', 'chaotic', 'aerion-brightflame'),
  ('world-of-westeros', 'Maekar Targaryen', 2, 'Maekar Targaryen — a draft-board staple from the The World of Westeros pool. [series=akotsk]', 'snipe', 'maekar-targaryen'),
  ('world-of-westeros', 'Daeron Targaryen (AKOTSK)', 2, 'Daeron Targaryen (AKOTSK) — a draft-board staple from the The World of Westeros pool. [series=akotsk]', 'snipe', 'daeron-akotsk'),
  ('world-of-westeros', 'Lyonel Baratheon', 5, 'Lyonel Baratheon — a draft-board staple from the The World of Westeros pool. [series=akotsk]', 'wildcard', 'lyonel-baratheon'),
  ('world-of-westeros', 'Steffon Fossoway', 1, 'Steffon Fossoway — a draft-board staple from the The World of Westeros pool. [series=akotsk]', 'thief', 'steffon-fossoway'),
  ('world-of-westeros', 'Raymun Fossoway', 2, 'Raymun Fossoway — a draft-board staple from the The World of Westeros pool. [series=akotsk]', 'snipe', 'raymun-fossoway'),
  ('world-of-westeros', 'Tanselle', 3, 'Tanselle — a draft-board staple from the The World of Westeros pool. [series=akotsk]', 'chaotic', 'tanselle'),
  ('world-of-westeros', 'Ser Arlan of Pennytree', 1, 'Ser Arlan of Pennytree — a draft-board staple from the The World of Westeros pool. [series=akotsk]', 'thief', 'arlan-of-pennytree')
) AS v(slug, name, price, description, meme_tag, family)
JOIN categories c ON c.slug = v.slug
ON CONFLICT (category_id, name) DO UPDATE SET
  price = EXCLUDED.price,
  description = EXCLUDED.description,
  meme_tag = EXCLUDED.meme_tag,
  family = EXCLUDED.family,
  is_active = true;

-- Category: star-wars-characters
INSERT INTO categories (slug, name, description, objective, emoji, group_name, accent, memes, sort_order, is_active)
VALUES (
  'star-wars-characters',
  'Star Wars Characters',
  'Jedi, Sith, rebels and bounty hunters across every era.',
  'Assemble the ultimate squad to dominate the galaxy.',
  '🌌',
  'Fantasy & Sci-Fi',
  'lime',
  '["This is the way.","I have the high ground.","The Force is strong with this draft.","Unlimited power.","Absolute cinema."]'::jsonb,
  33,
  true
)
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  objective = EXCLUDED.objective,
  emoji = EXCLUDED.emoji,
  group_name = EXCLUDED.group_name,
  accent = EXCLUDED.accent,
  memes = EXCLUDED.memes,
  sort_order = EXCLUDED.sort_order,
  is_active = true;

INSERT INTO category_items (category_id, name, price, description, meme_tag, family)
SELECT c.id, v.name, v.price, v.description, v.meme_tag, v.family
FROM (VALUES
  ('star-wars-characters', 'Darth Vader', 5, 'Darth Vader — a draft-board staple from the Star Wars Characters pool. [era=ot]', 'wildcard', 'anakin-skywalker'),
  ('star-wars-characters', 'Luke Skywalker', 3, 'Luke Skywalker — a draft-board staple from the Star Wars Characters pool. [era=ot]', 'chaotic', 'luke-skywalker'),
  ('star-wars-characters', 'Princess Leia', 1, 'Princess Leia — a draft-board staple from the Star Wars Characters pool. [era=ot]', 'thief', 'leia-organa'),
  ('star-wars-characters', 'Han Solo', 2, 'Han Solo — a draft-board staple from the Star Wars Characters pool. [era=ot]', 'snipe', 'han-solo'),
  ('star-wars-characters', 'Chewbacca', 1, 'Chewbacca — a draft-board staple from the Star Wars Characters pool. [era=ot]', 'thief', 'chewbacca'),
  ('star-wars-characters', 'Obi-Wan Kenobi', 2, 'Obi-Wan Kenobi — a draft-board staple from the Star Wars Characters pool. [era=pt]', 'snipe', 'obi-wan-kenobi'),
  ('star-wars-characters', 'Yoda', 4, 'Yoda — a draft-board staple from the Star Wars Characters pool. [era=pt]', 'chaotic', 'yoda'),
  ('star-wars-characters', 'Darth Sidious', 1, 'Darth Sidious — a draft-board staple from the Star Wars Characters pool. [era=pt]', 'thief', 'palpatine'),
  ('star-wars-characters', 'Darth Maul', 2, 'Darth Maul — a draft-board staple from the Star Wars Characters pool. [era=pt]', 'snipe', 'darth-maul'),
  ('star-wars-characters', 'Count Dooku', 1, 'Count Dooku — a draft-board staple from the Star Wars Characters pool. [era=pt]', 'thief', 'count-dooku'),
  ('star-wars-characters', 'Mace Windu', 1, 'Mace Windu — a draft-board staple from the Star Wars Characters pool. [era=pt]', 'thief', 'mace-windu'),
  ('star-wars-characters', 'Qui-Gon Jinn', 3, 'Qui-Gon Jinn — a draft-board staple from the Star Wars Characters pool. [era=pt]', 'chaotic', 'qui-gon-jinn'),
  ('star-wars-characters', 'Padmé Amidala', 5, 'Padmé Amidala — a draft-board staple from the Star Wars Characters pool. [era=pt]', 'wildcard', 'padme-amidala'),
  ('star-wars-characters', 'Ahsoka Tano', 3, 'Ahsoka Tano — a draft-board staple from the Star Wars Characters pool. [era=tcw]', 'chaotic', 'ahsoka-tano'),
  ('star-wars-characters', 'Captain Rex', 1, 'Captain Rex — a draft-board staple from the Star Wars Characters pool. [era=tcw]', 'thief', 'captain-rex'),
  ('star-wars-characters', 'General Grievous', 1, 'General Grievous — a draft-board staple from the Star Wars Characters pool. [era=pt]', 'thief', 'general-grievous'),
  ('star-wars-characters', 'Jango Fett', 2, 'Jango Fett — a draft-board staple from the Star Wars Characters pool. [era=pt]', 'snipe', 'jango-fett'),
  ('star-wars-characters', 'Boba Fett', 1, 'Boba Fett — a draft-board staple from the Star Wars Characters pool. [era=ot]', 'thief', 'boba-fett'),
  ('star-wars-characters', 'Din Djarin', 9, 'Din Djarin — a draft-board staple from the Star Wars Characters pool. [era=mando]', 'main-character', 'din-djarin'),
  ('star-wars-characters', 'Grogu', 3, 'Grogu — a draft-board staple from the Star Wars Characters pool. [era=mando]', 'chaotic', 'grogu'),
  ('star-wars-characters', 'Bo-Katan Kryze', 1, 'Bo-Katan Kryze — a draft-board staple from the Star Wars Characters pool. [era=mando]', 'thief', 'bo-katan'),
  ('star-wars-characters', 'Cara Dune', 1, 'Cara Dune — a draft-board staple from the Star Wars Characters pool. [era=mando]', 'thief', 'cara-dune'),
  ('star-wars-characters', 'Greef Karga', 1, 'Greef Karga — a draft-board staple from the Star Wars Characters pool. [era=mando]', 'thief', 'greef-karga'),
  ('star-wars-characters', 'Moff Gideon', 9, 'Moff Gideon — a draft-board staple from the Star Wars Characters pool. [era=mando]', 'main-character', 'moff-gideon'),
  ('star-wars-characters', 'Grand Admiral Thrawn', 2, 'Grand Admiral Thrawn — a draft-board staple from the Star Wars Characters pool. [era=rebels]', 'snipe', 'thrawn'),
  ('star-wars-characters', 'Ezra Bridger', 2, 'Ezra Bridger — a draft-board staple from the Star Wars Characters pool. [era=rebels]', 'snipe', 'ezra-bridger'),
  ('star-wars-characters', 'Kanan Jarrus', 9, 'Kanan Jarrus — a draft-board staple from the Star Wars Characters pool. [era=rebels]', 'main-character', 'kanan-jarrus'),
  ('star-wars-characters', 'Hera Syndulla', 2, 'Hera Syndulla — a draft-board staple from the Star Wars Characters pool. [era=rebels]', 'snipe', 'hera-syndulla'),
  ('star-wars-characters', 'Sabine Wren', 2, 'Sabine Wren — a draft-board staple from the Star Wars Characters pool. [era=rebels]', 'snipe', 'sabine-wren'),
  ('star-wars-characters', 'Chopper', 5, 'Chopper — a draft-board staple from the Star Wars Characters pool. [era=rebels]', 'wildcard', 'chopper'),
  ('star-wars-characters', 'Cassian Andor', 3, 'Cassian Andor — a draft-board staple from the Star Wars Characters pool. [era=andor]', 'chaotic', 'cassian-andor'),
  ('star-wars-characters', 'Jyn Erso', 1, 'Jyn Erso — a draft-board staple from the Star Wars Characters pool. [era=rogue-one]', 'thief', 'jyn-erso'),
  ('star-wars-characters', 'K-2SO', 7, 'K-2SO — a draft-board staple from the Star Wars Characters pool. [era=rogue-one]', 'certified', 'k-2so'),
  ('star-wars-characters', 'Chirrut Îmwe', 2, 'Chirrut Îmwe — a draft-board staple from the Star Wars Characters pool. [era=rogue-one]', 'snipe', 'chirrut'),
  ('star-wars-characters', 'Baze Malbus', 4, 'Baze Malbus — a draft-board staple from the Star Wars Characters pool. [era=rogue-one]', 'chaotic', 'baze-malbus'),
  ('star-wars-characters', 'Director Krennic', 1, 'Director Krennic — a draft-board staple from the Star Wars Characters pool. [era=rogue-one]', 'thief', 'krennic'),
  ('star-wars-characters', 'Rey', 1, 'Rey — a draft-board staple from the Star Wars Characters pool. [era=st]', 'thief', 'rey'),
  ('star-wars-characters', 'Kylo Ren', 2, 'Kylo Ren — a draft-board staple from the Star Wars Characters pool. [era=st]', 'snipe', 'kylo-ren'),
  ('star-wars-characters', 'Finn', 2, 'Finn — a draft-board staple from the Star Wars Characters pool. [era=st]', 'snipe', 'finn'),
  ('star-wars-characters', 'Poe Dameron', 4, 'Poe Dameron — a draft-board staple from the Star Wars Characters pool. [era=st]', 'chaotic', 'poe-dameron'),
  ('star-wars-characters', 'BB-8', 1, 'BB-8 — a draft-board staple from the Star Wars Characters pool. [era=st]', 'thief', 'bb-8'),
  ('star-wars-characters', 'R2-D2', 1, 'R2-D2 — a draft-board staple from the Star Wars Characters pool. [era=ot]', 'thief', 'r2-d2'),
  ('star-wars-characters', 'C-3PO', 3, 'C-3PO — a draft-board staple from the Star Wars Characters pool. [era=ot]', 'chaotic', 'c-3po'),
  ('star-wars-characters', 'Lando Calrissian', 4, 'Lando Calrissian — a draft-board staple from the Star Wars Characters pool. [era=ot]', 'chaotic', 'lando'),
  ('star-wars-characters', 'Admiral Ackbar', 3, 'Admiral Ackbar — a draft-board staple from the Star Wars Characters pool. [era=ot]', 'chaotic', 'ackbar'),
  ('star-wars-characters', 'Mon Mothma', 1, 'Mon Mothma — a draft-board staple from the Star Wars Characters pool. [era=andor]', 'thief', 'mon-mothma'),
  ('star-wars-characters', 'Saw Gerrera', 4, 'Saw Gerrera — a draft-board staple from the Star Wars Characters pool. [era=rogue-one]', 'chaotic', 'saw-gerrera'),
  ('star-wars-characters', 'Asajj Ventress', 7, 'Asajj Ventress — a draft-board staple from the Star Wars Characters pool. [era=tcw]', 'certified', 'asajj-ventress'),
  ('star-wars-characters', 'Cad Bane', 1, 'Cad Bane — a draft-board staple from the Star Wars Characters pool. [era=tcw]', 'thief', 'cad-bane'),
  ('star-wars-characters', 'Savage Opress', 1, 'Savage Opress — a draft-board staple from the Star Wars Characters pool. [era=tcw]', 'thief', 'savage-opress'),
  ('star-wars-characters', 'Kit Fisto', 3, 'Kit Fisto — a draft-board staple from the Star Wars Characters pool. [era=pt]', 'chaotic', 'kit-fisto'),
  ('star-wars-characters', 'Plo Koon', 1, 'Plo Koon — a draft-board staple from the Star Wars Characters pool. [era=pt]', 'thief', 'plo-koon'),
  ('star-wars-characters', 'Aayla Secura', 5, 'Aayla Secura — a draft-board staple from the Star Wars Characters pool. [era=pt]', 'wildcard', 'aayla-secura'),
  ('star-wars-characters', 'Shaak Ti', 7, 'Shaak Ti — a draft-board staple from the Star Wars Characters pool. [era=pt]', 'certified', 'shaak-ti'),
  ('star-wars-characters', 'Darth Revan', 1, 'Darth Revan — a draft-board staple from the Star Wars Characters pool. [era=legends]', 'thief', 'darth-revan'),
  ('star-wars-characters', 'Bastila Shan', 2, 'Bastila Shan — a draft-board staple from the Star Wars Characters pool. [era=legends]', 'snipe', 'bastila-shan'),
  ('star-wars-characters', 'HK-47', 3, 'HK-47 — a draft-board staple from the Star Wars Characters pool. [era=legends]', 'chaotic', 'hk-47'),
  ('star-wars-characters', 'Canderous Ordo', 4, 'Canderous Ordo — a draft-board staple from the Star Wars Characters pool. [era=legends]', 'chaotic', 'canderous-ordo'),
  ('star-wars-characters', 'Grand Moff Tarkin', 5, 'Grand Moff Tarkin — a draft-board staple from the Star Wars Characters pool. [era=ot]', 'wildcard', 'tarkin'),
  ('star-wars-characters', 'IG-11', 1, 'IG-11 — a draft-board staple from the Star Wars Characters pool. [era=mando]', 'thief', 'ig-11'),
  ('star-wars-characters', 'Fennec Shand', 3, 'Fennec Shand — a draft-board staple from the Star Wars Characters pool. [era=mando]', 'chaotic', 'fennec-shand'),
  ('star-wars-characters', 'Paz Vizsla', 4, 'Paz Vizsla — a draft-board staple from the Star Wars Characters pool. [era=mando]', 'chaotic', 'paz-vizsla'),
  ('star-wars-characters', 'The Armorer', 1, 'The Armorer — a draft-board staple from the Star Wars Characters pool. [era=mando]', 'thief', 'the-armorer')
) AS v(slug, name, price, description, meme_tag, family)
JOIN categories c ON c.slug = v.slug
ON CONFLICT (category_id, name) DO UPDATE SET
  price = EXCLUDED.price,
  description = EXCLUDED.description,
  meme_tag = EXCLUDED.meme_tag,
  family = EXCLUDED.family,
  is_active = true;

-- Skip auction lots whose family is already owned in the round
CREATE OR REPLACE FUNCTION public.auction_owned_families(p_round_id uuid)
RETURNS text[]
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT coalesce(array_agg(DISTINCT item_family) FILTER (WHERE item_family IS NOT NULL AND btrim(item_family) <> ''), ARRAY[]::text[])
  FROM draft_picks WHERE round_id = p_round_id;
$$;

GRANT EXECUTE ON FUNCTION public.auction_owned_families(uuid) TO authenticated;

-- Summary: [{"slug":"marvel-characters","items":70,"families":70,"cheapest5":5},{"slug":"dc-characters","items":65,"families":65,"cheapest5":5},{"slug":"marvel-vs-dc-superheroes","items":64,"families":64,"cheapest5":5},{"slug":"world-of-westeros","items":68,"families":68,"cheapest5":5},{"slug":"star-wars-characters","items":63,"families":63,"cheapest5":5}]