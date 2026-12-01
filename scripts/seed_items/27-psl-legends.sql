/*
# Seed category items (psl-legends)

Idempotent continuation: upserts category_items rows.
Matches on (category_id, name).
*/

INSERT INTO category_items (category_id, name, price, description, meme_tag, family)
SELECT c.id, v.name, v.price, v.description, v.meme_tag, v.family
FROM (VALUES
  ('psl-legends', 'Doctor Khumalo', 8, 'Doctor Khumalo — a draft-board staple from the PSL Legends pool.', 'fan-favourite', NULL),
  ('psl-legends', 'Lucas Radebe', 8, 'Lucas Radebe — a draft-board staple from the PSL Legends pool.', 'fan-favourite', NULL),
  ('psl-legends', 'Benni McCarthy', 8, 'Benni McCarthy — a draft-board staple from the PSL Legends pool.', 'fan-favourite', NULL),
  ('psl-legends', 'Steven Pienaar', 7, 'Steven Pienaar — a draft-board staple from the PSL Legends pool.', 'sleeper', NULL),
  ('psl-legends', 'Teko Modise', 8, 'Teko Modise — a draft-board staple from the PSL Legends pool.', 'fan-favourite', NULL),
  ('psl-legends', 'Siphiwe Tshabalala', 1, 'Siphiwe Tshabalala — a draft-board staple from the PSL Legends pool.', 'thief', NULL),
  ('psl-legends', 'Itumeleng Khune', 9, 'Itumeleng Khune — a draft-board staple from the PSL Legends pool.', 'certified', NULL),
  ('psl-legends', 'Hlompho Kekana', 1, 'Hlompho Kekana — a draft-board staple from the PSL Legends pool.', 'thief', NULL),
  ('psl-legends', 'Peter Shalulile', 6, 'Peter Shalulile — a draft-board staple from the PSL Legends pool.', 'underrated', NULL),
  ('psl-legends', 'Percy Tau', 1, 'Percy Tau — a draft-board staple from the PSL Legends pool.', 'thief', NULL),
  ('psl-legends', 'Themba Zwane', 6, 'Themba Zwane — a draft-board staple from the PSL Legends pool.', 'underrated', NULL),
  ('psl-legends', 'Ronwen Williams', 2, 'Ronwen Williams — a draft-board staple from the PSL Legends pool.', 'snipe', NULL),
  ('psl-legends', 'Teboho Mokoena', 1, 'Teboho Mokoena — a draft-board staple from the PSL Legends pool.', 'thief', NULL),
  ('psl-legends', 'Mothobi Mvala', 2, 'Mothobi Mvala — a draft-board staple from the PSL Legends pool.', 'snipe', NULL),
  ('psl-legends', 'Grant Kekana', 4, 'Grant Kekana — a draft-board staple from the PSL Legends pool.', 'solid-value', NULL),
  ('psl-legends', 'Reyaad Pieterse', 4, 'Reyaad Pieterse — a draft-board staple from the PSL Legends pool.', 'solid-value', NULL),
  ('psl-legends', 'Andile Jali', 2, 'Andile Jali — a draft-board staple from the PSL Legends pool.', 'snipe', NULL),
  ('psl-legends', 'Oupa Manyisa', 1, 'Oupa Manyisa — a draft-board staple from the PSL Legends pool.', 'thief', NULL),
  ('psl-legends', 'Siyabonga Nomvethe', 4, 'Siyabonga Nomvethe — a draft-board staple from the PSL Legends pool.', 'solid-value', NULL),
  ('psl-legends', 'Katlego Mphela', 5, 'Katlego Mphela — a draft-board staple from the PSL Legends pool.', 'wildcard', NULL),
  ('psl-legends', 'Bernard Parker', 7, 'Bernard Parker — a draft-board staple from the PSL Legends pool.', 'sleeper', NULL),
  ('psl-legends', 'Sibusiso Vilakazi', 1, 'Sibusiso Vilakazi — a draft-board staple from the PSL Legends pool.', 'thief', NULL),
  ('psl-legends', 'Kermit Erasmus', 3, 'Kermit Erasmus — a draft-board staple from the PSL Legends pool.', 'chaotic', NULL),
  ('psl-legends', 'Thulani Hlatshwayo', 6, 'Thulani Hlatshwayo — a draft-board staple from the PSL Legends pool.', 'underrated', NULL),
  ('psl-legends', 'Happy Jele', 8, 'Happy Jele — a draft-board staple from the PSL Legends pool.', 'fan-favourite', NULL),
  ('psl-legends', 'Innocent Mkhabela', 1, 'Innocent Mkhabela — a draft-board staple from the PSL Legends pool.', 'thief', NULL),
  ('psl-legends', 'Mark Fish', 4, 'Mark Fish — a draft-board staple from the PSL Legends pool.', 'solid-value', NULL),
  ('psl-legends', 'Shaun Bartlett', 6, 'Shaun Bartlett — a draft-board staple from the PSL Legends pool.', 'underrated', NULL),
  ('psl-legends', 'Quinton Fortune', 2, 'Quinton Fortune — a draft-board staple from the PSL Legends pool.', 'snipe', NULL),
  ('psl-legends', 'Aaron Mokoena', 9, 'Aaron Mokoena — a draft-board staple from the PSL Legends pool.', 'certified', NULL),
  ('psl-legends', 'Jabu Mahlangu', 7, 'Jabu Mahlangu — a draft-board staple from the PSL Legends pool.', 'sleeper', NULL),
  ('psl-legends', 'Scara Ngobese', 2, 'Scara Ngobese — a draft-board staple from the PSL Legends pool.', 'snipe', NULL),
  ('psl-legends', 'Gift Leremi', 1, 'Gift Leremi — a draft-board staple from the PSL Legends pool.', 'thief', NULL),
  ('psl-legends', 'Lefa Tsutsulupa', 6, 'Lefa Tsutsulupa — a draft-board staple from the PSL Legends pool.', 'underrated', NULL),
  ('psl-legends', 'Lelo Mbele', 2, 'Lelo Mbele — a draft-board staple from the PSL Legends pool.', 'snipe', NULL)
) AS v(slug, name, price, description, meme_tag, family)
JOIN categories c ON c.slug = v.slug
ON CONFLICT (category_id, name) DO UPDATE SET
  price = EXCLUDED.price,
  description = EXCLUDED.description,
  meme_tag = EXCLUDED.meme_tag,
  family = EXCLUDED.family;
