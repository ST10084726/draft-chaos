/*
# Seed category items (south-african-slang)

Idempotent continuation: upserts category_items rows.
Matches on (category_id, name).
*/

INSERT INTO category_items (category_id, name, price, description, meme_tag, family)
SELECT c.id, v.name, v.price, v.description, v.meme_tag, v.family
FROM (VALUES
  ('south-african-slang', 'Howzit', 9, 'Howzit — a draft-board staple from the South African Slang pool.', 'certified', NULL),
  ('south-african-slang', 'Lekker', 8, 'Lekker — a draft-board staple from the South African Slang pool.', 'fan-favourite', NULL),
  ('south-african-slang', 'Sharp Sharp', 1, 'Sharp Sharp — a draft-board staple from the South African Slang pool.', 'thief', NULL),
  ('south-african-slang', 'Eish', 4, 'Eish — a draft-board staple from the South African Slang pool.', 'solid-value', NULL),
  ('south-african-slang', 'Yoh', 1, 'Yoh — a draft-board staple from the South African Slang pool.', 'thief', NULL),
  ('south-african-slang', 'Ag Man', 1, 'Ag Man — a draft-board staple from the South African Slang pool.', 'thief', NULL),
  ('south-african-slang', 'Yebo', 6, 'Yebo — a draft-board staple from the South African Slang pool.', 'underrated', NULL),
  ('south-african-slang', 'Mfethu', 9, 'Mfethu — a draft-board staple from the South African Slang pool.', 'certified', NULL),
  ('south-african-slang', 'Majita', 5, 'Majita — a draft-board staple from the South African Slang pool.', 'wildcard', NULL),
  ('south-african-slang', 'Laaitie', 7, 'Laaitie — a draft-board staple from the South African Slang pool.', 'sleeper', NULL),
  ('south-african-slang', 'Gents', 6, 'Gents — a draft-board staple from the South African Slang pool.', 'underrated', NULL),
  ('south-african-slang', 'Sisi', 3, 'Sisi — a draft-board staple from the South African Slang pool.', 'chaotic', NULL),
  ('south-african-slang', 'Bra', 7, 'Bra — a draft-board staple from the South African Slang pool.', 'sleeper', NULL),
  ('south-african-slang', 'Cherrie', 4, 'Cherrie — a draft-board staple from the South African Slang pool.', 'solid-value', NULL),
  ('south-african-slang', 'Just Now', 3, 'Just Now — a draft-board staple from the South African Slang pool.', 'chaotic', NULL),
  ('south-african-slang', 'Now Now', 6, 'Now Now — a draft-board staple from the South African Slang pool.', 'underrated', NULL),
  ('south-african-slang', 'Ja Nee', 7, 'Ja Nee — a draft-board staple from the South African Slang pool.', 'sleeper', NULL),
  ('south-african-slang', 'Heita', 2, 'Heita — a draft-board staple from the South African Slang pool.', 'snipe', NULL),
  ('south-african-slang', 'Sho Sho', 3, 'Sho Sho — a draft-board staple from the South African Slang pool.', 'chaotic', NULL),
  ('south-african-slang', 'Voetsek', 9, 'Voetsek — a draft-board staple from the South African Slang pool.', 'certified', NULL),
  ('south-african-slang', 'Mara', 2, 'Mara — a draft-board staple from the South African Slang pool.', 'snipe', NULL),
  ('south-african-slang', 'Cha', 1, 'Cha — a draft-board staple from the South African Slang pool.', 'thief', NULL),
  ('south-african-slang', 'Hayi Bo', 3, 'Hayi Bo — a draft-board staple from the South African Slang pool.', 'chaotic', NULL),
  ('south-african-slang', 'Uyabona', 5, 'Uyabona — a draft-board staple from the South African Slang pool.', 'wildcard', NULL),
  ('south-african-slang', 'Awuzwe', 9, 'Awuzwe — a draft-board staple from the South African Slang pool.', 'certified', NULL),
  ('south-african-slang', 'Askies', 1, 'Askies — a draft-board staple from the South African Slang pool.', 'thief', NULL),
  ('south-african-slang', 'Babbelas', 1, 'Babbelas — a draft-board staple from the South African Slang pool.', 'thief', NULL),
  ('south-african-slang', 'Dwaal', 1, 'Dwaal — a draft-board staple from the South African Slang pool.', 'thief', NULL),
  ('south-african-slang', 'Moenie', 6, 'Moenie — a draft-board staple from the South African Slang pool.', 'underrated', NULL),
  ('south-african-slang', 'Robben', 3, 'Robben — a draft-board staple from the South African Slang pool.', 'chaotic', NULL),
  ('south-african-slang', 'Skyf', 1, 'Skyf — a draft-board staple from the South African Slang pool.', 'thief', NULL),
  ('south-african-slang', 'Dop', 7, 'Dop — a draft-board staple from the South African Slang pool.', 'sleeper', NULL),
  ('south-african-slang', 'Takkie', 6, 'Takkie — a draft-board staple from the South African Slang pool.', 'underrated', NULL),
  ('south-african-slang', 'Lokshin', 6, 'Lokshin — a draft-board staple from the South African Slang pool.', 'underrated', NULL),
  ('south-african-slang', 'Sho', 8, 'Sho — a draft-board staple from the South African Slang pool.', 'fan-favourite', NULL)
) AS v(slug, name, price, description, meme_tag, family)
JOIN categories c ON c.slug = v.slug
ON CONFLICT (category_id, name) DO UPDATE SET
  price = EXCLUDED.price,
  description = EXCLUDED.description,
  meme_tag = EXCLUDED.meme_tag,
  family = EXCLUDED.family;
