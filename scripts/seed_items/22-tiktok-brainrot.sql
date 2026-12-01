/*
# Seed category items (tiktok-brainrot)

Idempotent continuation: upserts category_items rows.
Matches on (category_id, name).
*/

INSERT INTO category_items (category_id, name, price, description, meme_tag, family)
SELECT c.id, v.name, v.price, v.description, v.meme_tag, v.family
FROM (VALUES
  ('tiktok-brainrot', 'Skibidi Toilet', 7, 'Skibidi Toilet — a draft-board staple from the TikTok Brainrot pool.', 'sleeper', NULL),
  ('tiktok-brainrot', 'Sigma Male Grindset', 1, 'Sigma Male Grindset — a draft-board staple from the TikTok Brainrot pool.', 'thief', NULL),
  ('tiktok-brainrot', 'Rizz', 2, 'Rizz — a draft-board staple from the TikTok Brainrot pool.', 'snipe', NULL),
  ('tiktok-brainrot', 'Gyatt', 4, 'Gyatt — a draft-board staple from the TikTok Brainrot pool.', 'solid-value', NULL),
  ('tiktok-brainrot', 'Fanum Tax', 1, 'Fanum Tax — a draft-board staple from the TikTok Brainrot pool.', 'thief', NULL),
  ('tiktok-brainrot', 'Mewing', 6, 'Mewing — a draft-board staple from the TikTok Brainrot pool.', 'underrated', NULL),
  ('tiktok-brainrot', 'Looksmaxxing', 6, 'Looksmaxxing — a draft-board staple from the TikTok Brainrot pool.', 'underrated', NULL),
  ('tiktok-brainrot', 'Mogging', 8, 'Mogging — a draft-board staple from the TikTok Brainrot pool.', 'fan-favourite', NULL),
  ('tiktok-brainrot', 'Aura Points', 1, 'Aura Points — a draft-board staple from the TikTok Brainrot pool.', 'thief', NULL),
  ('tiktok-brainrot', 'Ohio Energy', 2, 'Ohio Energy — a draft-board staple from the TikTok Brainrot pool.', 'snipe', NULL),
  ('tiktok-brainrot', 'Only in Ohio Memes', 6, 'Only in Ohio Memes — a draft-board staple from the TikTok Brainrot pool.', 'underrated', NULL),
  ('tiktok-brainrot', 'Backrooms', 5, 'Backrooms — a draft-board staple from the TikTok Brainrot pool.', 'wildcard', NULL),
  ('tiktok-brainrot', 'Grimace Shake', 1, 'Grimace Shake — a draft-board staple from the TikTok Brainrot pool.', 'thief', NULL),
  ('tiktok-brainrot', 'Just Put the Fries In the Bag', 7, 'Just Put the Fries In the Bag — a draft-board staple from the TikTok Brainrot pool.', 'sleeper', NULL),
  ('tiktok-brainrot', 'Little Mikey', 2, 'Little Mikey — a draft-board staple from the TikTok Brainrot pool.', 'snipe', NULL),
  ('tiktok-brainrot', 'Yes King', 1, 'Yes King — a draft-board staple from the TikTok Brainrot pool.', 'thief', NULL),
  ('tiktok-brainrot', 'Chopped Chin', 7, 'Chopped Chin — a draft-board staple from the TikTok Brainrot pool.', 'sleeper', NULL),
  ('tiktok-brainrot', 'Live Laugh Love Lore', 6, 'Live Laugh Love Lore — a draft-board staple from the TikTok Brainrot pool.', 'underrated', NULL),
  ('tiktok-brainrot', 'NPC Livestreams', 3, 'NPC Livestreams — a draft-board staple from the TikTok Brainrot pool.', 'chaotic', NULL),
  ('tiktok-brainrot', 'Pink Sauce', 7, 'Pink Sauce — a draft-board staple from the TikTok Brainrot pool.', 'sleeper', NULL),
  ('tiktok-brainrot', 'Hawk Tuah', 7, 'Hawk Tuah — a draft-board staple from the TikTok Brainrot pool.', 'sleeper', NULL),
  ('tiktok-brainrot', 'Very Demure Very Mindful', 6, 'Very Demure Very Mindful — a draft-board staple from the TikTok Brainrot pool.', 'underrated', NULL),
  ('tiktok-brainrot', 'Roman Empire Trend', 1, 'Roman Empire Trend — a draft-board staple from the TikTok Brainrot pool.', 'thief', NULL),
  ('tiktok-brainrot', 'Girl Dinner', 10, 'Girl Dinner — a draft-board staple from the TikTok Brainrot pool.', 'main-character', NULL),
  ('tiktok-brainrot', 'Girl Math', 1, 'Girl Math — a draft-board staple from the TikTok Brainrot pool.', 'thief', NULL),
  ('tiktok-brainrot', 'Corecore', 4, 'Corecore — a draft-board staple from the TikTok Brainrot pool.', 'solid-value', NULL),
  ('tiktok-brainrot', 'That Girl Routine', 2, 'That Girl Routine — a draft-board staple from the TikTok Brainrot pool.', 'snipe', NULL),
  ('tiktok-brainrot', 'Quiet Luxury', 4, 'Quiet Luxury — a draft-board staple from the TikTok Brainrot pool.', 'solid-value', NULL),
  ('tiktok-brainrot', 'Delulu', 9, 'Delulu — a draft-board staple from the TikTok Brainrot pool.', 'certified', NULL),
  ('tiktok-brainrot', 'Main Character Energy', 3, 'Main Character Energy — a draft-board staple from the TikTok Brainrot pool.', 'chaotic', NULL),
  ('tiktok-brainrot', 'Situationship', 10, 'Situationship — a draft-board staple from the TikTok Brainrot pool.', 'main-character', NULL),
  ('tiktok-brainrot', 'Brainrot Lexicon', 9, 'Brainrot Lexicon — a draft-board staple from the TikTok Brainrot pool.', 'certified', NULL),
  ('tiktok-brainrot', 'Mewing Streak', 2, 'Mewing Streak — a draft-board staple from the TikTok Brainrot pool.', 'snipe', NULL),
  ('tiktok-brainrot', 'Gigachad Edit', 8, 'Gigachad Edit — a draft-board staple from the TikTok Brainrot pool.', 'fan-favourite', NULL),
  ('tiktok-brainrot', 'Subway Surfers Split', 1, 'Subway Surfers Split — a draft-board staple from the TikTok Brainrot pool.', 'thief', NULL)
) AS v(slug, name, price, description, meme_tag, family)
JOIN categories c ON c.slug = v.slug
ON CONFLICT (category_id, name) DO UPDATE SET
  price = EXCLUDED.price,
  description = EXCLUDED.description,
  meme_tag = EXCLUDED.meme_tag,
  family = EXCLUDED.family;
