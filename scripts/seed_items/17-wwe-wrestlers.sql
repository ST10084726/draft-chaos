/*
# Seed category items (wwe-wrestlers)

Idempotent continuation: upserts category_items rows.
Matches on (category_id, name).
*/

INSERT INTO category_items (category_id, name, price, description, meme_tag, family)
SELECT c.id, v.name, v.price, v.description, v.meme_tag, v.family
FROM (VALUES
  ('wwe-wrestlers', 'John Cena', 9, 'John Cena — a draft-board staple from the WWE Wrestlers pool.', 'certified', NULL),
  ('wwe-wrestlers', 'Roman Reigns', 9, 'Roman Reigns — a draft-board staple from the WWE Wrestlers pool.', 'certified', NULL),
  ('wwe-wrestlers', 'The Rock', 10, 'The Rock — a draft-board staple from the WWE Wrestlers pool.', 'main-character', NULL),
  ('wwe-wrestlers', 'The Undertaker', 1, 'The Undertaker — a draft-board staple from the WWE Wrestlers pool.', 'thief', NULL),
  ('wwe-wrestlers', 'Stone Cold Steve Austin', 1, 'Stone Cold Steve Austin — a draft-board staple from the WWE Wrestlers pool.', 'thief', NULL),
  ('wwe-wrestlers', 'Randy Orton', 3, 'Randy Orton — a draft-board staple from the WWE Wrestlers pool.', 'chaotic', NULL),
  ('wwe-wrestlers', 'Triple H', 4, 'Triple H — a draft-board staple from the WWE Wrestlers pool.', 'solid-value', NULL),
  ('wwe-wrestlers', 'Shawn Michaels', 1, 'Shawn Michaels — a draft-board staple from the WWE Wrestlers pool.', 'thief', NULL),
  ('wwe-wrestlers', 'Batista', 8, 'Batista — a draft-board staple from the WWE Wrestlers pool.', 'fan-favourite', NULL),
  ('wwe-wrestlers', 'CM Punk', 1, 'CM Punk — a draft-board staple from the WWE Wrestlers pool.', 'thief', NULL),
  ('wwe-wrestlers', 'Seth Rollins', 4, 'Seth Rollins — a draft-board staple from the WWE Wrestlers pool.', 'solid-value', NULL),
  ('wwe-wrestlers', 'Cody Rhodes', 5, 'Cody Rhodes — a draft-board staple from the WWE Wrestlers pool.', 'wildcard', NULL),
  ('wwe-wrestlers', 'Rey Mysterio', 3, 'Rey Mysterio — a draft-board staple from the WWE Wrestlers pool.', 'chaotic', NULL),
  ('wwe-wrestlers', 'Brock Lesnar', 8, 'Brock Lesnar — a draft-board staple from the WWE Wrestlers pool.', 'fan-favourite', NULL),
  ('wwe-wrestlers', 'Rhea Ripley', 1, 'Rhea Ripley — a draft-board staple from the WWE Wrestlers pool.', 'thief', NULL),
  ('wwe-wrestlers', 'Becky Lynch', 6, 'Becky Lynch — a draft-board staple from the WWE Wrestlers pool.', 'underrated', NULL),
  ('wwe-wrestlers', 'Charlotte Flair', 8, 'Charlotte Flair — a draft-board staple from the WWE Wrestlers pool.', 'fan-favourite', NULL),
  ('wwe-wrestlers', 'Bianca Belair', 6, 'Bianca Belair — a draft-board staple from the WWE Wrestlers pool.', 'underrated', NULL),
  ('wwe-wrestlers', 'Kurt Angle', 2, 'Kurt Angle — a draft-board staple from the WWE Wrestlers pool.', 'snipe', NULL),
  ('wwe-wrestlers', 'Booker T', 1, 'Booker T — a draft-board staple from the WWE Wrestlers pool.', 'thief', NULL),
  ('wwe-wrestlers', 'Hulk Hogan', 2, 'Hulk Hogan — a draft-board staple from the WWE Wrestlers pool.', 'snipe', NULL),
  ('wwe-wrestlers', 'Andre the Giant', 1, 'Andre the Giant — a draft-board staple from the WWE Wrestlers pool.', 'thief', NULL),
  ('wwe-wrestlers', 'Bret Hart', 1, 'Bret Hart — a draft-board staple from the WWE Wrestlers pool.', 'thief', NULL),
  ('wwe-wrestlers', 'Mankind', 3, 'Mankind — a draft-board staple from the WWE Wrestlers pool.', 'chaotic', NULL),
  ('wwe-wrestlers', 'Edge', 4, 'Edge — a draft-board staple from the WWE Wrestlers pool.', 'solid-value', NULL),
  ('wwe-wrestlers', 'Christian', 7, 'Christian — a draft-board staple from the WWE Wrestlers pool.', 'sleeper', NULL),
  ('wwe-wrestlers', 'Eddie Guerrero', 3, 'Eddie Guerrero — a draft-board staple from the WWE Wrestlers pool.', 'chaotic', NULL),
  ('wwe-wrestlers', 'Chris Jericho', 1, 'Chris Jericho — a draft-board staple from the WWE Wrestlers pool.', 'thief', NULL),
  ('wwe-wrestlers', 'Jeff Hardy', 7, 'Jeff Hardy — a draft-board staple from the WWE Wrestlers pool.', 'sleeper', NULL),
  ('wwe-wrestlers', 'Kane', 6, 'Kane — a draft-board staple from the WWE Wrestlers pool.', 'underrated', NULL),
  ('wwe-wrestlers', 'Big Show', 5, 'Big Show — a draft-board staple from the WWE Wrestlers pool.', 'wildcard', NULL),
  ('wwe-wrestlers', 'Daniel Bryan', 2, 'Daniel Bryan — a draft-board staple from the WWE Wrestlers pool.', 'snipe', NULL),
  ('wwe-wrestlers', 'Kofi Kingston', 8, 'Kofi Kingston — a draft-board staple from the WWE Wrestlers pool.', 'fan-favourite', NULL),
  ('wwe-wrestlers', 'Kevin Owens', 2, 'Kevin Owens — a draft-board staple from the WWE Wrestlers pool.', 'snipe', NULL),
  ('wwe-wrestlers', 'Sami Zayn', 8, 'Sami Zayn — a draft-board staple from the WWE Wrestlers pool.', 'fan-favourite', NULL),
  ('wwe-wrestlers', 'Drew McIntyre', 2, 'Drew McIntyre — a draft-board staple from the WWE Wrestlers pool.', 'snipe', NULL),
  ('wwe-wrestlers', 'Gunther', 9, 'Gunther — a draft-board staple from the WWE Wrestlers pool.', 'certified', NULL),
  ('wwe-wrestlers', 'LA Knight', 4, 'LA Knight — a draft-board staple from the WWE Wrestlers pool.', 'solid-value', NULL),
  ('wwe-wrestlers', 'Jade Cargill', 8, 'Jade Cargill — a draft-board staple from the WWE Wrestlers pool.', 'fan-favourite', NULL),
  ('wwe-wrestlers', 'Bayley', 10, 'Bayley — a draft-board staple from the WWE Wrestlers pool.', 'main-character', NULL),
  ('wwe-wrestlers', 'Asuka', 6, 'Asuka — a draft-board staple from the WWE Wrestlers pool.', 'underrated', NULL),
  ('wwe-wrestlers', 'Alexa Bliss', 6, 'Alexa Bliss — a draft-board staple from the WWE Wrestlers pool.', 'underrated', NULL),
  ('wwe-wrestlers', 'Trish Stratus', 6, 'Trish Stratus — a draft-board staple from the WWE Wrestlers pool.', 'underrated', NULL),
  ('wwe-wrestlers', 'Lita', 5, 'Lita — a draft-board staple from the WWE Wrestlers pool.', 'wildcard', NULL),
  ('wwe-wrestlers', 'Chyna', 9, 'Chyna — a draft-board staple from the WWE Wrestlers pool.', 'certified', NULL),
  ('wwe-wrestlers', 'AJ Styles', 1, 'AJ Styles — a draft-board staple from the WWE Wrestlers pool.', 'thief', NULL),
  ('wwe-wrestlers', 'Finn Bálor', 2, 'Finn Bálor — a draft-board staple from the WWE Wrestlers pool.', 'snipe', NULL),
  ('wwe-wrestlers', 'Goldberg', 3, 'Goldberg — a draft-board staple from the WWE Wrestlers pool.', 'chaotic', NULL),
  ('wwe-wrestlers', 'Bruno Sammartino', 5, 'Bruno Sammartino — a draft-board staple from the WWE Wrestlers pool.', 'wildcard', NULL),
  ('wwe-wrestlers', 'Jimmy Uso', 6, 'Jimmy Uso — a draft-board staple from the WWE Wrestlers pool.', 'underrated', NULL),
  ('wwe-wrestlers', 'Jey Uso', 6, 'Jey Uso — a draft-board staple from the WWE Wrestlers pool.', 'underrated', NULL),
  ('wwe-wrestlers', 'Solo Sikoa', 8, 'Solo Sikoa — a draft-board staple from the WWE Wrestlers pool.', 'fan-favourite', NULL)
) AS v(slug, name, price, description, meme_tag, family)
JOIN categories c ON c.slug = v.slug
ON CONFLICT (category_id, name) DO UPDATE SET
  price = EXCLUDED.price,
  description = EXCLUDED.description,
  meme_tag = EXCLUDED.meme_tag,
  family = EXCLUDED.family;
