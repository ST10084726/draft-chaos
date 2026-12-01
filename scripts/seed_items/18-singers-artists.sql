/*
# Seed category items (singers-artists)

Idempotent continuation: upserts category_items rows.
Matches on (category_id, name).
*/

INSERT INTO category_items (category_id, name, price, description, meme_tag, family)
SELECT c.id, v.name, v.price, v.description, v.meme_tag, v.family
FROM (VALUES
  ('singers-artists', 'Michael Jackson', 10, 'Michael Jackson — a draft-board staple from the Famous Singers & Artists pool.', 'main-character', NULL),
  ('singers-artists', 'Drake', 8, 'Drake — a draft-board staple from the Famous Singers & Artists pool.', 'fan-favourite', NULL),
  ('singers-artists', 'The Weeknd', 1, 'The Weeknd — a draft-board staple from the Famous Singers & Artists pool.', 'thief', NULL),
  ('singers-artists', 'Kendrick Lamar', 1, 'Kendrick Lamar — a draft-board staple from the Famous Singers & Artists pool.', 'thief', NULL),
  ('singers-artists', 'Rihanna', 2, 'Rihanna — a draft-board staple from the Famous Singers & Artists pool.', 'snipe', NULL),
  ('singers-artists', 'Beyoncé', 9, 'Beyoncé — a draft-board staple from the Famous Singers & Artists pool.', 'certified', NULL),
  ('singers-artists', 'Bruno Mars', 7, 'Bruno Mars — a draft-board staple from the Famous Singers & Artists pool.', 'sleeper', NULL),
  ('singers-artists', 'Taylor Swift', 9, 'Taylor Swift — a draft-board staple from the Famous Singers & Artists pool.', 'certified', NULL),
  ('singers-artists', 'Eminem', 2, 'Eminem — a draft-board staple from the Famous Singers & Artists pool.', 'snipe', NULL),
  ('singers-artists', 'Adele', 6, 'Adele — a draft-board staple from the Famous Singers & Artists pool.', 'underrated', NULL),
  ('singers-artists', 'Ariana Grande', 9, 'Ariana Grande — a draft-board staple from the Famous Singers & Artists pool.', 'certified', NULL),
  ('singers-artists', 'Justin Bieber', 1, 'Justin Bieber — a draft-board staple from the Famous Singers & Artists pool.', 'thief', NULL),
  ('singers-artists', 'Travis Scott', 3, 'Travis Scott — a draft-board staple from the Famous Singers & Artists pool.', 'chaotic', NULL),
  ('singers-artists', 'Kanye West', 2, 'Kanye West — a draft-board staple from the Famous Singers & Artists pool.', 'snipe', NULL),
  ('singers-artists', 'SZA', 5, 'SZA — a draft-board staple from the Famous Singers & Artists pool.', 'wildcard', NULL),
  ('singers-artists', 'Billie Eilish', 2, 'Billie Eilish — a draft-board staple from the Famous Singers & Artists pool.', 'snipe', NULL),
  ('singers-artists', 'Chris Brown', 5, 'Chris Brown — a draft-board staple from the Famous Singers & Artists pool.', 'wildcard', NULL),
  ('singers-artists', 'Tupac Shakur', 1, 'Tupac Shakur — a draft-board staple from the Famous Singers & Artists pool.', 'thief', NULL),
  ('singers-artists', 'The Notorious B.I.G.', 6, 'The Notorious B.I.G. — a draft-board staple from the Famous Singers & Artists pool.', 'underrated', NULL),
  ('singers-artists', 'Freddie Mercury', 5, 'Freddie Mercury — a draft-board staple from the Famous Singers & Artists pool.', 'wildcard', NULL),
  ('singers-artists', 'Bob Marley', 7, 'Bob Marley — a draft-board staple from the Famous Singers & Artists pool.', 'sleeper', NULL),
  ('singers-artists', 'Whitney Houston', 3, 'Whitney Houston — a draft-board staple from the Famous Singers & Artists pool.', 'chaotic', NULL),
  ('singers-artists', 'Amy Winehouse', 1, 'Amy Winehouse — a draft-board staple from the Famous Singers & Artists pool.', 'thief', NULL),
  ('singers-artists', 'Tyla', 8, 'Tyla — a draft-board staple from the Famous Singers & Artists pool.', 'fan-favourite', NULL),
  ('singers-artists', 'Burna Boy', 1, 'Burna Boy — a draft-board staple from the Famous Singers & Artists pool.', 'thief', NULL),
  ('singers-artists', 'Wizkid', 5, 'Wizkid — a draft-board staple from the Famous Singers & Artists pool.', 'wildcard', NULL),
  ('singers-artists', 'Davido', 2, 'Davido — a draft-board staple from the Famous Singers & Artists pool.', 'snipe', NULL),
  ('singers-artists', 'Kabza De Small', 6, 'Kabza De Small — a draft-board staple from the Famous Singers & Artists pool.', 'underrated', NULL),
  ('singers-artists', 'DJ Maphorisa', 8, 'DJ Maphorisa — a draft-board staple from the Famous Singers & Artists pool.', 'fan-favourite', NULL),
  ('singers-artists', 'Master KG', 6, 'Master KG — a draft-board staple from the Famous Singers & Artists pool.', 'underrated', NULL),
  ('singers-artists', 'Nasty C', 1, 'Nasty C — a draft-board staple from the Famous Singers & Artists pool.', 'thief', NULL),
  ('singers-artists', 'Cassper Nyovest', 6, 'Cassper Nyovest — a draft-board staple from the Famous Singers & Artists pool.', 'underrated', NULL),
  ('singers-artists', 'AKA', 2, 'AKA — a draft-board staple from the Famous Singers & Artists pool.', 'snipe', NULL),
  ('singers-artists', 'Focalistic', 7, 'Focalistic — a draft-board staple from the Famous Singers & Artists pool.', 'sleeper', NULL),
  ('singers-artists', 'Uncle Waffles', 2, 'Uncle Waffles — a draft-board staple from the Famous Singers & Artists pool.', 'snipe', NULL),
  ('singers-artists', 'A$AP Rocky', 1, 'A$AP Rocky — a draft-board staple from the Famous Singers & Artists pool.', 'thief', NULL),
  ('singers-artists', 'J. Cole', 1, 'J. Cole — a draft-board staple from the Famous Singers & Artists pool.', 'thief', NULL),
  ('singers-artists', 'Nicki Minaj', 2, 'Nicki Minaj — a draft-board staple from the Famous Singers & Artists pool.', 'snipe', NULL),
  ('singers-artists', 'Dua Lipa', 8, 'Dua Lipa — a draft-board staple from the Famous Singers & Artists pool.', 'fan-favourite', NULL),
  ('singers-artists', 'Harry Styles', 4, 'Harry Styles — a draft-board staple from the Famous Singers & Artists pool.', 'solid-value', NULL),
  ('singers-artists', 'Olivia Rodrigo', 6, 'Olivia Rodrigo — a draft-board staple from the Famous Singers & Artists pool.', 'underrated', NULL),
  ('singers-artists', 'Doja Cat', 5, 'Doja Cat — a draft-board staple from the Famous Singers & Artists pool.', 'wildcard', NULL),
  ('singers-artists', 'Post Malone', 5, 'Post Malone — a draft-board staple from the Famous Singers & Artists pool.', 'wildcard', NULL),
  ('singers-artists', 'Lady Gaga', 8, 'Lady Gaga — a draft-board staple from the Famous Singers & Artists pool.', 'fan-favourite', NULL),
  ('singers-artists', 'Miley Cyrus', 4, 'Miley Cyrus — a draft-board staple from the Famous Singers & Artists pool.', 'solid-value', NULL),
  ('singers-artists', 'BTS', 5, 'BTS — a draft-board staple from the Famous Singers & Artists pool.', 'wildcard', NULL),
  ('singers-artists', 'BLACKPINK', 9, 'BLACKPINK — a draft-board staple from the Famous Singers & Artists pool.', 'certified', NULL)
) AS v(slug, name, price, description, meme_tag, family)
JOIN categories c ON c.slug = v.slug
ON CONFLICT (category_id, name) DO UPDATE SET
  price = EXCLUDED.price,
  description = EXCLUDED.description,
  meme_tag = EXCLUDED.meme_tag,
  family = EXCLUDED.family;
