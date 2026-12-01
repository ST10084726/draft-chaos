/*
# Seed category items (waifus)

Idempotent continuation: upserts category_items rows.
Matches on (category_id, name).
*/

INSERT INTO category_items (category_id, name, price, description, meme_tag, family)
SELECT c.id, v.name, v.price, v.description, v.meme_tag, v.family
FROM (VALUES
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
  ('waifus', 'Albedo (Overlord)', 5, 'Albedo (Overlord) — a draft-board staple from the Waifus pool.', 'wildcard', NULL)
) AS v(slug, name, price, description, meme_tag, family)
JOIN categories c ON c.slug = v.slug
ON CONFLICT (category_id, name) DO UPDATE SET
  price = EXCLUDED.price,
  description = EXCLUDED.description,
  meme_tag = EXCLUDED.meme_tag,
  family = EXCLUDED.family;
