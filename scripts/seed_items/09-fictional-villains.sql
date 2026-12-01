/*
# Seed category items (fictional-villains)

Idempotent continuation: upserts category_items rows.
Matches on (category_id, name).
*/

INSERT INTO category_items (category_id, name, price, description, meme_tag, family)
SELECT c.id, v.name, v.price, v.description, v.meme_tag, v.family
FROM (VALUES
  ('fictional-villains', 'Darth Vader', 10, 'Darth Vader — a draft-board staple from the Fictional Villains pool.', 'main-character', NULL),
  ('fictional-villains', 'Joker', 9, 'Joker — a draft-board staple from the Fictional Villains pool.', 'certified', NULL),
  ('fictional-villains', 'Voldemort', 8, 'Voldemort — a draft-board staple from the Fictional Villains pool.', 'fan-favourite', NULL),
  ('fictional-villains', 'Sauron', 6, 'Sauron — a draft-board staple from the Fictional Villains pool.', 'underrated', NULL),
  ('fictional-villains', 'Homelander', 7, 'Homelander — a draft-board staple from the Fictional Villains pool.', 'sleeper', NULL),
  ('fictional-villains', 'Lord Farquaad', 3, 'Lord Farquaad — a draft-board staple from the Fictional Villains pool.', 'chaotic', NULL),
  ('fictional-villains', 'Scar', 1, 'Scar — a draft-board staple from the Fictional Villains pool.', 'thief', NULL),
  ('fictional-villains', 'Jafar', 10, 'Jafar — a draft-board staple from the Fictional Villains pool.', 'main-character', NULL),
  ('fictional-villains', 'Ursula', 8, 'Ursula — a draft-board staple from the Fictional Villains pool.', 'fan-favourite', NULL),
  ('fictional-villains', 'Maleficent', 3, 'Maleficent — a draft-board staple from the Fictional Villains pool.', 'chaotic', NULL),
  ('fictional-villains', 'Bowser', 6, 'Bowser — a draft-board staple from the Fictional Villains pool.', 'underrated', NULL),
  ('fictional-villains', 'Ganondorf', 8, 'Ganondorf — a draft-board staple from the Fictional Villains pool.', 'fan-favourite', NULL),
  ('fictional-villains', 'Sephiroth', 3, 'Sephiroth — a draft-board staple from the Fictional Villains pool.', 'chaotic', NULL),
  ('fictional-villains', 'Agent Smith', 6, 'Agent Smith — a draft-board staple from the Fictional Villains pool.', 'underrated', NULL),
  ('fictional-villains', 'Megatron', 2, 'Megatron — a draft-board staple from the Fictional Villains pool.', 'snipe', NULL),
  ('fictional-villains', 'Emperor Palpatine', 8, 'Emperor Palpatine — a draft-board staple from the Fictional Villains pool.', 'fan-favourite', NULL),
  ('fictional-villains', 'Davy Jones', 5, 'Davy Jones — a draft-board staple from the Fictional Villains pool.', 'wildcard', NULL),
  ('fictional-villains', 'Aku', 7, 'Aku — a draft-board staple from the Fictional Villains pool.', 'sleeper', NULL),
  ('fictional-villains', 'Handsome Jack', 3, 'Handsome Jack — a draft-board staple from the Fictional Villains pool.', 'chaotic', NULL),
  ('fictional-villains', 'Saruman', 2, 'Saruman — a draft-board staple from the Fictional Villains pool.', 'snipe', NULL),
  ('fictional-villains', 'Witch-king of Angmar', 1, 'Witch-king of Angmar — a draft-board staple from the Fictional Villains pool.', 'thief', NULL),
  ('fictional-villains', 'Bane', 8, 'Bane — a draft-board staple from the Fictional Villains pool.', 'fan-favourite', NULL),
  ('fictional-villains', 'Two-Face', 6, 'Two-Face — a draft-board staple from the Fictional Villains pool.', 'underrated', NULL),
  ('fictional-villains', 'Harley Quinn', 8, 'Harley Quinn — a draft-board staple from the Fictional Villains pool.', 'fan-favourite', NULL),
  ('fictional-villains', 'Deadshot', 3, 'Deadshot — a draft-board staple from the Fictional Villains pool.', 'chaotic', NULL),
  ('fictional-villains', 'General Zod', 5, 'General Zod — a draft-board staple from the Fictional Villains pool.', 'wildcard', NULL),
  ('fictional-villains', 'Steppenwolf', 5, 'Steppenwolf — a draft-board staple from the Fictional Villains pool.', 'wildcard', NULL),
  ('fictional-villains', 'Reverse-Flash', 1, 'Reverse-Flash — a draft-board staple from the Fictional Villains pool.', 'thief', NULL),
  ('fictional-villains', 'Lex Luthor', 1, 'Lex Luthor — a draft-board staple from the Fictional Villains pool.', 'thief', NULL),
  ('fictional-villains', 'Darkseid', 5, 'Darkseid — a draft-board staple from the Fictional Villains pool.', 'wildcard', NULL),
  ('fictional-villains', 'Loki (MCU)', 1, 'Loki (MCU) — a draft-board staple from the Fictional Villains pool.', 'thief', NULL),
  ('fictional-villains', 'Hela', 5, 'Hela — a draft-board staple from the Fictional Villains pool.', 'wildcard', NULL),
  ('fictional-villains', 'Ultron', 3, 'Ultron — a draft-board staple from the Fictional Villains pool.', 'chaotic', NULL),
  ('fictional-villains', 'Kingpin', 3, 'Kingpin — a draft-board staple from the Fictional Villains pool.', 'chaotic', NULL),
  ('fictional-villains', 'Green Goblin', 8, 'Green Goblin — a draft-board staple from the Fictional Villains pool.', 'fan-favourite', NULL),
  ('fictional-villains', 'Doctor Doom', 9, 'Doctor Doom — a draft-board staple from the Fictional Villains pool.', 'certified', NULL),
  ('fictional-villains', 'Magneto', 7, 'Magneto — a draft-board staple from the Fictional Villains pool.', 'sleeper', NULL),
  ('fictional-villains', 'Thanos', 10, 'Thanos — a draft-board staple from the Fictional Villains pool.', 'main-character', NULL),
  ('fictional-villains', 'Kang the Conqueror', 1, 'Kang the Conqueror — a draft-board staple from the Fictional Villains pool.', 'thief', NULL),
  ('fictional-villains', 'Galactus', 6, 'Galactus — a draft-board staple from the Fictional Villains pool.', 'underrated', NULL),
  ('fictional-villains', 'Frieza', 6, 'Frieza — a draft-board staple from the Fictional Villains pool.', 'underrated', 'Frieza'),
  ('fictional-villains', 'Cell', 10, 'Cell — a draft-board staple from the Fictional Villains pool.', 'main-character', 'Cell'),
  ('fictional-villains', 'Majin Buu', 4, 'Majin Buu — a draft-board staple from the Fictional Villains pool.', 'solid-value', 'Majin Buu'),
  ('fictional-villains', 'Madara Uchiha', 1, 'Madara Uchiha — a draft-board staple from the Fictional Villains pool.', 'thief', NULL),
  ('fictional-villains', 'Aizen', 4, 'Aizen — a draft-board staple from the Fictional Villains pool.', 'solid-value', NULL),
  ('fictional-villains', 'Light Yagami', 3, 'Light Yagami — a draft-board staple from the Fictional Villains pool.', 'chaotic', NULL),
  ('fictional-villains', 'Ryuk', 1, 'Ryuk — a draft-board staple from the Fictional Villains pool.', 'thief', NULL),
  ('fictional-villains', 'Johan Liebert', 2, 'Johan Liebert — a draft-board staple from the Fictional Villains pool.', 'snipe', NULL),
  ('fictional-villains', 'The Lich', 1, 'The Lich — a draft-board staple from the Fictional Villains pool.', 'thief', NULL),
  ('fictional-villains', 'HIM', 6, 'HIM — a draft-board staple from the Fictional Villains pool.', 'underrated', NULL),
  ('fictional-villains', 'Mojo Jojo', 1, 'Mojo Jojo — a draft-board staple from the Fictional Villains pool.', 'thief', NULL),
  ('fictional-villains', 'Plankton', 5, 'Plankton — a draft-board staple from the Fictional Villains pool.', 'wildcard', NULL),
  ('fictional-villains', 'Dr. Doofenshmirtz', 3, 'Dr. Doofenshmirtz — a draft-board staple from the Fictional Villains pool.', 'chaotic', NULL),
  ('fictional-villains', 'Uka Uka', 1, 'Uka Uka — a draft-board staple from the Fictional Villains pool.', 'thief', NULL),
  ('fictional-villains', 'Kefka Palazzo', 6, 'Kefka Palazzo — a draft-board staple from the Fictional Villains pool.', 'underrated', NULL)
) AS v(slug, name, price, description, meme_tag, family)
JOIN categories c ON c.slug = v.slug
ON CONFLICT (category_id, name) DO UPDATE SET
  price = EXCLUDED.price,
  description = EXCLUDED.description,
  meme_tag = EXCLUDED.meme_tag,
  family = EXCLUDED.family;
