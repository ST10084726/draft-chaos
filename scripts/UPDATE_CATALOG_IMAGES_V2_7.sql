/*
 # UPDATE_CATALOG_IMAGES_V2_7.sql
 # Priority identity fixes for confirmed incorrect / missing catalog images.
 # Safe to re-run. Does not delete items. image_verified stays false until manual review.
 # Apply after SETUP_PASS_SYSTEM_V2_7.sql (or independently).
 #
 # Root causes fixed here:
 # - Christian (WWE) matched Wikipedia "Christians" (religious art)
 # - Khal Drogo matched "Khaldoon Al Mubarak"
 # - Rey (Star Wars) matched Rey Mysterio
 # - Finn (Star Wars) matched Flag of Finland
 # - Baela Targaryen had no image_url (still pending authorised match)
*/

ALTER TABLE category_items
  ADD COLUMN IF NOT EXISTS image_source_url text,
  ADD COLUMN IF NOT EXISTS image_author text,
  ADD COLUMN IF NOT EXISTS image_licence text,
  ADD COLUMN IF NOT EXISTS image_verified boolean NOT NULL DEFAULT false;

-- Christian Cage (WWE) — correct wrestler identity
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/2/2b/Christian_Cage_Photo_Op_Nightmare_Weekend_Chicago_2025.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Christian_Cage',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Christian Cage',
  image_verified = false
WHERE id = '003c79a9-be5c-411f-9584-8ed5630bf91a'::uuid
  AND name = 'Christian';

-- Khal Drogo — clear incorrect Khaldoon Al Mubarak photo (manual character art still required)
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_INCORRECT: was Khaldoon Al Mubarak — awaiting licensed character image',
  image_verified = false
WHERE id = 'af5b8b9a-cf52-45a6-b702-16b0e13ebe1e'::uuid
  AND name = 'Khal Drogo';

-- Rey (Star Wars) — clear Rey Mysterio mismatch
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_INCORRECT: was Rey Mysterio — awaiting Star Wars character image',
  image_verified = false
WHERE id = 'b32b34d3-88d4-4118-a474-4c47b8dab089'::uuid
  AND name = 'Rey';

-- Finn (Star Wars) — clear Finland flag mismatch
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_INCORRECT: was Flag of Finland — awaiting Star Wars character image',
  image_verified = false
WHERE id = '4f6652f9-a940-431f-9690-404786eaff1e'::uuid
  AND name = 'Finn';

-- Baela Targaryen remains missing until an authorised, correctly matched image is found.
-- id baabe27a-62ed-4791-9d0d-dab76cea0d5c

-- Declan Rice / The Undertaker already resolve to correct Wikipedia identities — left unchanged.
