/*
# Seed category items (italian-brainrot)

Idempotent continuation: upserts category_items rows.
Matches on (category_id, name).
*/

INSERT INTO category_items (category_id, name, price, description, meme_tag, family)
SELECT c.id, v.name, v.price, v.description, v.meme_tag, v.family
FROM (VALUES
  ('italian-brainrot', 'Tralalero Tralala', 9, 'Tralalero Tralala — a draft-board staple from the Italian Brainrot pool.', 'certified', NULL),
  ('italian-brainrot', 'Bombardiro Crocodilo', 8, 'Bombardiro Crocodilo — a draft-board staple from the Italian Brainrot pool.', 'fan-favourite', NULL),
  ('italian-brainrot', 'Tung Tung Tung Sahur', 6, 'Tung Tung Tung Sahur — a draft-board staple from the Italian Brainrot pool.', 'underrated', NULL),
  ('italian-brainrot', 'Lirili Larila', 5, 'Lirili Larila — a draft-board staple from the Italian Brainrot pool.', 'wildcard', NULL),
  ('italian-brainrot', 'Brr Brr Patapim', 4, 'Brr Brr Patapim — a draft-board staple from the Italian Brainrot pool.', 'solid-value', NULL),
  ('italian-brainrot', 'Chimpanzini Bananini', 1, 'Chimpanzini Bananini — a draft-board staple from the Italian Brainrot pool.', 'thief', NULL),
  ('italian-brainrot', 'Cappuccino Assassino', 2, 'Cappuccino Assassino — a draft-board staple from the Italian Brainrot pool.', 'snipe', NULL),
  ('italian-brainrot', 'Trippi Troppi', 5, 'Trippi Troppi — a draft-board staple from the Italian Brainrot pool.', 'wildcard', NULL),
  ('italian-brainrot', 'Ballerina Cappuccina', 6, 'Ballerina Cappuccina — a draft-board staple from the Italian Brainrot pool.', 'underrated', NULL),
  ('italian-brainrot', 'Bobrito Bandito', 5, 'Bobrito Bandito — a draft-board staple from the Italian Brainrot pool.', 'wildcard', NULL),
  ('italian-brainrot', 'Frigo Camelo', 3, 'Frigo Camelo — a draft-board staple from the Italian Brainrot pool.', 'chaotic', NULL),
  ('italian-brainrot', 'Il Cacto Hipopotamo', 2, 'Il Cacto Hipopotamo — a draft-board staple from the Italian Brainrot pool.', 'snipe', NULL),
  ('italian-brainrot', 'La Vacca Saturno Saturnita', 1, 'La Vacca Saturno Saturnita — a draft-board staple from the Italian Brainrot pool.', 'thief', NULL),
  ('italian-brainrot', 'Gorillo Watermellondrillo', 1, 'Gorillo Watermellondrillo — a draft-board staple from the Italian Brainrot pool.', 'thief', NULL),
  ('italian-brainrot', 'Trulimero Trulicina', 1, 'Trulimero Trulicina — a draft-board staple from the Italian Brainrot pool.', 'thief', NULL),
  ('italian-brainrot', 'Boneca Ambalabu', 9, 'Boneca Ambalabu — a draft-board staple from the Italian Brainrot pool.', 'certified', NULL),
  ('italian-brainrot', 'Ta Ta Ta Sahur', 1, 'Ta Ta Ta Sahur — a draft-board staple from the Italian Brainrot pool.', 'thief', NULL),
  ('italian-brainrot', 'Espresso Signora', 7, 'Espresso Signora — a draft-board staple from the Italian Brainrot pool.', 'sleeper', NULL),
  ('italian-brainrot', 'Cannelloni Dinosaurini', 10, 'Cannelloni Dinosaurini — a draft-board staple from the Italian Brainrot pool.', 'main-character', NULL),
  ('italian-brainrot', 'Spaghetti Monsteroni', 6, 'Spaghetti Monsteroni — a draft-board staple from the Italian Brainrot pool.', 'underrated', NULL),
  ('italian-brainrot', 'Gelato Gambino', 7, 'Gelato Gambino — a draft-board staple from the Italian Brainrot pool.', 'sleeper', NULL),
  ('italian-brainrot', 'Mozzarella Mafia', 7, 'Mozzarella Mafia — a draft-board staple from the Italian Brainrot pool.', 'sleeper', NULL),
  ('italian-brainrot', 'Pizza Piranha', 2, 'Pizza Piranha — a draft-board staple from the Italian Brainrot pool.', 'snipe', NULL),
  ('italian-brainrot', 'Lasagna Luchador', 2, 'Lasagna Luchador — a draft-board staple from the Italian Brainrot pool.', 'snipe', NULL),
  ('italian-brainrot', 'Ravioli Rizzler', 4, 'Ravioli Rizzler — a draft-board staple from the Italian Brainrot pool.', 'solid-value', NULL),
  ('italian-brainrot', 'Tiramisù Titan', 1, 'Tiramisù Titan — a draft-board staple from the Italian Brainrot pool.', 'thief', NULL),
  ('italian-brainrot', 'Pesto Pestilence', 1, 'Pesto Pestilence — a draft-board staple from the Italian Brainrot pool.', 'thief', NULL),
  ('italian-brainrot', 'Focaccia Phantom', 8, 'Focaccia Phantom — a draft-board staple from the Italian Brainrot pool.', 'fan-favourite', NULL),
  ('italian-brainrot', 'Carbonara Capo', 3, 'Carbonara Capo — a draft-board staple from the Italian Brainrot pool.', 'chaotic', NULL),
  ('italian-brainrot', 'Bruschetta Bandit', 4, 'Bruschetta Bandit — a draft-board staple from the Italian Brainrot pool.', 'solid-value', NULL),
  ('italian-brainrot', 'Parmigiano Phantom', 8, 'Parmigiano Phantom — a draft-board staple from the Italian Brainrot pool.', 'fan-favourite', NULL),
  ('italian-brainrot', 'Risotto Rizz', 1, 'Risotto Rizz — a draft-board staple from the Italian Brainrot pool.', 'thief', NULL),
  ('italian-brainrot', 'Gnocchi Gladiator', 6, 'Gnocchi Gladiator — a draft-board staple from the Italian Brainrot pool.', 'underrated', NULL),
  ('italian-brainrot', 'Mortadella Menace', 8, 'Mortadella Menace — a draft-board staple from the Italian Brainrot pool.', 'fan-favourite', NULL),
  ('italian-brainrot', 'Prosciutto Prince', 2, 'Prosciutto Prince — a draft-board staple from the Italian Brainrot pool.', 'snipe', NULL)
) AS v(slug, name, price, description, meme_tag, family)
JOIN categories c ON c.slug = v.slug
ON CONFLICT (category_id, name) DO UPDATE SET
  price = EXCLUDED.price,
  description = EXCLUDED.description,
  meme_tag = EXCLUDED.meme_tag,
  family = EXCLUDED.family;
