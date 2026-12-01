/*
# Seed category items (fast-food)

Idempotent continuation: upserts category_items rows.
Matches on (category_id, name).
*/

INSERT INTO category_items (category_id, name, price, description, meme_tag, family)
SELECT c.id, v.name, v.price, v.description, v.meme_tag, v.family
FROM (VALUES
  ('fast-food', 'Big Mac', 2, 'Big Mac — a draft-board staple from the Fast Food pool.', 'snipe', NULL),
  ('fast-food', 'Whopper', 7, 'Whopper — a draft-board staple from the Fast Food pool.', 'sleeper', NULL),
  ('fast-food', 'Zinger Burger', 1, 'Zinger Burger — a draft-board staple from the Fast Food pool.', 'thief', NULL),
  ('fast-food', 'KFC Bucket', 1, 'KFC Bucket — a draft-board staple from the Fast Food pool.', 'thief', NULL),
  ('fast-food', 'McFlurry', 3, 'McFlurry — a draft-board staple from the Fast Food pool.', 'chaotic', NULL),
  ('fast-food', 'Filet-O-Fish', 6, 'Filet-O-Fish — a draft-board staple from the Fast Food pool.', 'underrated', NULL),
  ('fast-food', 'Pizza Slice', 3, 'Pizza Slice — a draft-board staple from the Fast Food pool.', 'chaotic', NULL),
  ('fast-food', 'Hot Dog', 6, 'Hot Dog — a draft-board staple from the Fast Food pool.', 'underrated', NULL),
  ('fast-food', 'Tacos', 3, 'Tacos — a draft-board staple from the Fast Food pool.', 'chaotic', NULL),
  ('fast-food', 'Burrito', 4, 'Burrito — a draft-board staple from the Fast Food pool.', 'solid-value', NULL),
  ('fast-food', 'Sub Sandwich', 7, 'Sub Sandwich — a draft-board staple from the Fast Food pool.', 'sleeper', NULL),
  ('fast-food', 'Chicken Nuggets', 3, 'Chicken Nuggets — a draft-board staple from the Fast Food pool.', 'chaotic', NULL),
  ('fast-food', 'Onion Rings', 1, 'Onion Rings — a draft-board staple from the Fast Food pool.', 'thief', NULL),
  ('fast-food', 'Loaded Fries', 1, 'Loaded Fries — a draft-board staple from the Fast Food pool.', 'thief', NULL),
  ('fast-food', 'Milkshake', 9, 'Milkshake — a draft-board staple from the Fast Food pool.', 'certified', NULL),
  ('fast-food', 'Soft Serve Cone', 1, 'Soft Serve Cone — a draft-board staple from the Fast Food pool.', 'thief', NULL),
  ('fast-food', 'Fried Chicken Wings', 5, 'Fried Chicken Wings — a draft-board staple from the Fast Food pool.', 'wildcard', NULL),
  ('fast-food', 'Buffalo Wings', 5, 'Buffalo Wings — a draft-board staple from the Fast Food pool.', 'wildcard', NULL),
  ('fast-food', 'Cheeseburger', 10, 'Cheeseburger — a draft-board staple from the Fast Food pool.', 'main-character', NULL),
  ('fast-food', 'Double Cheeseburger', 2, 'Double Cheeseburger — a draft-board staple from the Fast Food pool.', 'snipe', NULL),
  ('fast-food', 'McChicken', 2, 'McChicken — a draft-board staple from the Fast Food pool.', 'snipe', NULL),
  ('fast-food', 'Quesadilla', 9, 'Quesadilla — a draft-board staple from the Fast Food pool.', 'certified', NULL),
  ('fast-food', 'Corn Dog', 1, 'Corn Dog — a draft-board staple from the Fast Food pool.', 'thief', NULL),
  ('fast-food', 'Poutine', 8, 'Poutine — a draft-board staple from the Fast Food pool.', 'fan-favourite', NULL),
  ('fast-food', 'Churros', 6, 'Churros — a draft-board staple from the Fast Food pool.', 'underrated', NULL),
  ('fast-food', 'Donut', 10, 'Donut — a draft-board staple from the Fast Food pool.', 'main-character', NULL),
  ('fast-food', 'Apple Pie (Fried)', 4, 'Apple Pie (Fried) — a draft-board staple from the Fast Food pool.', 'solid-value', NULL),
  ('fast-food', 'Garlic Bread', 8, 'Garlic Bread — a draft-board staple from the Fast Food pool.', 'fan-favourite', NULL),
  ('fast-food', 'Meatball Sub', 4, 'Meatball Sub — a draft-board staple from the Fast Food pool.', 'solid-value', NULL),
  ('fast-food', 'Philly Cheesesteak', 1, 'Philly Cheesesteak — a draft-board staple from the Fast Food pool.', 'thief', NULL),
  ('fast-food', 'Sliders', 8, 'Sliders — a draft-board staple from the Fast Food pool.', 'fan-favourite', NULL),
  ('fast-food', 'Fish & Chips', 1, 'Fish & Chips — a draft-board staple from the Fast Food pool.', 'thief', NULL),
  ('fast-food', 'Shawarma Wrap', 5, 'Shawarma Wrap — a draft-board staple from the Fast Food pool.', 'wildcard', NULL),
  ('fast-food', 'Falafel Wrap', 4, 'Falafel Wrap — a draft-board staple from the Fast Food pool.', 'solid-value', NULL),
  ('fast-food', 'Ribs', 8, 'Ribs — a draft-board staple from the Fast Food pool.', 'fan-favourite', NULL)
) AS v(slug, name, price, description, meme_tag, family)
JOIN categories c ON c.slug = v.slug
ON CONFLICT (category_id, name) DO UPDATE SET
  price = EXCLUDED.price,
  description = EXCLUDED.description,
  meme_tag = EXCLUDED.meme_tag,
  family = EXCLUDED.family;
