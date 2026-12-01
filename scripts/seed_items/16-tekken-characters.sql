/*
# Seed category items (tekken-characters)

Idempotent continuation: upserts category_items rows.
Matches on (category_id, name).
*/

INSERT INTO category_items (category_id, name, price, description, meme_tag, family)
SELECT c.id, v.name, v.price, v.description, v.meme_tag, v.family
FROM (VALUES
  ('tekken-characters', 'Jin Kazama', 9, 'Jin Kazama — a draft-board staple from the Tekken Characters pool.', 'certified', 'Jin Kazama'),
  ('tekken-characters', 'Kazuya Mishima', 9, 'Kazuya Mishima — a draft-board staple from the Tekken Characters pool.', 'certified', 'Kazuya Mishima'),
  ('tekken-characters', 'Heihachi Mishima', 4, 'Heihachi Mishima — a draft-board staple from the Tekken Characters pool.', 'solid-value', 'Mishima Patriarch'),
  ('tekken-characters', 'King', 7, 'King — a draft-board staple from the Tekken Characters pool.', 'sleeper', NULL),
  ('tekken-characters', 'Armor King', 4, 'Armor King — a draft-board staple from the Tekken Characters pool.', 'solid-value', NULL),
  ('tekken-characters', 'Hwoarang', 5, 'Hwoarang — a draft-board staple from the Tekken Characters pool.', 'wildcard', NULL),
  ('tekken-characters', 'Paul Phoenix', 2, 'Paul Phoenix — a draft-board staple from the Tekken Characters pool.', 'snipe', NULL),
  ('tekken-characters', 'Marshall Law', 8, 'Marshall Law — a draft-board staple from the Tekken Characters pool.', 'fan-favourite', NULL),
  ('tekken-characters', 'Forest Law', 2, 'Forest Law — a draft-board staple from the Tekken Characters pool.', 'snipe', NULL),
  ('tekken-characters', 'Yoshimitsu', 1, 'Yoshimitsu — a draft-board staple from the Tekken Characters pool.', 'thief', NULL),
  ('tekken-characters', 'Nina Williams', 3, 'Nina Williams — a draft-board staple from the Tekken Characters pool.', 'chaotic', NULL),
  ('tekken-characters', 'Anna Williams', 4, 'Anna Williams — a draft-board staple from the Tekken Characters pool.', 'solid-value', NULL),
  ('tekken-characters', 'Lili', 3, 'Lili — a draft-board staple from the Tekken Characters pool.', 'chaotic', NULL),
  ('tekken-characters', 'Asuka Kazama', 6, 'Asuka Kazama — a draft-board staple from the Tekken Characters pool.', 'underrated', NULL),
  ('tekken-characters', 'Bryan Fury', 5, 'Bryan Fury — a draft-board staple from the Tekken Characters pool.', 'wildcard', NULL),
  ('tekken-characters', 'Steve Fox', 3, 'Steve Fox — a draft-board staple from the Tekken Characters pool.', 'chaotic', NULL),
  ('tekken-characters', 'Sergei Dragunov', 1, 'Sergei Dragunov — a draft-board staple from the Tekken Characters pool.', 'thief', NULL),
  ('tekken-characters', 'Jun Kazama', 6, 'Jun Kazama — a draft-board staple from the Tekken Characters pool.', 'underrated', NULL),
  ('tekken-characters', 'Ling Xiaoyu', 2, 'Ling Xiaoyu — a draft-board staple from the Tekken Characters pool.', 'snipe', NULL),
  ('tekken-characters', 'Julia Chang', 6, 'Julia Chang — a draft-board staple from the Tekken Characters pool.', 'underrated', NULL),
  ('tekken-characters', 'Michelle Chang', 3, 'Michelle Chang — a draft-board staple from the Tekken Characters pool.', 'chaotic', NULL),
  ('tekken-characters', 'Baek Doo San', 1, 'Baek Doo San — a draft-board staple from the Tekken Characters pool.', 'thief', NULL),
  ('tekken-characters', 'Lei Wulong', 1, 'Lei Wulong — a draft-board staple from the Tekken Characters pool.', 'thief', NULL),
  ('tekken-characters', 'Eddy Gordo', 6, 'Eddy Gordo — a draft-board staple from the Tekken Characters pool.', 'underrated', NULL),
  ('tekken-characters', 'Christie Monteiro', 10, 'Christie Monteiro — a draft-board staple from the Tekken Characters pool.', 'main-character', NULL),
  ('tekken-characters', 'Kuma', 5, 'Kuma — a draft-board staple from the Tekken Characters pool.', 'wildcard', NULL),
  ('tekken-characters', 'Panda', 10, 'Panda — a draft-board staple from the Tekken Characters pool.', 'main-character', NULL),
  ('tekken-characters', 'Mokujin', 4, 'Mokujin — a draft-board staple from the Tekken Characters pool.', 'solid-value', NULL),
  ('tekken-characters', 'Roger Jr.', 2, 'Roger Jr. — a draft-board staple from the Tekken Characters pool.', 'snipe', NULL),
  ('tekken-characters', 'Ganryu', 10, 'Ganryu — a draft-board staple from the Tekken Characters pool.', 'main-character', NULL),
  ('tekken-characters', 'Wang Jinrei', 4, 'Wang Jinrei — a draft-board staple from the Tekken Characters pool.', 'solid-value', NULL),
  ('tekken-characters', 'Ogre', 5, 'Ogre — a draft-board staple from the Tekken Characters pool.', 'wildcard', NULL),
  ('tekken-characters', 'Devil Jin', 1, 'Devil Jin — a draft-board staple from the Tekken Characters pool.', 'thief', 'Jin Kazama'),
  ('tekken-characters', 'Alisa Bosconovitch', 1, 'Alisa Bosconovitch — a draft-board staple from the Tekken Characters pool.', 'thief', NULL),
  ('tekken-characters', 'Lars Alexandersson', 7, 'Lars Alexandersson — a draft-board staple from the Tekken Characters pool.', 'sleeper', NULL),
  ('tekken-characters', 'Lee Chaolan', 3, 'Lee Chaolan — a draft-board staple from the Tekken Characters pool.', 'chaotic', NULL),
  ('tekken-characters', 'Craig Marduk', 10, 'Craig Marduk — a draft-board staple from the Tekken Characters pool.', 'main-character', NULL),
  ('tekken-characters', 'Feng Wei', 1, 'Feng Wei — a draft-board staple from the Tekken Characters pool.', 'thief', NULL),
  ('tekken-characters', 'Raven', 8, 'Raven — a draft-board staple from the Tekken Characters pool.', 'fan-favourite', NULL),
  ('tekken-characters', 'Zafina', 1, 'Zafina — a draft-board staple from the Tekken Characters pool.', 'thief', NULL),
  ('tekken-characters', 'Bob', 2, 'Bob — a draft-board staple from the Tekken Characters pool.', 'snipe', NULL),
  ('tekken-characters', 'Miguel Caballero Rojo', 4, 'Miguel Caballero Rojo — a draft-board staple from the Tekken Characters pool.', 'solid-value', NULL),
  ('tekken-characters', 'Claudio Serafino', 1, 'Claudio Serafino — a draft-board staple from the Tekken Characters pool.', 'thief', NULL),
  ('tekken-characters', 'Katarina Alves', 1, 'Katarina Alves — a draft-board staple from the Tekken Characters pool.', 'thief', NULL),
  ('tekken-characters', 'Lucky Chloe', 7, 'Lucky Chloe — a draft-board staple from the Tekken Characters pool.', 'sleeper', NULL),
  ('tekken-characters', 'Josie Rizal', 5, 'Josie Rizal — a draft-board staple from the Tekken Characters pool.', 'wildcard', NULL),
  ('tekken-characters', 'Shaheen', 8, 'Shaheen — a draft-board staple from the Tekken Characters pool.', 'fan-favourite', NULL),
  ('tekken-characters', 'Kazumi Mishima', 7, 'Kazumi Mishima — a draft-board staple from the Tekken Characters pool.', 'sleeper', NULL),
  ('tekken-characters', 'Lidia Sobieska', 5, 'Lidia Sobieska — a draft-board staple from the Tekken Characters pool.', 'wildcard', NULL),
  ('tekken-characters', 'Leroy Smith', 8, 'Leroy Smith — a draft-board staple from the Tekken Characters pool.', 'fan-favourite', NULL),
  ('tekken-characters', 'Reina', 7, 'Reina — a draft-board staple from the Tekken Characters pool.', 'sleeper', NULL),
  ('tekken-characters', 'Azucena Ortiz', 5, 'Azucena Ortiz — a draft-board staple from the Tekken Characters pool.', 'wildcard', NULL),
  ('tekken-characters', 'Victor Chevalier', 3, 'Victor Chevalier — a draft-board staple from the Tekken Characters pool.', 'chaotic', NULL)
) AS v(slug, name, price, description, meme_tag, family)
JOIN categories c ON c.slug = v.slug
ON CONFLICT (category_id, name) DO UPDATE SET
  price = EXCLUDED.price,
  description = EXCLUDED.description,
  meme_tag = EXCLUDED.meme_tag,
  family = EXCLUDED.family;
