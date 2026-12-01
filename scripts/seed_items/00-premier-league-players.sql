/*
# Seed category items (premier-league-players)

Idempotent continuation: upserts category_items rows.
Matches on (category_id, name).
*/

INSERT INTO category_items (category_id, name, price, description, meme_tag, family)
SELECT c.id, v.name, v.price, v.description, v.meme_tag, v.family
FROM (VALUES
  ('premier-league-players', 'Erling Haaland', 10, 'Erling Haaland — a draft-board staple from the Premier League Players pool.', 'main-character', NULL),
  ('premier-league-players', 'Mohamed Salah', 9, 'Mohamed Salah — a draft-board staple from the Premier League Players pool.', 'certified', NULL),
  ('premier-league-players', 'Kevin De Bruyne', 9, 'Kevin De Bruyne — a draft-board staple from the Premier League Players pool.', 'certified', NULL),
  ('premier-league-players', 'Bukayo Saka', 1, 'Bukayo Saka — a draft-board staple from the Premier League Players pool.', 'thief', NULL),
  ('premier-league-players', 'Martin Ødegaard', 1, 'Martin Ødegaard — a draft-board staple from the Premier League Players pool.', 'thief', NULL),
  ('premier-league-players', 'Cole Palmer', 3, 'Cole Palmer — a draft-board staple from the Premier League Players pool.', 'chaotic', NULL),
  ('premier-league-players', 'Virgil van Dijk', 1, 'Virgil van Dijk — a draft-board staple from the Premier League Players pool.', 'thief', NULL),
  ('premier-league-players', 'Rodri', 3, 'Rodri — a draft-board staple from the Premier League Players pool.', 'chaotic', NULL),
  ('premier-league-players', 'Phil Foden', 1, 'Phil Foden — a draft-board staple from the Premier League Players pool.', 'thief', NULL),
  ('premier-league-players', 'Declan Rice', 4, 'Declan Rice — a draft-board staple from the Premier League Players pool.', 'solid-value', NULL),
  ('premier-league-players', 'Bruno Fernandes', 1, 'Bruno Fernandes — a draft-board staple from the Premier League Players pool.', 'thief', NULL),
  ('premier-league-players', 'Marcus Rashford', 8, 'Marcus Rashford — a draft-board staple from the Premier League Players pool.', 'fan-favourite', NULL),
  ('premier-league-players', 'Son Heung-min', 5, 'Son Heung-min — a draft-board staple from the Premier League Players pool.', 'wildcard', NULL),
  ('premier-league-players', 'James Maddison', 7, 'James Maddison — a draft-board staple from the Premier League Players pool.', 'sleeper', NULL),
  ('premier-league-players', 'Alexander Isak', 5, 'Alexander Isak — a draft-board staple from the Premier League Players pool.', 'wildcard', NULL),
  ('premier-league-players', 'Anthony Gordon', 6, 'Anthony Gordon — a draft-board staple from the Premier League Players pool.', 'underrated', NULL),
  ('premier-league-players', 'William Saliba', 1, 'William Saliba — a draft-board staple from the Premier League Players pool.', 'thief', NULL),
  ('premier-league-players', 'Gabriel Magalhães', 4, 'Gabriel Magalhães — a draft-board staple from the Premier League Players pool.', 'solid-value', NULL),
  ('premier-league-players', 'Alisson Becker', 4, 'Alisson Becker — a draft-board staple from the Premier League Players pool.', 'solid-value', NULL),
  ('premier-league-players', 'Bernd Leno', 2, 'Bernd Leno — a draft-board staple from the Premier League Players pool.', 'snipe', NULL),
  ('premier-league-players', 'Ollie Watkins', 3, 'Ollie Watkins — a draft-board staple from the Premier League Players pool.', 'chaotic', NULL),
  ('premier-league-players', 'Dominic Solanke', 5, 'Dominic Solanke — a draft-board staple from the Premier League Players pool.', 'wildcard', NULL),
  ('premier-league-players', 'Chris Wood', 10, 'Chris Wood — a draft-board staple from the Premier League Players pool.', 'main-character', NULL),
  ('premier-league-players', 'Morgan Gibbs-White', 2, 'Morgan Gibbs-White — a draft-board staple from the Premier League Players pool.', 'snipe', NULL),
  ('premier-league-players', 'Antoine Semenyo', 3, 'Antoine Semenyo — a draft-board staple from the Premier League Players pool.', 'chaotic', NULL),
  ('premier-league-players', 'Bryan Mbeumo', 7, 'Bryan Mbeumo — a draft-board staple from the Premier League Players pool.', 'sleeper', NULL),
  ('premier-league-players', 'João Pedro', 1, 'João Pedro — a draft-board staple from the Premier League Players pool.', 'thief', NULL),
  ('premier-league-players', 'Kaoru Mitoma', 6, 'Kaoru Mitoma — a draft-board staple from the Premier League Players pool.', 'underrated', NULL),
  ('premier-league-players', 'Antonee Robinson', 3, 'Antonee Robinson — a draft-board staple from the Premier League Players pool.', 'chaotic', NULL),
  ('premier-league-players', 'Daniel Muñoz', 1, 'Daniel Muñoz — a draft-board staple from the Premier League Players pool.', 'thief', NULL),
  ('premier-league-players', 'Ezri Konsa', 5, 'Ezri Konsa — a draft-board staple from the Premier League Players pool.', 'wildcard', NULL),
  ('premier-league-players', 'Adam Wharton', 8, 'Adam Wharton — a draft-board staple from the Premier League Players pool.', 'fan-favourite', NULL),
  ('premier-league-players', 'Andrey Santos', 7, 'Andrey Santos — a draft-board staple from the Premier League Players pool.', 'sleeper', NULL),
  ('premier-league-players', 'Elliot Anderson', 7, 'Elliot Anderson — a draft-board staple from the Premier League Players pool.', 'sleeper', NULL),
  ('premier-league-players', 'Dean Huijsen', 6, 'Dean Huijsen — a draft-board staple from the Premier League Players pool.', 'underrated', NULL)
) AS v(slug, name, price, description, meme_tag, family)
JOIN categories c ON c.slug = v.slug
ON CONFLICT (category_id, name) DO UPDATE SET
  price = EXCLUDED.price,
  description = EXCLUDED.description,
  meme_tag = EXCLUDED.meme_tag,
  family = EXCLUDED.family;
