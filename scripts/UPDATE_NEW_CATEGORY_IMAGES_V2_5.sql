/*
 # UPDATE_NEW_CATEGORY_IMAGES_V2_5.sql
 # Prepared Wikimedia/Wikipedia image candidates for V2.5 categories.
 # Safe re-run: only fills blank image_url. image_verified stays false.
 # Apply AFTER SETUP_NEW_CATEGORIES_V2_5.sql
 # Generated: 2026-12-03T09:46:48.684Z
 */

ALTER TABLE category_items
  ADD COLUMN IF NOT EXISTS image_source_url text,
  ADD COLUMN IF NOT EXISTS image_author text,
  ADD COLUMN IF NOT EXISTS image_licence text,
  ADD COLUMN IF NOT EXISTS image_verified boolean NOT NULL DEFAULT false;

-- marvel-characters / Iron Man
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/4/47/Iron_Man_%28circa_2018%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Iron_Man',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Iron Man',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Iron Man'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Captain America
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/5/53/Captain_America_Civil_War_poster.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Captain_America%3A_Civil_War',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Captain America: Civil War',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Captain America'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Thor
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/d/d8/A_painting_by_Max_Friedrich_Koch_-_Donar-Thor.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Thor',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Thor',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Thor'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Hulk
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/a/aa/Hulk_%28circa_2019%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Hulk',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Hulk',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Hulk'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Black Widow
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/e/e9/Black_Widow_%282021_film%29_poster.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Black_Widow_(2021_film)',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Black Widow (2021 film)',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Black Widow'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Hawkeye
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/7/7a/Hawkeye_%28miniseries%29_logo.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Hawkeye_(miniseries)',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Hawkeye (miniseries)',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Hawkeye'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Spider-Man
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/2/21/Web_of_Spider-Man_Vol_1_129-1.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Spider-Man',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Spider-Man',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Spider-Man'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Doctor Strange
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/4/4f/Doctor_Strange_Vol_4_2_Ross_Variant_Textless.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Doctor_Strange',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Doctor Strange',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Doctor Strange'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Scarlet Witch
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/e/ec/Scarlet_Witch_Various_incarnations_2021.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Scarlet_Witch',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Scarlet Witch',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Scarlet Witch'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Vision
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/d/d5/VisionQuest_logo.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/VisionQuest',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: VisionQuest',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Vision'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Falcon
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/d/df/Eurasian_hobby_%28Falco_subbuteo%29_by_Shantanu_Kuveskar.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Falcon',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Falcon',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Falcon'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Black Panther
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/3/3b/Black_Panther_Wakanda_Forever_poster.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Black_Panther%3A_Wakanda_Forever',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Black Panther: Wakanda Forever',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Black Panther'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Shuri
UPDATE category_items ci
SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/56/Naha_Okinawa_Japan_Shuri-Castle-01.jpg/3840px-Naha_Okinawa_Japan_Shuri-Castle-01.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Shuri_Castle',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Shuri Castle',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Shuri'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Okoye
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/93/Okoye_2026.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Maduka_Okoye',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Maduka Okoye',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Okoye'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Ant-Man
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/6b/Irredeemable_Ant-Man_Vol_1_5_Textless.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Ant-Man',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Ant-Man',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Ant-Man'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Wasp
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/5/59/Vespula_germanica_Richard_Bartz.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Wasp',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Wasp',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Wasp'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Captain Marvel
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/4/4e/Captain_Marvel_%28film%29_poster.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Captain_Marvel_(film)',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Captain Marvel (film)',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Captain Marvel'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Nick Fury
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/7/71/Nick_Fury_I.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Nick_Fury',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Nick Fury',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Nick Fury'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / War Machine
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/e/e6/War_Machine_%28James_Rhodes%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/War_Machine',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: War Machine',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'War Machine'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Star-Lord
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/1/15/ST1.PNG',
  image_source_url = 'https://en.wikipedia.org/wiki/Star-Lord',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Star-Lord',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Star-Lord'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Gamora
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/0/08/Gamora-cover.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Gamora',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Gamora',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Gamora'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Rocket Raccoon
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/1/1b/Rocketraccoon.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Rocket_Raccoon',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Rocket Raccoon',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Rocket Raccoon'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Groot
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/3/3b/Groot.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Groot',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Groot',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Groot'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Nebula
UPDATE category_items ci
SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/75/Trifid_Nebula_by_Deddy_Dayag.jpg/3840px-Trifid_Nebula_by_Deddy_Dayag.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Nebula',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Nebula',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Nebula'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Wolverine
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/8/86/J%C3%A4rv1.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Wolverine',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Wolverine',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Wolverine'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Deadpool
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/c/ca/Deadpool.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Deadpool',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Deadpool',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Deadpool'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Storm
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/e/e3/Cloud_cumulonimbus_at_baltic_sea%281%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Storm',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Storm',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Storm'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Jean Grey
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/8/8c/Jean_Grey_%28Modern%29.webp',
  image_source_url = 'https://en.wikipedia.org/wiki/Jean_Grey',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Jean Grey',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Jean Grey'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Cyclops
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/c/cb/Head_of_a_Cyclops_Colosseum.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Cyclopes',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Cyclopes',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Cyclops'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Professor X
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/a/a8/Professor_X.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Professor_X',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Professor X',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Professor X'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Beast
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/c/c3/Beastie_Boys_2009_%286184423405%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Beastie_Boys',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Beastie Boys',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Beast'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Nightcrawler
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/f/f7/Nightcrawler_%28character%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Nightcrawler_(character)',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Nightcrawler (character)',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Nightcrawler'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Rogue
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/f/f3/Wea00800%2C1.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Rogue_wave',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Rogue wave',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Rogue'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Gambit
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/8/8c/Gambit_incarnations.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Gambit_(Marvel_Comics)',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Gambit (Marvel Comics)',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Gambit'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Mr. Fantastic
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/d/d3/Mister_Fantastic.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Mister_Fantastic',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Mister Fantastic',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Mr. Fantastic'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Invisible Woman
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/e/e4/Invisible_Woman.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Invisible_Woman',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Invisible Woman',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Invisible Woman'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Human Torch
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/c/c7/Human_Torch_%28Johnny_Storm%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Human_Torch',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Human Torch',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Human Torch'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / The Thing
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/e/e3/The_Thing_%281982_film%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/The_Thing_(1982_film)',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: The Thing (1982 film)',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'The Thing'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Silver Surfer
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/3/34/Silver_Surfer.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Silver_Surfer',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Silver Surfer',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Silver Surfer'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Sentry
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/5/57/Sentry_%28Robert_Reynolds%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Sentry_(Robert_Reynolds)',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Sentry (Robert Reynolds)',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Sentry'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Ghost Rider
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/6e/Ghost_Rider_first_issue_cover.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Ghost_Rider',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Ghost Rider',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Ghost Rider'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Moon Knight
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/4/4a/Moon_Knight_%28Marc_Spector%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Moon_Knight',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Moon Knight',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Moon Knight'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Daredevil
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/8/8a/Daredevil_%28TV_series%29_logo.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Daredevil_(TV_series)',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Daredevil (TV series)',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Daredevil'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Punisher
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/c/c8/Punisher_%28circa_2026%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Punisher',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Punisher',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Punisher'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Iron Fist
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/0/00/Iron_Fist_%28Danny_Rand%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Iron_Fist_(character)',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Iron Fist (character)',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Iron Fist'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Shang-Chi
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/62/Shang-Chi_Vol_1_%2C1.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Shang-Chi',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Shang-Chi',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Shang-Chi'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Ms. Marvel
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/8/8a/Generations_Ms._Marvel_%26_Ms._Marvel_Vol_1_1.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Ms._Marvel',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Ms. Marvel',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Ms. Marvel'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / She-Hulk
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/1/14/She-Hulk_Various_incarnations.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/She-Hulk',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: She-Hulk',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'She-Hulk'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Thanos
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/b/b7/Thanos_%28Infobox_image%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Thanos',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Thanos',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Thanos'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Doctor Doom
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/e/e1/Doctor_Doom_%28circa_2019%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Doctor_Doom',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Doctor Doom',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Doctor Doom'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Magneto
UPDATE category_items ci
SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/4e/Magneto-electric_machine-MHS_642-IMG_3851-gradient.jpg/3840px-Magneto-electric_machine-MHS_642-IMG_3851-gradient.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Magneto',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Magneto',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Magneto'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Loki
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/4/40/Processed_SAM_loki.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Loki',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Loki',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Loki'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Venom
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/92/Russell%27s_Viper_venom_on_fang_%283972410998%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Venom',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Venom',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Venom'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Galactus
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/a/a7/Galactus_%282018%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Galactus',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Galactus',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Galactus'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Green Goblin
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/3/35/Green_Goblin_Comic_Art_by_Miguel_Mercado.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Green_Goblin',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Green Goblin',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Green Goblin'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Kingpin
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/5/54/Kingpin_%28Wilson_Grant_Fisk%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Kingpin_(character)',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Kingpin (character)',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Kingpin'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Killmonger
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/e/e6/Black_Panther_Vol4_37.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Erik_Killmonger',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Erik Killmonger',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Killmonger'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Hela
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/9b/Chaos_Company_strikes_back_with_Operation_Viper_Strike_130410-A-PV892-016.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Helmand_Province',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Helmand Province',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Hela'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Kang the Conqueror
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/0/06/Kang_the_Conqueror.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Kang_the_Conqueror',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Kang the Conqueror',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Kang the Conqueror'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-characters / Mystique
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/68/Mystique_%28circa_2020%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Mystique_(character)',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Mystique (character)',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-characters'
  AND ci.name = 'Mystique'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Batman
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/c/c7/Batman_Infobox.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Batman',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Batman',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Batman'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Superman
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/3/35/Supermanflying.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Superman',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Superman',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Superman'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Wonder Woman
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/6b/Wonder_Woman_750.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Wonder_Woman',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Wonder Woman',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Wonder Woman'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / The Flash
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/e/ed/The_Flash_Family.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/The_Flash',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: The Flash',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'The Flash'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Green Lantern
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/8/80/Green_Lantern_Rebirth_6.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Green_Lantern',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Green Lantern',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Green Lantern'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Cyborg
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/e/ea/Serengeti_Cyborg%2C_by_Fanuel_Leul.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Cyborg',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Cyborg',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Cyborg'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Martian Manhunter
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/3/34/Martian_Manhunter_Alex_Ross.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Martian_Manhunter',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Martian Manhunter',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Martian Manhunter'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Nightwing
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/8/8b/Nightwing_Vol_4_137_%282026_Cover_B_David_Nakayama_art.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Nightwing',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Nightwing',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Nightwing'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Red Hood
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/6e/Red_Hood_and_the_Outlaws_Vol_1_1.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Red_Hood_and_the_Outlaws',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Red Hood and the Outlaws',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Red Hood'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Robin (Damian Wayne)
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/b/b7/Robin_Williams_1996_%28cropped%29_2.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Robin_Williams',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Robin Williams',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Robin (Damian Wayne)'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Batgirl
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/3/3a/Batgirls1variant.jpeg',
  image_source_url = 'https://en.wikipedia.org/wiki/Batgirl',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Batgirl',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Batgirl'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Oracle
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/f/fa/John_William_Waterhouse_-_Consulting_the_Oracle_-_Christie%27s.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Oracle',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Oracle',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Oracle'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Catwoman
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/e/e4/Catwoman_Infobox.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Catwoman',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Catwoman',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Catwoman'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Huntress
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/e/e8/Helena_Bertinelli_Huntress_%28Modern%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Huntress_(Helena_Bertinelli)',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Huntress (Helena Bertinelli)',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Huntress'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Shazam
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/d/d5/Billy_Batson%2C_Shazam_Captain_Marvel_%28Modern%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Shazam_(DC_Comics)',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Shazam (DC Comics)',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Shazam'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Doctor Fate
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/f/f1/Doctor_Fate_%28Kent_Nelson%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Doctor_Fate',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Doctor Fate',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Doctor Fate'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Zatanna
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/64/Zatanna_Bring_Down_The_House.jpeg',
  image_source_url = 'https://en.wikipedia.org/wiki/Zatanna',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Zatanna',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Zatanna'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Hawkman
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/3/32/Hawkman_%28DC_Comics%29_001.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Hawkman',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Hawkman',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Hawkman'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Green Arrow
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/61/Green_Arrow_-_Infobox_image.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Green_Arrow',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Green Arrow',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Green Arrow'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Black Canary
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/1/11/Black_Canaries_%28DC_Comics_characters%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Black_Canary',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Black Canary',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Black Canary'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Supergirl
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/e/e1/The_Supergirls.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Supergirl',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Supergirl',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Supergirl'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Superboy
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/3/3d/Superboy_v2_61.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Superboy',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Superboy',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Superboy'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Raven
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/3/31/3782_Common_Raven_in_flight.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Raven',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Raven',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Raven'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Starfire
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/7/7e/Modern_Starfire_Teen_Titans.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Starfire_(Teen_Titans)',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Starfire (Teen Titans)',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Starfire'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Beast Boy
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/0/09/Beast_Boy_%28DC_Rebirth_version%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Beast_Boy',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Beast Boy',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Beast Boy'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Cyborg (Teen Titans)
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/e/ea/Serengeti_Cyborg%2C_by_Fanuel_Leul.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Cyborg',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Cyborg',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Cyborg (Teen Titans)'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Blue Beetle
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/4/49/BlueBeetles.PNG',
  image_source_url = 'https://en.wikipedia.org/wiki/Blue_Beetle',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Blue Beetle',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Blue Beetle'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Plastic Man
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/3/38/PoliceComicNo15.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Plastic_Man',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Plastic Man',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Plastic Man'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Atom
UPDATE category_items ci
SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/23/Helium_atom_QM.svg/960px-Helium_atom_QM.svg.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Atom',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Atom',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Atom'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Firestorm
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/7/7d/View_of_Tillamook_Fire%2C_Oregon_from_airplane_-_NARA_-_299308.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Firestorm',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Firestorm',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Firestorm'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Vixen
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/3/30/Vulpes_vulpes_ssp_fulvus.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Fox',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Fox',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Vixen'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Swamp Thing
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/5/57/Swamp_Thing_%28Alec_Holland%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Swamp_Thing',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Swamp Thing',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Swamp Thing'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Spectre
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/b/b9/Spectre_2015_poster.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Spectre_(2015_film)',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Spectre (2015 film)',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Spectre'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Joker
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/5/5f/Batman_Three_Jokers.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Joker_(character)',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Joker (character)',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Joker'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Harley Quinn
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/c/c9/HarleyQuinn_Various_incarnations.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Harley_Quinn',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Harley Quinn',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Harley Quinn'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Doomsday
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/7/71/Doomsday_%28DC_Comics_character%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Doomsday_(DC_Comics)',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Doomsday (DC Comics)',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Doomsday'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Lex Luthor
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/9/9b/Lex_Luthor_%28comic_book_supervillain%29_infobox_image.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Lex_Luthor',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Lex Luthor',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Lex Luthor'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Black Adam
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/e/e3/Modern_Black_Adam.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Black_Adam',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Black Adam',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Black Adam'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Reverse Flash
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/8/8e/Reverse-Flash_%28Eobard_Thawne%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Eobard_Thawne',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Eobard Thawne',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Reverse Flash'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Bane
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/4/4d/Official_portrait_of_Mamata_Banerjee.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Mamata_Banerjee',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Mamata Banerjee',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Bane'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Scarecrow
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/7/76/Kakashi2.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Scarecrow',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Scarecrow',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Scarecrow'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Two-Face
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/0/02/TwoFaceYearOne.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Two-Face',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Two-Face',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Two-Face'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Penguin
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/0/08/South_Shetland-2016-Deception_Island%E2%80%93Chinstrap_penguin_%28Pygoscelis_antarctica%29_04.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Penguin',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Penguin',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Penguin'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Riddler
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/68/Riddler.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Riddler',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Riddler',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Riddler'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Ra's al Ghul
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/f/f7/Ra%27s_al_Ghul.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Ra''s_al_Ghul',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Ra''s al Ghul',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Ra''s al Ghul'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Talia al Ghul
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/3/3f/Talia_al_Ghul.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Talia_al_Ghul',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Talia al Ghul',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Talia al Ghul'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Mr. Freeze
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/a/a3/Mr._Freeze_%28Victor_Fries%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Mr._Freeze',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Mr. Freeze',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Mr. Freeze'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Sinestro
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/e/e1/Sinestro_%28circa_2011%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Sinestro',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Sinestro',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Sinestro'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Cheetah
UPDATE category_items ci
SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/92/Male_cheetah_facing_left_in_South_Africa.jpg/3840px-Male_cheetah_facing_left_in_South_Africa.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Cheetah',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Cheetah',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Cheetah'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Ares
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/a/a1/%CE%9F_%CE%86%CF%81%CE%B7%CF%82_%28Borghese-%CE%9B%CE%BF%CF%8D%CE%B2%CF%81%CE%BF%CF%85%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Ares',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Ares',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Ares'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Steppenwolf
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/a/aa/Steppenwolf_%281971%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Steppenwolf_(band)',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Steppenwolf (band)',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Steppenwolf'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Amanda Waller
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/8/8e/Amanda_Waller_Suicide_Squad_v5_8.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Amanda_Waller',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Amanda Waller',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Amanda Waller'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Peacemaker
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/a/a0/Peacemaker_%28TV_series%29_logo.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Peacemaker_(TV_series)',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Peacemaker (TV series)',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Peacemaker'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / Bloodsport
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/4/4f/Bloodsport_%28movie_poster%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Bloodsport_(film)',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Bloodsport (film)',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'Bloodsport'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- dc-characters / King Shark
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/2/2e/King_shark.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/King_Shark',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: King Shark',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'dc-characters'
  AND ci.name = 'King Shark'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Iron Man
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/4/47/Iron_Man_%28circa_2018%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Iron_Man',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Iron Man',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Iron Man'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Captain America
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/5/53/Captain_America_Civil_War_poster.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Captain_America%3A_Civil_War',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Captain America: Civil War',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Captain America'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Thor
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/d/d8/A_painting_by_Max_Friedrich_Koch_-_Donar-Thor.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Thor',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Thor',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Thor'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Hulk
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/a/aa/Hulk_%28circa_2019%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Hulk',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Hulk',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Hulk'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Spider-Man
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/2/21/Web_of_Spider-Man_Vol_1_129-1.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Spider-Man',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Spider-Man',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Spider-Man'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Doctor Strange
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/4/4f/Doctor_Strange_Vol_4_2_Ross_Variant_Textless.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Doctor_Strange',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Doctor Strange',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Doctor Strange'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Black Panther
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/3/3b/Black_Panther_Wakanda_Forever_poster.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Black_Panther%3A_Wakanda_Forever',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Black Panther: Wakanda Forever',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Black Panther'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Captain Marvel
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/4/4e/Captain_Marvel_%28film%29_poster.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Captain_Marvel_(film)',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Captain Marvel (film)',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Captain Marvel'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Wolverine
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/8/86/J%C3%A4rv1.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Wolverine',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Wolverine',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Wolverine'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Storm
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/e/e3/Cloud_cumulonimbus_at_baltic_sea%281%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Storm',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Storm',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Storm'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Jean Grey
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/8/8c/Jean_Grey_%28Modern%29.webp',
  image_source_url = 'https://en.wikipedia.org/wiki/Jean_Grey',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Jean Grey',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Jean Grey'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Professor X
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/a/a8/Professor_X.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Professor_X',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Professor X',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Professor X'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Deadpool
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/c/ca/Deadpool.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Deadpool',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Deadpool',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Deadpool'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Star-Lord
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/1/15/ST1.PNG',
  image_source_url = 'https://en.wikipedia.org/wiki/Star-Lord',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Star-Lord',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Star-Lord'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Gamora
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/0/08/Gamora-cover.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Gamora',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Gamora',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Gamora'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Groot
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/3/3b/Groot.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Groot',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Groot',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Groot'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Rocket Raccoon
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/1/1b/Rocketraccoon.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Rocket_Raccoon',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Rocket Raccoon',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Rocket Raccoon'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Ant-Man
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/6b/Irredeemable_Ant-Man_Vol_1_5_Textless.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Ant-Man',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Ant-Man',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Ant-Man'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Wasp
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/5/59/Vespula_germanica_Richard_Bartz.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Wasp',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Wasp',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Wasp'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Scarlet Witch
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/e/ec/Scarlet_Witch_Various_incarnations_2021.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Scarlet_Witch',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Scarlet Witch',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Scarlet Witch'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Vision
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/d/d5/VisionQuest_logo.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/VisionQuest',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: VisionQuest',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Vision'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Black Widow
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/e/e9/Black_Widow_%282021_film%29_poster.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Black_Widow_(2021_film)',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Black Widow (2021 film)',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Black Widow'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Hawkeye
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/7/7a/Hawkeye_%28miniseries%29_logo.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Hawkeye_(miniseries)',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Hawkeye (miniseries)',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Hawkeye'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Shang-Chi
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/62/Shang-Chi_Vol_1_%2C1.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Shang-Chi',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Shang-Chi',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Shang-Chi'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Ms. Marvel
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/8/8a/Generations_Ms._Marvel_%26_Ms._Marvel_Vol_1_1.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Ms._Marvel',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Ms. Marvel',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Ms. Marvel'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / She-Hulk
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/1/14/She-Hulk_Various_incarnations.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/She-Hulk',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: She-Hulk',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'She-Hulk'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Daredevil
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/8/8a/Daredevil_%28TV_series%29_logo.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Daredevil_(TV_series)',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Daredevil (TV series)',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Daredevil'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Ghost Rider
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/6e/Ghost_Rider_first_issue_cover.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Ghost_Rider',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Ghost Rider',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Ghost Rider'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Silver Surfer
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/3/34/Silver_Surfer.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Silver_Surfer',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Silver Surfer',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Silver Surfer'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Mr. Fantastic
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/d/d3/Mister_Fantastic.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Mister_Fantastic',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Mister Fantastic',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Mr. Fantastic'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Invisible Woman
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/e/e4/Invisible_Woman.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Invisible_Woman',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Invisible Woman',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Invisible Woman'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / The Thing
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/e/e3/The_Thing_%281982_film%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/The_Thing_(1982_film)',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: The Thing (1982 film)',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'The Thing'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Batman
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/c/c7/Batman_Infobox.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Batman',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Batman',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Batman'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Superman
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/3/35/Supermanflying.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Superman',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Superman',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Superman'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Wonder Woman
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/6b/Wonder_Woman_750.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Wonder_Woman',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Wonder Woman',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Wonder Woman'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / The Flash
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/e/ed/The_Flash_Family.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/The_Flash',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: The Flash',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'The Flash'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Aquaman
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/9/9d/Aquaman_Rebirth_1.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Aquaman',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Aquaman',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Aquaman'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Green Lantern
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/8/80/Green_Lantern_Rebirth_6.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Green_Lantern',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Green Lantern',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Green Lantern'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Cyborg
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/e/ea/Serengeti_Cyborg%2C_by_Fanuel_Leul.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Cyborg',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Cyborg',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Cyborg'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Nightwing
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/8/8b/Nightwing_Vol_4_137_%282026_Cover_B_David_Nakayama_art.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Nightwing',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Nightwing',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Nightwing'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Batgirl
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/3/3a/Batgirls1variant.jpeg',
  image_source_url = 'https://en.wikipedia.org/wiki/Batgirl',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Batgirl',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Batgirl'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Shazam
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/d/d5/Billy_Batson%2C_Shazam_Captain_Marvel_%28Modern%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Shazam_(DC_Comics)',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Shazam (DC Comics)',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Shazam'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Doctor Fate
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/f/f1/Doctor_Fate_%28Kent_Nelson%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Doctor_Fate',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Doctor Fate',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Doctor Fate'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Zatanna
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/64/Zatanna_Bring_Down_The_House.jpeg',
  image_source_url = 'https://en.wikipedia.org/wiki/Zatanna',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Zatanna',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Zatanna'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Green Arrow
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/61/Green_Arrow_-_Infobox_image.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Green_Arrow',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Green Arrow',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Green Arrow'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Black Canary
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/1/11/Black_Canaries_%28DC_Comics_characters%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Black_Canary',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Black Canary',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Black Canary'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Supergirl
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/e/e1/The_Supergirls.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Supergirl',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Supergirl',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Supergirl'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Martian Manhunter
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/3/34/Martian_Manhunter_Alex_Ross.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Martian_Manhunter',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Martian Manhunter',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Martian Manhunter'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Hawkman
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/3/32/Hawkman_%28DC_Comics%29_001.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Hawkman',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Hawkman',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Hawkman'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Hawkgirl
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/b/bc/The_Hawkgirls_DC_Comics.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Hawkgirl',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Hawkgirl',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Hawkgirl'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Raven
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/3/31/3782_Common_Raven_in_flight.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Raven',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Raven',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Raven'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Starfire
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/7/7e/Modern_Starfire_Teen_Titans.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Starfire_(Teen_Titans)',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Starfire (Teen Titans)',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Starfire'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Beast Boy
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/0/09/Beast_Boy_%28DC_Rebirth_version%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Beast_Boy',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Beast Boy',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Beast Boy'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Blue Beetle
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/4/49/BlueBeetles.PNG',
  image_source_url = 'https://en.wikipedia.org/wiki/Blue_Beetle',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Blue Beetle',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Blue Beetle'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Static
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/1/15/Hyundai_RAM_HY6116AP-10.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Static_random-access_memory',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Static random-access memory',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Static'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Red Hood
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/6e/Red_Hood_and_the_Outlaws_Vol_1_1.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Red_Hood_and_the_Outlaws',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Red Hood and the Outlaws',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Red Hood'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Catwoman
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/e/e4/Catwoman_Infobox.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Catwoman',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Catwoman',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Catwoman'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Swamp Thing
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/5/57/Swamp_Thing_%28Alec_Holland%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Swamp_Thing',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Swamp Thing',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Swamp Thing'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Booster Gold
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/8/86/Booster_Gold_%28circa_1988%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Booster_Gold',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Booster Gold',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Booster Gold'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Plastic Man
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/3/38/PoliceComicNo15.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Plastic_Man',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Plastic Man',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Plastic Man'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Vixen
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/3/30/Vulpes_vulpes_ssp_fulvus.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Fox',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Fox',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Vixen'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Firestorm
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/7/7d/View_of_Tillamook_Fire%2C_Oregon_from_airplane_-_NARA_-_299308.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Firestorm',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Firestorm',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Firestorm'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- marvel-vs-dc-superheroes / Atom
UPDATE category_items ci
SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/23/Helium_atom_QM.svg/960px-Helium_atom_QM.svg.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Atom',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Atom',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'marvel-vs-dc-superheroes'
  AND ci.name = 'Atom'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- world-of-westeros / Jon Snow
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/3/30/Jon_Snow_Season_8.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Jon_Snow_(character)',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Jon Snow (character)',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'world-of-westeros'
  AND ci.name = 'Jon Snow'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- world-of-westeros / Daenerys Targaryen
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/0/0d/Daenerys_Targaryen_with_Dragon-Emilia_Clarke.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Daenerys_Targaryen',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Daenerys Targaryen',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'world-of-westeros'
  AND ci.name = 'Daenerys Targaryen'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- world-of-westeros / Tyrion Lannister
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/5/50/Tyrion_Lannister-Peter_Dinklage.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Tyrion_Lannister',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Tyrion Lannister',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'world-of-westeros'
  AND ci.name = 'Tyrion Lannister'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- world-of-westeros / Jaime Lannister
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/b/b4/Jaime_Lannister-Nikolaj_Coster-Waldau.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Jaime_Lannister',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Jaime Lannister',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'world-of-westeros'
  AND ci.name = 'Jaime Lannister'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- world-of-westeros / Cersei Lannister
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/2/22/Cersei_Lannister_in_Black_Dress_in_Season_5.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Cersei_Lannister',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Cersei Lannister',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'world-of-westeros'
  AND ci.name = 'Cersei Lannister'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- world-of-westeros / Arya Stark
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/3/39/Arya_Stark-Maisie_Williams.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Arya_Stark',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Arya Stark',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'world-of-westeros'
  AND ci.name = 'Arya Stark'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- world-of-westeros / Sansa Stark
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/7/74/SophieTurnerasSansaStark.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Sansa_Stark',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Sansa Stark',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'world-of-westeros'
  AND ci.name = 'Sansa Stark'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- world-of-westeros / Ned Stark
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/5/52/Ned_Stark-Sean_Bean.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Ned_Stark',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Ned Stark',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'world-of-westeros'
  AND ci.name = 'Ned Stark'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- world-of-westeros / Robb Stark
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/c/ce/Robb_Stark-Richard_Madden.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Robb_Stark',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Robb Stark',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'world-of-westeros'
  AND ci.name = 'Robb Stark'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- world-of-westeros / Catelyn Stark
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/3/3c/Michelle_Fairley_Cat_Stark_in_the_Vale.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Catelyn_Stark',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Catelyn Stark',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'world-of-westeros'
  AND ci.name = 'Catelyn Stark'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- world-of-westeros / Bran Stark
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/f/fa/Bran_Stark_-_Isaac_Hempstead-Wright.jpeg',
  image_source_url = 'https://en.wikipedia.org/wiki/Bran_Stark',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Bran Stark',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'world-of-westeros'
  AND ci.name = 'Bran Stark'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- world-of-westeros / Robert Baratheon
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/0/06/Robert_Baratheon_Profile_Mark_Addy.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Robert_Baratheon',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Robert Baratheon',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'world-of-westeros'
  AND ci.name = 'Robert Baratheon'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- world-of-westeros / Stannis Baratheon
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/0/0f/King_Stannis_Baratheon_Profile_Picture_Down_Facing.jpeg',
  image_source_url = 'https://en.wikipedia.org/wiki/Stannis_Baratheon',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Stannis Baratheon',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'world-of-westeros'
  AND ci.name = 'Stannis Baratheon'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- world-of-westeros / Renly Baratheon
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/a/a9/Renly_Baratheon_Profile_Gethin_Anthony.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Renly_Baratheon',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Renly Baratheon',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'world-of-westeros'
  AND ci.name = 'Renly Baratheon'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- world-of-westeros / Oberyn Martell
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/a/ac/Oberyn_Martell-Pedro_Pascal.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Oberyn_Martell',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Oberyn Martell',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'world-of-westeros'
  AND ci.name = 'Oberyn Martell'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- world-of-westeros / Tywin Lannister
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/b/b9/Tywin_Lannister_Profile_Charles_Dance.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Tywin_Lannister',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Tywin Lannister',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'world-of-westeros'
  AND ci.name = 'Tywin Lannister'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- world-of-westeros / The Mountain
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/d/d8/Gregor_Clegane-The_Mountain-Haf%C3%BE%C3%B3r_J%C3%BAl%C3%ADus_Bj%C3%B6rnsson.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Gregor_Clegane',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Gregor Clegane',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'world-of-westeros'
  AND ci.name = 'The Mountain'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- world-of-westeros / Brienne of Tarth
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/9/93/Brienne_of_Tarth-Gwendoline_Christie.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Brienne_of_Tarth',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Brienne of Tarth',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'world-of-westeros'
  AND ci.name = 'Brienne of Tarth'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- world-of-westeros / The Night King
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/c/c6/The_Night_King_at_Hardhome.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Night_King',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Night King',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'world-of-westeros'
  AND ci.name = 'The Night King'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- world-of-westeros / Khal Drogo
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/5/5b/Khaldoon_Al_Mubarak_-_The_White_House_-_54410779860_%28cropped%29_2.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Khaldoon_Al_Mubarak',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Khaldoon Al Mubarak',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'world-of-westeros'
  AND ci.name = 'Khal Drogo'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- world-of-westeros / Jorah Mormont
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/93/Ian_glen.JPG',
  image_source_url = 'https://en.wikipedia.org/wiki/Jorah_Mormont',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Jorah Mormont',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'world-of-westeros'
  AND ci.name = 'Jorah Mormont'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- world-of-westeros / Samwell Tarly
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/4/4d/Samwell_Tarly-John_Bradley.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Samwell_Tarly',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Samwell Tarly',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'world-of-westeros'
  AND ci.name = 'Samwell Tarly'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- world-of-westeros / Margaery Tyrell
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/3/37/Margaery_Tyrell_in_the_Gardens.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Margaery_Tyrell',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Margaery Tyrell',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'world-of-westeros'
  AND ci.name = 'Margaery Tyrell'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- world-of-westeros / Olenna Tyrell
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/d/da/Olenna_Tyrell-Diana_Rigg.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Olenna_Tyrell',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Olenna Tyrell',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'world-of-westeros'
  AND ci.name = 'Olenna Tyrell'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- world-of-westeros / Petyr Baelish
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/d/d5/Aidan_Gillen_playing_Petyr_Baelish.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Petyr_Baelish',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Petyr Baelish',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'world-of-westeros'
  AND ci.name = 'Petyr Baelish'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- world-of-westeros / Varys
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/0/01/Varys-Conleth_Hill.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Varys',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Varys',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'world-of-westeros'
  AND ci.name = 'Varys'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- world-of-westeros / Melisandre
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/8/80/Melisandre-Carice_van_Houten.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Melisandre',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Melisandre',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'world-of-westeros'
  AND ci.name = 'Melisandre'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- world-of-westeros / Davos Seaworth
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/9/98/Davos_Seaworth_Sitting_Liam_Cunningham.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Davos_Seaworth',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Davos Seaworth',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'world-of-westeros'
  AND ci.name = 'Davos Seaworth'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- world-of-westeros / Tormund Giantsbane
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/2/29/Tormund_Giantsbane_Profile_Kristopher_Hivju.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Tormund_Giantsbane',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Tormund Giantsbane',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'world-of-westeros'
  AND ci.name = 'Tormund Giantsbane'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- world-of-westeros / Ygritte
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/8/86/Yorite_Konoha_wa_Kurenai_ni_cover.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Yorite_Konoha_wa_Kurenai_ni',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Yorite Konoha wa Kurenai ni',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'world-of-westeros'
  AND ci.name = 'Ygritte'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- world-of-westeros / Theon Greyjoy
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/5/51/Theon_Greyjoy-Alfie_Allen.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Theon_Greyjoy',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Theon Greyjoy',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'world-of-westeros'
  AND ci.name = 'Theon Greyjoy'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- world-of-westeros / Joffrey Baratheon
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/b/bd/Joffrey_Baratheon-Jack_Gleeson.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Joffrey_Baratheon',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Joffrey Baratheon',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'world-of-westeros'
  AND ci.name = 'Joffrey Baratheon'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- world-of-westeros / Daemon Targaryen
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/7/76/Daemon_Targaryen.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Daemon_Targaryen',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Daemon Targaryen',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'world-of-westeros'
  AND ci.name = 'Daemon Targaryen'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- world-of-westeros / Rhaenyra Targaryen
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/f/fa/Rhaenyra_Targaryen.webp',
  image_source_url = 'https://en.wikipedia.org/wiki/Rhaenyra_Targaryen',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Rhaenyra Targaryen',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'world-of-westeros'
  AND ci.name = 'Rhaenyra Targaryen'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- world-of-westeros / Aegon II Targaryen
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/f/f6/The_Princess_and_the_Queen.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/The_Princess_and_the_Queen',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: The Princess and the Queen',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'world-of-westeros'
  AND ci.name = 'Aegon II Targaryen'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- world-of-westeros / Alicent Hightower
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/8/81/Alicent_Hightower.webp',
  image_source_url = 'https://en.wikipedia.org/wiki/Alicent_Hightower',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Alicent Hightower',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'world-of-westeros'
  AND ci.name = 'Alicent Hightower'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- world-of-westeros / Viserys I Targaryen
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/e/ea/Viserys_Targaryen.webp',
  image_source_url = 'https://en.wikipedia.org/wiki/Viserys_I_Targaryen',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Viserys I Targaryen',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'world-of-westeros'
  AND ci.name = 'Viserys I Targaryen'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- world-of-westeros / Criston Cole
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/b/b5/Criston_Cole.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Criston_Cole',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Criston Cole',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'world-of-westeros'
  AND ci.name = 'Criston Cole'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- world-of-westeros / Corlys Velaryon
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/f/fe/Corlys_Velaryon.webp',
  image_source_url = 'https://en.wikipedia.org/wiki/Corlys_Velaryon',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Corlys Velaryon',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'world-of-westeros'
  AND ci.name = 'Corlys Velaryon'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- world-of-westeros / Helaena Targaryen
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/f/f6/The_Princess_and_the_Queen.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/The_Princess_and_the_Queen',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: The Princess and the Queen',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'world-of-westeros'
  AND ci.name = 'Helaena Targaryen'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- world-of-westeros / Jacaerys Velaryon
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/c/c9/Jacaerys_Velaryon.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Jacaerys_Velaryon',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Jacaerys Velaryon',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'world-of-westeros'
  AND ci.name = 'Jacaerys Velaryon'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- world-of-westeros / Rhaena Targaryen (HOTD)
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/f/fa/Rhaenyra_Targaryen.webp',
  image_source_url = 'https://en.wikipedia.org/wiki/Rhaenyra_Targaryen',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Rhaenyra Targaryen',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'world-of-westeros'
  AND ci.name = 'Rhaena Targaryen (HOTD)'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- world-of-westeros / Mysaria
