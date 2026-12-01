/*
# Seed category items (internet-memes)

Idempotent continuation: upserts category_items rows.
Matches on (category_id, name).
*/

INSERT INTO category_items (category_id, name, price, description, meme_tag, family)
SELECT c.id, v.name, v.price, v.description, v.meme_tag, v.family
FROM (VALUES
  ('internet-memes', 'Doge', 6, 'Doge — a draft-board staple from the Internet Memes pool.', 'underrated', NULL),
  ('internet-memes', 'Grumpy Cat', 3, 'Grumpy Cat — a draft-board staple from the Internet Memes pool.', 'chaotic', NULL),
  ('internet-memes', 'Distracted Boyfriend', 1, 'Distracted Boyfriend — a draft-board staple from the Internet Memes pool.', 'thief', NULL),
  ('internet-memes', 'Woman Yelling at Cat', 2, 'Woman Yelling at Cat — a draft-board staple from the Internet Memes pool.', 'snipe', NULL),
  ('internet-memes', 'Drake Posting', 7, 'Drake Posting — a draft-board staple from the Internet Memes pool.', 'sleeper', NULL),
  ('internet-memes', 'Two Buttons', 1, 'Two Buttons — a draft-board staple from the Internet Memes pool.', 'thief', NULL),
  ('internet-memes', 'Expanding Brain', 1, 'Expanding Brain — a draft-board staple from the Internet Memes pool.', 'thief', NULL),
  ('internet-memes', 'Galaxy Brain', 3, 'Galaxy Brain — a draft-board staple from the Internet Memes pool.', 'chaotic', NULL),
  ('internet-memes', 'Hide the Pain Harold', 1, 'Hide the Pain Harold — a draft-board staple from the Internet Memes pool.', 'thief', NULL),
  ('internet-memes', 'Success Kid', 7, 'Success Kid — a draft-board staple from the Internet Memes pool.', 'sleeper', NULL),
  ('internet-memes', 'Disaster Girl', 2, 'Disaster Girl — a draft-board staple from the Internet Memes pool.', 'snipe', NULL),
  ('internet-memes', 'Salt Bae', 3, 'Salt Bae — a draft-board staple from the Internet Memes pool.', 'chaotic', NULL),
  ('internet-memes', 'Roll Safe', 3, 'Roll Safe — a draft-board staple from the Internet Memes pool.', 'chaotic', NULL),
  ('internet-memes', 'Big Chungus', 4, 'Big Chungus — a draft-board staple from the Internet Memes pool.', 'solid-value', NULL),
  ('internet-memes', 'Ugandan Knuckles', 1, 'Ugandan Knuckles — a draft-board staple from the Internet Memes pool.', 'thief', NULL),
  ('internet-memes', 'Pepe the Frog', 7, 'Pepe the Frog — a draft-board staple from the Internet Memes pool.', 'sleeper', NULL),
  ('internet-memes', 'Trollface', 5, 'Trollface — a draft-board staple from the Internet Memes pool.', 'wildcard', NULL),
  ('internet-memes', 'Rickroll', 10, 'Rickroll — a draft-board staple from the Internet Memes pool.', 'main-character', NULL),
  ('internet-memes', 'Nyan Cat', 6, 'Nyan Cat — a draft-board staple from the Internet Memes pool.', 'underrated', NULL),
  ('internet-memes', 'Baby Yoda', 9, 'Baby Yoda — a draft-board staple from the Internet Memes pool.', 'certified', NULL),
  ('internet-memes', 'Stonks Guy', 5, 'Stonks Guy — a draft-board staple from the Internet Memes pool.', 'wildcard', NULL),
  ('internet-memes', 'This is Fine Dog', 6, 'This is Fine Dog — a draft-board staple from the Internet Memes pool.', 'underrated', NULL),
  ('internet-memes', 'Surprised Pikachu', 6, 'Surprised Pikachu — a draft-board staple from the Internet Memes pool.', 'underrated', NULL),
  ('internet-memes', 'Confused Math Lady', 5, 'Confused Math Lady — a draft-board staple from the Internet Memes pool.', 'wildcard', NULL),
  ('internet-memes', 'Karen', 9, 'Karen — a draft-board staple from the Internet Memes pool.', 'certified', NULL),
  ('internet-memes', 'Chad vs Virgin', 4, 'Chad vs Virgin — a draft-board staple from the Internet Memes pool.', 'solid-value', NULL),
  ('internet-memes', 'Gigachad', 10, 'Gigachad — a draft-board staple from the Internet Memes pool.', 'main-character', NULL),
  ('internet-memes', 'Swole Doge vs Cheems', 1, 'Swole Doge vs Cheems — a draft-board staple from the Internet Memes pool.', 'thief', NULL),
  ('internet-memes', 'Buff Doge', 3, 'Buff Doge — a draft-board staple from the Internet Memes pool.', 'chaotic', NULL),
  ('internet-memes', 'Wednesday Frog', 5, 'Wednesday Frog — a draft-board staple from the Internet Memes pool.', 'wildcard', NULL),
  ('internet-memes', 'Erm What the Sigma', 8, 'Erm What the Sigma — a draft-board staple from the Internet Memes pool.', 'fan-favourite', NULL),
  ('internet-memes', 'Skibidi Toilet', 7, 'Skibidi Toilet — a draft-board staple from the Internet Memes pool.', 'sleeper', NULL),
  ('internet-memes', 'Ohio Final Boss', 8, 'Ohio Final Boss — a draft-board staple from the Internet Memes pool.', 'fan-favourite', NULL),
  ('internet-memes', 'Rizz God', 1, 'Rizz God — a draft-board staple from the Internet Memes pool.', 'thief', NULL),
  ('internet-memes', 'Only in Ohio', 1, 'Only in Ohio — a draft-board staple from the Internet Memes pool.', 'thief', NULL)
) AS v(slug, name, price, description, meme_tag, family)
JOIN categories c ON c.slug = v.slug
ON CONFLICT (category_id, name) DO UPDATE SET
  price = EXCLUDED.price,
  description = EXCLUDED.description,
  meme_tag = EXCLUDED.meme_tag,
  family = EXCLUDED.family;
