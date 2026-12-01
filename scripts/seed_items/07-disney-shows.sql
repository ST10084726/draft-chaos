/*
# Seed category items (disney-shows)

Idempotent continuation: upserts category_items rows.
Matches on (category_id, name).
*/

INSERT INTO category_items (category_id, name, price, description, meme_tag, family)
SELECT c.id, v.name, v.price, v.description, v.meme_tag, v.family
FROM (VALUES
  ('disney-shows', 'Hannah Montana', 8, 'Hannah Montana — a draft-board staple from the Disney Shows pool.', 'fan-favourite', NULL),
  ('disney-shows', 'Wizards of Waverly Place', 1, 'Wizards of Waverly Place — a draft-board staple from the Disney Shows pool.', 'thief', NULL),
  ('disney-shows', 'The Suite Life of Zack & Cody', 5, 'The Suite Life of Zack & Cody — a draft-board staple from the Disney Shows pool.', 'wildcard', NULL),
  ('disney-shows', 'The Suite Life on Deck', 1, 'The Suite Life on Deck — a draft-board staple from the Disney Shows pool.', 'thief', NULL),
  ('disney-shows', 'Jessie', 4, 'Jessie — a draft-board staple from the Disney Shows pool.', 'solid-value', NULL),
  ('disney-shows', 'Good Luck Charlie', 8, 'Good Luck Charlie — a draft-board staple from the Disney Shows pool.', 'fan-favourite', NULL),
  ('disney-shows', 'That''s So Raven', 5, 'That''s So Raven — a draft-board staple from the Disney Shows pool.', 'wildcard', NULL),
  ('disney-shows', 'Lizzie McGuire', 7, 'Lizzie McGuire — a draft-board staple from the Disney Shows pool.', 'sleeper', NULL),
  ('disney-shows', 'Kim Possible', 10, 'Kim Possible — a draft-board staple from the Disney Shows pool.', 'main-character', NULL),
  ('disney-shows', 'Phineas and Ferb', 3, 'Phineas and Ferb — a draft-board staple from the Disney Shows pool.', 'chaotic', NULL),
  ('disney-shows', 'Gravity Falls', 10, 'Gravity Falls — a draft-board staple from the Disney Shows pool.', 'main-character', NULL),
  ('disney-shows', 'Austin & Ally', 1, 'Austin & Ally — a draft-board staple from the Disney Shows pool.', 'thief', NULL),
  ('disney-shows', 'Shake It Up', 1, 'Shake It Up — a draft-board staple from the Disney Shows pool.', 'thief', NULL),
  ('disney-shows', 'Sonny with a Chance', 6, 'Sonny with a Chance — a draft-board staple from the Disney Shows pool.', 'underrated', NULL),
  ('disney-shows', 'The Proud Family', 4, 'The Proud Family — a draft-board staple from the Disney Shows pool.', 'solid-value', NULL),
  ('disney-shows', 'American Dragon: Jake Long', 4, 'American Dragon: Jake Long — a draft-board staple from the Disney Shows pool.', 'solid-value', NULL),
  ('disney-shows', 'Recess', 6, 'Recess — a draft-board staple from the Disney Shows pool.', 'underrated', NULL),
  ('disney-shows', 'Lab Rats', 4, 'Lab Rats — a draft-board staple from the Disney Shows pool.', 'solid-value', NULL),
  ('disney-shows', 'Kickin'' It', 7, 'Kickin'' It — a draft-board staple from the Disney Shows pool.', 'sleeper', NULL),
  ('disney-shows', 'Even Stevens', 8, 'Even Stevens — a draft-board staple from the Disney Shows pool.', 'fan-favourite', NULL),
  ('disney-shows', 'Phil of the Future', 4, 'Phil of the Future — a draft-board staple from the Disney Shows pool.', 'solid-value', NULL),
  ('disney-shows', 'The Emperor''s New School', 2, 'The Emperor''s New School — a draft-board staple from the Disney Shows pool.', 'snipe', NULL),
  ('disney-shows', 'Brandy & Mr. Whiskers', 1, 'Brandy & Mr. Whiskers — a draft-board staple from the Disney Shows pool.', 'thief', NULL),
  ('disney-shows', 'The Replacements', 6, 'The Replacements — a draft-board staple from the Disney Shows pool.', 'underrated', NULL),
  ('disney-shows', 'Fish Hooks', 6, 'Fish Hooks — a draft-board staple from the Disney Shows pool.', 'underrated', NULL),
  ('disney-shows', 'A.N.T. Farm', 2, 'A.N.T. Farm — a draft-board staple from the Disney Shows pool.', 'snipe', NULL),
  ('disney-shows', 'Dog with a Blog', 4, 'Dog with a Blog — a draft-board staple from the Disney Shows pool.', 'solid-value', NULL),
  ('disney-shows', 'Liv and Maddie', 3, 'Liv and Maddie — a draft-board staple from the Disney Shows pool.', 'chaotic', NULL),
  ('disney-shows', 'Girl Meets World', 1, 'Girl Meets World — a draft-board staple from the Disney Shows pool.', 'thief', NULL),
  ('disney-shows', 'K.C. Undercover', 2, 'K.C. Undercover — a draft-board staple from the Disney Shows pool.', 'snipe', NULL),
  ('disney-shows', 'Andi Mack', 8, 'Andi Mack — a draft-board staple from the Disney Shows pool.', 'fan-favourite', NULL),
  ('disney-shows', 'Best Friends Whenever', 1, 'Best Friends Whenever — a draft-board staple from the Disney Shows pool.', 'thief', NULL),
  ('disney-shows', 'Bunk''d', 9, 'Bunk''d — a draft-board staple from the Disney Shows pool.', 'certified', NULL),
  ('disney-shows', 'Bizaardvark', 9, 'Bizaardvark — a draft-board staple from the Disney Shows pool.', 'certified', NULL),
  ('disney-shows', 'Sydney to the Max', 1, 'Sydney to the Max — a draft-board staple from the Disney Shows pool.', 'thief', NULL),
  ('disney-shows', 'Pair of Kings', 1, 'Pair of Kings — a draft-board staple from the Disney Shows pool.', 'thief', NULL),
  ('disney-shows', 'Jonas', 6, 'Jonas — a draft-board staple from the Disney Shows pool.', 'underrated', NULL),
  ('disney-shows', 'My Babysitter''s a Vampire', 1, 'My Babysitter''s a Vampire — a draft-board staple from the Disney Shows pool.', 'thief', NULL),
  ('disney-shows', 'Zeke and Luther', 3, 'Zeke and Luther — a draft-board staple from the Disney Shows pool.', 'chaotic', NULL),
  ('disney-shows', 'Jonas L.A.', 3, 'Jonas L.A. — a draft-board staple from the Disney Shows pool.', 'chaotic', NULL),
  ('disney-shows', 'PrankStars', 9, 'PrankStars — a draft-board staple from the Disney Shows pool.', 'certified', NULL),
  ('disney-shows', 'So Random!', 3, 'So Random! — a draft-board staple from the Disney Shows pool.', 'chaotic', NULL),
  ('disney-shows', 'Mighty Med', 8, 'Mighty Med — a draft-board staple from the Disney Shows pool.', 'fan-favourite', NULL),
  ('disney-shows', 'I''m in the Band', 8, 'I''m in the Band — a draft-board staple from the Disney Shows pool.', 'fan-favourite', NULL),
  ('disney-shows', 'Cory in the House', 2, 'Cory in the House — a draft-board staple from the Disney Shows pool.', 'snipe', NULL),
  ('disney-shows', 'The Buzz on Maggie', 2, 'The Buzz on Maggie — a draft-board staple from the Disney Shows pool.', 'snipe', NULL),
  ('disney-shows', 'Dave the Barbarian', 2, 'Dave the Barbarian — a draft-board staple from the Disney Shows pool.', 'snipe', NULL),
  ('disney-shows', 'Fillmore!', 9, 'Fillmore! — a draft-board staple from the Disney Shows pool.', 'certified', NULL),
  ('disney-shows', 'Pepper Ann', 7, 'Pepper Ann — a draft-board staple from the Disney Shows pool.', 'sleeper', NULL),
  ('disney-shows', 'Teacher''s Pet', 4, 'Teacher''s Pet — a draft-board staple from the Disney Shows pool.', 'solid-value', NULL)
) AS v(slug, name, price, description, meme_tag, family)
JOIN categories c ON c.slug = v.slug
ON CONFLICT (category_id, name) DO UPDATE SET
  price = EXCLUDED.price,
  description = EXCLUDED.description,
  meme_tag = EXCLUDED.meme_tag,
  family = EXCLUDED.family;
