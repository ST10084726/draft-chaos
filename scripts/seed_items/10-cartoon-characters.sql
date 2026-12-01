/*
# Seed category items (cartoon-characters)

Idempotent continuation: upserts category_items rows.
Matches on (category_id, name).
*/

INSERT INTO category_items (category_id, name, price, description, meme_tag, family)
SELECT c.id, v.name, v.price, v.description, v.meme_tag, v.family
FROM (VALUES
  ('cartoon-characters', 'SpongeBob SquarePants', 8, 'SpongeBob SquarePants — a draft-board staple from the Cartoon Characters pool.', 'fan-favourite', NULL),
  ('cartoon-characters', 'Patrick Star', 5, 'Patrick Star — a draft-board staple from the Cartoon Characters pool.', 'wildcard', NULL),
  ('cartoon-characters', 'Squidward Tentacles', 7, 'Squidward Tentacles — a draft-board staple from the Cartoon Characters pool.', 'sleeper', NULL),
  ('cartoon-characters', 'Ben Tennyson', 2, 'Ben Tennyson — a draft-board staple from the Cartoon Characters pool.', 'snipe', NULL),
  ('cartoon-characters', 'Johnny Bravo', 6, 'Johnny Bravo — a draft-board staple from the Cartoon Characters pool.', 'underrated', NULL),
  ('cartoon-characters', 'Courage the Cowardly Dog', 3, 'Courage the Cowardly Dog — a draft-board staple from the Cartoon Characters pool.', 'chaotic', NULL),
  ('cartoon-characters', 'Dexter', 10, 'Dexter — a draft-board staple from the Cartoon Characters pool.', 'main-character', NULL),
  ('cartoon-characters', 'Gumball Watterson', 2, 'Gumball Watterson — a draft-board staple from the Cartoon Characters pool.', 'snipe', NULL),
  ('cartoon-characters', 'Darwin Watterson', 5, 'Darwin Watterson — a draft-board staple from the Cartoon Characters pool.', 'wildcard', NULL),
  ('cartoon-characters', 'Finn the Human', 1, 'Finn the Human — a draft-board staple from the Cartoon Characters pool.', 'thief', NULL),
  ('cartoon-characters', 'Jake the Dog', 1, 'Jake the Dog — a draft-board staple from the Cartoon Characters pool.', 'thief', NULL),
  ('cartoon-characters', 'Mordecai', 8, 'Mordecai — a draft-board staple from the Cartoon Characters pool.', 'fan-favourite', NULL),
  ('cartoon-characters', 'Rigby', 6, 'Rigby — a draft-board staple from the Cartoon Characters pool.', 'underrated', NULL),
  ('cartoon-characters', 'Scooby-Doo', 10, 'Scooby-Doo — a draft-board staple from the Cartoon Characters pool.', 'main-character', NULL),
  ('cartoon-characters', 'Shaggy Rogers', 6, 'Shaggy Rogers — a draft-board staple from the Cartoon Characters pool.', 'underrated', NULL),
  ('cartoon-characters', 'Bugs Bunny', 1, 'Bugs Bunny — a draft-board staple from the Cartoon Characters pool.', 'thief', NULL),
  ('cartoon-characters', 'Daffy Duck', 1, 'Daffy Duck — a draft-board staple from the Cartoon Characters pool.', 'thief', NULL),
  ('cartoon-characters', 'Tom Cat', 1, 'Tom Cat — a draft-board staple from the Cartoon Characters pool.', 'thief', NULL),
  ('cartoon-characters', 'Jerry Mouse', 7, 'Jerry Mouse — a draft-board staple from the Cartoon Characters pool.', 'sleeper', NULL),
  ('cartoon-characters', 'Samurai Jack', 1, 'Samurai Jack — a draft-board staple from the Cartoon Characters pool.', 'thief', NULL),
  ('cartoon-characters', 'Ed (Ed, Edd n Eddy)', 1, 'Ed (Ed, Edd n Eddy) — a draft-board staple from the Cartoon Characters pool.', 'thief', NULL),
  ('cartoon-characters', 'Edd (Double D)', 2, 'Edd (Double D) — a draft-board staple from the Cartoon Characters pool.', 'snipe', NULL),
  ('cartoon-characters', 'Eddy', 10, 'Eddy — a draft-board staple from the Cartoon Characters pool.', 'main-character', NULL),
  ('cartoon-characters', 'Blossom (PPG)', 6, 'Blossom (PPG) — a draft-board staple from the Cartoon Characters pool.', 'underrated', 'Blossom'),
  ('cartoon-characters', 'Bubbles (PPG)', 5, 'Bubbles (PPG) — a draft-board staple from the Cartoon Characters pool.', 'wildcard', 'Bubbles'),
  ('cartoon-characters', 'Buttercup (PPG)', 4, 'Buttercup (PPG) — a draft-board staple from the Cartoon Characters pool.', 'solid-value', 'Buttercup'),
  ('cartoon-characters', 'Professor Utonium', 5, 'Professor Utonium — a draft-board staple from the Cartoon Characters pool.', 'wildcard', NULL),
  ('cartoon-characters', 'Mojo Jojo', 2, 'Mojo Jojo — a draft-board staple from the Cartoon Characters pool.', 'snipe', NULL),
  ('cartoon-characters', 'Him', 10, 'Him — a draft-board staple from the Cartoon Characters pool.', 'main-character', NULL),
  ('cartoon-characters', 'The Rowdyruff Boys', 6, 'The Rowdyruff Boys — a draft-board staple from the Cartoon Characters pool.', 'underrated', NULL),
  ('cartoon-characters', 'Numbuh 1', 1, 'Numbuh 1 — a draft-board staple from the Cartoon Characters pool.', 'thief', NULL),
  ('cartoon-characters', 'Numbuh 2', 7, 'Numbuh 2 — a draft-board staple from the Cartoon Characters pool.', 'sleeper', NULL),
  ('cartoon-characters', 'Numbuh 3', 6, 'Numbuh 3 — a draft-board staple from the Cartoon Characters pool.', 'underrated', NULL),
  ('cartoon-characters', 'Numbuh 4', 4, 'Numbuh 4 — a draft-board staple from the Cartoon Characters pool.', 'solid-value', NULL),
  ('cartoon-characters', 'Numbuh 5', 3, 'Numbuh 5 — a draft-board staple from the Cartoon Characters pool.', 'chaotic', NULL),
  ('cartoon-characters', 'Father (KND)', 8, 'Father (KND) — a draft-board staple from the Cartoon Characters pool.', 'fan-favourite', NULL),
  ('cartoon-characters', 'Jimmy Neutron', 1, 'Jimmy Neutron — a draft-board staple from the Cartoon Characters pool.', 'thief', NULL),
  ('cartoon-characters', 'Timmy Turner', 3, 'Timmy Turner — a draft-board staple from the Cartoon Characters pool.', 'chaotic', NULL),
  ('cartoon-characters', 'Cosmo', 2, 'Cosmo — a draft-board staple from the Cartoon Characters pool.', 'snipe', NULL),
  ('cartoon-characters', 'Wanda', 6, 'Wanda — a draft-board staple from the Cartoon Characters pool.', 'underrated', NULL),
  ('cartoon-characters', 'Danny Phantom', 2, 'Danny Phantom — a draft-board staple from the Cartoon Characters pool.', 'snipe', NULL),
  ('cartoon-characters', 'Jimmy Two-Shoes', 7, 'Jimmy Two-Shoes — a draft-board staple from the Cartoon Characters pool.', 'sleeper', NULL),
  ('cartoon-characters', 'Harvey Beaks', 7, 'Harvey Beaks — a draft-board staple from the Cartoon Characters pool.', 'sleeper', NULL),
  ('cartoon-characters', 'Star Butterfly', 1, 'Star Butterfly — a draft-board staple from the Cartoon Characters pool.', 'thief', NULL),
  ('cartoon-characters', 'Marco Diaz', 10, 'Marco Diaz — a draft-board staple from the Cartoon Characters pool.', 'main-character', NULL),
  ('cartoon-characters', 'Arnold Shortman', 6, 'Arnold Shortman — a draft-board staple from the Cartoon Characters pool.', 'underrated', NULL),
  ('cartoon-characters', 'Helga Pataki', 2, 'Helga Pataki — a draft-board staple from the Cartoon Characters pool.', 'snipe', NULL),
  ('cartoon-characters', 'Rocko', 6, 'Rocko — a draft-board staple from the Cartoon Characters pool.', 'underrated', NULL),
  ('cartoon-characters', 'Heffer Wolfe', 2, 'Heffer Wolfe — a draft-board staple from the Cartoon Characters pool.', 'snipe', NULL),
  ('cartoon-characters', 'Ickis', 4, 'Ickis — a draft-board staple from the Cartoon Characters pool.', 'solid-value', NULL),
  ('cartoon-characters', 'Zim', 1, 'Zim — a draft-board staple from the Cartoon Characters pool.', 'thief', NULL),
  ('cartoon-characters', 'GIR', 3, 'GIR — a draft-board staple from the Cartoon Characters pool.', 'chaotic', NULL),
  ('cartoon-characters', 'Johnny Test', 10, 'Johnny Test — a draft-board staple from the Cartoon Characters pool.', 'main-character', NULL),
  ('cartoon-characters', 'Lazlo', 5, 'Lazlo — a draft-board staple from the Cartoon Characters pool.', 'wildcard', NULL),
  ('cartoon-characters', 'Chowder', 8, 'Chowder — a draft-board staple from the Cartoon Characters pool.', 'fan-favourite', NULL)
) AS v(slug, name, price, description, meme_tag, family)
JOIN categories c ON c.slug = v.slug
ON CONFLICT (category_id, name) DO UPDATE SET
  price = EXCLUDED.price,
  description = EXCLUDED.description,
  meme_tag = EXCLUDED.meme_tag,
  family = EXCLUDED.family;