UPDATE category_items ci
SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/dc/%CE%9C%CF%85%CF%83%CF%84%CF%81%CE%AC%CF%82%2C_Mystras.jpg/3840px-%CE%9C%CF%85%CF%83%CF%84%CF%81%CE%AC%CF%82%2C_Mystras.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Mystras',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Mystras',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'world-of-westeros'
  AND ci.name = 'Mysaria'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- world-of-westeros / Egg (Aegon V Targaryen)
UPDATE category_items ci
SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/54/Adolphe_Millot_oeufs-fixed.jpg/3840px-Adolphe_Millot_oeufs-fixed.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Egg',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Egg',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'world-of-westeros'
  AND ci.name = 'Egg (Aegon V Targaryen)'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- world-of-westeros / Daeron Targaryen (AKOTSK)
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/c/ca/A_Knight_of_the_Seven_Kingdoms_cover.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Tales_of_Dunk_and_Egg',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Tales of Dunk and Egg',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'world-of-westeros'
  AND ci.name = 'Daeron Targaryen (AKOTSK)'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- star-wars-characters / Darth Vader
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/0/0b/Darth_Vader_in_The_Empire_Strikes_Back.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Darth_Vader',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Darth Vader',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'star-wars-characters'
  AND ci.name = 'Darth Vader'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- star-wars-characters / Luke Skywalker
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/6/67/Luke_Skywalker_-_Welcome_Banner_%28Cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Luke_Skywalker',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Luke Skywalker',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'star-wars-characters'
  AND ci.name = 'Luke Skywalker'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- star-wars-characters / Chewbacca
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/f/f1/Chewbacca.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Chewbacca',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Chewbacca',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'star-wars-characters'
  AND ci.name = 'Chewbacca'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- star-wars-characters / Obi-Wan Kenobi
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/3/32/Ben_Kenobi.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Obi-Wan_Kenobi',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Obi-Wan Kenobi',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'star-wars-characters'
  AND ci.name = 'Obi-Wan Kenobi'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- star-wars-characters / Yoda
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/9/9b/Yoda_Empire_Strikes_Back.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Yoda',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Yoda',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'star-wars-characters'
  AND ci.name = 'Yoda'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- star-wars-characters / Darth Sidious
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/8/8f/Emperor_RotJ.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Palpatine',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Palpatine',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'star-wars-characters'
  AND ci.name = 'Darth Sidious'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- star-wars-characters / Darth Maul
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/b/bb/MaulStarWars.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Darth_Maul',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Darth Maul',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'star-wars-characters'
  AND ci.name = 'Darth Maul'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- star-wars-characters / Count Dooku
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/5/58/Count_Dooku_%28Christopher_Lee%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Count_Dooku',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Count Dooku',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'star-wars-characters'
  AND ci.name = 'Count Dooku'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- star-wars-characters / Mace Windu
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/b/bf/Mace_Windu.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Mace_Windu',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Mace Windu',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'star-wars-characters'
  AND ci.name = 'Mace Windu'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- star-wars-characters / Qui-Gon Jinn
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/a/ad/Qui-Gon_Jinn.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Qui-Gon_Jinn',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Qui-Gon Jinn',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'star-wars-characters'
  AND ci.name = 'Qui-Gon Jinn'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- star-wars-characters / Padmé Amidala
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/e/ee/Amidala.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Padm%C3%A9_Amidala',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Padmé Amidala',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'star-wars-characters'
  AND ci.name = 'Padmé Amidala'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- star-wars-characters / Ahsoka Tano
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/d/d7/Ahsoka_Tano.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Ahsoka_Tano',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Ahsoka Tano',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'star-wars-characters'
  AND ci.name = 'Ahsoka Tano'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- star-wars-characters / Jango Fett
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/7/7c/Jango_Fett_Attack_of_the_Clones.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Jango_Fett',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Jango Fett',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'star-wars-characters'
  AND ci.name = 'Jango Fett'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- star-wars-characters / Boba Fett
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/3/3e/FettbobaJB.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Boba_Fett',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Boba Fett',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'star-wars-characters'
  AND ci.name = 'Boba Fett'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- star-wars-characters / Din Djarin
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/a/a1/TheMandalorian.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Mandalorian_(character)',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Mandalorian (character)',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'star-wars-characters'
  AND ci.name = 'Din Djarin'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- star-wars-characters / Grogu
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/a/a0/Grogu_%28Star_Wars%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Grogu',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Grogu',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'star-wars-characters'
  AND ci.name = 'Grogu'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- star-wars-characters / Bo-Katan Kryze
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/c/c8/Bo-katan_Kryze.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Bo-Katan_Kryze',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Bo-Katan Kryze',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'star-wars-characters'
  AND ci.name = 'Bo-Katan Kryze'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- star-wars-characters / Cara Dune
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/64/Cara_Dune_Star_Wars.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Cara_Dune',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Cara Dune',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'star-wars-characters'
  AND ci.name = 'Cara Dune'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- star-wars-characters / Greef Karga
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/1/14/Greef_Karga_Star_Wars.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Greef_Karga',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Greef Karga',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'star-wars-characters'
  AND ci.name = 'Greef Karga'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- star-wars-characters / Moff Gideon
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/d/d8/Moff_Gideon_Star_Wars.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Moff_Gideon',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Moff Gideon',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'star-wars-characters'
  AND ci.name = 'Moff Gideon'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- star-wars-characters / Grand Admiral Thrawn
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/d/d3/Grand_Admiral_Thrawn.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Grand_Admiral_Thrawn',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Grand Admiral Thrawn',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'star-wars-characters'
  AND ci.name = 'Grand Admiral Thrawn'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- star-wars-characters / Ezra Bridger
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/0/02/Ezra_Bridger_%28Star_Wars_Rebels%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Ezra_Bridger',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Ezra Bridger',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'star-wars-characters'
  AND ci.name = 'Ezra Bridger'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- star-wars-characters / Kanan Jarrus
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/3/3e/Kanan_Jarrus.jpeg',
  image_source_url = 'https://en.wikipedia.org/wiki/Kanan_Jarrus',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Kanan Jarrus',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'star-wars-characters'
  AND ci.name = 'Kanan Jarrus'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- star-wars-characters / Hera Syndulla
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/c/c3/Hera_Syndulla.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Hera_Syndulla',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Hera Syndulla',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'star-wars-characters'
  AND ci.name = 'Hera Syndulla'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- star-wars-characters / Sabine Wren
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/e/e5/Sabine_Wren_Rendr_series_4.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Sabine_Wren',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Sabine Wren',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'star-wars-characters'
  AND ci.name = 'Sabine Wren'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- star-wars-characters / Jyn Erso
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/9/9d/Felicity_Jones_as_Jyn_Erso_%282016%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Jyn_Erso',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Jyn Erso',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'star-wars-characters'
  AND ci.name = 'Jyn Erso'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- star-wars-characters / K-2SO
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/2/29/Alan_Tudyk_as_K-2SO-Rogue_One_%282016%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/K-2SO',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: K-2SO',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'star-wars-characters'
  AND ci.name = 'K-2SO'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- star-wars-characters / Chirrut Îmwe
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/f/f8/GuardiansoftheWhills.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Guardians_of_the_Whills',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Guardians of the Whills',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'star-wars-characters'
  AND ci.name = 'Chirrut Îmwe'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- star-wars-characters / Baze Malbus
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/f/f8/GuardiansoftheWhills.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Guardians_of_the_Whills',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Guardians of the Whills',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'star-wars-characters'
  AND ci.name = 'Baze Malbus'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- star-wars-characters / Director Krennic
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/a/ad/Ben_Mendelsohn_as_Orson_Krennic-Rogue_One_%282016%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Orson_Krennic',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Orson Krennic',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'star-wars-characters'
  AND ci.name = 'Director Krennic'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- star-wars-characters / Rey
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/1/19/Rey_Mysterio_at_San_Diego_Comic_Con_2026_%283x4_cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Rey_Mysterio',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Rey Mysterio',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'star-wars-characters'
  AND ci.name = 'Rey'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- star-wars-characters / Kylo Ren
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/3/34/Kylo_Ren.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Kylo_Ren',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Kylo Ren',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'star-wars-characters'
  AND ci.name = 'Kylo Ren'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- star-wars-characters / Finn
