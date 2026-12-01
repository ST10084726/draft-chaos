/*
# Seed category items (dream-garage)

Idempotent continuation: upserts category_items rows.
Matches on (category_id, name).
*/

INSERT INTO category_items (category_id, name, price, description, meme_tag, family)
SELECT c.id, v.name, v.price, v.description, v.meme_tag, v.family
FROM (VALUES
  ('dream-garage', 'Bugatti Chiron', 4, 'Bugatti Chiron — a draft-board staple from the Dream Garage pool.', 'solid-value', NULL),
  ('dream-garage', 'Lamborghini Huracán', 3, 'Lamborghini Huracán — a draft-board staple from the Dream Garage pool.', 'chaotic', NULL),
  ('dream-garage', 'Ferrari 488', 1, 'Ferrari 488 — a draft-board staple from the Dream Garage pool.', 'thief', NULL),
  ('dream-garage', 'McLaren 720S', 5, 'McLaren 720S — a draft-board staple from the Dream Garage pool.', 'wildcard', NULL),
  ('dream-garage', 'Porsche 911 GT3', 7, 'Porsche 911 GT3 — a draft-board staple from the Dream Garage pool.', 'sleeper', NULL),
  ('dream-garage', 'Rolls-Royce Phantom', 5, 'Rolls-Royce Phantom — a draft-board staple from the Dream Garage pool.', 'wildcard', NULL),
  ('dream-garage', 'Bentley Continental GT', 2, 'Bentley Continental GT — a draft-board staple from the Dream Garage pool.', 'snipe', NULL),
  ('dream-garage', 'Mercedes G-Wagon', 4, 'Mercedes G-Wagon — a draft-board staple from the Dream Garage pool.', 'solid-value', NULL),
  ('dream-garage', 'Range Rover Sport', 2, 'Range Rover Sport — a draft-board staple from the Dream Garage pool.', 'snipe', NULL),
  ('dream-garage', 'Tesla Model S Plaid', 1, 'Tesla Model S Plaid — a draft-board staple from the Dream Garage pool.', 'thief', NULL),
  ('dream-garage', 'BMW M4', 4, 'BMW M4 — a draft-board staple from the Dream Garage pool.', 'solid-value', NULL),
  ('dream-garage', 'Audi RS6', 10, 'Audi RS6 — a draft-board staple from the Dream Garage pool.', 'main-character', NULL),
  ('dream-garage', 'Nissan GTR R35', 1, 'Nissan GTR R35 — a draft-board staple from the Dream Garage pool.', 'thief', NULL),
  ('dream-garage', 'Toyota Supra MK4', 5, 'Toyota Supra MK4 — a draft-board staple from the Dream Garage pool.', 'wildcard', NULL),
  ('dream-garage', 'Honda Civic Type R', 3, 'Honda Civic Type R — a draft-board staple from the Dream Garage pool.', 'chaotic', NULL),
  ('dream-garage', 'Subaru WRX STI', 1, 'Subaru WRX STI — a draft-board staple from the Dream Garage pool.', 'thief', NULL),
  ('dream-garage', 'Mitsubishi Lancer Evo', 8, 'Mitsubishi Lancer Evo — a draft-board staple from the Dream Garage pool.', 'fan-favourite', NULL),
  ('dream-garage', 'Ford Mustang GT', 1, 'Ford Mustang GT — a draft-board staple from the Dream Garage pool.', 'thief', NULL),
  ('dream-garage', 'Dodge Challenger Hellcat', 2, 'Dodge Challenger Hellcat — a draft-board staple from the Dream Garage pool.', 'snipe', NULL),
  ('dream-garage', 'Chevrolet Corvette C8', 6, 'Chevrolet Corvette C8 — a draft-board staple from the Dream Garage pool.', 'underrated', NULL),
  ('dream-garage', 'Aston Martin DB11', 3, 'Aston Martin DB11 — a draft-board staple from the Dream Garage pool.', 'chaotic', NULL),
  ('dream-garage', 'Maserati Ghibli', 6, 'Maserati Ghibli — a draft-board staple from the Dream Garage pool.', 'underrated', NULL),
  ('dream-garage', 'Jeep Wrangler', 10, 'Jeep Wrangler — a draft-board staple from the Dream Garage pool.', 'main-character', NULL),
  ('dream-garage', 'Ford Raptor', 9, 'Ford Raptor — a draft-board staple from the Dream Garage pool.', 'certified', NULL),
  ('dream-garage', 'Toyota Hilux', 8, 'Toyota Hilux — a draft-board staple from the Dream Garage pool.', 'fan-favourite', NULL),
  ('dream-garage', 'VW Golf GTI', 2, 'VW Golf GTI — a draft-board staple from the Dream Garage pool.', 'snipe', NULL),
  ('dream-garage', 'Mini Cooper S', 4, 'Mini Cooper S — a draft-board staple from the Dream Garage pool.', 'solid-value', NULL),
  ('dream-garage', 'Mazda MX-5', 10, 'Mazda MX-5 — a draft-board staple from the Dream Garage pool.', 'main-character', NULL),
  ('dream-garage', 'Toyota AE86', 8, 'Toyota AE86 — a draft-board staple from the Dream Garage pool.', 'fan-favourite', NULL),
  ('dream-garage', 'Nissan 350Z', 1, 'Nissan 350Z — a draft-board staple from the Dream Garage pool.', 'thief', NULL),
  ('dream-garage', 'Batmobile', 7, 'Batmobile — a draft-board staple from the Dream Garage pool.', 'sleeper', NULL),
  ('dream-garage', 'KITT from Knight Rider', 1, 'KITT from Knight Rider — a draft-board staple from the Dream Garage pool.', 'thief', NULL),
  ('dream-garage', 'DeLorean Time Machine', 6, 'DeLorean Time Machine — a draft-board staple from the Dream Garage pool.', 'underrated', NULL),
  ('dream-garage', 'Ferrari F40', 7, 'Ferrari F40 — a draft-board staple from the Dream Garage pool.', 'sleeper', NULL),
  ('dream-garage', 'Pagani Huayra', 1, 'Pagani Huayra — a draft-board staple from the Dream Garage pool.', 'thief', NULL)
) AS v(slug, name, price, description, meme_tag, family)
JOIN categories c ON c.slug = v.slug
ON CONFLICT (category_id, name) DO UPDATE SET
  price = EXCLUDED.price,
  description = EXCLUDED.description,
  meme_tag = EXCLUDED.meme_tag,
  family = EXCLUDED.family;
