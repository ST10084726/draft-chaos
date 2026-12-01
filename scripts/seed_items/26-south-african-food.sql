/*
# Seed category items (south-african-food)

Idempotent continuation: upserts category_items rows.
Matches on (category_id, name).
*/

INSERT INTO category_items (category_id, name, price, description, meme_tag, family)
SELECT c.id, v.name, v.price, v.description, v.meme_tag, v.family
FROM (VALUES
  ('south-african-food', 'Braai T-Bone Steak', 3, 'Braai T-Bone Steak — a draft-board staple from the South African Food pool.', 'chaotic', NULL),
  ('south-african-food', 'Boerewors Roll', 5, 'Boerewors Roll — a draft-board staple from the South African Food pool.', 'wildcard', NULL),
  ('south-african-food', 'Bunny Chow', 5, 'Bunny Chow — a draft-board staple from the South African Food pool.', 'wildcard', NULL),
  ('south-african-food', 'Kota (Quarter)', 4, 'Kota (Quarter) — a draft-board staple from the South African Food pool.', 'solid-value', NULL),
  ('south-african-food', 'Gatsby Sandwich', 1, 'Gatsby Sandwich — a draft-board staple from the South African Food pool.', 'thief', NULL),
  ('south-african-food', 'Biltong', 9, 'Biltong — a draft-board staple from the South African Food pool.', 'certified', NULL),
  ('south-african-food', 'Droëwors', 4, 'Droëwors — a draft-board staple from the South African Food pool.', 'solid-value', NULL),
  ('south-african-food', 'Braai Broodjies', 8, 'Braai Broodjies — a draft-board staple from the South African Food pool.', 'fan-favourite', NULL),
  ('south-african-food', 'Pap & Chakalaka', 1, 'Pap & Chakalaka — a draft-board staple from the South African Food pool.', 'thief', NULL),
  ('south-african-food', 'Vetkoek', 2, 'Vetkoek — a draft-board staple from the South African Food pool.', 'snipe', NULL),
  ('south-african-food', 'Samoosas', 8, 'Samoosas — a draft-board staple from the South African Food pool.', 'fan-favourite', NULL),
  ('south-african-food', 'Bobotie', 10, 'Bobotie — a draft-board staple from the South African Food pool.', 'main-character', NULL),
  ('south-african-food', 'Potjiekos', 8, 'Potjiekos — a draft-board staple from the South African Food pool.', 'fan-favourite', NULL),
  ('south-african-food', 'Curry & Rice', 1, 'Curry & Rice — a draft-board staple from the South African Food pool.', 'thief', NULL),
  ('south-african-food', 'Pickled Fish', 1, 'Pickled Fish — a draft-board staple from the South African Food pool.', 'thief', NULL),
  ('south-african-food', 'Waterblommetjie Bredie', 3, 'Waterblommetjie Bredie — a draft-board staple from the South African Food pool.', 'chaotic', NULL),
  ('south-african-food', 'Melktert', 8, 'Melktert — a draft-board staple from the South African Food pool.', 'fan-favourite', NULL),
  ('south-african-food', 'Koeksisters', 4, 'Koeksisters — a draft-board staple from the South African Food pool.', 'solid-value', NULL),
  ('south-african-food', 'Malva Pudding', 3, 'Malva Pudding — a draft-board staple from the South African Food pool.', 'chaotic', NULL),
  ('south-african-food', 'Hertzoggies', 4, 'Hertzoggies — a draft-board staple from the South African Food pool.', 'solid-value', NULL),
  ('south-african-food', 'Soetkoekies', 1, 'Soetkoekies — a draft-board staple from the South African Food pool.', 'thief', NULL),
  ('south-african-food', 'Ouma Rusks', 4, 'Ouma Rusks — a draft-board staple from the South African Food pool.', 'solid-value', NULL),
  ('south-african-food', 'Mrs Balls Chutney', 4, 'Mrs Balls Chutney — a draft-board staple from the South African Food pool.', 'solid-value', NULL),
  ('south-african-food', 'Nik Naks', 2, 'Nik Naks — a draft-board staple from the South African Food pool.', 'snipe', NULL),
  ('south-african-food', 'Chappies', 6, 'Chappies — a draft-board staple from the South African Food pool.', 'underrated', NULL),
  ('south-african-food', 'Simba Chips', 1, 'Simba Chips — a draft-board staple from the South African Food pool.', 'thief', NULL),
  ('south-african-food', 'Fizzer', 6, 'Fizzer — a draft-board staple from the South African Food pool.', 'underrated', NULL),
  ('south-african-food', 'Durban Curry', 2, 'Durban Curry — a draft-board staple from the South African Food pool.', 'snipe', NULL),
  ('south-african-food', 'Cape Malay Curry', 1, 'Cape Malay Curry — a draft-board staple from the South African Food pool.', 'thief', NULL),
  ('south-african-food', 'Snoek on the Braai', 2, 'Snoek on the Braai — a draft-board staple from the South African Food pool.', 'snipe', NULL),
  ('south-african-food', 'Walkie Talkies', 1, 'Walkie Talkies — a draft-board staple from the South African Food pool.', 'thief', NULL),
  ('south-african-food', 'Umngqusho', 9, 'Umngqusho — a draft-board staple from the South African Food pool.', 'certified', NULL),
  ('south-african-food', 'Chakalaka', 7, 'Chakalaka — a draft-board staple from the South African Food pool.', 'sleeper', NULL),
  ('south-african-food', 'Amagwinya', 8, 'Amagwinya — a draft-board staple from the South African Food pool.', 'fan-favourite', NULL),
  ('south-african-food', 'Smiley', 9, 'Smiley — a draft-board staple from the South African Food pool.', 'certified', NULL)
) AS v(slug, name, price, description, meme_tag, family)
JOIN categories c ON c.slug = v.slug
ON CONFLICT (category_id, name) DO UPDATE SET
  price = EXCLUDED.price,
  description = EXCLUDED.description,
  meme_tag = EXCLUDED.meme_tag,
  family = EXCLUDED.family;