UPDATE category_items ci
SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/bc/Flag_of_Finland.svg/1920px-Flag_of_Finland.svg.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Finland',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Finland',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'star-wars-characters'
  AND ci.name = 'Finn'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- star-wars-characters / Poe Dameron
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/0/0b/Poe_Dameron-Force_Awakens_%282015%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Poe_Dameron',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Poe Dameron',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'star-wars-characters'
  AND ci.name = 'Poe Dameron'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- star-wars-characters / C-3PO
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/3/36/Kellogg_World_Headquarters_%28battlecreekcvb%29_001.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Kellogg''s',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Kellogg''s',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'star-wars-characters'
  AND ci.name = 'C-3PO'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- star-wars-characters / Lando Calrissian
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/c/cb/Lando6-2.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Lando_Calrissian',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Lando Calrissian',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'star-wars-characters'
  AND ci.name = 'Lando Calrissian'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- star-wars-characters / Admiral Ackbar
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/6e/AckbarStanding.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Admiral_Ackbar',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Admiral Ackbar',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'star-wars-characters'
  AND ci.name = 'Admiral Ackbar'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- star-wars-characters / Mon Mothma
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/b/bf/Mon_Mothma-Genevieve_O%27Reilly_%28Andor_2022%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Mon_Mothma',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Mon Mothma',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'star-wars-characters'
  AND ci.name = 'Mon Mothma'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- star-wars-characters / Saw Gerrera
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/0/02/Saw_Gerrera.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Saw_Gerrera',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Saw Gerrera',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'star-wars-characters'
  AND ci.name = 'Saw Gerrera'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- star-wars-characters / Asajj Ventress
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/1/18/Asajj_Ventress_CW.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Asajj_Ventress',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Asajj Ventress',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'star-wars-characters'
  AND ci.name = 'Asajj Ventress'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- star-wars-characters / Cad Bane
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/9/9a/Cad_Bane_Star_Wars.jpeg',
  image_source_url = 'https://en.wikipedia.org/wiki/Cad_Bane',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Cad Bane',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'star-wars-characters'
  AND ci.name = 'Cad Bane'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- star-wars-characters / Savage Opress
