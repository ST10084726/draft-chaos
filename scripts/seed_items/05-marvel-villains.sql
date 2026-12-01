/*
# Seed category items (marvel-villains)

Idempotent continuation: upserts category_items rows.
Matches on (category_id, name).
*/

INSERT INTO category_items (category_id, name, price, description, meme_tag, family)
SELECT c.id, v.name, v.price, v.description, v.meme_tag, v.family
FROM (VALUES
  ('marvel-villains', 'Thanos', 10, 'Thanos — a draft-board staple from the Marvel Villains pool.', 'main-character', NULL),
  ('marvel-villains', 'Doctor Doom', 9, 'Doctor Doom — a draft-board staple from the Marvel Villains pool.', 'certified', NULL),
  ('marvel-villains', 'Loki', 8, 'Loki — a draft-board staple from the Marvel Villains pool.', 'fan-favourite', NULL),
  ('marvel-villains', 'Ultron', 3, 'Ultron — a draft-board staple from the Marvel Villains pool.', 'chaotic', NULL),
  ('marvel-villains', 'Green Goblin', 6, 'Green Goblin — a draft-board staple from the Marvel Villains pool.', 'underrated', NULL),
  ('marvel-villains', 'Magneto', 4, 'Magneto — a draft-board staple from the Marvel Villains pool.', 'solid-value', NULL),
  ('marvel-villains', 'Kingpin', 3, 'Kingpin — a draft-board staple from the Marvel Villains pool.', 'chaotic', NULL),
  ('marvel-villains', 'Red Skull', 3, 'Red Skull — a draft-board staple from the Marvel Villains pool.', 'chaotic', NULL),
  ('marvel-villains', 'Hela', 5, 'Hela — a draft-board staple from the Marvel Villains pool.', 'wildcard', NULL),
  ('marvel-villains', 'Kang the Conqueror', 1, 'Kang the Conqueror — a draft-board staple from the Marvel Villains pool.', 'thief', NULL),
  ('marvel-villains', 'Apocalypse', 2, 'Apocalypse — a draft-board staple from the Marvel Villains pool.', 'snipe', NULL),
  ('marvel-villains', 'Galactus', 6, 'Galactus — a draft-board staple from the Marvel Villains pool.', 'underrated', NULL),
  ('marvel-villains', 'Mysterio', 8, 'Mysterio — a draft-board staple from the Marvel Villains pool.', 'fan-favourite', NULL),
  ('marvel-villains', 'Carnage', 2, 'Carnage — a draft-board staple from the Marvel Villains pool.', 'snipe', NULL),
  ('marvel-villains', 'Killmonger', 5, 'Killmonger — a draft-board staple from the Marvel Villains pool.', 'wildcard', NULL),
  ('marvel-villains', 'Dormammu', 8, 'Dormammu — a draft-board staple from the Marvel Villains pool.', 'fan-favourite', NULL),
  ('marvel-villains', 'Abomination', 2, 'Abomination — a draft-board staple from the Marvel Villains pool.', 'snipe', NULL),
  ('marvel-villains', 'Bullseye', 7, 'Bullseye — a draft-board staple from the Marvel Villains pool.', 'sleeper', NULL),
  ('marvel-villains', 'Taskmaster', 1, 'Taskmaster — a draft-board staple from the Marvel Villains pool.', 'thief', NULL),
  ('marvel-villains', 'Ronan the Accuser', 1, 'Ronan the Accuser — a draft-board staple from the Marvel Villains pool.', 'thief', NULL),
  ('marvel-villains', 'Venom', 5, 'Venom — a draft-board staple from the Marvel Villains pool.', 'wildcard', NULL),
  ('marvel-villains', 'Doctor Octopus', 1, 'Doctor Octopus — a draft-board staple from the Marvel Villains pool.', 'thief', NULL),
  ('marvel-villains', 'Sandman', 8, 'Sandman — a draft-board staple from the Marvel Villains pool.', 'fan-favourite', NULL),
  ('marvel-villains', 'Electro', 5, 'Electro — a draft-board staple from the Marvel Villains pool.', 'wildcard', NULL),
  ('marvel-villains', 'The Vulture', 1, 'The Vulture — a draft-board staple from the Marvel Villains pool.', 'thief', NULL),
  ('marvel-villains', 'Rhino', 1, 'Rhino — a draft-board staple from the Marvel Villains pool.', 'thief', NULL),
  ('marvel-villains', 'Scorpion', 2, 'Scorpion — a draft-board staple from the Marvel Villains pool.', 'snipe', NULL),
  ('marvel-villains', 'Jigsaw', 9, 'Jigsaw — a draft-board staple from the Marvel Villains pool.', 'certified', NULL),
  ('marvel-villains', 'Crossbones', 9, 'Crossbones — a draft-board staple from the Marvel Villains pool.', 'certified', NULL),
  ('marvel-villains', 'Baron Zemo', 7, 'Baron Zemo — a draft-board staple from the Marvel Villains pool.', 'sleeper', NULL),
  ('marvel-villains', 'Ghost (Marvel)', 5, 'Ghost (Marvel) — a draft-board staple from the Marvel Villains pool.', 'wildcard', NULL),
  ('marvel-villains', 'The Mandarin', 1, 'The Mandarin — a draft-board staple from the Marvel Villains pool.', 'thief', NULL),
  ('marvel-villains', 'Leader', 9, 'Leader — a draft-board staple from the Marvel Villains pool.', 'certified', NULL),
  ('marvel-villains', 'Modok', 3, 'Modok — a draft-board staple from the Marvel Villains pool.', 'chaotic', NULL),
  ('marvel-villains', 'Mystique', 4, 'Mystique — a draft-board staple from the Marvel Villains pool.', 'solid-value', NULL),
  ('marvel-villains', 'Juggernaut', 4, 'Juggernaut — a draft-board staple from the Marvel Villains pool.', 'solid-value', NULL),
  ('marvel-villains', 'Sabretooth', 7, 'Sabretooth — a draft-board staple from the Marvel Villains pool.', 'sleeper', NULL),
  ('marvel-villains', 'Lady Deathstrike', 4, 'Lady Deathstrike — a draft-board staple from the Marvel Villains pool.', 'solid-value', NULL),
  ('marvel-villains', 'Mr. Sinister', 1, 'Mr. Sinister — a draft-board staple from the Marvel Villains pool.', 'thief', NULL),
  ('marvel-villains', 'Super-Skrull', 6, 'Super-Skrull — a draft-board staple from the Marvel Villains pool.', 'underrated', NULL),
  ('marvel-villains', 'Gorr the God Butcher', 1, 'Gorr the God Butcher — a draft-board staple from the Marvel Villains pool.', 'thief', NULL),
  ('marvel-villains', 'Arishem', 5, 'Arishem — a draft-board staple from the Marvel Villains pool.', 'wildcard', NULL),
  ('marvel-villains', 'Yellowjacket', 3, 'Yellowjacket — a draft-board staple from the Marvel Villains pool.', 'chaotic', NULL),
  ('marvel-villains', 'Whiplash', 8, 'Whiplash — a draft-board staple from the Marvel Villains pool.', 'fan-favourite', NULL),
  ('marvel-villains', 'Ebony Maw', 8, 'Ebony Maw — a draft-board staple from the Marvel Villains pool.', 'fan-favourite', NULL)
) AS v(slug, name, price, description, meme_tag, family)
JOIN categories c ON c.slug = v.slug
ON CONFLICT (category_id, name) DO UPDATE SET
  price = EXCLUDED.price,
  description = EXCLUDED.description,
  meme_tag = EXCLUDED.meme_tag,
  family = EXCLUDED.family;
