/*
# Seed category items (male-celebrities)

Idempotent continuation: upserts category_items rows.
Matches on (category_id, name).
*/

INSERT INTO category_items (category_id, name, price, description, meme_tag, family)
SELECT c.id, v.name, v.price, v.description, v.meme_tag, v.family
FROM (VALUES
  ('male-celebrities', 'Henry Cavill', 8, 'Henry Cavill — a draft-board staple from the Male Celebrities pool.', 'fan-favourite', NULL),
  ('male-celebrities', 'Ryan Gosling', 2, 'Ryan Gosling — a draft-board staple from the Male Celebrities pool.', 'snipe', NULL),
  ('male-celebrities', 'Ryan Reynolds', 8, 'Ryan Reynolds — a draft-board staple from the Male Celebrities pool.', 'fan-favourite', NULL),
  ('male-celebrities', 'Michael B. Jordan', 2, 'Michael B. Jordan — a draft-board staple from the Male Celebrities pool.', 'snipe', NULL),
  ('male-celebrities', 'Chris Hemsworth', 1, 'Chris Hemsworth — a draft-board staple from the Male Celebrities pool.', 'thief', NULL),
  ('male-celebrities', 'Chris Evans', 5, 'Chris Evans — a draft-board staple from the Male Celebrities pool.', 'wildcard', NULL),
  ('male-celebrities', 'Pedro Pascal', 1, 'Pedro Pascal — a draft-board staple from the Male Celebrities pool.', 'thief', NULL),
  ('male-celebrities', 'Brad Pitt', 10, 'Brad Pitt — a draft-board staple from the Male Celebrities pool.', 'main-character', NULL),
  ('male-celebrities', 'Leonardo DiCaprio', 5, 'Leonardo DiCaprio — a draft-board staple from the Male Celebrities pool.', 'wildcard', NULL),
  ('male-celebrities', 'Tom Hardy', 1, 'Tom Hardy — a draft-board staple from the Male Celebrities pool.', 'thief', NULL),
  ('male-celebrities', 'Cillian Murphy', 4, 'Cillian Murphy — a draft-board staple from the Male Celebrities pool.', 'solid-value', NULL),
  ('male-celebrities', 'Keanu Reeves', 8, 'Keanu Reeves — a draft-board staple from the Male Celebrities pool.', 'fan-favourite', NULL),
  ('male-celebrities', 'Idris Elba', 9, 'Idris Elba — a draft-board staple from the Male Celebrities pool.', 'certified', NULL),
  ('male-celebrities', 'Timothée Chalamet', 6, 'Timothée Chalamet — a draft-board staple from the Male Celebrities pool.', 'underrated', NULL),
  ('male-celebrities', 'Tom Holland', 8, 'Tom Holland — a draft-board staple from the Male Celebrities pool.', 'fan-favourite', NULL),
  ('male-celebrities', 'Jacob Elordi', 8, 'Jacob Elordi — a draft-board staple from the Male Celebrities pool.', 'fan-favourite', NULL),
  ('male-celebrities', 'Glen Powell', 5, 'Glen Powell — a draft-board staple from the Male Celebrities pool.', 'wildcard', NULL),
  ('male-celebrities', 'Austin Butler', 5, 'Austin Butler — a draft-board staple from the Male Celebrities pool.', 'wildcard', NULL),
  ('male-celebrities', 'Paul Mescal', 1, 'Paul Mescal — a draft-board staple from the Male Celebrities pool.', 'thief', NULL),
  ('male-celebrities', 'Dev Patel', 2, 'Dev Patel — a draft-board staple from the Male Celebrities pool.', 'snipe', NULL),
  ('male-celebrities', 'John Boyega', 8, 'John Boyega — a draft-board staple from the Male Celebrities pool.', 'fan-favourite', NULL),
  ('male-celebrities', 'Daniel Kaluuya', 6, 'Daniel Kaluuya — a draft-board staple from the Male Celebrities pool.', 'underrated', NULL),
  ('male-celebrities', 'LaKeith Stanfield', 8, 'LaKeith Stanfield — a draft-board staple from the Male Celebrities pool.', 'fan-favourite', NULL),
  ('male-celebrities', 'Donald Glover', 5, 'Donald Glover — a draft-board staple from the Male Celebrities pool.', 'wildcard', NULL),
  ('male-celebrities', 'Denzel Washington', 5, 'Denzel Washington — a draft-board staple from the Male Celebrities pool.', 'wildcard', NULL),
  ('male-celebrities', 'Will Smith', 1, 'Will Smith — a draft-board staple from the Male Celebrities pool.', 'thief', NULL),
  ('male-celebrities', 'Dwayne Johnson', 1, 'Dwayne Johnson — a draft-board staple from the Male Celebrities pool.', 'thief', NULL),
  ('male-celebrities', 'Jason Momoa', 1, 'Jason Momoa — a draft-board staple from the Male Celebrities pool.', 'thief', NULL),
  ('male-celebrities', 'Jackie Chan', 9, 'Jackie Chan — a draft-board staple from the Male Celebrities pool.', 'certified', NULL),
  ('male-celebrities', 'Kevin Hart', 6, 'Kevin Hart — a draft-board staple from the Male Celebrities pool.', 'underrated', NULL),
  ('male-celebrities', 'Trevor Noah', 1, 'Trevor Noah — a draft-board staple from the Male Celebrities pool.', 'thief', NULL),
  ('male-celebrities', 'KSI', 2, 'KSI — a draft-board staple from the Male Celebrities pool.', 'snipe', NULL),
  ('male-celebrities', 'MrBeast', 3, 'MrBeast — a draft-board staple from the Male Celebrities pool.', 'chaotic', NULL),
  ('male-celebrities', 'IShowSpeed', 5, 'IShowSpeed — a draft-board staple from the Male Celebrities pool.', 'wildcard', NULL),
  ('male-celebrities', 'Kai Cenat', 3, 'Kai Cenat — a draft-board staple from the Male Celebrities pool.', 'chaotic', NULL),
  ('male-celebrities', 'Druski', 3, 'Druski — a draft-board staple from the Male Celebrities pool.', 'chaotic', NULL),
  ('male-celebrities', 'Snoop Dogg', 8, 'Snoop Dogg — a draft-board staple from the Male Celebrities pool.', 'fan-favourite', NULL),
  ('male-celebrities', 'Matthew McConaughey', 6, 'Matthew McConaughey — a draft-board staple from the Male Celebrities pool.', 'underrated', NULL),
  ('male-celebrities', 'Oscar Isaac', 4, 'Oscar Isaac — a draft-board staple from the Male Celebrities pool.', 'solid-value', NULL),
  ('male-celebrities', 'Diego Luna', 3, 'Diego Luna — a draft-board staple from the Male Celebrities pool.', 'chaotic', NULL)
) AS v(slug, name, price, description, meme_tag, family)
JOIN categories c ON c.slug = v.slug
ON CONFLICT (category_id, name) DO UPDATE SET
  price = EXCLUDED.price,
  description = EXCLUDED.description,
  meme_tag = EXCLUDED.meme_tag,
  family = EXCLUDED.family;