UPDATE category_items ci
SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/39/Sith_Emblem_%28Star_Wars%29.svg/960px-Sith_Emblem_%28Star_Wars%29.svg.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Sith',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Sith',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'star-wars-characters'
  AND ci.name = 'Savage Opress'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- star-wars-characters / Shaak Ti
UPDATE category_items ci
SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b8/Qianling_Mausoleum_25_2013-08.JPG/3840px-Qianling_Mausoleum_25_2013-08.JPG',
  image_source_url = 'https://en.wikipedia.org/wiki/Shaanxi',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Shaanxi',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'star-wars-characters'
  AND ci.name = 'Shaak Ti'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- star-wars-characters / HK-47
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/5/59/HK-47-posing.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/HK-47',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: HK-47',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'star-wars-characters'
  AND ci.name = 'HK-47'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- star-wars-characters / Grand Moff Tarkin
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/5/5a/Grand_Moff_Tarkin.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Grand_Moff_Tarkin',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Grand Moff Tarkin',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'star-wars-characters'
  AND ci.name = 'Grand Moff Tarkin'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- star-wars-characters / IG-11
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/7/74/IG-11_Star_Wars_transparent.png',
  image_source_url = 'https://en.wikipedia.org/wiki/IG-11',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: IG-11',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'star-wars-characters'
  AND ci.name = 'IG-11'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- star-wars-characters / The Armorer
UPDATE category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/f/f3/The_Armorer_Star_Wars.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/The_Armorer',
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: The Armorer',
  image_verified = false
FROM categories c
WHERE ci.category_id = c.id
  AND c.slug = 'star-wars-characters'
  AND ci.name = 'The Armorer'
  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');

-- Prepared: 270/330. Still unmatched: 60