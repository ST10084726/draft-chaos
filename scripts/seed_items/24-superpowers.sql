/*
# Seed category items (superpowers)

Idempotent continuation: upserts category_items rows.
Matches on (category_id, name).
*/

INSERT INTO category_items (category_id, name, price, description, meme_tag, family)
SELECT c.id, v.name, v.price, v.description, v.meme_tag, v.family
FROM (VALUES
  ('superpowers', 'Flight', 8, 'Flight — a draft-board staple from the Superpowers pool.', 'fan-favourite', NULL),
  ('superpowers', 'Invisibility', 9, 'Invisibility — a draft-board staple from the Superpowers pool.', 'certified', NULL),
  ('superpowers', 'Super Strength', 10, 'Super Strength — a draft-board staple from the Superpowers pool.', 'main-character', NULL),
  ('superpowers', 'Time Control', 3, 'Time Control — a draft-board staple from the Superpowers pool.', 'chaotic', NULL),
  ('superpowers', 'Teleportation', 1, 'Teleportation — a draft-board staple from the Superpowers pool.', 'thief', NULL),
  ('superpowers', 'Mind Reading', 3, 'Mind Reading — a draft-board staple from the Superpowers pool.', 'chaotic', NULL),
  ('superpowers', 'Telekinesis', 8, 'Telekinesis — a draft-board staple from the Superpowers pool.', 'fan-favourite', NULL),
  ('superpowers', 'Shapeshifting', 5, 'Shapeshifting — a draft-board staple from the Superpowers pool.', 'wildcard', NULL),
  ('superpowers', 'Super Speed', 5, 'Super Speed — a draft-board staple from the Superpowers pool.', 'wildcard', NULL),
  ('superpowers', 'Healing Factor', 1, 'Healing Factor — a draft-board staple from the Superpowers pool.', 'thief', NULL),
  ('superpowers', 'Immortality', 6, 'Immortality — a draft-board staple from the Superpowers pool.', 'underrated', NULL),
  ('superpowers', 'X-Ray Vision', 6, 'X-Ray Vision — a draft-board staple from the Superpowers pool.', 'underrated', NULL),
  ('superpowers', 'Weather Control', 7, 'Weather Control — a draft-board staple from the Superpowers pool.', 'sleeper', NULL),
  ('superpowers', 'Fire Manipulation', 7, 'Fire Manipulation — a draft-board staple from the Superpowers pool.', 'sleeper', NULL),
  ('superpowers', 'Ice Powers', 9, 'Ice Powers — a draft-board staple from the Superpowers pool.', 'certified', NULL),
  ('superpowers', 'Electric Powers', 2, 'Electric Powers — a draft-board staple from the Superpowers pool.', 'snipe', NULL),
  ('superpowers', 'Super Intelligence', 5, 'Super Intelligence — a draft-board staple from the Superpowers pool.', 'wildcard', NULL),
  ('superpowers', 'Precognition', 2, 'Precognition — a draft-board staple from the Superpowers pool.', 'snipe', NULL),
  ('superpowers', 'Phasing Through Walls', 1, 'Phasing Through Walls — a draft-board staple from the Superpowers pool.', 'thief', NULL),
  ('superpowers', 'Talking to Animals', 6, 'Talking to Animals — a draft-board staple from the Superpowers pool.', 'underrated', NULL),
  ('superpowers', 'Perfect Memory', 1, 'Perfect Memory — a draft-board staple from the Superpowers pool.', 'thief', NULL),
  ('superpowers', 'Luck Manipulation', 10, 'Luck Manipulation — a draft-board staple from the Superpowers pool.', 'main-character', NULL),
  ('superpowers', 'Size Changing', 1, 'Size Changing — a draft-board staple from the Superpowers pool.', 'thief', NULL),
  ('superpowers', 'Duplication', 5, 'Duplication — a draft-board staple from the Superpowers pool.', 'wildcard', NULL),
  ('superpowers', 'Invisibility to Cameras', 3, 'Invisibility to Cameras — a draft-board staple from the Superpowers pool.', 'chaotic', NULL),
  ('superpowers', 'Never Needing Sleep', 4, 'Never Needing Sleep — a draft-board staple from the Superpowers pool.', 'solid-value', NULL),
  ('superpowers', 'Perfect Sense of Direction', 6, 'Perfect Sense of Direction — a draft-board staple from the Superpowers pool.', 'underrated', NULL),
  ('superpowers', 'Always Finding Parking', 1, 'Always Finding Parking — a draft-board staple from the Superpowers pool.', 'thief', NULL),
  ('superpowers', 'Never Being Tired', 7, 'Never Being Tired — a draft-board staple from the Superpowers pool.', 'sleeper', NULL),
  ('superpowers', 'Instant Hangover Cure', 1, 'Instant Hangover Cure — a draft-board staple from the Superpowers pool.', 'thief', NULL),
  ('superpowers', 'Perfect Cooking', 2, 'Perfect Cooking — a draft-board staple from the Superpowers pool.', 'snipe', NULL),
  ('superpowers', 'Perfect Singing Voice', 3, 'Perfect Singing Voice — a draft-board staple from the Superpowers pool.', 'chaotic', NULL),
  ('superpowers', 'Speaking Every Language', 6, 'Speaking Every Language — a draft-board staple from the Superpowers pool.', 'underrated', NULL),
  ('superpowers', 'Perfect Humor', 1, 'Perfect Humor — a draft-board staple from the Superpowers pool.', 'thief', NULL),
  ('superpowers', 'Extreme Charisma', 8, 'Extreme Charisma — a draft-board staple from the Superpowers pool.', 'fan-favourite', NULL)
) AS v(slug, name, price, description, meme_tag, family)
JOIN categories c ON c.slug = v.slug
ON CONFLICT (category_id, name) DO UPDATE SET
  price = EXCLUDED.price,
  description = EXCLUDED.description,
  meme_tag = EXCLUDED.meme_tag,
  family = EXCLUDED.family;
