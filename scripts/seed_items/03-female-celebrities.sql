/*
# Seed category items (female-celebrities)

Idempotent continuation: upserts category_items rows.
Matches on (category_id, name).
*/

INSERT INTO category_items (category_id, name, price, description, meme_tag, family)
SELECT c.id, v.name, v.price, v.description, v.meme_tag, v.family
FROM (VALUES
  ('female-celebrities', 'Zendaya', 9, 'Zendaya — a draft-board staple from the Female Celebrities pool.', 'certified', NULL),
  ('female-celebrities', 'Sydney Sweeney', 3, 'Sydney Sweeney — a draft-board staple from the Female Celebrities pool.', 'chaotic', NULL),
  ('female-celebrities', 'Margot Robbie', 8, 'Margot Robbie — a draft-board staple from the Female Celebrities pool.', 'fan-favourite', NULL),
  ('female-celebrities', 'Ana de Armas', 1, 'Ana de Armas — a draft-board staple from the Female Celebrities pool.', 'thief', NULL),
  ('female-celebrities', 'Jenna Ortega', 8, 'Jenna Ortega — a draft-board staple from the Female Celebrities pool.', 'fan-favourite', NULL),
  ('female-celebrities', 'Megan Fox', 4, 'Megan Fox — a draft-board staple from the Female Celebrities pool.', 'solid-value', NULL),
  ('female-celebrities', 'Scarlett Johansson', 6, 'Scarlett Johansson — a draft-board staple from the Female Celebrities pool.', 'underrated', NULL),
  ('female-celebrities', 'Emma Watson', 1, 'Emma Watson — a draft-board staple from the Female Celebrities pool.', 'thief', NULL),
  ('female-celebrities', 'Gal Gadot', 7, 'Gal Gadot — a draft-board staple from the Female Celebrities pool.', 'sleeper', NULL),
  ('female-celebrities', 'Rihanna', 2, 'Rihanna — a draft-board staple from the Female Celebrities pool.', 'snipe', NULL),
  ('female-celebrities', 'Beyoncé', 9, 'Beyoncé — a draft-board staple from the Female Celebrities pool.', 'certified', NULL),
  ('female-celebrities', 'Jennifer Lawrence', 8, 'Jennifer Lawrence — a draft-board staple from the Female Celebrities pool.', 'fan-favourite', NULL),
  ('female-celebrities', 'Alexandra Daddario', 3, 'Alexandra Daddario — a draft-board staple from the Female Celebrities pool.', 'chaotic', NULL),
  ('female-celebrities', 'Elizabeth Olsen', 4, 'Elizabeth Olsen — a draft-board staple from the Female Celebrities pool.', 'solid-value', NULL),
  ('female-celebrities', 'Florence Pugh', 8, 'Florence Pugh — a draft-board staple from the Female Celebrities pool.', 'fan-favourite', NULL),
  ('female-celebrities', 'Anya Taylor-Joy', 9, 'Anya Taylor-Joy — a draft-board staple from the Female Celebrities pool.', 'certified', NULL),
  ('female-celebrities', 'Millie Bobby Brown', 1, 'Millie Bobby Brown — a draft-board staple from the Female Celebrities pool.', 'thief', NULL),
  ('female-celebrities', 'Anne Hathaway', 1, 'Anne Hathaway — a draft-board staple from the Female Celebrities pool.', 'thief', NULL),
  ('female-celebrities', 'Natalie Portman', 5, 'Natalie Portman — a draft-board staple from the Female Celebrities pool.', 'wildcard', NULL),
  ('female-celebrities', 'Angelina Jolie', 1, 'Angelina Jolie — a draft-board staple from the Female Celebrities pool.', 'thief', NULL),
  ('female-celebrities', 'Jennifer Aniston', 2, 'Jennifer Aniston — a draft-board staple from the Female Celebrities pool.', 'snipe', NULL),
  ('female-celebrities', 'Sandra Bullock', 6, 'Sandra Bullock — a draft-board staple from the Female Celebrities pool.', 'underrated', NULL),
  ('female-celebrities', 'Charlize Theron', 8, 'Charlize Theron — a draft-board staple from the Female Celebrities pool.', 'fan-favourite', NULL),
  ('female-celebrities', 'Keke Palmer', 4, 'Keke Palmer — a draft-board staple from the Female Celebrities pool.', 'solid-value', NULL),
  ('female-celebrities', 'Halle Bailey', 8, 'Halle Bailey — a draft-board staple from the Female Celebrities pool.', 'fan-favourite', NULL),
  ('female-celebrities', 'Lupita Nyong''o', 4, 'Lupita Nyong''o — a draft-board staple from the Female Celebrities pool.', 'solid-value', NULL),
  ('female-celebrities', 'Zoe Saldaña', 2, 'Zoe Saldaña — a draft-board staple from the Female Celebrities pool.', 'snipe', NULL),
  ('female-celebrities', 'Aubrey Plaza', 10, 'Aubrey Plaza — a draft-board staple from the Female Celebrities pool.', 'main-character', NULL),
  ('female-celebrities', 'Salma Hayek', 1, 'Salma Hayek — a draft-board staple from the Female Celebrities pool.', 'thief', NULL),
  ('female-celebrities', 'Penélope Cruz', 4, 'Penélope Cruz — a draft-board staple from the Female Celebrities pool.', 'solid-value', NULL),
  ('female-celebrities', 'Sofía Vergara', 1, 'Sofía Vergara — a draft-board staple from the Female Celebrities pool.', 'thief', NULL),
  ('female-celebrities', 'Emilia Clarke', 7, 'Emilia Clarke — a draft-board staple from the Female Celebrities pool.', 'sleeper', NULL),
  ('female-celebrities', 'Sophie Turner', 3, 'Sophie Turner — a draft-board staple from the Female Celebrities pool.', 'chaotic', NULL),
  ('female-celebrities', 'Kim Kardashian', 6, 'Kim Kardashian — a draft-board staple from the Female Celebrities pool.', 'underrated', NULL),
  ('female-celebrities', 'Kylie Jenner', 4, 'Kylie Jenner — a draft-board staple from the Female Celebrities pool.', 'solid-value', NULL),
  ('female-celebrities', 'Tyla', 5, 'Tyla — a draft-board staple from the Female Celebrities pool.', 'wildcard', NULL),
  ('female-celebrities', 'Thuso Mbedu', 3, 'Thuso Mbedu — a draft-board staple from the Female Celebrities pool.', 'chaotic', NULL),
  ('female-celebrities', 'Emma Stone', 2, 'Emma Stone — a draft-board staple from the Female Celebrities pool.', 'snipe', NULL),
  ('female-celebrities', 'Saoirse Ronan', 1, 'Saoirse Ronan — a draft-board staple from the Female Celebrities pool.', 'thief', NULL),
  ('female-celebrities', 'Hailee Steinfeld', 5, 'Hailee Steinfeld — a draft-board staple from the Female Celebrities pool.', 'wildcard', NULL)
) AS v(slug, name, price, description, meme_tag, family)
JOIN categories c ON c.slug = v.slug
ON CONFLICT (category_id, name) DO UPDATE SET
  price = EXCLUDED.price,
  description = EXCLUDED.description,
  meme_tag = EXCLUDED.meme_tag,
  family = EXCLUDED.family;
