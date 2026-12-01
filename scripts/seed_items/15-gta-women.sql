/*
# Seed category items (gta-women)

Idempotent continuation: upserts category_items rows.
Matches on (category_id, name).
*/

INSERT INTO category_items (category_id, name, price, description, meme_tag, family)
SELECT c.id, v.name, v.price, v.description, v.meme_tag, v.family
FROM (VALUES
  ('gta-women', 'Lucia Caminos', 8, 'Lucia Caminos — a draft-board staple from the GTA Women pool.', 'fan-favourite', NULL),
  ('gta-women', 'Misty', 4, 'Misty — a draft-board staple from the GTA Women pool.', 'solid-value', NULL),
  ('gta-women', 'Maria Latore', 7, 'Maria Latore — a draft-board staple from the GTA Women pool.', 'sleeper', NULL),
  ('gta-women', 'Asuka Kasen', 2, 'Asuka Kasen — a draft-board staple from the GTA Women pool.', 'snipe', NULL),
  ('gta-women', 'Catalina', 2, 'Catalina — a draft-board staple from the GTA Women pool.', 'snipe', NULL),
  ('gta-women', 'Mercedes Cortez', 7, 'Mercedes Cortez — a draft-board staple from the GTA Women pool.', 'sleeper', NULL),
  ('gta-women', 'Denise Robinson', 1, 'Denise Robinson — a draft-board staple from the GTA Women pool.', 'thief', NULL),
  ('gta-women', 'Katie Zhan', 2, 'Katie Zhan — a draft-board staple from the GTA Women pool.', 'snipe', NULL),
  ('gta-women', 'Helena Wankstein', 7, 'Helena Wankstein — a draft-board staple from the GTA Women pool.', 'sleeper', NULL),
  ('gta-women', 'Michelle Cannes', 6, 'Michelle Cannes — a draft-board staple from the GTA Women pool.', 'underrated', NULL),
  ('gta-women', 'Barbara Schternvart', 9, 'Barbara Schternvart — a draft-board staple from the GTA Women pool.', 'certified', NULL),
  ('gta-women', 'Millie Perkins', 1, 'Millie Perkins — a draft-board staple from the GTA Women pool.', 'thief', NULL),
  ('gta-women', 'Lola', 3, 'Lola — a draft-board staple from the GTA Women pool.', 'chaotic', NULL),
  ('gta-women', 'Toshiko Kasen', 5, 'Toshiko Kasen — a draft-board staple from the GTA Women pool.', 'wildcard', NULL),
  ('gta-women', 'Franca Forelli', 3, 'Franca Forelli — a draft-board staple from the GTA Women pool.', 'chaotic', NULL),
  ('gta-women', 'Elizabeta Torres', 3, 'Elizabeta Torres — a draft-board staple from the GTA Women pool.', 'chaotic', NULL),
  ('gta-women', 'Mallorie Bardas', 8, 'Mallorie Bardas — a draft-board staple from the GTA Women pool.', 'fan-favourite', NULL),
  ('gta-women', 'Karen Daniels', 1, 'Karen Daniels — a draft-board staple from the GTA Women pool.', 'thief', NULL),
  ('gta-women', 'Kate McReary', 8, 'Kate McReary — a draft-board staple from the GTA Women pool.', 'fan-favourite', NULL),
  ('gta-women', 'Kiki Jenkins', 4, 'Kiki Jenkins — a draft-board staple from the GTA Women pool.', 'solid-value', NULL),
  ('gta-women', 'Carmen Ortiz', 4, 'Carmen Ortiz — a draft-board staple from the GTA Women pool.', 'solid-value', NULL),
  ('gta-women', 'Alex Chilton', 5, 'Alex Chilton — a draft-board staple from the GTA Women pool.', 'wildcard', NULL),
  ('gta-women', 'Cheryl', 9, 'Cheryl — a draft-board staple from the GTA Women pool.', 'certified', NULL),
  ('gta-women', 'Ashley Butler', 1, 'Ashley Butler — a draft-board staple from the GTA Women pool.', 'thief', NULL),
  ('gta-women', 'Marnie Allen', 1, 'Marnie Allen — a draft-board staple from the GTA Women pool.', 'thief', NULL),
  ('gta-women', 'Paige Harris', 1, 'Paige Harris — a draft-board staple from the GTA Women pool.', 'thief', NULL),
  ('gta-women', 'Amanda De Santa', 4, 'Amanda De Santa — a draft-board staple from the GTA Women pool.', 'solid-value', NULL),
  ('gta-women', 'Tracey De Santa', 3, 'Tracey De Santa — a draft-board staple from the GTA Women pool.', 'chaotic', NULL),
  ('gta-women', 'Patricia Madrazo', 4, 'Patricia Madrazo — a draft-board staple from the GTA Women pool.', 'solid-value', NULL),
  ('gta-women', 'Natalia', 4, 'Natalia — a draft-board staple from the GTA Women pool.', 'solid-value', NULL),
  ('gta-women', 'Ursula', 10, 'Ursula — a draft-board staple from the GTA Women pool.', 'main-character', NULL),
  ('gta-women', 'Tanisha Jackson', 2, 'Tanisha Jackson — a draft-board staple from the GTA Women pool.', 'snipe', NULL),
  ('gta-women', 'Molly Schultz', 5, 'Molly Schultz — a draft-board staple from the GTA Women pool.', 'wildcard', NULL),
  ('gta-women', 'Sessanta Núñez', 6, 'Sessanta Núñez — a draft-board staple from the GTA Women pool.', 'underrated', NULL),
  ('gta-women', 'Rosa Beltrán', 1, 'Rosa Beltrán — a draft-board staple from the GTA Women pool.', 'thief', NULL),
  ('gta-women', 'Georgina Cheng', 9, 'Georgina Cheng — a draft-board staple from the GTA Women pool.', 'certified', NULL),
  ('gta-women', 'Tiffany (Casino Heist)', 1, 'Tiffany (Casino Heist) — a draft-board staple from the GTA Women pool.', 'thief', NULL)
) AS v(slug, name, price, description, meme_tag, family)
JOIN categories c ON c.slug = v.slug
ON CONFLICT (category_id, name) DO UPDATE SET
  price = EXCLUDED.price,
  description = EXCLUDED.description,
  meme_tag = EXCLUDED.meme_tag,
  family = EXCLUDED.family;
