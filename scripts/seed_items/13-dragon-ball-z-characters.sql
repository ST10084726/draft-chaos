/*
# Seed category items (dragon-ball-z-characters)

Idempotent continuation: upserts category_items rows.
Matches on (category_id, name).
*/

INSERT INTO category_items (category_id, name, price, description, meme_tag, family)
SELECT c.id, v.name, v.price, v.description, v.meme_tag, v.family
FROM (VALUES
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
  ('dragon-ball-z-characters', 'Super Saiyan 2 Gohan', 2, 'Super Saiyan 2 Gohan — a draft-board staple from the Dragon Ball Z Characters pool.', 'snipe', 'Gohan'),
  ('dragon-ball-z-characters', 'Super Saiyan 3 Goku', 5, 'Super Saiyan 3 Goku — a draft-board staple from the Dragon Ball Z Characters pool.', 'wildcard', 'Goku'),
  ('dragon-ball-z-characters', 'Majin Vegeta', 4, 'Majin Vegeta — a draft-board staple from the Dragon Ball Z Characters pool.', 'solid-value', 'Vegeta'),
  ('dragon-ball-z-characters', 'Perfect Cell', 6, 'Perfect Cell — a draft-board staple from the Dragon Ball Z Characters pool.', 'underrated', 'Cell'),
  ('dragon-ball-z-characters', 'Kid Buu', 3, 'Kid Buu — a draft-board staple from the Dragon Ball Z Characters pool.', 'chaotic', 'Majin Buu'),
  ('dragon-ball-z-characters', 'Super Buu', 2, 'Super Buu — a draft-board staple from the Dragon Ball Z Characters pool.', 'snipe', 'Majin Buu'),
  ('dragon-ball-z-characters', 'Final Form Frieza', 4, 'Final Form Frieza — a draft-board staple from the Dragon Ball Z Characters pool.', 'solid-value', 'Frieza'),
  ('dragon-ball-z-characters', 'Broly', 5, 'Broly — a draft-board staple from the Dragon Ball Z Characters pool.', 'wildcard', NULL),
  ('dragon-ball-z-characters', 'Cooler', 3, 'Cooler — a draft-board staple from the Dragon Ball Z Characters pool.', 'chaotic', NULL),
  ('dragon-ball-z-characters', 'King Kai', 1, 'King Kai — a draft-board staple from the Dragon Ball Z Characters pool.', 'thief', NULL),
  ('dragon-ball-z-characters', 'Yajirobe', 9, 'Yajirobe — a draft-board staple from the Dragon Ball Z Characters pool.', 'certified', NULL),
  ('dragon-ball-z-characters', 'Chiaotzu', 2, 'Chiaotzu — a draft-board staple from the Dragon Ball Z Characters pool.', 'snipe', NULL),
  ('dragon-ball-z-characters', 'Oolong', 3, 'Oolong — a draft-board staple from the Dragon Ball Z Characters pool.', 'chaotic', NULL),
  ('dragon-ball-z-characters', 'Nail', 3, 'Nail — a draft-board staple from the Dragon Ball Z Characters pool.', 'chaotic', NULL),
  ('dragon-ball-z-characters', 'Dr. Gero', 1, 'Dr. Gero — a draft-board staple from the Dragon Ball Z Characters pool.', 'thief', NULL),
  ('dragon-ball-z-characters', 'Android 16', 1, 'Android 16 — a draft-board staple from the Dragon Ball Z Characters pool.', 'thief', NULL),
  ('dragon-ball-z-characters', 'Dabura', 6, 'Dabura — a draft-board staple from the Dragon Ball Z Characters pool.', 'underrated', NULL),
  ('dragon-ball-z-characters', 'Zarbon', 1, 'Zarbon — a draft-board staple from the Dragon Ball Z Characters pool.', 'thief', NULL),
  ('dragon-ball-z-characters', 'Dodoria', 8, 'Dodoria — a draft-board staple from the Dragon Ball Z Characters pool.', 'fan-favourite', NULL),
  ('dragon-ball-z-characters', 'Recoome', 3, 'Recoome — a draft-board staple from the Dragon Ball Z Characters pool.', 'chaotic', NULL),
  ('dragon-ball-z-characters', 'Pikkon', 4, 'Pikkon — a draft-board staple from the Dragon Ball Z Characters pool.', 'solid-value', NULL),
  ('dragon-ball-z-characters', 'Garlic Jr.', 5, 'Garlic Jr. — a draft-board staple from the Dragon Ball Z Characters pool.', 'wildcard', NULL),
  ('dragon-ball-z-characters', 'Korin', 2, 'Korin — a draft-board staple from the Dragon Ball Z Characters pool.', 'snipe', NULL),
  ('dragon-ball-z-characters', 'Grandpa Gohan', 5, 'Grandpa Gohan — a draft-board staple from the Dragon Ball Z Characters pool.', 'wildcard', NULL)
) AS v(slug, name, price, description, meme_tag, family)
JOIN categories c ON c.slug = v.slug
ON CONFLICT (category_id, name) DO UPDATE SET
  price = EXCLUDED.price,
  description = EXCLUDED.description,
  meme_tag = EXCLUDED.meme_tag,
  family = EXCLUDED.family;
