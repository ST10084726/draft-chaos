/*
# Seed category items (childhood-crushes)

Idempotent continuation: upserts category_items rows.
Matches on (category_id, name).
*/

INSERT INTO category_items (category_id, name, price, description, meme_tag, family)
SELECT c.id, v.name, v.price, v.description, v.meme_tag, v.family
FROM (VALUES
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
  ('childhood-crushes', 'Wonder Woman', 1, 'Wonder Woman — a draft-board staple from the Childhood Crushes pool.', 'thief', NULL)
) AS v(slug, name, price, description, meme_tag, family)
JOIN categories c ON c.slug = v.slug
ON CONFLICT (category_id, name) DO UPDATE SET
  price = EXCLUDED.price,
  description = EXCLUDED.description,
  meme_tag = EXCLUDED.meme_tag,
  family = EXCLUDED.family;
