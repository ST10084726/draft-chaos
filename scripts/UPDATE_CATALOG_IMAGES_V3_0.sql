/*
 # UPDATE_CATALOG_IMAGES_V3_0.sql
 # Priority identity corrections for recurring production mismatches.
 # Safe to re-run. Preserves item IDs / prices / categories.
 # Does not overwrite rows already matching these approved URLs.
*/

ALTER TABLE category_items
  ADD COLUMN IF NOT EXISTS image_source_url text,
  ADD COLUMN IF NOT EXISTS image_author text,
  ADD COLUMN IF NOT EXISTS image_licence text,
  ADD COLUMN IF NOT EXISTS image_verified boolean NOT NULL DEFAULT false,
  ADD COLUMN IF NOT EXISTS image_version integer NOT NULL DEFAULT 1;

-- Kaneki (catalog name) — was Kimberly Kane Wikipedia page
UPDATE category_items SET
  image_url = 'https://s4.anilist.co/file/anilistcdn/character/large/b87275-mb13EWZBdbh3.png',
  image_source_url = 'https://anilist.co/character/87275',
  image_author = NULL,
  image_licence = 'AniList CDN (review)',
  image_attribution = 'AniList: Ken Kaneki',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1
WHERE id = '71b6d764-c2c8-4f8d-b7de-da428f2dcf4d'::uuid
  AND name = 'Kaneki'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://s4.anilist.co/file/anilistcdn/character/large/b87275-mb13EWZBdbh3.png';

-- Ainz Ooal Gown — replace cosplay with AniList character portrait
UPDATE category_items SET
  image_url = 'https://s4.anilist.co/file/anilistcdn/character/large/b89103-ZsnA0r77GHsR.png',
  image_source_url = 'https://anilist.co/character/89103',
  image_author = NULL,
  image_licence = 'AniList CDN (review)',
  image_attribution = 'AniList: Momonga / Ainz Ooal Gown',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1
WHERE id = '5e281c26-2baa-4a4c-888c-24f81e0e4792'::uuid
  AND name = 'Ainz Ooal Gown'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://s4.anilist.co/file/anilistcdn/character/large/b89103-ZsnA0r77GHsR.png';

-- Kaguya Otsutsuki — replace Major_Konoha group art
UPDATE category_items SET
  image_url = 'https://s4.anilist.co/file/anilistcdn/character/large/b126069-CYxn8C4AHwiD.png',
  image_source_url = 'https://anilist.co/character/126069',
  image_author = NULL,
  image_licence = 'AniList CDN (review)',
  image_attribution = 'AniList: Kaguya Ootsutsuki',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1
WHERE id = 'cfa9a0ad-b06d-4de4-8079-a697113333ea'::uuid
  AND name = 'Kaguya Otsutsuki'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://s4.anilist.co/file/anilistcdn/character/large/b126069-CYxn8C4AHwiD.png';

-- Princess Leia
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/1/1b/Princess_Leia%27s_characteristic_hairstyle.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Princess_Leia',
  image_author = NULL,
  image_licence = 'Fair use character art (review)',
  image_attribution = 'Wikipedia: Princess Leia',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1
WHERE id = '10d5233b-07a5-4056-a0ed-89a179cf2c0b'::uuid
  AND name = 'Princess Leia'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://upload.wikimedia.org/wikipedia/en/1/1b/Princess_Leia%27s_characteristic_hairstyle.jpg';

-- General Grievous
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/5/54/General_Grievous.png',
  image_source_url = 'https://en.wikipedia.org/wiki/General_Grievous',
  image_author = NULL,
  image_licence = 'Fair use character art (review)',
  image_attribution = 'Wikipedia: General Grievous',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1
WHERE id = 'a8b52b72-712c-40e9-b83f-50a6e8d43b03'::uuid
  AND name = 'General Grievous'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://upload.wikimedia.org/wikipedia/en/5/54/General_Grievous.png';

-- BB-8
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/3/39/BB-8%2C_Star_Wars_The_Force_Awakens.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/BB-8',
  image_author = NULL,
  image_licence = 'Fair use character art (review)',
  image_attribution = 'Wikipedia: BB-8',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1
WHERE id = 'dbc396e3-ae5c-4686-bf99-76b2a2cd20b1'::uuid
  AND name = 'BB-8'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://upload.wikimedia.org/wikipedia/en/3/39/BB-8%2C_Star_Wars_The_Force_Awakens.jpg';

-- Mei Terumi (Waifus) — same Major_Konoha group fingerprint as Kaguya
UPDATE category_items SET
  image_url = 'https://s4.anilist.co/file/anilistcdn/character/large/b23478-U7n8YUe2gFDW.png',
  image_source_url = 'https://anilist.co/character/23478',
  image_author = NULL,
  image_licence = 'AniList CDN (review)',
  image_attribution = 'AniList: Mei Terumi',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1
WHERE id = '658170af-cc9f-4505-9361-15ba6d6185e2'::uuid
  AND name = 'Mei Terumi'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://s4.anilist.co/file/anilistcdn/character/large/b23478-U7n8YUe2gFDW.png';

-- Clear remaining known unsafe fingerprints (do not assign unrelated replacements)
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V3_0: unsafe group/wrong-entity fingerprint pending individual image',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1
WHERE image_url IS NOT NULL
  AND (
    image_url LIKE '%Kimberly_Kane%'
    OR image_url LIKE '%Major_Konoha%'
    OR image_url LIKE '%Cosplay_of_Ainz_Ooal_Gown%'
    OR image_url LIKE '%Tekken_Characters.jpg%'
    OR image_url LIKE '%Civil_War_poster%'
    OR image_url LIKE '%Dragon_Ball_Cast%'
  );
