/*
# Seed category items (video-game-characters)

Idempotent continuation: upserts category_items rows.
Matches on (category_id, name).
*/

INSERT INTO category_items (category_id, name, price, description, meme_tag, family)
SELECT c.id, v.name, v.price, v.description, v.meme_tag, v.family
FROM (VALUES
  ('video-game-characters', 'Kratos', 9, 'Kratos — a draft-board staple from the Video Game Characters pool.', 'certified', NULL),
  ('video-game-characters', 'Master Chief', 8, 'Master Chief — a draft-board staple from the Video Game Characters pool.', 'fan-favourite', NULL),
  ('video-game-characters', 'Lara Croft', 3, 'Lara Croft — a draft-board staple from the Video Game Characters pool.', 'chaotic', NULL),
  ('video-game-characters', 'Mario', 8, 'Mario — a draft-board staple from the Video Game Characters pool.', 'fan-favourite', NULL),
  ('video-game-characters', 'Link', 3, 'Link — a draft-board staple from the Video Game Characters pool.', 'chaotic', NULL),
  ('video-game-characters', 'Samus Aran', 1, 'Samus Aran — a draft-board staple from the Video Game Characters pool.', 'thief', NULL),
  ('video-game-characters', 'Solid Snake', 1, 'Solid Snake — a draft-board staple from the Video Game Characters pool.', 'thief', NULL),
  ('video-game-characters', 'Geralt of Rivia', 5, 'Geralt of Rivia — a draft-board staple from the Video Game Characters pool.', 'wildcard', NULL),
  ('video-game-characters', 'Arthur Morgan', 8, 'Arthur Morgan — a draft-board staple from the Video Game Characters pool.', 'fan-favourite', NULL),
  ('video-game-characters', 'Ezio Auditore', 1, 'Ezio Auditore — a draft-board staple from the Video Game Characters pool.', 'thief', NULL),
  ('video-game-characters', 'Cloud Strife', 8, 'Cloud Strife — a draft-board staple from the Video Game Characters pool.', 'fan-favourite', NULL),
  ('video-game-characters', 'Sephiroth', 1, 'Sephiroth — a draft-board staple from the Video Game Characters pool.', 'thief', NULL),
  ('video-game-characters', 'Doomguy', 6, 'Doomguy — a draft-board staple from the Video Game Characters pool.', 'underrated', NULL),
  ('video-game-characters', 'Gordon Freeman', 7, 'Gordon Freeman — a draft-board staple from the Video Game Characters pool.', 'sleeper', NULL),
  ('video-game-characters', 'Sonic the Hedgehog', 1, 'Sonic the Hedgehog — a draft-board staple from the Video Game Characters pool.', 'thief', NULL),
  ('video-game-characters', 'Pikachu', 4, 'Pikachu — a draft-board staple from the Video Game Characters pool.', 'solid-value', NULL),
  ('video-game-characters', 'Kirby', 1, 'Kirby — a draft-board staple from the Video Game Characters pool.', 'thief', NULL),
  ('video-game-characters', 'Bowser', 3, 'Bowser — a draft-board staple from the Video Game Characters pool.', 'chaotic', NULL),
  ('video-game-characters', 'Donkey Kong', 2, 'Donkey Kong — a draft-board staple from the Video Game Characters pool.', 'snipe', NULL),
  ('video-game-characters', 'Luigi', 3, 'Luigi — a draft-board staple from the Video Game Characters pool.', 'chaotic', NULL),
  ('video-game-characters', 'Wario', 10, 'Wario — a draft-board staple from the Video Game Characters pool.', 'main-character', NULL),
  ('video-game-characters', 'Ellie Williams', 5, 'Ellie Williams — a draft-board staple from the Video Game Characters pool.', 'wildcard', NULL),
  ('video-game-characters', 'Joel Miller', 1, 'Joel Miller — a draft-board staple from the Video Game Characters pool.', 'thief', NULL),
  ('video-game-characters', 'Aloy', 4, 'Aloy — a draft-board staple from the Video Game Characters pool.', 'solid-value', NULL),
  ('video-game-characters', 'Eivor', 7, 'Eivor — a draft-board staple from the Video Game Characters pool.', 'sleeper', NULL),
  ('video-game-characters', 'Scorpion', 6, 'Scorpion — a draft-board staple from the Video Game Characters pool.', 'underrated', NULL),
  ('video-game-characters', 'Sub-Zero', 6, 'Sub-Zero — a draft-board staple from the Video Game Characters pool.', 'underrated', NULL),
  ('video-game-characters', 'Raiden', 4, 'Raiden — a draft-board staple from the Video Game Characters pool.', 'solid-value', NULL),
  ('video-game-characters', 'Jin Kazama', 9, 'Jin Kazama — a draft-board staple from the Video Game Characters pool.', 'certified', 'Jin Kazama'),
  ('video-game-characters', 'Kazuya Mishima', 9, 'Kazuya Mishima — a draft-board staple from the Video Game Characters pool.', 'certified', 'Kazuya Mishima'),
  ('video-game-characters', 'Chun-Li', 3, 'Chun-Li — a draft-board staple from the Video Game Characters pool.', 'chaotic', NULL),
  ('video-game-characters', 'Ryu', 5, 'Ryu — a draft-board staple from the Video Game Characters pool.', 'wildcard', NULL),
  ('video-game-characters', 'Ken Masters', 1, 'Ken Masters — a draft-board staple from the Video Game Characters pool.', 'thief', NULL),
  ('video-game-characters', 'Akuma', 6, 'Akuma — a draft-board staple from the Video Game Characters pool.', 'underrated', NULL),
  ('video-game-characters', 'Bayonetta', 2, 'Bayonetta — a draft-board staple from the Video Game Characters pool.', 'snipe', NULL)
) AS v(slug, name, price, description, meme_tag, family)
JOIN categories c ON c.slug = v.slug
ON CONFLICT (category_id, name) DO UPDATE SET
  price = EXCLUDED.price,
  description = EXCLUDED.description,
  meme_tag = EXCLUDED.meme_tag,
  family = EXCLUDED.family;
