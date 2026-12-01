/*
# Seed category items (greatest-footballers)

Idempotent continuation: upserts category_items rows.
Matches on (category_id, name).
*/

INSERT INTO category_items (category_id, name, price, description, meme_tag, family)
SELECT c.id, v.name, v.price, v.description, v.meme_tag, v.family
FROM (VALUES
  ('greatest-footballers', 'Lionel Messi', 10, 'Lionel Messi — a draft-board staple from the Greatest Footballers of All Time pool.', 'main-character', NULL),
  ('greatest-footballers', 'Cristiano Ronaldo', 10, 'Cristiano Ronaldo — a draft-board staple from the Greatest Footballers of All Time pool.', 'main-character', NULL),
  ('greatest-footballers', 'Pelé', 10, 'Pelé — a draft-board staple from the Greatest Footballers of All Time pool.', 'main-character', NULL),
  ('greatest-footballers', 'Diego Maradona', 9, 'Diego Maradona — a draft-board staple from the Greatest Footballers of All Time pool.', 'certified', NULL),
  ('greatest-footballers', 'Johan Cruyff', 6, 'Johan Cruyff — a draft-board staple from the Greatest Footballers of All Time pool.', 'underrated', NULL),
  ('greatest-footballers', 'Franz Beckenbauer', 1, 'Franz Beckenbauer — a draft-board staple from the Greatest Footballers of All Time pool.', 'thief', NULL),
  ('greatest-footballers', 'Zinedine Zidane', 1, 'Zinedine Zidane — a draft-board staple from the Greatest Footballers of All Time pool.', 'thief', NULL),
  ('greatest-footballers', 'Ronaldo Nazário', 1, 'Ronaldo Nazário — a draft-board staple from the Greatest Footballers of All Time pool.', 'thief', NULL),
  ('greatest-footballers', 'Ronaldinho', 8, 'Ronaldinho — a draft-board staple from the Greatest Footballers of All Time pool.', 'fan-favourite', NULL),
  ('greatest-footballers', 'Michel Platini', 1, 'Michel Platini — a draft-board staple from the Greatest Footballers of All Time pool.', 'thief', NULL),
  ('greatest-footballers', 'Alfredo Di Stéfano', 6, 'Alfredo Di Stéfano — a draft-board staple from the Greatest Footballers of All Time pool.', 'underrated', NULL),
  ('greatest-footballers', 'Garrincha', 4, 'Garrincha — a draft-board staple from the Greatest Footballers of All Time pool.', 'solid-value', NULL),
  ('greatest-footballers', 'Ferenc Puskás', 8, 'Ferenc Puskás — a draft-board staple from the Greatest Footballers of All Time pool.', 'fan-favourite', NULL),
  ('greatest-footballers', 'Eusébio', 8, 'Eusébio — a draft-board staple from the Greatest Footballers of All Time pool.', 'fan-favourite', NULL),
  ('greatest-footballers', 'Paolo Maldini', 2, 'Paolo Maldini — a draft-board staple from the Greatest Footballers of All Time pool.', 'snipe', NULL),
  ('greatest-footballers', 'Franco Baresi', 1, 'Franco Baresi — a draft-board staple from the Greatest Footballers of All Time pool.', 'thief', NULL),
  ('greatest-footballers', 'Cafu', 9, 'Cafu — a draft-board staple from the Greatest Footballers of All Time pool.', 'certified', NULL),
  ('greatest-footballers', 'Roberto Carlos', 7, 'Roberto Carlos — a draft-board staple from the Greatest Footballers of All Time pool.', 'sleeper', NULL),
  ('greatest-footballers', 'Marco van Basten', 1, 'Marco van Basten — a draft-board staple from the Greatest Footballers of All Time pool.', 'thief', NULL),
  ('greatest-footballers', 'George Best', 5, 'George Best — a draft-board staple from the Greatest Footballers of All Time pool.', 'wildcard', NULL),
  ('greatest-footballers', 'Bobby Charlton', 2, 'Bobby Charlton — a draft-board staple from the Greatest Footballers of All Time pool.', 'snipe', NULL),
  ('greatest-footballers', 'Xavi', 1, 'Xavi — a draft-board staple from the Greatest Footballers of All Time pool.', 'thief', NULL),
  ('greatest-footballers', 'Andrés Iniesta', 5, 'Andrés Iniesta — a draft-board staple from the Greatest Footballers of All Time pool.', 'wildcard', NULL),
  ('greatest-footballers', 'Sergio Ramos', 5, 'Sergio Ramos — a draft-board staple from the Greatest Footballers of All Time pool.', 'wildcard', NULL),
  ('greatest-footballers', 'Fabio Cannavaro', 5, 'Fabio Cannavaro — a draft-board staple from the Greatest Footballers of All Time pool.', 'wildcard', NULL),
  ('greatest-footballers', 'Gianluigi Buffon', 2, 'Gianluigi Buffon — a draft-board staple from the Greatest Footballers of All Time pool.', 'snipe', NULL),
  ('greatest-footballers', 'Iker Casillas', 7, 'Iker Casillas — a draft-board staple from the Greatest Footballers of All Time pool.', 'sleeper', NULL),
  ('greatest-footballers', 'Lev Yashin', 4, 'Lev Yashin — a draft-board staple from the Greatest Footballers of All Time pool.', 'solid-value', NULL),
  ('greatest-footballers', 'Thierry Henry', 5, 'Thierry Henry — a draft-board staple from the Greatest Footballers of All Time pool.', 'wildcard', NULL),
  ('greatest-footballers', 'Rivaldo', 2, 'Rivaldo — a draft-board staple from the Greatest Footballers of All Time pool.', 'snipe', NULL),
  ('greatest-footballers', 'Kaká', 3, 'Kaká — a draft-board staple from the Greatest Footballers of All Time pool.', 'chaotic', NULL),
  ('greatest-footballers', 'Luka Modrić', 5, 'Luka Modrić — a draft-board staple from the Greatest Footballers of All Time pool.', 'wildcard', NULL),
  ('greatest-footballers', 'Karim Benzema', 3, 'Karim Benzema — a draft-board staple from the Greatest Footballers of All Time pool.', 'chaotic', NULL),
  ('greatest-footballers', 'Robert Lewandowski', 1, 'Robert Lewandowski — a draft-board staple from the Greatest Footballers of All Time pool.', 'thief', NULL),
  ('greatest-footballers', 'Neymar Jr', 3, 'Neymar Jr — a draft-board staple from the Greatest Footballers of All Time pool.', 'chaotic', NULL)
) AS v(slug, name, price, description, meme_tag, family)
JOIN categories c ON c.slug = v.slug
ON CONFLICT (category_id, name) DO UPDATE SET
  price = EXCLUDED.price,
  description = EXCLUDED.description,
  meme_tag = EXCLUDED.meme_tag,
  family = EXCLUDED.family;
