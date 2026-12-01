/*
# Seed category items (disney-characters)

Idempotent continuation: upserts category_items rows.
Matches on (category_id, name).
*/

INSERT INTO category_items (category_id, name, price, description, meme_tag, family)
SELECT c.id, v.name, v.price, v.description, v.meme_tag, v.family
FROM (VALUES
  ('disney-characters', 'Mickey Mouse', 8, 'Mickey Mouse — a draft-board staple from the Disney Characters pool.', 'fan-favourite', NULL),
  ('disney-characters', 'Donald Duck', 7, 'Donald Duck — a draft-board staple from the Disney Characters pool.', 'sleeper', NULL),
  ('disney-characters', 'Goofy', 3, 'Goofy — a draft-board staple from the Disney Characters pool.', 'chaotic', NULL),
  ('disney-characters', 'Stitch', 7, 'Stitch — a draft-board staple from the Disney Characters pool.', 'sleeper', NULL),
  ('disney-characters', 'Simba', 1, 'Simba — a draft-board staple from the Disney Characters pool.', 'thief', NULL),
  ('disney-characters', 'Mufasa', 1, 'Mufasa — a draft-board staple from the Disney Characters pool.', 'thief', NULL),
  ('disney-characters', 'Genie', 3, 'Genie — a draft-board staple from the Disney Characters pool.', 'chaotic', NULL),
  ('disney-characters', 'Aladdin', 2, 'Aladdin — a draft-board staple from the Disney Characters pool.', 'snipe', NULL),
  ('disney-characters', 'Elsa', 8, 'Elsa — a draft-board staple from the Disney Characters pool.', 'fan-favourite', NULL),
  ('disney-characters', 'Anna', 6, 'Anna — a draft-board staple from the Disney Characters pool.', 'underrated', NULL),
  ('disney-characters', 'Olaf', 3, 'Olaf — a draft-board staple from the Disney Characters pool.', 'chaotic', NULL),
  ('disney-characters', 'Mushu', 10, 'Mushu — a draft-board staple from the Disney Characters pool.', 'main-character', NULL),
  ('disney-characters', 'Woody', 4, 'Woody — a draft-board staple from the Disney Characters pool.', 'solid-value', NULL),
  ('disney-characters', 'Buzz Lightyear', 3, 'Buzz Lightyear — a draft-board staple from the Disney Characters pool.', 'chaotic', NULL),
  ('disney-characters', 'Lightning McQueen', 3, 'Lightning McQueen — a draft-board staple from the Disney Characters pool.', 'chaotic', NULL),
  ('disney-characters', 'WALL-E', 8, 'WALL-E — a draft-board staple from the Disney Characters pool.', 'fan-favourite', NULL),
  ('disney-characters', 'Sulley', 8, 'Sulley — a draft-board staple from the Disney Characters pool.', 'fan-favourite', NULL),
  ('disney-characters', 'Mike Wazowski', 5, 'Mike Wazowski — a draft-board staple from the Disney Characters pool.', 'wildcard', NULL),
  ('disney-characters', 'Baymax', 10, 'Baymax — a draft-board staple from the Disney Characters pool.', 'main-character', NULL),
  ('disney-characters', 'Rapunzel', 4, 'Rapunzel — a draft-board staple from the Disney Characters pool.', 'solid-value', NULL),
  ('disney-characters', 'Cinderella', 4, 'Cinderella — a draft-board staple from the Disney Characters pool.', 'solid-value', NULL),
  ('disney-characters', 'Ariel', 9, 'Ariel — a draft-board staple from the Disney Characters pool.', 'certified', NULL),
  ('disney-characters', 'Belle', 5, 'Belle — a draft-board staple from the Disney Characters pool.', 'wildcard', NULL),
  ('disney-characters', 'Moana', 3, 'Moana — a draft-board staple from the Disney Characters pool.', 'chaotic', NULL),
  ('disney-characters', 'Maui', 5, 'Maui — a draft-board staple from the Disney Characters pool.', 'wildcard', NULL),
  ('disney-characters', 'Hercules', 9, 'Hercules — a draft-board staple from the Disney Characters pool.', 'certified', NULL),
  ('disney-characters', 'Mulan', 2, 'Mulan — a draft-board staple from the Disney Characters pool.', 'snipe', NULL),
  ('disney-characters', 'Tarzan', 1, 'Tarzan — a draft-board staple from the Disney Characters pool.', 'thief', NULL),
  ('disney-characters', 'Peter Pan', 1, 'Peter Pan — a draft-board staple from the Disney Characters pool.', 'thief', NULL),
  ('disney-characters', 'Tinker Bell', 1, 'Tinker Bell — a draft-board staple from the Disney Characters pool.', 'thief', NULL),
  ('disney-characters', 'Maleficent', 3, 'Maleficent — a draft-board staple from the Disney Characters pool.', 'chaotic', NULL),
  ('disney-characters', 'Scar', 1, 'Scar — a draft-board staple from the Disney Characters pool.', 'thief', NULL),
  ('disney-characters', 'Ursula', 8, 'Ursula — a draft-board staple from the Disney Characters pool.', 'fan-favourite', NULL),
  ('disney-characters', 'Jafar', 10, 'Jafar — a draft-board staple from the Disney Characters pool.', 'main-character', NULL),
  ('disney-characters', 'Hades', 9, 'Hades — a draft-board staple from the Disney Characters pool.', 'certified', NULL),
  ('disney-characters', 'Pinocchio', 1, 'Pinocchio — a draft-board staple from the Disney Characters pool.', 'thief', NULL),
  ('disney-characters', 'Dumbo', 5, 'Dumbo — a draft-board staple from the Disney Characters pool.', 'wildcard', NULL),
  ('disney-characters', 'Bambi', 4, 'Bambi — a draft-board staple from the Disney Characters pool.', 'solid-value', NULL),
  ('disney-characters', 'Baloo', 6, 'Baloo — a draft-board staple from the Disney Characters pool.', 'underrated', NULL),
  ('disney-characters', 'Timon', 7, 'Timon — a draft-board staple from the Disney Characters pool.', 'sleeper', NULL),
  ('disney-characters', 'Pumbaa', 6, 'Pumbaa — a draft-board staple from the Disney Characters pool.', 'underrated', NULL),
  ('disney-characters', 'Remy (Ratatouille)', 1, 'Remy (Ratatouille) — a draft-board staple from the Disney Characters pool.', 'thief', NULL),
  ('disney-characters', 'Joy', 3, 'Joy — a draft-board staple from the Disney Characters pool.', 'chaotic', NULL),
  ('disney-characters', 'Sadness', 5, 'Sadness — a draft-board staple from the Disney Characters pool.', 'wildcard', NULL),
  ('disney-characters', 'Anger', 4, 'Anger — a draft-board staple from the Disney Characters pool.', 'solid-value', NULL),
  ('disney-characters', 'Dory', 6, 'Dory — a draft-board staple from the Disney Characters pool.', 'underrated', NULL),
  ('disney-characters', 'Marlin', 2, 'Marlin — a draft-board staple from the Disney Characters pool.', 'snipe', NULL),
  ('disney-characters', 'Nemo', 7, 'Nemo — a draft-board staple from the Disney Characters pool.', 'sleeper', NULL),
  ('disney-characters', 'Mr. Incredible', 4, 'Mr. Incredible — a draft-board staple from the Disney Characters pool.', 'solid-value', NULL),
  ('disney-characters', 'Elastigirl', 5, 'Elastigirl — a draft-board staple from the Disney Characters pool.', 'wildcard', NULL),
  ('disney-characters', 'Robin Hood (Disney)', 2, 'Robin Hood (Disney) — a draft-board staple from the Disney Characters pool.', 'snipe', NULL),
  ('disney-characters', 'Rafiki', 1, 'Rafiki — a draft-board staple from the Disney Characters pool.', 'thief', NULL),
  ('disney-characters', 'Bruno Madrigal', 4, 'Bruno Madrigal — a draft-board staple from the Disney Characters pool.', 'solid-value', NULL),
  ('disney-characters', 'Mirabel Madrigal', 1, 'Mirabel Madrigal — a draft-board staple from the Disney Characters pool.', 'thief', NULL),
  ('disney-characters', 'Pascal', 1, 'Pascal — a draft-board staple from the Disney Characters pool.', 'thief', NULL)
) AS v(slug, name, price, description, meme_tag, family)
JOIN categories c ON c.slug = v.slug
ON CONFLICT (category_id, name) DO UPDATE SET
  price = EXCLUDED.price,
  description = EXCLUDED.description,
  meme_tag = EXCLUDED.meme_tag,
  family = EXCLUDED.family;
