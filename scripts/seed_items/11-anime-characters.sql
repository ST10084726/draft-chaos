/*
# Seed category items (anime-characters)

Idempotent continuation: upserts category_items rows.
Matches on (category_id, name).
*/

INSERT INTO category_items (category_id, name, price, description, meme_tag, family)
SELECT c.id, v.name, v.price, v.description, v.meme_tag, v.family
FROM (VALUES
  ('anime-characters', 'Goku', 10, 'Goku — a draft-board staple from the Anime Characters pool.', 'main-character', 'Goku'),
  ('anime-characters', 'Saitama', 9, 'Saitama — a draft-board staple from the Anime Characters pool.', 'certified', NULL),
  ('anime-characters', 'Naruto Uzumaki', 8, 'Naruto Uzumaki — a draft-board staple from the Anime Characters pool.', 'fan-favourite', NULL),
  ('anime-characters', 'Luffy', 9, 'Luffy — a draft-board staple from the Anime Characters pool.', 'certified', NULL),
  ('anime-characters', 'Levi Ackerman', 8, 'Levi Ackerman — a draft-board staple from the Anime Characters pool.', 'fan-favourite', NULL),
  ('anime-characters', 'Itachi Uchiha', 4, 'Itachi Uchiha — a draft-board staple from the Anime Characters pool.', 'solid-value', NULL),
  ('anime-characters', 'Gojo Satoru', 4, 'Gojo Satoru — a draft-board staple from the Anime Characters pool.', 'solid-value', NULL),
  ('anime-characters', 'Eren Yeager', 5, 'Eren Yeager — a draft-board staple from the Anime Characters pool.', 'wildcard', NULL),
  ('anime-characters', 'Light Yagami', 3, 'Light Yagami — a draft-board staple from the Anime Characters pool.', 'chaotic', NULL),
  ('anime-characters', 'L', 5, 'L — a draft-board staple from the Anime Characters pool.', 'wildcard', NULL),
  ('anime-characters', 'Vegeta', 9, 'Vegeta — a draft-board staple from the Anime Characters pool.', 'certified', 'Vegeta'),
  ('anime-characters', 'Ichigo Kurosaki', 8, 'Ichigo Kurosaki — a draft-board staple from the Anime Characters pool.', 'fan-favourite', NULL),
  ('anime-characters', 'Edward Elric', 3, 'Edward Elric — a draft-board staple from the Anime Characters pool.', 'chaotic', NULL),
  ('anime-characters', 'Zoro', 8, 'Zoro — a draft-board staple from the Anime Characters pool.', 'fan-favourite', NULL),
  ('anime-characters', 'Madara Uchiha', 1, 'Madara Uchiha — a draft-board staple from the Anime Characters pool.', 'thief', NULL),
  ('anime-characters', 'Sasuke Uchiha', 5, 'Sasuke Uchiha — a draft-board staple from the Anime Characters pool.', 'wildcard', NULL),
  ('anime-characters', 'Killua Zoldyck', 3, 'Killua Zoldyck — a draft-board staple from the Anime Characters pool.', 'chaotic', NULL),
  ('anime-characters', 'Gon Freecss', 6, 'Gon Freecss — a draft-board staple from the Anime Characters pool.', 'underrated', NULL),
  ('anime-characters', 'Kaneki', 1, 'Kaneki — a draft-board staple from the Anime Characters pool.', 'thief', NULL),
  ('anime-characters', 'Ryomen Sukuna', 1, 'Ryomen Sukuna — a draft-board staple from the Anime Characters pool.', 'thief', NULL),
  ('anime-characters', 'Anos Voldigoad', 3, 'Anos Voldigoad — a draft-board staple from the Anime Characters pool.', 'chaotic', NULL),
  ('anime-characters', 'Rimuru Tempest', 1, 'Rimuru Tempest — a draft-board staple from the Anime Characters pool.', 'thief', NULL),
  ('anime-characters', 'Ainz Ooal Gown', 1, 'Ainz Ooal Gown — a draft-board staple from the Anime Characters pool.', 'thief', NULL),
  ('anime-characters', 'Tanjiro Kamado', 1, 'Tanjiro Kamado — a draft-board staple from the Anime Characters pool.', 'thief', NULL),
  ('anime-characters', 'Rengoku', 2, 'Rengoku — a draft-board staple from the Anime Characters pool.', 'snipe', NULL),
  ('anime-characters', 'Alucard (Hellsing)', 7, 'Alucard (Hellsing) — a draft-board staple from the Anime Characters pool.', 'sleeper', NULL),
  ('anime-characters', 'Guts', 4, 'Guts — a draft-board staple from the Anime Characters pool.', 'solid-value', NULL),
  ('anime-characters', 'Thorfinn', 3, 'Thorfinn — a draft-board staple from the Anime Characters pool.', 'chaotic', NULL),
  ('anime-characters', 'Senku Ishigami', 1, 'Senku Ishigami — a draft-board staple from the Anime Characters pool.', 'thief', NULL),
  ('anime-characters', 'Yusuke Urameshi', 3, 'Yusuke Urameshi — a draft-board staple from the Anime Characters pool.', 'chaotic', NULL),
  ('anime-characters', 'Kaguya Otsutsuki', 5, 'Kaguya Otsutsuki — a draft-board staple from the Anime Characters pool.', 'wildcard', NULL),
  ('anime-characters', 'Broly', 5, 'Broly — a draft-board staple from the Anime Characters pool.', 'wildcard', NULL),
  ('anime-characters', 'Jiren', 10, 'Jiren — a draft-board staple from the Anime Characters pool.', 'main-character', NULL),
  ('anime-characters', 'Beerus', 5, 'Beerus — a draft-board staple from the Anime Characters pool.', 'wildcard', NULL),
  ('anime-characters', 'Whis', 1, 'Whis — a draft-board staple from the Anime Characters pool.', 'thief', NULL)
) AS v(slug, name, price, description, meme_tag, family)
JOIN categories c ON c.slug = v.slug
ON CONFLICT (category_id, name) DO UPDATE SET
  price = EXCLUDED.price,
  description = EXCLUDED.description,
  meme_tag = EXCLUDED.meme_tag,
  family = EXCLUDED.family;
