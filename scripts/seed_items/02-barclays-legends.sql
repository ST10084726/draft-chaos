/*
# Seed category items (barclays-legends)

Idempotent continuation: upserts category_items rows.
Matches on (category_id, name).
*/

INSERT INTO category_items (category_id, name, price, description, meme_tag, family)
SELECT c.id, v.name, v.price, v.description, v.meme_tag, v.family
FROM (VALUES
  ('barclays-legends', 'Didier Drogba', 5, 'Didier Drogba — a draft-board staple from the Barclays Legends pool.', 'wildcard', NULL),
  ('barclays-legends', 'Frank Lampard', 4, 'Frank Lampard — a draft-board staple from the Barclays Legends pool.', 'solid-value', NULL),
  ('barclays-legends', 'Steven Gerrard', 1, 'Steven Gerrard — a draft-board staple from the Barclays Legends pool.', 'thief', NULL),
  ('barclays-legends', 'Thierry Henry', 7, 'Thierry Henry — a draft-board staple from the Barclays Legends pool.', 'sleeper', NULL),
  ('barclays-legends', 'Wayne Rooney', 6, 'Wayne Rooney — a draft-board staple from the Barclays Legends pool.', 'underrated', NULL),
  ('barclays-legends', 'Cristiano Ronaldo (Man United)', 1, 'Cristiano Ronaldo (Man United) — a draft-board staple from the Barclays Legends pool.', 'thief', NULL),
  ('barclays-legends', 'Carlos Tevez', 3, 'Carlos Tevez — a draft-board staple from the Barclays Legends pool.', 'chaotic', NULL),
  ('barclays-legends', 'Emmanuel Adebayor', 1, 'Emmanuel Adebayor — a draft-board staple from the Barclays Legends pool.', 'thief', NULL),
  ('barclays-legends', 'Sergio Agüero', 4, 'Sergio Agüero — a draft-board staple from the Barclays Legends pool.', 'solid-value', NULL),
  ('barclays-legends', 'Yaya Touré', 4, 'Yaya Touré — a draft-board staple from the Barclays Legends pool.', 'solid-value', NULL),
  ('barclays-legends', 'David Silva', 6, 'David Silva — a draft-board staple from the Barclays Legends pool.', 'underrated', NULL),
  ('barclays-legends', 'Eden Hazard', 1, 'Eden Hazard — a draft-board staple from the Barclays Legends pool.', 'thief', NULL),
  ('barclays-legends', 'Luis Suárez', 2, 'Luis Suárez — a draft-board staple from the Barclays Legends pool.', 'snipe', NULL),
  ('barclays-legends', 'Robin van Persie', 1, 'Robin van Persie — a draft-board staple from the Barclays Legends pool.', 'thief', NULL),
  ('barclays-legends', 'Juan Mata', 7, 'Juan Mata — a draft-board staple from the Barclays Legends pool.', 'sleeper', NULL),
  ('barclays-legends', 'David Beckham', 5, 'David Beckham — a draft-board staple from the Barclays Legends pool.', 'wildcard', NULL),
  ('barclays-legends', 'Dennis Bergkamp', 10, 'Dennis Bergkamp — a draft-board staple from the Barclays Legends pool.', 'main-character', NULL),
  ('barclays-legends', 'Patrick Vieira', 1, 'Patrick Vieira — a draft-board staple from the Barclays Legends pool.', 'thief', NULL),
  ('barclays-legends', 'Ruud van Nistelrooy', 5, 'Ruud van Nistelrooy — a draft-board staple from the Barclays Legends pool.', 'wildcard', NULL),
  ('barclays-legends', 'Michael Essien', 3, 'Michael Essien — a draft-board staple from the Barclays Legends pool.', 'chaotic', NULL),
  ('barclays-legends', 'Claude Makélélé', 8, 'Claude Makélélé — a draft-board staple from the Barclays Legends pool.', 'fan-favourite', NULL),
  ('barclays-legends', 'Petr Čech', 2, 'Petr Čech — a draft-board staple from the Barclays Legends pool.', 'snipe', NULL),
  ('barclays-legends', 'Edwin van der Sar', 1, 'Edwin van der Sar — a draft-board staple from the Barclays Legends pool.', 'thief', NULL),
  ('barclays-legends', 'Nemanja Vidić', 2, 'Nemanja Vidić — a draft-board staple from the Barclays Legends pool.', 'snipe', NULL),
  ('barclays-legends', 'Rio Ferdinand', 7, 'Rio Ferdinand — a draft-board staple from the Barclays Legends pool.', 'sleeper', NULL),
  ('barclays-legends', 'John Terry', 9, 'John Terry — a draft-board staple from the Barclays Legends pool.', 'certified', NULL),
  ('barclays-legends', 'Ashley Cole', 9, 'Ashley Cole — a draft-board staple from the Barclays Legends pool.', 'certified', NULL),
  ('barclays-legends', 'Gary Neville', 5, 'Gary Neville — a draft-board staple from the Barclays Legends pool.', 'wildcard', NULL),
  ('barclays-legends', 'Jamie Carragher', 2, 'Jamie Carragher — a draft-board staple from the Barclays Legends pool.', 'snipe', NULL),
  ('barclays-legends', 'Sol Campbell', 1, 'Sol Campbell — a draft-board staple from the Barclays Legends pool.', 'thief', NULL),
  ('barclays-legends', 'Peter Crouch', 8, 'Peter Crouch — a draft-board staple from the Barclays Legends pool.', 'fan-favourite', NULL),
  ('barclays-legends', 'Emile Heskey', 7, 'Emile Heskey — a draft-board staple from the Barclays Legends pool.', 'sleeper', NULL),
  ('barclays-legends', 'Djibril Cissé', 5, 'Djibril Cissé — a draft-board staple from the Barclays Legends pool.', 'wildcard', NULL),
  ('barclays-legends', 'Benni McCarthy', 8, 'Benni McCarthy — a draft-board staple from the Barclays Legends pool.', 'fan-favourite', NULL),
  ('barclays-legends', 'Andy Carroll', 2, 'Andy Carroll — a draft-board staple from the Barclays Legends pool.', 'snipe', NULL)
) AS v(slug, name, price, description, meme_tag, family)
JOIN categories c ON c.slug = v.slug
ON CONFLICT (category_id, name) DO UPDATE SET
  price = EXCLUDED.price,
  description = EXCLUDED.description,
  meme_tag = EXCLUDED.meme_tag,
  family = EXCLUDED.family;
