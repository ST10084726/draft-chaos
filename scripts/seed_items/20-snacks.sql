/*
# Seed category items (snacks)

Idempotent continuation: upserts category_items rows.
Matches on (category_id, name).
*/

INSERT INTO category_items (category_id, name, price, description, meme_tag, family)
SELECT c.id, v.name, v.price, v.description, v.meme_tag, v.family
FROM (VALUES
  ('snacks', 'Doritos', 4, 'Doritos — a draft-board staple from the Snacks pool.', 'solid-value', NULL),
  ('snacks', 'Pringles', 10, 'Pringles — a draft-board staple from the Snacks pool.', 'main-character', NULL),
  ('snacks', 'Lays Chips', 8, 'Lays Chips — a draft-board staple from the Snacks pool.', 'fan-favourite', NULL),
  ('snacks', 'Cheetos', 9, 'Cheetos — a draft-board staple from the Snacks pool.', 'certified', NULL),
  ('snacks', 'Popcorn', 1, 'Popcorn — a draft-board staple from the Snacks pool.', 'thief', NULL),
  ('snacks', 'Oreos', 6, 'Oreos — a draft-board staple from the Snacks pool.', 'underrated', NULL),
  ('snacks', 'Kit Kat', 3, 'Kit Kat — a draft-board staple from the Snacks pool.', 'chaotic', NULL),
  ('snacks', 'Snickers', 3, 'Snickers — a draft-board staple from the Snacks pool.', 'chaotic', NULL),
  ('snacks', 'M&Ms', 7, 'M&Ms — a draft-board staple from the Snacks pool.', 'sleeper', NULL),
  ('snacks', 'Skittles', 4, 'Skittles — a draft-board staple from the Snacks pool.', 'solid-value', NULL),
  ('snacks', 'Haribo Gummy Bears', 1, 'Haribo Gummy Bears — a draft-board staple from the Snacks pool.', 'thief', NULL),
  ('snacks', 'Twix', 8, 'Twix — a draft-board staple from the Snacks pool.', 'fan-favourite', NULL),
  ('snacks', 'Pretzels', 7, 'Pretzels — a draft-board staple from the Snacks pool.', 'sleeper', NULL),
  ('snacks', 'Nachos with Cheese', 4, 'Nachos with Cheese — a draft-board staple from the Snacks pool.', 'solid-value', NULL),
  ('snacks', 'Rice Krispies Treats', 6, 'Rice Krispies Treats — a draft-board staple from the Snacks pool.', 'underrated', NULL),
  ('snacks', 'Beef Jerky', 2, 'Beef Jerky — a draft-board staple from the Snacks pool.', 'snipe', NULL),
  ('snacks', 'Biltong', 9, 'Biltong — a draft-board staple from the Snacks pool.', 'certified', NULL),
  ('snacks', 'Chocolate Chip Cookies', 7, 'Chocolate Chip Cookies — a draft-board staple from the Snacks pool.', 'sleeper', NULL),
  ('snacks', 'Brownies', 9, 'Brownies — a draft-board staple from the Snacks pool.', 'certified', NULL),
  ('snacks', 'Ice Cream Tub', 3, 'Ice Cream Tub — a draft-board staple from the Snacks pool.', 'chaotic', NULL),
  ('snacks', 'Peanut Butter Cups', 1, 'Peanut Butter Cups — a draft-board staple from the Snacks pool.', 'thief', NULL),
  ('snacks', 'Trail Mix', 1, 'Trail Mix — a draft-board staple from the Snacks pool.', 'thief', NULL),
  ('snacks', 'Granola Bars', 8, 'Granola Bars — a draft-board staple from the Snacks pool.', 'fan-favourite', NULL),
  ('snacks', 'Cheese Strings', 2, 'Cheese Strings — a draft-board staple from the Snacks pool.', 'snipe', NULL),
  ('snacks', 'Gummy Worms', 5, 'Gummy Worms — a draft-board staple from the Snacks pool.', 'wildcard', NULL),
  ('snacks', 'Salted Peanuts', 1, 'Salted Peanuts — a draft-board staple from the Snacks pool.', 'thief', NULL),
  ('snacks', 'Marshmallows', 6, 'Marshmallows — a draft-board staple from the Snacks pool.', 'underrated', NULL),
  ('snacks', 'Rice Cakes', 1, 'Rice Cakes — a draft-board staple from the Snacks pool.', 'thief', NULL),
  ('snacks', 'Instant Noodles', 6, 'Instant Noodles — a draft-board staple from the Snacks pool.', 'underrated', NULL),
  ('snacks', 'Cheese & Onion Crisps', 3, 'Cheese & Onion Crisps — a draft-board staple from the Snacks pool.', 'chaotic', NULL),
  ('snacks', 'Salt & Vinegar Chips', 4, 'Salt & Vinegar Chips — a draft-board staple from the Snacks pool.', 'solid-value', NULL),
  ('snacks', 'BBQ Chips', 1, 'BBQ Chips — a draft-board staple from the Snacks pool.', 'thief', NULL),
  ('snacks', 'Wotsits', 1, 'Wotsits — a draft-board staple from the Snacks pool.', 'thief', NULL),
  ('snacks', 'Hula Hoops', 2, 'Hula Hoops — a draft-board staple from the Snacks pool.', 'snipe', NULL),
  ('snacks', 'Pork Scratchings', 5, 'Pork Scratchings — a draft-board staple from the Snacks pool.', 'wildcard', NULL)
) AS v(slug, name, price, description, meme_tag, family)
JOIN categories c ON c.slug = v.slug
ON CONFLICT (category_id, name) DO UPDATE SET
  price = EXCLUDED.price,
  description = EXCLUDED.description,
  meme_tag = EXCLUDED.meme_tag,
  family = EXCLUDED.family;
