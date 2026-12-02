/*
 # UPDATE_CATEGORY_IMAGES_V2_2.sql
 # Prepared image URL candidates (Wikipedia Commons-backed + Commons search).
 # Execution order: 1) SETUP_ARENA_V2_2.sql  2) this file
 # image_verified remains false — review fictional/character matches carefully.
 # Generated: 2026-12-02T13:38:08.382Z
 */

-- Ensure attribution columns exist (safe if already applied in V2.1)
ALTER TABLE category_items
  ADD COLUMN IF NOT EXISTS image_source_url text,
  ADD COLUMN IF NOT EXISTS image_author text,
  ADD COLUMN IF NOT EXISTS image_licence text,
  ADD COLUMN IF NOT EXISTS image_verified boolean NOT NULL DEFAULT false;

-- premier-league-players / Adam Wharton
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/b/b6/Fredrikstad_Fotballklubb_v_Crystal_Palace_FC%2C_28_August_2025_B06_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Adam_Wharton',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Adam Wharton',
  image_verified = false
WHERE id = '7f67cd7c-f255-414b-a354-dd7f0cf42fa2' AND (image_url IS NULL OR btrim(image_url) = '');

-- premier-league-players / Alexander Isak
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/3/32/Alexander_Isak_-_Sweden_-_Greece21_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Alexander_Isak',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Alexander Isak',
  image_verified = false
WHERE id = 'a65f338b-3b25-4d29-8dda-073224a02bc9' AND (image_url IS NULL OR btrim(image_url) = '');

-- premier-league-players / Alisson Becker
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/4/4f/Alisson_Becker_Brazil_V_Morocco_13_June_2026-117_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Alisson_Becker',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Alisson Becker',
  image_verified = false
WHERE id = 'e09223ee-474e-4df1-a303-f3bc66e37dbb' AND (image_url IS NULL OR btrim(image_url) = '');

-- premier-league-players / Andrey Santos
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/2/23/Santos_asse_rcsa_2425.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Andrey_Santos',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Andrey Santos',
  image_verified = false
WHERE id = 'b49c9eff-0780-416e-be07-4aeb93163609' AND (image_url IS NULL OR btrim(image_url) = '');

-- premier-league-players / Antoine Semenyo
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/5/51/Antoine_Semenyo_England_v_Ghana_23_June_2026-209_%28cropped2%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Antoine_Semenyo',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Antoine Semenyo',
  image_verified = false
WHERE id = 'ca3c8110-430e-4ed5-9cc2-b771533ffc91' AND (image_url IS NULL OR btrim(image_url) = '');

-- premier-league-players / Antonee Robinson
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/3/3a/Antonee_Robinson_Australia_v_USA_19_June_2026-24_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Antonee_Robinson',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Antonee Robinson',
  image_verified = false
WHERE id = '0422235d-9682-4136-b757-9f96bda698fe' AND (image_url IS NULL OR btrim(image_url) = '');

-- premier-league-players / Bernd Leno
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/2/29/Bernd_Leno_24052026_%282%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Bernd_Leno',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Bernd Leno',
  image_verified = false
WHERE id = 'f637047b-c61b-4206-ae76-0e6307cc06e9' AND (image_url IS NULL OR btrim(image_url) = '');

-- premier-league-players / Bruno Fernandes
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/c/c7/Bruno_Fernandes_USMNT_v_Portugal_Mar_31_2026-27_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Bruno_Fernandes',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Bruno Fernandes',
  image_verified = false
WHERE id = '60ff78b9-0b65-4b47-8d5c-5ba3956c66ee' AND (image_url IS NULL OR btrim(image_url) = '');

-- premier-league-players / Bryan Mbeumo
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/7/78/Bryan_Mbeumo_00-02-31.18.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Bryan_Mbeumo',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Bryan Mbeumo',
  image_verified = false
WHERE id = '8db15f0d-61b8-470e-acd2-ed3fa732fa7f' AND (image_url IS NULL OR btrim(image_url) = '');

-- premier-league-players / Bukayo Saka
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/2/2f/Bukayo_Saka_England_v_Ghana_23_June_2026-057_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Bukayo_Saka',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Bukayo Saka',
  image_verified = false
WHERE id = '89d939eb-880a-4607-9437-029f885eb584' AND (image_url IS NULL OR btrim(image_url) = '');

-- premier-league-players / Cole Palmer
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/f/fb/Cole_Palmer_2025_FIFA_Club_World_Cup_Final.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Cole_Palmer',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Cole Palmer',
  image_verified = false
WHERE id = 'f5be3d08-8df2-4d6d-ba38-a6009968f6a6' AND (image_url IS NULL OR btrim(image_url) = '');

-- premier-league-players / Dean Huijsen
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/d/d6/Dean_Huijsen_2024.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Dean_Huijsen',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Dean Huijsen',
  image_verified = false
WHERE id = 'f5b6b1d2-7f8d-444b-8ec9-260483980029' AND (image_url IS NULL OR btrim(image_url) = '');

-- premier-league-players / Dominic Solanke
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/d/d0/Dominic_Solanke_at_Avatar_fire_and_ash_premiere_London_2025.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Dominic_Solanke',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Dominic Solanke',
  image_verified = false
WHERE id = 'f55a45b7-33be-4f29-8d70-7a694405a1d2' AND (image_url IS NULL OR btrim(image_url) = '');

-- premier-league-players / Elliot Anderson
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/5/52/Elliot_Anderson_England_v_Ghana_23_June_2026-059_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Elliot_Anderson',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Elliot Anderson',
  image_verified = false
WHERE id = '5c44ffe4-259d-40a3-8c27-bfdc1c633beb' AND (image_url IS NULL OR btrim(image_url) = '');

-- premier-league-players / Erling Haaland
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/b/ba/Erling_Haaland_France_v_Norway_26_June_26-008.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Erling_Haaland',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Erling Haaland',
  image_verified = false
WHERE id = '45944b6c-75ea-4db2-aae2-f178789e2b64' AND (image_url IS NULL OR btrim(image_url) = '');

-- premier-league-players / Ezri Konsa
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/c/c7/Ezri_Konsa_England_v_Panama_27_June_26-259_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Ezri_Konsa',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Ezri Konsa',
  image_verified = false
WHERE id = '9832d5a9-9e23-4a86-bb4d-4c06bccbc489' AND (image_url IS NULL OR btrim(image_url) = '');

-- premier-league-players / Gabriel Magalhães
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/8/8e/Gabriel_Magalhaes_Brazil_V_Morocco_13_June_2026-132_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Gabriel_Magalh%C3%A3es',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Gabriel Magalhães',
  image_verified = false
WHERE id = '55c0e480-0cbc-439a-b5e8-7f36ada86802' AND (image_url IS NULL OR btrim(image_url) = '');

-- premier-league-players / James Maddison
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/92/James_Maddison_pre-match_training_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/James_Maddison',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: James Maddison',
  image_verified = false
WHERE id = '09eb1ee0-1f7e-4060-8705-e8e08474d2fe' AND (image_url IS NULL OR btrim(image_url) = '');

-- premier-league-players / João Pedro
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/1/1d/Jo%C3%A3o_Pedro%2C_2025_FIFA_Club_World_Cup_final_%2854654843615%29.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Jo%C3%A3o_Pedro,_2025_FIFA_Club_World_Cup_final_(54654843615).jpg',
  image_author = 'DHSgov',
  image_licence = 'Public domain',
  image_attribution = 'DHSgov · Public domain',
  image_verified = false
WHERE id = '9a96a1c7-b05b-4b2c-81b2-dbb6178d6bb8' AND (image_url IS NULL OR btrim(image_url) = '');

-- premier-league-players / Kaoru Mitoma
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/6/65/Kaoru_Mitoma_2026.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Kaoru_Mitoma',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Kaoru Mitoma',
  image_verified = false
WHERE id = '6df49dff-375a-4d45-ace7-12d44c95c841' AND (image_url IS NULL OR btrim(image_url) = '');

-- premier-league-players / Kevin De Bruyne
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/4/40/Kevin_De_Bruyne_USMNT_v_Belgium_Mar_28_2026-64_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Kevin_De_Bruyne',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Kevin De Bruyne',
  image_verified = false
WHERE id = '2085a657-2462-4c7e-a455-f5cf6ee894d5' AND (image_url IS NULL OR btrim(image_url) = '');

-- premier-league-players / Marcus Rashford
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/5/54/Marcus_Rashford_England_v_Ghana_23_June_2026-073.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Marcus_Rashford',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Marcus Rashford',
  image_verified = false
WHERE id = 'a03ae355-0a99-4775-a5da-237502a55ccb' AND (image_url IS NULL OR btrim(image_url) = '');

-- premier-league-players / Martin Ødegaard
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/1/13/Martin_Odegaard_France_v_Norway_26_June_26-014.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Martin_%C3%98degaard',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Martin Ødegaard',
  image_verified = false
WHERE id = 'eb310d64-1afe-4a7f-9dff-d0ee6fa3ae6e' AND (image_url IS NULL OR btrim(image_url) = '');

-- premier-league-players / Mohamed Salah
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/a/a6/Mohamed_Salah_Argentina_v_Egypt_7_July_2026-163_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Mohamed_Salah',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Mohamed Salah',
  image_verified = false
WHERE id = '6ce635b9-adbf-423b-9882-65f2bd2557ad' AND (image_url IS NULL OR btrim(image_url) = '');

-- premier-league-players / Morgan Gibbs-White
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/61/Morgan_Gibbs-White_-_Nottingham_Forest_-_2025.jpg/1280px-Morgan_Gibbs-White_-_Nottingham_Forest_-_2025.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Morgan_Gibbs-White',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Morgan Gibbs-White',
  image_verified = false
WHERE id = 'bbe4ba9d-f313-4308-8fae-5a41f36cbba3' AND (image_url IS NULL OR btrim(image_url) = '');

-- premier-league-players / Ollie Watkins
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/4/4a/Ollie_Watkins_England_v_Ghana_23_June_2026-035.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Ollie_Watkins',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Ollie Watkins',
  image_verified = false
WHERE id = 'bca21ad9-051e-460c-85f3-e5c88d3b743a' AND (image_url IS NULL OR btrim(image_url) = '');

-- premier-league-players / Phil Foden
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/5/53/2023-10-04_Fu%C3%9Fball%2C_M%C3%A4nner%2C_UEFA_Champions_League%2C_RB_Leipzig_-_Manchester_City_FC_1DX_2613%2C_Phil_Foden.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Phil_Foden',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Phil Foden',
  image_verified = false
WHERE id = '641f3fb7-1866-46a6-935e-5b5c77d13b86' AND (image_url IS NULL OR btrim(image_url) = '');

-- premier-league-players / Rodri
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/7/7a/Rodri_Argentina_v_Spain_19_July_2026-187_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Rodri',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Rodri',
  image_verified = false
WHERE id = '1068db47-0090-4220-9713-d38e013391d1' AND (image_url IS NULL OR btrim(image_url) = '');

-- premier-league-players / Son Heung-min
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/b/b0/BFA_2023_-2_Heung-Min_Son_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Son_Heung-min',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Son Heung-min',
  image_verified = false
WHERE id = '4b17ad17-5280-49ef-9aaf-2f2b9c2daa17' AND (image_url IS NULL OR btrim(image_url) = '');

-- premier-league-players / Virgil van Dijk
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/5/5d/20160604_AUT_NED_8876_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Virgil_van_Dijk',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Virgil van Dijk',
  image_verified = false
WHERE id = '57c7a9f8-8d4c-41fc-a355-14cf0d7a25b1' AND (image_url IS NULL OR btrim(image_url) = '');

-- premier-league-players / William Saliba
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/0/06/William_Saliba_France_v_Paraguay_4_July_2026-183.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/William_Saliba',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: William Saliba',
  image_verified = false
WHERE id = 'ef9e3409-9856-486c-98c7-a33c21006c7b' AND (image_url IS NULL OR btrim(image_url) = '');

-- greatest-footballers / Alfredo Di Stéfano
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/6/67/Alfredo_Di_Stefano_River_Plate.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Alfredo_Di_St%C3%A9fano',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Alfredo Di Stéfano',
  image_verified = false
WHERE id = '1d2db142-4f0c-4621-86c7-b1895e889dfd' AND (image_url IS NULL OR btrim(image_url) = '');

-- greatest-footballers / Andrés Iniesta
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/a/ac/Andr%C3%A9s_Iniesta_Argentina_v_Spain_19_July_2026-034_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Andr%C3%A9s_Iniesta',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Andrés Iniesta',
  image_verified = false
WHERE id = '4cd52d2c-0d61-4d01-84c3-01667ffefd0d' AND (image_url IS NULL OR btrim(image_url) = '');

-- greatest-footballers / Bobby Charlton
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/0/09/LondonHouseAmsterdam1966_Bobby_Charlton.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Bobby_Charlton',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Bobby Charlton',
  image_verified = false
WHERE id = '791fea69-72ad-4fa6-b488-014a1b189591' AND (image_url IS NULL OR btrim(image_url) = '');

-- greatest-footballers / Cafu
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/6/64/Cafu_-_26.02.2026_-_Cerim%C3%B4nia_de_apresenta%C3%A7%C3%A3o_das_ta%C3%A7as_da_Copa_do_Mundo_de_2026.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Cafu',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Cafu',
  image_verified = false
WHERE id = '75032918-1848-42fa-ab70-1a3bb856cab7' AND (image_url IS NULL OR btrim(image_url) = '');

-- greatest-footballers / Cristiano Ronaldo
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/2/26/Cristiano_Ronaldo_Croatia_v_Portugal_2_July_2026-075_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Cristiano_Ronaldo',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Cristiano Ronaldo',
  image_verified = false
WHERE id = '7c5fb82e-37f8-402b-b160-8ec55957b424' AND (image_url IS NULL OR btrim(image_url) = '');

-- greatest-footballers / Diego Maradona
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/4/48/Argentina_celebrando_copa_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Diego_Maradona',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Diego Maradona',
  image_verified = false
WHERE id = '454aed7a-080a-45b4-b696-0ef1075b338e' AND (image_url IS NULL OR btrim(image_url) = '');

-- greatest-footballers / Eusébio
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/5/55/Eusebio_en_1973.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Eus%C3%A9bio',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Eusébio',
  image_verified = false
WHERE id = 'dda59482-ed36-431a-a57d-a9eb5e87da05' AND (image_url IS NULL OR btrim(image_url) = '');

-- greatest-footballers / Fabio Cannavaro
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/0/09/Fabio_Cannavaro_2011.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Fabio_Cannavaro',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Fabio Cannavaro',
  image_verified = false
WHERE id = 'ee77f64d-a704-491a-acfe-4135448a0645' AND (image_url IS NULL OR btrim(image_url) = '');

-- greatest-footballers / Ferenc Puskás
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/93/Ferenc_Puskas_en_1965.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Ferenc_Pusk%C3%A1s',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Ferenc Puskás',
  image_verified = false
WHERE id = '41f7dd05-27f9-4cff-abe8-5f6957438a4e' AND (image_url IS NULL OR btrim(image_url) = '');

-- greatest-footballers / Franco Baresi
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/2/28/Franco_baresi_panini_card_1979.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Franco_Baresi',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Franco Baresi',
  image_verified = false
WHERE id = 'fb0a35c4-a624-4eea-9c48-d1103ae875f7' AND (image_url IS NULL OR btrim(image_url) = '');

-- greatest-footballers / Franz Beckenbauer
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/5/56/Franz_Beckenbauer_%281975%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Franz_Beckenbauer',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Franz Beckenbauer',
  image_verified = false
WHERE id = '66aa29f0-1279-42a4-b0c4-01c6d1bc43ea' AND (image_url IS NULL OR btrim(image_url) = '');

-- greatest-footballers / Garrincha
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/3/3f/Manoel_Francisco_dos_Santos-Garrincha.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Garrincha',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Garrincha',
  image_verified = false
WHERE id = 'd8b43ec0-c681-493d-b2b0-64963e9e8f14' AND (image_url IS NULL OR btrim(image_url) = '');

-- greatest-footballers / Iker Casillas
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/c/c8/Iker-Casillas-SportsTrade-2021-cropped.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Iker_Casillas',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Iker Casillas',
  image_verified = false
WHERE id = 'ab3a5acb-e2af-4824-810d-8e8dbdc024cf' AND (image_url IS NULL OR btrim(image_url) = '');

-- greatest-footballers / Karim Benzema
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/e/e7/Karim_Benzema_vs._FC_Schalke_04_%2816647992937%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Karim_Benzema',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Karim Benzema',
  image_verified = false
WHERE id = '62fa45b9-eda6-4630-985e-fd7d430a13f8' AND (image_url IS NULL OR btrim(image_url) = '');

-- greatest-footballers / Lev Yashin
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/f/f5/LevYashin.JPG',
  image_source_url = 'https://en.wikipedia.org/wiki/Lev_Yashin',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Lev Yashin',
  image_verified = false
WHERE id = 'f35d188b-201c-4578-8751-321b20eca19a' AND (image_url IS NULL OR btrim(image_url) = '');

-- greatest-footballers / Luka Modrić
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/8/80/Luka_Modric_Croatia_v_Portugal_2_July_2026-055.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Luka_Modri%C4%87',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Luka Modrić',
  image_verified = false
WHERE id = '5136dc34-34e6-4aa3-afe2-85f1d79a9dde' AND (image_url IS NULL OR btrim(image_url) = '');

-- greatest-footballers / Michel Platini
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/6/66/Michel_Platini_2010_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Michel_Platini',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Michel Platini',
  image_verified = false
WHERE id = '7695ef3d-1292-4ec1-9bc0-f861794e6683' AND (image_url IS NULL OR btrim(image_url) = '');

-- greatest-footballers / Neymar Jr
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/c/c0/Neymar_Junior_Brazil_V_Morocco_13_June_2026-40.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Neymar',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Neymar',
  image_verified = false
WHERE id = 'a18f0a75-896e-4fbb-ab65-96e76a21660c' AND (image_url IS NULL OR btrim(image_url) = '');

-- greatest-footballers / Paolo Maldini
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/0/0a/Paolo_Maldini_AC_Milan_Technical_director_2018.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Paolo_Maldini',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Paolo Maldini',
  image_verified = false
WHERE id = '9ce10abf-715c-4f3c-bbcb-2958f106c073' AND (image_url IS NULL OR btrim(image_url) = '');

-- greatest-footballers / Pelé
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/5/5e/Pele_con_brasil_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Pel%C3%A9',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Pelé',
  image_verified = false
WHERE id = 'ea5ef034-b54d-4ffa-8b66-9059334821e9' AND (image_url IS NULL OR btrim(image_url) = '');

-- greatest-footballers / Robert Lewandowski
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/95/Robert_Lewandowski_NYCFC_v_Chicago_25_July_2026-383.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Robert_Lewandowski',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Robert Lewandowski',
  image_verified = false
WHERE id = 'cb5bcc67-9a90-4bb2-8e7b-300869c1b6f2' AND (image_url IS NULL OR btrim(image_url) = '');

-- greatest-footballers / Roberto Carlos
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/a/a8/LS3_1288_%2853332367864%29_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Roberto_Carlos',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Roberto Carlos',
  image_verified = false
WHERE id = 'e17dfae0-804b-40d4-9abf-ea2b188580e2' AND (image_url IS NULL OR btrim(image_url) = '');

-- greatest-footballers / Ronaldinho
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/7/77/2019_-_Press_conferences_-_Day_1_ENX_6950_%2849019873887%29_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Ronaldinho',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Ronaldinho',
  image_verified = false
WHERE id = '760075fd-8625-422a-81b1-a523fc2ee5da' AND (image_url IS NULL OR btrim(image_url) = '');

-- greatest-footballers / Sergio Ramos
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/4/4b/Sergio_Ramos_Interview_2021_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Sergio_Ramos',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Sergio Ramos',
  image_verified = false
WHERE id = '1e9f5391-de4b-42b1-8d2e-51476429166c' AND (image_url IS NULL OR btrim(image_url) = '');

-- male-celebrities / Austin Butler
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/05/Austin_Butler_at_the_2025_Cannes_Film_Festival_02.jpg/3840px-Austin_Butler_at_the_2025_Cannes_Film_Festival_02.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Austin_Butler',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Austin Butler',
  image_verified = false
WHERE id = '6e6be7d2-e6b6-430f-ae72-7147da6e5bf5' AND (image_url IS NULL OR btrim(image_url) = '');

-- male-celebrities / Brad Pitt
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/90/Brad_Pitt-69858.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Brad_Pitt',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Brad Pitt',
  image_verified = false
WHERE id = 'ad52a040-fa8b-42a7-9f5e-aab30efe2f6c' AND (image_url IS NULL OR btrim(image_url) = '');

-- male-celebrities / Chris Hemsworth
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/8/86/Chris_Hemsworth_-_Crime_101.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Chris_Hemsworth',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Chris Hemsworth',
  image_verified = false
WHERE id = '44687ba4-ceeb-458a-bbdf-e6745bdac3c4' AND (image_url IS NULL OR btrim(image_url) = '');

-- male-celebrities / Cillian Murphy
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/e/ed/Cillian_Murphy_at_the_London_premier_of_Steve_in_September_2025_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Cillian_Murphy',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Cillian Murphy',
  image_verified = false
WHERE id = '54e7fa12-6434-4c92-b950-23f311d5eaff' AND (image_url IS NULL OR btrim(image_url) = '');

-- male-celebrities / Daniel Kaluuya
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/0/0d/Daniel_Kaluuya_in_2026_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Daniel_Kaluuya',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Daniel Kaluuya',
  image_verified = false
WHERE id = '2f120ce7-9b14-4d05-97f6-e6fe2bfb474a' AND (image_url IS NULL OR btrim(image_url) = '');

-- male-celebrities / Denzel Washington
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/cc/Denzel_Washington_at_the_2025_Cannes_Film_Festival.jpg/3840px-Denzel_Washington_at_the_2025_Cannes_Film_Festival.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Denzel_Washington',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Denzel Washington',
  image_verified = false
WHERE id = 'b25c6a44-857b-4ba2-8574-23c844c528fe' AND (image_url IS NULL OR btrim(image_url) = '');

-- male-celebrities / Dev Patel
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/9e/Dev_Patel_%2829870651654%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Dev_Patel',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Dev Patel',
  image_verified = false
WHERE id = 'e8cdc59a-8094-4b86-bf72-2e69ca4acfde' AND (image_url IS NULL OR btrim(image_url) = '');

-- male-celebrities / Diego Luna
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/1/16/Diego_Luna-4406.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Diego_Luna',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Diego Luna',
  image_verified = false
WHERE id = '28d3db34-0ad0-4a8f-bc35-3b6c535160d5' AND (image_url IS NULL OR btrim(image_url) = '');

-- male-celebrities / Donald Glover
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/2/2a/Donald_Glover_TIFF_2015.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Donald_Glover',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Donald Glover',
  image_verified = false
WHERE id = '78aa51a9-3cfa-4d74-acd1-ec701b2b8f74' AND (image_url IS NULL OR btrim(image_url) = '');

-- male-celebrities / Druski
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/c/ce/Druski_Essence_Festival_of_Culture_2025_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Druski',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Druski',
  image_verified = false
WHERE id = 'b465898a-fed6-4e36-a809-399184be3894' AND (image_url IS NULL OR btrim(image_url) = '');

-- male-celebrities / Dwayne Johnson
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/7/7e/Dwayne_Johnson-1764_%284x5_cropped_with_moderate_headroom%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Dwayne_Johnson',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Dwayne Johnson',
  image_verified = false
WHERE id = '9bda1140-5881-408a-b188-ee105fcea007' AND (image_url IS NULL OR btrim(image_url) = '');

-- male-celebrities / Glen Powell
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/9f/Glen_Powell_by_Gage_Skidmore.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Glen_Powell',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Glen Powell',
  image_verified = false
WHERE id = '5102fb2d-6f3f-4261-a876-6314763fb57f' AND (image_url IS NULL OR btrim(image_url) = '');

-- male-celebrities / Henry Cavill
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/3/30/Henry_Cavill_%2848417913146%29_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Henry_Cavill',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Henry Cavill',
  image_verified = false
WHERE id = '81ef778e-c4f0-4c62-b91e-44a743ba56a0' AND (image_url IS NULL OR btrim(image_url) = '');

-- male-celebrities / Idris Elba
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/3/3a/Idris_Elba_A_House_of_Dynamite-21_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Idris_Elba',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Idris Elba',
  image_verified = false
WHERE id = '9d0dfb8b-5a0a-479f-8012-e4345380ecb8' AND (image_url IS NULL OR btrim(image_url) = '');

-- male-celebrities / IShowSpeed
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/e/ea/IShowSpeed_at_Chinatown_%28Portrait%29_04.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/IShowSpeed',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: IShowSpeed',
  image_verified = false
WHERE id = '24ab40dd-3095-4b55-89e9-016ca61c3c8e' AND (image_url IS NULL OR btrim(image_url) = '');

-- male-celebrities / Jackie Chan
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/3/34/Jackie_Chan_%283x4_cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Jackie_Chan',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Jackie Chan',
  image_verified = false
WHERE id = '56f9dc0f-69af-41a3-918a-f2644ab8256d' AND (image_url IS NULL OR btrim(image_url) = '');

-- male-celebrities / Jacob Elordi
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/93/JacobElordi-TIFF2025-01_%28cropped_2%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Jacob_Elordi',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Jacob Elordi',
  image_verified = false
WHERE id = 'a708c91a-4483-4fb3-9dee-bbbd9cd156d3' AND (image_url IS NULL OR btrim(image_url) = '');

-- male-celebrities / Jason Momoa
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/2/22/Jason_Momoa_%2843055621224%29_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Jason_Momoa',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Jason Momoa',
  image_verified = false
WHERE id = '04743c69-0b33-4ef1-9a69-1fe6a7215c8b' AND (image_url IS NULL OR btrim(image_url) = '');

-- male-celebrities / John Boyega
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/b/b9/John_Boyega_%2854716098702%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/John_Boyega',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: John Boyega',
  image_verified = false
WHERE id = '8f24b230-580d-40a8-b567-2b5713169d60' AND (image_url IS NULL OR btrim(image_url) = '');

-- male-celebrities / Kai Cenat
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/7/79/Kai_Cenat_July_2025.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Kai_Cenat',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Kai Cenat',
  image_verified = false
WHERE id = 'd4d926ff-3a95-4427-9e4d-65e5ff64479f' AND (image_url IS NULL OR btrim(image_url) = '');

-- male-celebrities / Keanu Reeves
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/b/b4/Keanu_Reeves_at_TIFF_2025_02_%28Cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Keanu_Reeves',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Keanu Reeves',
  image_verified = false
WHERE id = '40cf8586-f7f6-4182-b866-b7d716a57cbe' AND (image_url IS NULL OR btrim(image_url) = '');

-- male-celebrities / Kevin Hart
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/8/80/Kevin_Hart_2014_%28cropped_2%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Kevin_Hart',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Kevin Hart',
  image_verified = false
WHERE id = '4b00424d-2a7f-4575-9290-8a9bba72b5bd' AND (image_url IS NULL OR btrim(image_url) = '');

-- male-celebrities / KSI
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/b/be/KSI_in_2024_%282%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/KSI',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: KSI',
  image_verified = false
WHERE id = 'a8bcad53-61d7-4eed-ad25-5d9b2abc0e0f' AND (image_url IS NULL OR btrim(image_url) = '');

-- male-celebrities / LaKeith Stanfield
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/a/ae/LaKeith_Stanfield_by_Gage_Skidmore.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/LaKeith_Stanfield',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: LaKeith Stanfield',
  image_verified = false
WHERE id = '77c0adba-c994-4075-82e7-55fd57fb1498' AND (image_url IS NULL OR btrim(image_url) = '');

-- male-celebrities / Leonardo DiCaprio
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/2/2d/LeoPTABFI191125-28_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Leonardo_DiCaprio',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Leonardo DiCaprio',
  image_verified = false
WHERE id = 'c6c42da1-7636-4f4d-9b08-131fe1fb314a' AND (image_url IS NULL OR btrim(image_url) = '');

-- male-celebrities / Matthew McConaughey
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/0/0d/Matthew_McConaughey_at_the_2025_Toronto_Film_Festival_%283x4_cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Matthew_McConaughey',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Matthew McConaughey',
  image_verified = false
WHERE id = '1787c267-85e6-459a-975e-e2c7bf9d11f2' AND (image_url IS NULL OR btrim(image_url) = '');

-- male-celebrities / Michael B. Jordan
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/2/23/Michael_B_Jordan_-_Sinners_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Michael_B._Jordan',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Michael B. Jordan',
  image_verified = false
WHERE id = '0adcbc2b-d075-465c-a846-bea2fc47d308' AND (image_url IS NULL OR btrim(image_url) = '');

-- male-celebrities / MrBeast
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/4/47/MrBeast_in_2026_%28cropped_4%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/MrBeast',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: MrBeast',
  image_verified = false
WHERE id = 'fe365eec-dfd0-4ee9-8516-ffaff5290cc4' AND (image_url IS NULL OR btrim(image_url) = '');

-- male-celebrities / Oscar Isaac
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/0/0d/Oscar_Isaac_at_82nd_Venice_International_Film_Festival-1_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Oscar_Isaac',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Oscar Isaac',
  image_verified = false
WHERE id = '492e8cd1-e039-486b-95c3-552df7f50f1d' AND (image_url IS NULL OR btrim(image_url) = '');

-- male-celebrities / Paul Mescal
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/4/46/Paul_Mescal_at_the_Toronto_International_Film_Festival_in_2025_2_%28cropped_2%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Paul_Mescal',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Paul Mescal',
  image_verified = false
WHERE id = 'b9f0a8a5-4a7c-45ae-9f9b-d7a9fa53ba86' AND (image_url IS NULL OR btrim(image_url) = '');

-- male-celebrities / Pedro Pascal
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/5/56/Pedro_Pascal_at_the_2026_New_York_Film_Festival-042.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Pedro_Pascal',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Pedro Pascal',
  image_verified = false
WHERE id = 'adc58480-b929-4ca6-8198-3f5957bb33ca' AND (image_url IS NULL OR btrim(image_url) = '');

-- male-celebrities / Ryan Reynolds
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/1/14/Deadpool_2_Japan_Premiere_Red_Carpet_Ryan_Reynolds_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Ryan_Reynolds',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Ryan Reynolds',
  image_verified = false
WHERE id = '4aa0f937-80b8-44d2-b744-1f881a35f00e' AND (image_url IS NULL OR btrim(image_url) = '');

-- male-celebrities / Snoop Dogg
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/f/f0/Snoop_Dogg%2C_WrestleMania_XL_%28cropped%29_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Snoop_Dogg',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Snoop Dogg',
  image_verified = false
WHERE id = '90593987-1cd6-4585-b813-c63266918842' AND (image_url IS NULL OR btrim(image_url) = '');

-- male-celebrities / Timothée Chalamet
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/5/5c/Timoth%C3%A9e_Chalamet-63482_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Timoth%C3%A9e_Chalamet',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Timothée Chalamet',
  image_verified = false
WHERE id = '1cc24e12-44ce-48f4-aecb-1ed85a9e6ce4' AND (image_url IS NULL OR btrim(image_url) = '');

-- male-celebrities / Tom Hardy
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/1/14/Tom_Hardy_by_Gage_Skidmore_in_2018.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Tom_Hardy',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Tom Hardy',
  image_verified = false
WHERE id = '955f25f0-a7d4-4d88-9e72-b12b3f0570b3' AND (image_url IS NULL OR btrim(image_url) = '');

-- male-celebrities / Tom Holland
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/18/TomHolland-byPhilipRomano.jpg/3840px-TomHolland-byPhilipRomano.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Tom_Holland',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Tom Holland',
  image_verified = false
WHERE id = '5daa9838-43c5-405a-9e0b-e458e398fac7' AND (image_url IS NULL OR btrim(image_url) = '');

-- male-celebrities / Trevor Noah
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/2/28/Trevor_Noah_%2853554114243%29_%28portrait_crop%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Trevor_Noah',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Trevor Noah',
  image_verified = false
WHERE id = '8a68f4c1-d76b-4103-bad8-842601cdff6c' AND (image_url IS NULL OR btrim(image_url) = '');

-- male-celebrities / Will Smith
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/5/55/TechCrunch_Disrupt_San_Francisco_2019_-_Day_1_%2848834070763%29_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Will_Smith',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Will Smith',
  image_verified = false
WHERE id = '3cf467e4-b1b3-4a7e-b63c-3ad3ea90066f' AND (image_url IS NULL OR btrim(image_url) = '');

-- female-celebrities / Alexandra Daddario
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/0/03/Alexandra_Daddario_NYC_3.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Alexandra_Daddario',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Alexandra Daddario',
  image_verified = false
WHERE id = 'cfbdf334-3f0a-419f-9a45-35677ed177f0' AND (image_url IS NULL OR btrim(image_url) = '');

-- female-celebrities / Ana de Armas
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/c/c4/Ana_de_Armas_%2854462619561%29_%28cropped_3%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Ana_de_Armas',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Ana de Armas',
  image_verified = false
WHERE id = '8237bc15-0f54-45dc-a766-2cc9c0ade80c' AND (image_url IS NULL OR btrim(image_url) = '');

-- female-celebrities / Angelina Jolie
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/4/47/Angelina_Jolie_at_the_2024_Toronto_International_Film_Festival_%28recropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Angelina_Jolie',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Angelina Jolie',
  image_verified = false
WHERE id = '217a42e9-e2f9-4577-abaa-968b31561289' AND (image_url IS NULL OR btrim(image_url) = '');

-- female-celebrities / Anne Hathaway
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a5/AnneHathaway-byPhilipRomano-Crop.jpg/3840px-AnneHathaway-byPhilipRomano-Crop.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Anne_Hathaway',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Anne Hathaway',
  image_verified = false
WHERE id = '3b094e89-f6fd-47d2-8272-b617b085f9f2' AND (image_url IS NULL OR btrim(image_url) = '');

-- female-celebrities / Anya Taylor-Joy
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/7/7a/Anya_Taylor-Joy_at_the_2025_Toronto_International_Film_Festival._07_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Anya_Taylor-Joy',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Anya Taylor-Joy',
  image_verified = false
WHERE id = '37b8fc93-74d6-42d0-9c48-3e790ee3a3b8' AND (image_url IS NULL OR btrim(image_url) = '');

-- female-celebrities / Beyoncé
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/b/b7/Beyonc%C3%A9_-_Tottenham_Hotspur_Stadium_-_1st_June_2023_%2810_of_118%29_%2852946364598%29_%28best_crop%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Beyonc%C3%A9',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Beyoncé',
  image_verified = false
WHERE id = 'a6ad5251-cf44-46ea-804b-b702596429ac' AND (image_url IS NULL OR btrim(image_url) = '');

-- female-celebrities / Charlize Theron
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/73/CharlizeTheron-byPhilipRomano2.jpg/3840px-CharlizeTheron-byPhilipRomano2.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Charlize_Theron',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Charlize Theron',
  image_verified = false
WHERE id = 'da97dc33-8d91-4fa3-980f-a1e43957d375' AND (image_url IS NULL OR btrim(image_url) = '');

-- female-celebrities / Elizabeth Olsen
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/5/5c/Elizabeth_Olsen_-_Los_Angeles_Comic_Con_2025.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Elizabeth_Olsen',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Elizabeth Olsen',
  image_verified = false
WHERE id = '00b894a1-3fad-4779-856a-80926a26876e' AND (image_url IS NULL OR btrim(image_url) = '');

-- female-celebrities / Emilia Clarke
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/2/23/Emilia_Clarke_at_the_2023_Harper%27s_Bazaar_Women_of_the_Year_Awards.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Emilia_Clarke',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Emilia Clarke',
  image_verified = false
WHERE id = '9e1fa755-e3de-4dbc-94f7-690095a5958c' AND (image_url IS NULL OR btrim(image_url) = '');

-- female-celebrities / Emma Stone
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/2/23/Emma_Stone_at_the_2025_Venice_Film_Festival-6313_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Emma_Stone',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Emma Stone',
  image_verified = false
WHERE id = '792303d8-067d-4a0e-8595-1ee77382409d' AND (image_url IS NULL OR btrim(image_url) = '');

-- female-celebrities / Florence Pugh
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/3/36/Florence_Pugh_2026.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Florence_Pugh',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Florence Pugh',
  image_verified = false
WHERE id = '117ce560-e6ac-425a-96f1-e5e188302da1' AND (image_url IS NULL OR btrim(image_url) = '');

-- female-celebrities / Gal Gadot
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/3/38/Gal_Gadot_by_Gage_Skidmore_3.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Gal_Gadot',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Gal Gadot',
  image_verified = false
WHERE id = '00a9dc0e-0e44-40ef-acd6-50f922b55cb6' AND (image_url IS NULL OR btrim(image_url) = '');

-- female-celebrities / Hailee Steinfeld
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/8/8a/Hailee_Steinfeld_by_Gage_Skidmore.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Hailee_Steinfeld',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Hailee Steinfeld',
  image_verified = false
WHERE id = 'd9f41004-ff82-4c1f-a388-742e4305628f' AND (image_url IS NULL OR btrim(image_url) = '');

-- female-celebrities / Halle Bailey
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/d/d0/Halle_Bailey_in_2023.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Halle_Bailey',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Halle Bailey',
  image_verified = false
WHERE id = '2113b172-79fa-4f5a-ae1f-afa1547e6e14' AND (image_url IS NULL OR btrim(image_url) = '');

-- female-celebrities / Jenna Ortega
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/4/42/Jenna_Ortega-63799_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Jenna_Ortega',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Jenna Ortega',
  image_verified = false
WHERE id = '23ccfe6e-dc26-4f63-bfe8-994dd12e762b' AND (image_url IS NULL OR btrim(image_url) = '');

-- female-celebrities / Jennifer Aniston
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/1/16/JenniferAnistonHWoFFeb2012.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Jennifer_Aniston',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Jennifer Aniston',
  image_verified = false
WHERE id = 'b61be35f-6f71-41ae-ac8d-da797cd09e83' AND (image_url IS NULL OR btrim(image_url) = '');

-- female-celebrities / Jennifer Lawrence
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/0/01/Jennifer_Lawrence%2C_Cannes_Film_Festival_2025.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Jennifer_Lawrence',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Jennifer Lawrence',
  image_verified = false
WHERE id = '8d07c73e-ab6e-48ba-8890-785fe7fb0209' AND (image_url IS NULL OR btrim(image_url) = '');

-- female-celebrities / Keke Palmer
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/aa/Keke_Palmer_at_SXSW_2026_07.jpg/3840px-Keke_Palmer_at_SXSW_2026_07.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Keke_Palmer',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Keke Palmer',
  image_verified = false
WHERE id = 'c1f2f3e8-cc84-4f39-88b6-7beeac718711' AND (image_url IS NULL OR btrim(image_url) = '');

-- female-celebrities / Kim Kardashian
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/d/df/Kim_Kardashian_West_2014.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Kim_Kardashian',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Kim Kardashian',
  image_verified = false
WHERE id = '67508885-5ec1-4b99-b215-cf5a0f253f23' AND (image_url IS NULL OR btrim(image_url) = '');

-- female-celebrities / Kylie Jenner
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/4/43/Kylie_Jenner2_%28cropped%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Kylie_Jenner',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Kylie Jenner',
  image_verified = false
WHERE id = '40b2c3df-b5bd-4312-96fe-3dcbb3aa03a3' AND (image_url IS NULL OR btrim(image_url) = '');

-- female-celebrities / Lupita Nyong'o
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c4/LupitaNyongo-byPhilipRomano3.jpg/3840px-LupitaNyongo-byPhilipRomano3.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Lupita_Nyong''o',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Lupita Nyong''o',
  image_verified = false
WHERE id = 'a3ecfc24-2e51-4d00-80d7-90e7b554843b' AND (image_url IS NULL OR btrim(image_url) = '');

-- female-celebrities / Margot Robbie
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/90/Margot_Robbie_Wuthering_Heights_premiere_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Margot_Robbie',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Margot Robbie',
  image_verified = false
WHERE id = '5a96b1d7-a4e8-4cb3-90a9-83c20ea1e4ac' AND (image_url IS NULL OR btrim(image_url) = '');

-- female-celebrities / Megan Fox
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/a/a8/Megan_Fox_-_Jennifer%27s_Body.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Megan_Fox',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Megan Fox',
  image_verified = false
WHERE id = '9ba57f38-2e1c-43d7-a2bc-070e81ed9798' AND (image_url IS NULL OR btrim(image_url) = '');

-- female-celebrities / Millie Bobby Brown
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/6/6d/Millie_Bobby_Brown_2025_%281%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Millie_Bobby_Brown',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Millie Bobby Brown',
  image_verified = false
WHERE id = 'ea052705-f185-4b80-a789-146c648a2809' AND (image_url IS NULL OR btrim(image_url) = '');

-- female-celebrities / Natalie Portman
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/f/f9/NataliePortman.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Natalie_Portman',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Natalie Portman',
  image_verified = false
WHERE id = '3665d045-3351-45f2-a457-50f6c6b5c589' AND (image_url IS NULL OR btrim(image_url) = '');

-- female-celebrities / Penélope Cruz
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/1/15/Penelope_Cruz_Venice_Film_Festival.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Pen%C3%A9lope_Cruz',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Penélope Cruz',
  image_verified = false
WHERE id = 'b7c3c673-080a-4978-924f-23575eca9597' AND (image_url IS NULL OR btrim(image_url) = '');

-- female-celebrities / Rihanna
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/c/c2/Rihanna_Fenty_2018.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Rihanna',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Rihanna',
  image_verified = false
WHERE id = '8a06c952-e7cd-4dc3-99f3-e6835fbbd64b' AND (image_url IS NULL OR btrim(image_url) = '');

-- female-celebrities / Salma Hayek
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/8/80/MKr383631_Salma_Hayek_%28Women_In_Motion%2C_Cannes_2025%29_crop.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Salma_Hayek',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Salma Hayek',
  image_verified = false
WHERE id = 'bf421b4b-9361-4004-9f12-a8900ffc9622' AND (image_url IS NULL OR btrim(image_url) = '');

-- female-celebrities / Sandra Bullock
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/7/74/Sandra_Bullock_at_The_Egyptian_Theatre_2024.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Sandra_Bullock',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Sandra Bullock',
  image_verified = false
WHERE id = '4ca447d9-e1fd-4040-a8ec-997664ed7b7e' AND (image_url IS NULL OR btrim(image_url) = '');

-- female-celebrities / Saoirse Ronan
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/a/ae/MKr349648_Saoirse_Ronan_%28The_Outrun%2C_Berlinale_2024%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Saoirse_Ronan',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Saoirse Ronan',
  image_verified = false
WHERE id = '92c8f310-2393-4536-82a1-9ab4549a2490' AND (image_url IS NULL OR btrim(image_url) = '');

-- female-celebrities / Scarlett Johansson
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/a/ad/Scarlett_Johansson-8588.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Scarlett_Johansson',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Scarlett Johansson',
  image_verified = false
WHERE id = 'ad512336-2844-4752-8ec7-920ec980c53b' AND (image_url IS NULL OR btrim(image_url) = '');

-- female-celebrities / Sofía Vergara
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/1/14/Sof%C3%ADa_Vergara_2019_by_Glenn_Francis.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Sof%C3%ADa_Vergara',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Sofía Vergara',
  image_verified = false
WHERE id = 'ec9fc3e4-7149-4719-b4b2-55472f75f155' AND (image_url IS NULL OR btrim(image_url) = '');

-- female-celebrities / Sophie Turner
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/e/ed/Sophie_Turner_at_SXSW_London_June_2025_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Sophie_Turner',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Sophie Turner',
  image_verified = false
WHERE id = 'b4ba160c-8200-4c01-bbb8-08d16566ad97' AND (image_url IS NULL OR btrim(image_url) = '');

-- female-celebrities / Sydney Sweeney
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/f/f8/Sydney_Sweeney_at_the_2024_Toronto_International_Film_Festival_01_%283x4_cropped_and_rotated%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Sydney_Sweeney',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Sydney Sweeney',
  image_verified = false
WHERE id = 'e03d08ac-a485-4523-ab90-a25a1ace1a94' AND (image_url IS NULL OR btrim(image_url) = '');

-- female-celebrities / Thuso Mbedu
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/4/42/Thuso_Mbedu_at_83rd_Venice_International_Film_Festival-17_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Thuso_Mbedu',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Thuso Mbedu',
  image_verified = false
WHERE id = '5b48c231-c40b-44d1-b9a0-664cec71877f' AND (image_url IS NULL OR btrim(image_url) = '');

-- female-celebrities / Tyla
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/a/ad/Tyla_at_2026_Montreux_Jazz_Festival_2_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Tyla',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Tyla',
  image_verified = false
WHERE id = '4b850e3b-a44a-4ce5-ac51-201faad1bb09' AND (image_url IS NULL OR btrim(image_url) = '');

-- female-celebrities / Zendaya
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/5a/Zendaya-byPhilipRomano.jpg/3840px-Zendaya-byPhilipRomano.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Zendaya',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Zendaya',
  image_verified = false
WHERE id = '23f44f16-e3e8-4182-971f-411931b58eff' AND (image_url IS NULL OR btrim(image_url) = '');

-- female-celebrities / Zoe Saldaña
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/e/e1/Zoe_Salda%C3%B1a_at_the_2024_Toronto_International_Film_Festival_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Zoe_Salda%C3%B1a',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Zoe Saldaña',
  image_verified = false
WHERE id = '486f9c19-5a5c-4e72-847e-3e2efa325b36' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / AJ Styles
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/b/bf/AJ_Styles_RR24_%281%29_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/AJ_Styles',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: AJ Styles',
  image_verified = false
WHERE id = 'd111cb6c-688b-4012-928e-687dcf75f828' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / Alexa Bliss
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/f/f0/Alexa_Bliss_RR25_%281%29_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Alexa_Bliss',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Alexa Bliss',
  image_verified = false
WHERE id = 'd174c079-dafe-4554-8f63-1c7406c440ff' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / Andre the Giant
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/5/5b/Andre_1972.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Andr%C3%A9_the_Giant',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: André the Giant',
  image_verified = false
WHERE id = '73c8b5a8-e097-4f6b-9bd9-cb1e0c41e22f' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / Asuka
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c7/Ishibutai-kofun_Asuka_Nara_pref05n4592.jpg/960px-Ishibutai-kofun_Asuka_Nara_pref05n4592.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Ishibutai-kofun_Asuka_Nara_pref05n4592.jpg',
  image_author = '663highland',
  image_licence = 'CC BY 2.5',
  image_attribution = '663highland · CC BY 2.5',
  image_verified = false
WHERE id = 'e68988a9-b8f2-4811-8ae9-4129d10b9e68' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / Becky Lynch
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/1/1e/Becky_Lynch_at_Vulture_Festival_2024_03_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Becky_Lynch',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Becky Lynch',
  image_verified = false
WHERE id = '524333a1-d9d3-4459-9263-34039a0955e7' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / Big Show
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/c/cc/Big-Show-T4.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Big_Show',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Big Show',
  image_verified = false
WHERE id = '88715d63-6f97-46d2-b797-10cb796fd6a2' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / Charlotte Flair
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/b/bf/Charlotte_Flair_RR25_%28cropped2%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Charlotte_Flair',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Charlotte Flair',
  image_verified = false
WHERE id = 'a9ceed87-ff46-4146-b520-bdd3af88335d' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / Christian
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/cc/Raphael_-_The_Miraculous_Draft_of_Fishes_-_Google_Art_Project.jpg/3840px-Raphael_-_The_Miraculous_Draft_of_Fishes_-_Google_Art_Project.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Christians',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Christians',
  image_verified = false
WHERE id = '003c79a9-be5c-411f-9584-8ed5630bf91a' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / Chyna
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/b/b3/Joanie_Laurer.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Chyna',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Chyna',
  image_verified = false
WHERE id = '4f17e447-fbf8-4bc9-98ef-9044f9ff2254' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / CM Punk
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/c/c2/CM_Punk_at_San_Diego_Comic_Con_2026.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/CM_Punk',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: CM Punk',
  image_verified = false
WHERE id = '88aab1be-6a5b-4207-b75d-1971717c4575' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / Drew McIntyre
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/c/c2/Drew_McIntyre%2C_WrestleMania_XL_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Drew_McIntyre',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Drew McIntyre',
  image_verified = false
WHERE id = '03d34e8f-b3ef-4582-90cd-4c41a50e1f95' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / Eddie Guerrero
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/0/06/Eddie_Guerrero_2004.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Eddie_Guerrero',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Eddie Guerrero',
  image_verified = false
WHERE id = '14398909-8ad6-459a-a942-7d97c8186af6' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / Hulk Hogan
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/5/57/Hulk_Hogan%2C_circa_1985.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Hulk_Hogan',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Hulk Hogan',
  image_verified = false
WHERE id = 'e13fab91-344a-4465-aa12-96e1cfa5ed94' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / Jade Cargill
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/4/47/All_Elite_Wrestling_TBS_Champion_-_Jade_Cargill_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Jade_Cargill',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Jade Cargill',
  image_verified = false
WHERE id = 'a3d4adaf-f2f3-411b-ac90-db87c03fe6ef' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / John Cena
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/2/2e/John_Cena_by_Gage_Skidmore.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/John_Cena',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: John Cena',
  image_verified = false
WHERE id = '9195d457-8a5a-4a54-ad62-0022115ae78f' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / Kevin Owens
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/1/1f/Kevin_Owens_at_IGN_Live_2026.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Kevin_Owens',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Kevin Owens',
  image_verified = false
WHERE id = 'dbede0ed-86cb-4b76-94c0-eafd6cd037d1' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / Kofi Kingston
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/d/d5/Kofi_GalaxyCon_Oklahoma_City_052026-3.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Kofi_Kingston',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Kofi Kingston',
  image_verified = false
WHERE id = '9fe41859-2435-4890-8253-e7e8242d6c3c' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / Kurt Angle
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/c/c5/Kurt_Angle_%2854570231913%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Kurt_Angle',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Kurt Angle',
  image_verified = false
WHERE id = '54a7794f-5051-4d5b-95c9-b374e12de953' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / LA Knight
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/2/29/LA_Knight_RR24_%282%29_%28headshot%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/LA_Knight',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: LA Knight',
  image_verified = false
WHERE id = '622f922d-7f52-40c2-95c5-bb8eba0f4d44' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / Mankind
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/6/68/Akha_cropped_hires.JPG',
  image_source_url = 'https://en.wikipedia.org/wiki/Human',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Human',
  image_verified = false
WHERE id = '71a123b2-82c9-4d54-a416-11f39991b1e8' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / Randy Orton
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/d/d5/Randy_Orton_RR24_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Randy_Orton',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Randy Orton',
  image_verified = false
WHERE id = 'b7d97ca3-2268-42a9-aee8-2d5dfa726afe' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / Rey Mysterio
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/1/19/Rey_Mysterio_at_San_Diego_Comic_Con_2026_%283x4_cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Rey_Mysterio',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Rey Mysterio',
  image_verified = false
WHERE id = 'f1330ecb-e684-46af-b4a3-3c963ffef57f' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / Roman Reigns
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/b/b5/Roman_Reigns_RR25_%281%29_%28headshot%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Roman_Reigns',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Roman Reigns',
  image_verified = false
WHERE id = 'a61a4f63-7d5c-480b-91ce-237adc99c27b' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / Seth Rollins
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/4/41/Seth_Rollins%2C_WrestleMania_XL_2.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Seth_Rollins',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Seth Rollins',
  image_verified = false
WHERE id = '4518874d-bc90-4940-86f5-d38154f59223' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / Shawn Michaels
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/92/Shawn_Michaels_%2830045287538%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Shawn_Michaels',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Shawn Michaels',
  image_verified = false
WHERE id = '0af0a37d-db1a-4321-b52e-d8f74b3e6bbc' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / Solo Sikoa
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/d/d2/Solo_Sikoa_2024_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Solo_Sikoa',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Solo Sikoa',
  image_verified = false
WHERE id = '62e7140d-5714-4771-b25a-1aaa44cb80b9' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / Stone Cold Steve Austin
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/8/89/Stone_Cold_Steve_Austin_%284840047167%29_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Stone_Cold_Steve_Austin',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Stone Cold Steve Austin',
  image_verified = false
WHERE id = 'ef5b3872-5e52-4474-923f-6810de4f849e' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / The Undertaker
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/0/07/The_Undertaker_US_Marine_Visit_2019_%28cropped%292.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/The_Undertaker',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: The Undertaker',
  image_verified = false
WHERE id = 'c11da5aa-d4a3-49d9-9db9-db0f06ae8ca1' AND (image_url IS NULL OR btrim(image_url) = '');

-- singers-artists / Adele
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/7/7c/Adele_2016.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Adele',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Adele',
  image_verified = false
WHERE id = 'a02bfdf0-7416-4cf9-a32f-bf9114a1474e' AND (image_url IS NULL OR btrim(image_url) = '');

-- singers-artists / Amy Winehouse
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/c/cf/Amy_Winehouse_f4962007_crop.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Amy_Winehouse',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Amy Winehouse',
  image_verified = false
WHERE id = 'e5e85631-463c-46da-8138-431ad9e990c5' AND (image_url IS NULL OR btrim(image_url) = '');

-- singers-artists / Ariana Grande
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/2/25/ArianaGrande-byPhilipRomano6_%28crop_1%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Ariana_Grande',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Ariana Grande',
  image_verified = false
WHERE id = 'a9b1f645-ee02-46f2-ae38-07e6beae9f58' AND (image_url IS NULL OR btrim(image_url) = '');

-- singers-artists / Beyoncé
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/b/b7/Beyonc%C3%A9_-_Tottenham_Hotspur_Stadium_-_1st_June_2023_%2810_of_118%29_%2852946364598%29_%28best_crop%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Beyonc%C3%A9',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Beyoncé',
  image_verified = false
WHERE id = '38411f07-31a0-4257-ae51-5dc7de68853f' AND (image_url IS NULL OR btrim(image_url) = '');

-- singers-artists / Billie Eilish
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/c/c7/BillieEilishO2140725-39_-_54665577407_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Billie_Eilish',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Billie Eilish',
  image_verified = false
WHERE id = '12b8e430-569d-428e-adf6-7140186f9f0a' AND (image_url IS NULL OR btrim(image_url) = '');

-- singers-artists / BLACKPINK
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/1/18/20240809_Blackpink_Pink_Carpet_09.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Blackpink',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Blackpink',
  image_verified = false
WHERE id = '2e6b0719-8fe8-434e-9cef-d4061ed7965f' AND (image_url IS NULL OR btrim(image_url) = '');

-- singers-artists / Bob Marley
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/d/d6/Bob_Marley_circa_1976_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Bob_Marley',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Bob Marley',
  image_verified = false
WHERE id = '6f5f0d0a-ffa1-40b7-9f04-25751b4e8daf' AND (image_url IS NULL OR btrim(image_url) = '');

-- singers-artists / BTS
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/7/73/BTS_during_a_White_House_press_conference_May_31%2C_2022_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/BTS',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: BTS',
  image_verified = false
WHERE id = '63508c23-2499-479c-8f43-452eb0d609a5' AND (image_url IS NULL OR btrim(image_url) = '');

-- singers-artists / Cassper Nyovest
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/34/Cassper_Nyovest_Back_to_the_City_2014.jpg/3840px-Cassper_Nyovest_Back_to_the_City_2014.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Cassper_Nyovest',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Cassper Nyovest',
  image_verified = false
WHERE id = '3b060ed6-028f-4c3b-975f-bf0aef179ebe' AND (image_url IS NULL OR btrim(image_url) = '');

-- singers-artists / Chris Brown
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/c/c4/A1_Chris_Brown_2025.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Chris_Brown',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Chris Brown',
  image_verified = false
WHERE id = '1d217702-c234-4c41-9ea4-b663abdcf08b' AND (image_url IS NULL OR btrim(image_url) = '');

-- singers-artists / Davido
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/7/77/Davido_2024_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Davido',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Davido',
  image_verified = false
WHERE id = '34b4756b-d6c6-4141-8739-14fe0265f0fe' AND (image_url IS NULL OR btrim(image_url) = '');

-- singers-artists / Doja Cat
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/2/29/Doja_Cat_x_Amazon1.1_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Doja_Cat',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Doja Cat',
  image_verified = false
WHERE id = 'f2c048b1-0413-4be8-81aa-48bbab262d29' AND (image_url IS NULL OR btrim(image_url) = '');

-- singers-artists / Dua Lipa
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/6/66/Dua_Lipa-69798_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Dua_Lipa',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Dua Lipa',
  image_verified = false
WHERE id = '40c462da-f4a1-463d-acf1-213189866e95' AND (image_url IS NULL OR btrim(image_url) = '');

-- singers-artists / Eminem
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/0/0f/Eminem_2021_Color_Corrected.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Eminem',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Eminem',
  image_verified = false
WHERE id = 'fb533e55-64db-4d10-b33b-732802e11226' AND (image_url IS NULL OR btrim(image_url) = '');

-- singers-artists / Focalistic
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/0/0b/Focalistic_%282020%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Focalistic',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Focalistic',
  image_verified = false
WHERE id = 'a5351c3b-42d7-49ad-bfe4-5f4a2a677d5e' AND (image_url IS NULL OR btrim(image_url) = '');

-- singers-artists / Freddie Mercury
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/e/ef/Freddie_Mercury_performing_in_New_Haven%2C_CT%2C_November_1977.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Freddie_Mercury',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Freddie Mercury',
  image_verified = false
WHERE id = 'f49ec15e-95bc-403d-b585-b57a5605a183' AND (image_url IS NULL OR btrim(image_url) = '');

-- singers-artists / Harry Styles
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/b/b2/HarryStylesWembley170623_%2865_of_93%29_%2852982678051%29_%28cropped_2%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Harry_Styles',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Harry Styles',
  image_verified = false
WHERE id = '584a281c-df88-483b-bafb-a72f8457e8fc' AND (image_url IS NULL OR btrim(image_url) = '');

-- singers-artists / J. Cole
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/8/82/HOTSPOTATL_-_21_Savage_%26_J.Cole_Light_Birthday_Bash_ATL_2023_On_FIRE_%28xu6HKf40MX0_-_2m38s%29_%28cropped%29_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/J._Cole',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: J. Cole',
  image_verified = false
WHERE id = '7ac9532e-8953-454f-bc30-e9394cc1c926' AND (image_url IS NULL OR btrim(image_url) = '');

-- singers-artists / Justin Bieber
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/6/6c/P20260719DT-1213_President_Donald_J._Trump_and_First_Lady_Melania_Trump_attend_the_FIFA_World_Cup_Final_%28cropped_2%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Justin_Bieber',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Justin Bieber',
  image_verified = false
WHERE id = 'a9faaf68-ee23-4637-b834-fe267860bd0f' AND (image_url IS NULL OR btrim(image_url) = '');

-- singers-artists / Kanye West
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/5/5c/Kanye_West_at_the_2009_Tribeca_Film_Festival_%28crop_2%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Kanye_West',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Kanye West',
  image_verified = false
WHERE id = 'c7a3a2db-df75-4bfd-894e-f825239ec7d3' AND (image_url IS NULL OR btrim(image_url) = '');

-- singers-artists / Kendrick Lamar
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/1/18/KendrickSZASPurs230725-144_%28cropped%29_desaturated.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Kendrick_Lamar',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Kendrick Lamar',
  image_verified = false
WHERE id = 'db1f00d3-a33c-4e63-a338-942d45e31105' AND (image_url IS NULL OR btrim(image_url) = '');

-- singers-artists / Lady Gaga
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/0/0e/Lady_Gaga_at_Joe_Biden%27s_inauguration_%28cropped_5%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Lady_Gaga',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Lady Gaga',
  image_verified = false
WHERE id = 'dabb7077-4ba8-4d58-a747-10bc468fb7ed' AND (image_url IS NULL OR btrim(image_url) = '');

-- singers-artists / Master KG
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/75/Porsche_Master_F418_50PS_1960.jpg/960px-Porsche_Master_F418_50PS_1960.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Porsche_Master_F418_50PS_1960.jpg',
  image_author = 'Späth Chr. (user ChiemseeMan)',
  image_licence = 'Public domain',
  image_attribution = 'Späth Chr. (user ChiemseeMan) · Public domain',
  image_verified = false
WHERE id = '29d69ec0-033c-420c-9a5c-854a9db4529e' AND (image_url IS NULL OR btrim(image_url) = '');

-- singers-artists / Michael Jackson
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/b/b9/Michael_Jackson_1983_%283x4_cropped%29_%28contrast%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Michael_Jackson',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Michael Jackson',
  image_verified = false
WHERE id = '418fd513-3bbc-46e1-be3c-f7937d1d7dae' AND (image_url IS NULL OR btrim(image_url) = '');

-- singers-artists / Miley Cyrus
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/5/52/Miley_Cyrus_Primavera19_-226_%2848986293772%29_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Miley_Cyrus',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Miley Cyrus',
  image_verified = false
WHERE id = '69993685-c55a-4c18-a814-476a1ecd1a39' AND (image_url IS NULL OR btrim(image_url) = '');

-- singers-artists / Nicki Minaj
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/a/a4/Nicki_Minaj_2025_%283x4_cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Nicki_Minaj',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Nicki Minaj',
  image_verified = false
WHERE id = 'cdf9882c-7839-48fe-b1ec-ea92132fe65b' AND (image_url IS NULL OR btrim(image_url) = '');

-- singers-artists / Olivia Rodrigo
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/6/68/Glasto2025-546_%28cropped%29_2.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Olivia_Rodrigo',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Olivia Rodrigo',
  image_verified = false
WHERE id = '084d4293-69be-45c1-bee8-548b732de370' AND (image_url IS NULL OR btrim(image_url) = '');

-- singers-artists / Post Malone
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/a/a9/Post_Malone_July_2021_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Post_Malone',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Post Malone',
  image_verified = false
WHERE id = '204bf00c-e9e0-45a7-bcc5-bb1111cb890d' AND (image_url IS NULL OR btrim(image_url) = '');

-- singers-artists / Rihanna
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/c/c2/Rihanna_Fenty_2018.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Rihanna',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Rihanna',
  image_verified = false
WHERE id = 'd75e4237-7bbb-4605-b7bd-a13946826d3b' AND (image_url IS NULL OR btrim(image_url) = '');

-- singers-artists / SZA
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/f/f4/KendrickSZASPurs230725-19_-_54683179509_%28cropped%29_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/SZA',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: SZA',
  image_verified = false
WHERE id = 'f9b1d161-0bd8-4e1c-8fa0-0c75d4f0daa4' AND (image_url IS NULL OR btrim(image_url) = '');

-- singers-artists / Taylor Swift
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/b/b1/Taylor_Swift_at_the_2023_MTV_Video_Music_Awards_%283%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Taylor_Swift',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Taylor Swift',
  image_verified = false
WHERE id = 'c925af03-99ae-4c7c-96a8-6cbabfd78bbc' AND (image_url IS NULL OR btrim(image_url) = '');

-- singers-artists / The Notorious B.I.G.
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/8/8c/Biggie_Smalls_1997.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/The_Notorious_B.I.G.',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: The Notorious B.I.G.',
  image_verified = false
WHERE id = '2cc802ad-b398-4afa-8d66-8e0a4a944711' AND (image_url IS NULL OR btrim(image_url) = '');

-- singers-artists / The Weeknd
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/a/a0/The_Weeknd_Portrait_by_Brian_Ziff.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/The_Weeknd',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: The Weeknd',
  image_verified = false
WHERE id = '121cf537-1033-4459-986e-ba6bdd032595' AND (image_url IS NULL OR btrim(image_url) = '');

-- singers-artists / Travis Scott
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/3/30/TravisScott-byPhilipRomano_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Travis_Scott',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Travis Scott',
  image_verified = false
WHERE id = '6cf314ca-6877-402a-959a-62293eb4ced3' AND (image_url IS NULL OR btrim(image_url) = '');

-- singers-artists / Tupac Shakur
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/b/b8/Tupac_Shakur_in_1995.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Tupac_Shakur',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Tupac Shakur',
  image_verified = false
WHERE id = '0efcc34b-b3a7-4020-9c3a-38895dec37e0' AND (image_url IS NULL OR btrim(image_url) = '');

-- singers-artists / Tyla
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/a/ad/Tyla_at_2026_Montreux_Jazz_Festival_2_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Tyla',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Tyla',
  image_verified = false
WHERE id = '3b7e5200-bfe4-4bd7-8f1e-3a5e5026e57d' AND (image_url IS NULL OR btrim(image_url) = '');

-- singers-artists / Uncle Waffles
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/4/4b/Uncle_Waffles_01.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Uncle_Waffles',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Uncle Waffles',
  image_verified = false
WHERE id = '72b196e7-5b0b-4522-8afc-77f97780ac07' AND (image_url IS NULL OR btrim(image_url) = '');

-- singers-artists / Whitney Houston
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/5/52/Whitney_Houston_%28cropped3%29.JPEG',
  image_source_url = 'https://en.wikipedia.org/wiki/Whitney_Houston',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Whitney Houston',
  image_verified = false
WHERE id = '652f5fc1-a27d-4941-b9fe-4d7055ab54a1' AND (image_url IS NULL OR btrim(image_url) = '');

-- anime-characters / Beerus
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/0/09/Beerus_by_Akira_Toriyama.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Beerus',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Beerus',
  image_verified = false
WHERE id = '1fde73bc-6c6d-4f40-9cd4-2ef41b7603a3' AND (image_url IS NULL OR btrim(image_url) = '');

-- anime-characters / Goku
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/4/4c/GokumangaToriyama.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Goku',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Goku',
  image_verified = false
WHERE id = '0f0b6841-9a9e-409d-823c-363f862cdc04' AND (image_url IS NULL OR btrim(image_url) = '');

-- anime-characters / Itachi Uchiha
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/e/e5/Itachi_Uchiha.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Itachi_Uchiha',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Itachi Uchiha',
  image_verified = false
WHERE id = '17fcb3d7-20b7-4fc5-8464-9d2d56d82a2d' AND (image_url IS NULL OR btrim(image_url) = '');

-- anime-characters / L
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ad/Latin_letter_L.svg/500px-Latin_letter_L.svg.png',
  image_source_url = 'https://en.wikipedia.org/wiki/L',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: L',
  image_verified = false
WHERE id = '637302d0-4df1-42bc-b305-2764dd04080e' AND (image_url IS NULL OR btrim(image_url) = '');

-- anime-characters / Naruto Uzumaki
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/9/9a/NarutoUzumaki.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Naruto_Uzumaki',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Naruto Uzumaki',
  image_verified = false
WHERE id = '7f6efba4-1e3c-42e1-b41f-276d295ea7d2' AND (image_url IS NULL OR btrim(image_url) = '');

-- anime-characters / Rimuru Tempest
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/4/4f/That_Time_I_Got_Reincarnated_as_a_Slime_official_anime_cover.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/List_of_That_Time_I_Got_Reincarnated_as_a_Slime_characters',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: List of That Time I Got Reincarnated as a Slime characters',
  image_verified = false
WHERE id = 'd7fba5b0-ada3-4c75-b795-9b997ac19485' AND (image_url IS NULL OR btrim(image_url) = '');

-- anime-characters / Yusuke Urameshi
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/0/0d/Yusuke_Urameshi.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Yusuke_Urameshi',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Yusuke Urameshi',
  image_verified = false
WHERE id = 'b0e4f85f-877d-432c-ae5c-027597354012' AND (image_url IS NULL OR btrim(image_url) = '');

-- waifus / 2B
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/7/77/2B_Nier_Automata.png',
  image_source_url = 'https://en.wikipedia.org/wiki/2B',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: 2B',
  image_verified = false
WHERE id = '37e35e3a-26bc-4541-b830-ac31937c4a57' AND (image_url IS NULL OR btrim(image_url) = '');

-- waifus / Albedo (Overlord)
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/7/72/Greenland_Albedo_Change.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Albedo',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Albedo',
  image_verified = false
WHERE id = '5adb0068-c34c-4fcd-819e-a8189440316d' AND (image_url IS NULL OR btrim(image_url) = '');

-- waifus / Bayonetta
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/d/d5/Logo_for_Bayonetta.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Bayonetta',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Bayonetta',
  image_verified = false
WHERE id = '7a227eb2-6460-4602-9948-0f317daf3954' AND (image_url IS NULL OR btrim(image_url) = '');

-- waifus / Boa Hancock
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/9/98/One_Piece_Pirate_Groups.png',
  image_source_url = 'https://en.wikipedia.org/wiki/List_of_One_Piece_pirates',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: List of One Piece pirates',
  image_verified = false
WHERE id = 'bf7d8fb6-d94d-4e94-8c39-55516acd6fdf' AND (image_url IS NULL OR btrim(image_url) = '');

-- waifus / Bulma
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/8/8f/BulmaToriyama.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Bulma',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Bulma',
  image_verified = false
WHERE id = '32493faa-61dc-4de3-855f-6676ed157e12' AND (image_url IS NULL OR btrim(image_url) = '');

-- waifus / Cammy White
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/2/27/Cammy_%28Street_Fighter_character%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Cammy',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Cammy',
  image_verified = false
WHERE id = '66067530-167d-4f2b-8635-b203a62b5273' AND (image_url IS NULL OR btrim(image_url) = '');

-- waifus / Erza Scarlet
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/0/0a/Fairy_Tail_Group_Shot.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/List_of_Fairy_Tail_characters',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: List of Fairy Tail characters',
  image_verified = false
WHERE id = '7986f1e2-68e3-44f6-b82b-3393076dba9d' AND (image_url IS NULL OR btrim(image_url) = '');

-- waifus / Esdeath
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/6b/Akamegakillcast.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/List_of_Akame_ga_Kill!_characters',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: List of Akame ga Kill! characters',
  image_verified = false
WHERE id = '025a5af6-8fd7-4e5f-89e9-d6c0e6584d11' AND (image_url IS NULL OR btrim(image_url) = '');

-- waifus / Kitana
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/2/20/KitanaMK11.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Kitana',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Kitana',
  image_verified = false
WHERE id = '6ff12ea5-5209-4d55-ae61-f5e5cc425522' AND (image_url IS NULL OR btrim(image_url) = '');

-- waifus / Mai Shiranui
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/9/9a/Mai_Shiranui.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Mai_Shiranui',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Mai Shiranui',
  image_verified = false
WHERE id = '2fcc7eb1-03c6-4e68-9165-2a6d9fc19dfe' AND (image_url IS NULL OR btrim(image_url) = '');

-- waifus / Makima
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/a/aa/Makima.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Makima',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Makima',
  image_verified = false
WHERE id = '23caa5d6-18cc-4294-ba24-5dc0cf20cd3e' AND (image_url IS NULL OR btrim(image_url) = '');

-- waifus / Motoko Kusanagi
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/3/3f/Ghost_in_the_Shell_S.A.C._2nd_GIG_Motoko_Kusanagi.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Motoko_Kusanagi',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Motoko Kusanagi',
  image_verified = false
WHERE id = '8c8bf8a3-4c96-4984-aeaa-6174c9f832b8' AND (image_url IS NULL OR btrim(image_url) = '');

-- waifus / Nico Robin
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/a/a1/Nico_Robin_%28One_Piece_Odyssey%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Nico_Robin',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Nico Robin',
  image_verified = false
WHERE id = '172bf45e-8e19-4417-b80b-e46db714b72f' AND (image_url IS NULL OR btrim(image_url) = '');

-- waifus / Rangiku Matsumoto
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/1/10/Bleach-_Matsumoto_and_Kira.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Bleach-_Matsumoto_and_Kira.jpg',
  image_author = 'Reginaldo Andrade',
  image_licence = 'CC BY 2.0',
  image_attribution = 'Reginaldo Andrade · CC BY 2.0',
  image_verified = false
WHERE id = '20ad29ee-aa92-4dba-8541-51746f8d69c0' AND (image_url IS NULL OR btrim(image_url) = '');

-- waifus / Revy
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/65/Cosplay_of_Revy_from_Black_Lagoon_at_Otakon.jpg/960px-Cosplay_of_Revy_from_Black_Lagoon_at_Otakon.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Cosplay_of_Revy_from_Black_Lagoon_at_Otakon.jpg',
  image_author = 'myself (User:Piotrus)',
  image_licence = 'CC BY-SA 3.0',
  image_attribution = 'myself (User:Piotrus) · CC BY-SA 3.0',
  image_verified = false
WHERE id = 'd82fdb22-76f2-4860-88c8-569730d0b3ce' AND (image_url IS NULL OR btrim(image_url) = '');

-- waifus / Riza Hawkeye
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/7/7e/Illustration_of_Fullmetal_Alchemist_Characters.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/List_of_Fullmetal_Alchemist_characters',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: List of Fullmetal Alchemist characters',
  image_verified = false
WHERE id = 'c788ece7-81e5-4bc1-a648-83f3c82fc6ab' AND (image_url IS NULL OR btrim(image_url) = '');

-- waifus / Samus Aran
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/d/d6/Samus_Aran.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Samus_Aran',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Samus Aran',
  image_verified = false
WHERE id = '914e6ae7-aeb9-46d9-a075-aee5f29fbc36' AND (image_url IS NULL OR btrim(image_url) = '');

-- waifus / Tifa Lockhart
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/61/Tifa_Lockhart_art.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Tifa_Lockhart',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Tifa Lockhart',
  image_verified = false
WHERE id = 'eaaf7a5d-4b16-4a6c-8b3a-917e8497eabd' AND (image_url IS NULL OR btrim(image_url) = '');

-- waifus / Triss Merigold
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/b/ba/Cosplay_of_Triss_Merigold_in_alternative_outfit_%28The_Witcher_3_Wild_Hunt%29.png',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Cosplay_of_Triss_Merigold_in_alternative_outfit_(The_Witcher_3_Wild_Hunt).png',
  image_author = 'Victoria Romanova',
  image_licence = 'CC BY-SA 2.0',
  image_attribution = 'Victoria Romanova · CC BY-SA 2.0',
  image_verified = false
WHERE id = 'f31cab64-a950-492f-954d-77dfaa2c44b4' AND (image_url IS NULL OR btrim(image_url) = '');

-- waifus / Tsunade
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/d/d5/Tsunade%2C_Orochimaru_and_Jiraiya.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Tsunade',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Tsunade',
  image_verified = false
WHERE id = '6cbf7c1c-793a-45f6-a6de-1cf8f004c8df' AND (image_url IS NULL OR btrim(image_url) = '');

-- waifus / Videl
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/e/e0/VidelCover.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Videl',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Videl',
  image_verified = false
WHERE id = '969b6d75-cf3e-4a78-88ab-cd1781a5cbbc' AND (image_url IS NULL OR btrim(image_url) = '');

-- waifus / Yennefer of Vengerberg
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/6/63/Lyudmila_Dymkova_%28Yennefer_from_Vengerberg%29.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Lyudmila_Dymkova_(Yennefer_from_Vengerberg).jpg',
  image_author = 'Doktor Pronin',
  image_licence = 'CC BY-SA 3.0',
  image_attribution = 'Doktor Pronin · CC BY-SA 3.0',
  image_verified = false
WHERE id = 'e1a88dcb-f66d-47a1-b773-d553b4b5fbac' AND (image_url IS NULL OR btrim(image_url) = '');

-- waifus / Yor Forger
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/a/a3/YorForgerinfobox.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Yor_Forger',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Yor Forger',
  image_verified = false
WHERE id = 'a8e0583f-c996-4844-8fa2-0366b952b727' AND (image_url IS NULL OR btrim(image_url) = '');

-- dragon-ball-z-characters / Android 17
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/f/fe/Android_17_screenshot.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Android_17',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Android 17',
  image_verified = false
WHERE id = 'b11c8a4c-05a8-4e37-8334-963f70184acb' AND (image_url IS NULL OR btrim(image_url) = '');

-- dragon-ball-z-characters / Bulma
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/8/8f/BulmaToriyama.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Bulma',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Bulma',
  image_verified = false
WHERE id = '8da86c27-07e5-40e5-9547-93ec0274c80f' AND (image_url IS NULL OR btrim(image_url) = '');

-- dragon-ball-z-characters / Goku
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/4/4c/GokumangaToriyama.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Goku',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Goku',
  image_verified = false
WHERE id = '9dc97f94-9ab5-4433-b8c5-7dcd43e821c6' AND (image_url IS NULL OR btrim(image_url) = '');

-- dragon-ball-z-characters / Videl
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/e/e0/VidelCover.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Videl',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Videl',
  image_verified = false
WHERE id = '0d893fb5-1e54-4963-81c1-4345a0ed9972' AND (image_url IS NULL OR btrim(image_url) = '');

-- tekken-characters / Christie Monteiro
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/c/c6/Christie-Monteiro.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Christie_Monteiro',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Christie Monteiro',
  image_verified = false
WHERE id = '40db7c42-46ec-4f51-b387-1d8a0ad05b19' AND (image_url IS NULL OR btrim(image_url) = '');

-- tekken-characters / Claudio Serafino
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/5/5c/Tekken_Characters.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Characters_of_the_Tekken_series',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Characters of the Tekken series',
  image_verified = false
WHERE id = '3f82d048-d663-4964-8712-acc4ebb12664' AND (image_url IS NULL OR btrim(image_url) = '');

-- tekken-characters / Craig Marduk
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/5/5c/Tekken_Characters.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Characters_of_the_Tekken_series',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Characters of the Tekken series',
  image_verified = false
WHERE id = '94740595-d4cc-49a7-8563-133f06882f65' AND (image_url IS NULL OR btrim(image_url) = '');

-- tekken-characters / Devil Jin
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/3/3a/Jin_Kazama_Tekken_8.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Jin_Kazama',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Jin Kazama',
  image_verified = false
WHERE id = '81027b7f-c208-4de1-83d6-f84cf4121798' AND (image_url IS NULL OR btrim(image_url) = '');

-- tekken-characters / Eddy Gordo
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/1/16/Eddy_Gordo_%28T7%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Eddy_Gordo',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Eddy Gordo',
  image_verified = false
WHERE id = '8221eb9d-a62a-4fd5-99fb-4ce5902244e2' AND (image_url IS NULL OR btrim(image_url) = '');

-- tekken-characters / Feng Wei
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/5/5c/Tekken_Characters.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Characters_of_the_Tekken_series',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Characters of the Tekken series',
  image_verified = false
WHERE id = '51a9eec0-0766-4255-bbda-43082a89ea08' AND (image_url IS NULL OR btrim(image_url) = '');

-- tekken-characters / Forest Law
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/bf/Forest_edge_on_Cardon_Law_-_geograph.org.uk_-_5263013.jpg/960px-Forest_edge_on_Cardon_Law_-_geograph.org.uk_-_5263013.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Forest_edge_on_Cardon_Law_-_geograph.org.uk_-_5263013.jpg',
  image_author = 'Jim Barton ',
  image_licence = 'CC BY-SA 2.0',
  image_attribution = 'Jim Barton  · CC BY-SA 2.0',
  image_verified = false
WHERE id = 'bb3fef64-b8b1-4c8d-a867-670d9bea7d6f' AND (image_url IS NULL OR btrim(image_url) = '');

-- tekken-characters / Ganryu
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/0/08/Sasaki-Ganryu-%28Kojiro%29-by-Utagawa-Kuniyoshi-1845.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Sasaki_Kojir%C5%8D',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Sasaki Kojirō',
  image_verified = false
WHERE id = 'f55f02d5-7c71-428c-bc10-2964e0426885' AND (image_url IS NULL OR btrim(image_url) = '');

-- tekken-characters / Jun Kazama
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/5/5c/Tekken_Characters.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Characters_of_the_Tekken_series',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Characters of the Tekken series',
  image_verified = false
WHERE id = 'd72b9ba2-51e3-4cbd-b2c4-9cd287e715fa' AND (image_url IS NULL OR btrim(image_url) = '');

-- tekken-characters / King
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/b/b5/Aachen_Domschatz_Bueste1.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/King',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: King',
  image_verified = false
WHERE id = '6b5f04b8-e393-44d7-94fe-79a43a4c8e8f' AND (image_url IS NULL OR btrim(image_url) = '');

-- tekken-characters / Panda
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0f/Grosser_Panda.JPG/3840px-Grosser_Panda.JPG',
  image_source_url = 'https://en.wikipedia.org/wiki/Giant_panda',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Giant panda',
  image_verified = false
WHERE id = 'f9b53923-16a9-4218-a684-ba41404d2252' AND (image_url IS NULL OR btrim(image_url) = '');

-- tekken-characters / Raven
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/3/31/3782_Common_Raven_in_flight.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Raven',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Raven',
  image_verified = false
WHERE id = '14aa2ae7-da4f-4a5e-bace-402acf50ff4c' AND (image_url IS NULL OR btrim(image_url) = '');

-- gta-women / Alex Chilton
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/5/5e/Alex_Chilton.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Alex_Chilton',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Alex Chilton',
  image_verified = false
WHERE id = '0d7fd609-7637-4611-a7c8-8a49ae096c30' AND (image_url IS NULL OR btrim(image_url) = '');

-- gta-women / Lucia Caminos
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/9/96/Lucia_Caminos_GTA6.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Lucia_Caminos',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Lucia Caminos',
  image_verified = false
WHERE id = 'a0227b29-8425-4d20-bd88-35657fd8c47f' AND (image_url IS NULL OR btrim(image_url) = '');

-- marvel-villains / Arishem
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/b/b0/Celestials.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Arishem_the_Judge',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Arishem the Judge',
  image_verified = false
WHERE id = '6bc524f2-c6d9-4e65-b9ad-82c68f6b1875' AND (image_url IS NULL OR btrim(image_url) = '');

-- marvel-villains / Baron Zemo
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/4/4c/Baron-zemo.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Baron_Zemo',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Baron Zemo',
  image_verified = false
WHERE id = '1411063c-0170-477c-ac03-97d67e208681' AND (image_url IS NULL OR btrim(image_url) = '');

-- marvel-villains / Doctor Doom
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/e/e1/Doctor_Doom_%28circa_2019%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Doctor_Doom',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Doctor Doom',
  image_verified = false
WHERE id = '97b3d6c6-b282-4d41-b247-1886ecaaaa35' AND (image_url IS NULL OR btrim(image_url) = '');

-- marvel-villains / Doctor Octopus
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/b/bc/Dr._Octopus_Marvel.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Doctor_Octopus',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Doctor Octopus',
  image_verified = false
WHERE id = 'bd0da267-e1a8-460e-862c-30db91e82388' AND (image_url IS NULL OR btrim(image_url) = '');

-- marvel-villains / Dormammu
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/8/80/Dormammu.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Dormammu',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Dormammu',
  image_verified = false
WHERE id = 'a5c1c869-b7e1-4e90-ad04-83e68e215262' AND (image_url IS NULL OR btrim(image_url) = '');

-- marvel-villains / Ebony Maw
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/dc/Chaffne_Ebony_veneered_table_clock_%28detail%29.jpg/960px-Chaffne_Ebony_veneered_table_clock_%28detail%29.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Chaffne_Ebony_veneered_table_clock_(detail).jpg',
  image_author = '
Creator:Du Chaffne',
  image_licence = 'CC0',
  image_attribution = '
Creator:Du Chaffne · CC0',
  image_verified = false
WHERE id = '0d13885f-9123-41af-bf10-6840e80eb910' AND (image_url IS NULL OR btrim(image_url) = '');

-- marvel-villains / Ghost (Marvel)
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/0/02/Hammersmith_Ghost.PNG',
  image_source_url = 'https://en.wikipedia.org/wiki/Ghost',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Ghost',
  image_verified = false
WHERE id = 'e4df9b66-8fb8-4708-b643-8815a9a9c734' AND (image_url IS NULL OR btrim(image_url) = '');

-- marvel-villains / Green Goblin
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/3/35/Green_Goblin_Comic_Art_by_Miguel_Mercado.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Green_Goblin',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Green Goblin',
  image_verified = false
WHERE id = 'a15ead27-e90e-4f3b-8361-157f5491763c' AND (image_url IS NULL OR btrim(image_url) = '');

-- marvel-villains / Juggernaut
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/c/cb/Juggernaut.jpeg',
  image_source_url = 'https://en.wikipedia.org/wiki/Juggernaut',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Juggernaut',
  image_verified = false
WHERE id = '49efae4f-798d-4f3b-9c89-45b50d3739aa' AND (image_url IS NULL OR btrim(image_url) = '');

-- marvel-villains / Leader
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/0/0e/Wishnu_Wardhana_-_Opening_APEC_CEO_Summit_2013.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Leadership',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Leadership',
  image_verified = false
WHERE id = '68b3eb71-d85a-46d7-8423-120937e6c308' AND (image_url IS NULL OR btrim(image_url) = '');

-- marvel-villains / Loki
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/4/40/Processed_SAM_loki.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Loki',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Loki',
  image_verified = false
WHERE id = 'e3e5dbaf-6579-4b49-8176-d7e50acfe746' AND (image_url IS NULL OR btrim(image_url) = '');

-- marvel-villains / Red Skull
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/4/4b/Red_Skull_%28Johann_Shmidt%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Red_Skull',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Red Skull',
  image_verified = false
WHERE id = '19beaf3b-d400-4877-83ab-cfb749424be0' AND (image_url IS NULL OR btrim(image_url) = '');

-- marvel-villains / Scorpion
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/f/fe/Scorpion_Photograph_By_Shantanu_Kuveskar.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Scorpion',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Scorpion',
  image_verified = false
WHERE id = '6f5efebc-6ac5-4c87-a15b-cff0147af0dc' AND (image_url IS NULL OR btrim(image_url) = '');

-- marvel-villains / Ultron
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/7/74/Ultron_%28Marvel_Comics_character%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Ultron',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Ultron',
  image_verified = false
WHERE id = 'fd670505-4920-4cb8-bd86-08da5fd604fe' AND (image_url IS NULL OR btrim(image_url) = '');

-- marvel-villains / Venom
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/92/Russell%27s_Viper_venom_on_fang_%283972410998%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Venom',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Venom',
  image_verified = false
WHERE id = '0e9bd4ad-80ef-4ce2-8b59-10a359ae5971' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / Anger
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/f/fe/Angry-2766265_960_720.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Anger',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Anger',
  image_verified = false
WHERE id = 'c6a65b61-e112-4662-893a-40c25c47768d' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / Bambi
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/8/88/Walt_Disney%27s_Bambi_poster.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Bambi',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Bambi',
  image_verified = false
WHERE id = 'c73e3bc9-696c-4db2-9b4a-d2b917d1d3bc' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / Buzz Lightyear
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/0/02/Buzz_Lightyear_sculpture_of_Toy_Story_Hotel_Shanghai_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Buzz_Lightyear',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Buzz Lightyear',
  image_verified = false
WHERE id = '603ea32f-623b-4d96-87d3-09f72476fae1' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / Donald Duck
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/a/a5/Donald_Duck_angry_transparent_background.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Donald_Duck',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Donald Duck',
  image_verified = false
WHERE id = '70679a3c-a3a7-4cf9-9ecc-3c4a01ad8d42' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / Dumbo
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/a/a7/Dumbo-1941-poster.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Dumbo',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Dumbo',
  image_verified = false
WHERE id = '126ec71e-6fb5-4160-bba5-5824d045b914' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / Hades
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/3/39/Persephone_Hades_BM_Vase_E82_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Hades',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Hades',
  image_verified = false
WHERE id = '7632e18f-4d58-4c5c-ba43-de674fe89350' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / Marlin
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b9/Atlantic_blue_marlin.jpg/3840px-Atlantic_blue_marlin.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Marlin',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Marlin',
  image_verified = false
WHERE id = '587e4157-59d4-4dc6-909c-f0e4f5e7d1f4' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / Maui
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/5/5c/Maui_Landsat_Photo.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Maui',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Maui',
  image_verified = false
WHERE id = 'bec070ef-5794-453e-844e-02d3ddfef666' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / Mickey Mouse
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/e/e7/Mickey-Mouse.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Mickey_Mouse',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Mickey Mouse',
  image_verified = false
WHERE id = '9dd91a25-bb66-4b69-bfe4-f770936e540c' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / Mushu
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/1/10/Mushu.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Mushu',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Mushu',
  image_verified = false
WHERE id = '5c35c0f1-9e6c-4602-bdcc-787a2f9f7be1' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / Pinocchio
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/6/65/Pinocchio.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Pinocchio',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Pinocchio',
  image_verified = false
WHERE id = '7b2037ad-42e9-445a-ba86-9d6938884aca' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / Sadness
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/7/7d/S%C3%A9pulcre_Arc-en-Barrois_111008_12.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Sadness',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Sadness',
  image_verified = false
WHERE id = '936525cb-264a-46df-8cf6-dd52b316a2bc' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / Scar
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/5/58/Scar_%28xndr%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Scar',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Scar',
  image_verified = false
WHERE id = 'a432f285-71fe-40fb-a434-ab421746145a' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / Tarzan
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/4/48/Tarzan_of_the_Apes_in_color.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Tarzan',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Tarzan',
  image_verified = false
WHERE id = '9a2aab63-76ae-4a7d-b8cb-1ce9d8f99764' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / Timon
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/45/Diakon_Timon_%28Menologion_of_Basil_II%29.jpg/960px-Diakon_Timon_%28Menologion_of_Basil_II%29.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Diakon_Timon_(Menologion_of_Basil_II).jpg',
  image_author = '



Authors of Menologion of Basil II (circa 985 AC, Constantinople), Byzantine manuscript illuminators[1]:
Pantoleon with Georgios, Michael the Younger, Michael of Blachernae, Sym',
  image_licence = 'Public domain',
  image_attribution = '



Authors of Menologion of Basil II (circa 985 AC, Constantinople), Byzantine manuscript illuminators[1]:
Pantoleon with Georgios, Michael the Younger, Michael of Blachernae, Sym · Public domain',
  image_verified = false
WHERE id = '8da2458f-39a3-4645-850a-3b104f3ff334' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / Tinker Bell
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/4/42/Tinkclose-1-.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Tinker_Bell',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Tinker Bell',
  image_verified = false
WHERE id = 'f1922dd0-6a2c-42c0-a9d5-c7080df19bf2' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / Ursula
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f6/Accademia_-_Saint_Ursula_by_Francesco_Ruschi.jpg/960px-Accademia_-_Saint_Ursula_by_Francesco_Ruschi.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Accademia_-_Saint_Ursula_by_Francesco_Ruschi.jpg',
  image_author = 'Didier Descouens',
  image_licence = 'CC BY-SA 4.0',
  image_attribution = 'Didier Descouens · CC BY-SA 4.0',
  image_verified = false
WHERE id = 'af566b5e-bee8-4250-9c38-e467a8234760' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / WALL-E
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/4/4c/WALL-E_poster.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/WALL-E',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: WALL-E',
  image_verified = false
WHERE id = '4d9879c3-b32e-4f77-8949-1c59ebbd6546' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / Woody
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/3/3c/Woody_Allen_%282006%29.jpeg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Woody_Allen_(2006).jpeg',
  image_author = 'Colin Swan',
  image_licence = 'CC BY-SA 2.0',
  image_attribution = 'Colin Swan · CC BY-SA 2.0',
  image_verified = false
WHERE id = '33615903-c05a-4c4a-a0d5-71e8ed91d430' AND (image_url IS NULL OR btrim(image_url) = '');

-- cartoon-characters / Blossom (PPG)
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/8/81/Badamwari_Flower_Series_2.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Blossom',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Blossom',
  image_verified = false
WHERE id = 'ce1ead2b-75ae-4e13-bf1b-854c13aacc3c' AND (image_url IS NULL OR btrim(image_url) = '');

-- cartoon-characters / Buttercup (PPG)
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/d/d9/Ranunculus_eschscholtzii.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Ranunculus',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Ranunculus',
  image_verified = false
WHERE id = '4f590f0c-f483-4633-a1e9-dc6bc31e65d6' AND (image_url IS NULL OR btrim(image_url) = '');

-- cartoon-characters / Courage the Cowardly Dog
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/13/Courage_The_Cowardly_Dog_logo.png/3840px-Courage_The_Cowardly_Dog_logo.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Courage_the_Cowardly_Dog',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Courage the Cowardly Dog',
  image_verified = false
WHERE id = '2f80f353-8226-4a05-89bc-0d86be5ca5e5' AND (image_url IS NULL OR btrim(image_url) = '');

-- cartoon-characters / Finn the Human
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a6/Finn_the_Human_character.svg/500px-Finn_the_Human_character.svg.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Finn_the_Human',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Finn the Human',
  image_verified = false
WHERE id = '53294229-4d94-4500-a1de-62cb880e100b' AND (image_url IS NULL OR btrim(image_url) = '');

-- cartoon-characters / Harvey Beaks
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/a/ac/Harvey_Beaks_Logo.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Harvey_Beaks',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Harvey Beaks',
  image_verified = false
WHERE id = '06347bdd-205f-48d1-a05f-72e6acc7d1a0' AND (image_url IS NULL OR btrim(image_url) = '');

-- cartoon-characters / Jerry Mouse
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/2/2f/Jerry_Mouse.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Jerry_Mouse',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Jerry Mouse',
  image_verified = false
WHERE id = '58ccd502-294b-46ad-9921-5a7c7cda8135' AND (image_url IS NULL OR btrim(image_url) = '');

-- cartoon-characters / Jimmy Two-Shoes
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/9/96/Jimmy_Two_Shoes_logo.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Jimmy_Two-Shoes',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Jimmy Two-Shoes',
  image_verified = false
WHERE id = '34c61b5a-e797-4622-942f-69f63258ba64' AND (image_url IS NULL OR btrim(image_url) = '');

-- cartoon-characters / Johnny Test
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/1/1e/Johnny_Test_Title_Logo.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Johnny_Test',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Johnny Test',
  image_verified = false
WHERE id = 'ffbc8e85-bc1e-4fa8-bb32-c3a81baabf7f' AND (image_url IS NULL OR btrim(image_url) = '');

-- cartoon-characters / Patrick Star
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/2/28/Patrick_Star_character.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Patrick_Star',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Patrick Star',
  image_verified = false
WHERE id = '6fc69fdb-6ac4-49f2-854f-9e83fa676e67' AND (image_url IS NULL OR btrim(image_url) = '');

-- cartoon-characters / Rocko
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/99/Rocko_%28intro%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Rocko',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Rocko',
  image_verified = false
WHERE id = '2053e914-5d11-4567-a0be-16deea67cdc8' AND (image_url IS NULL OR btrim(image_url) = '');

-- cartoon-characters / SpongeBob SquarePants
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/en/thumb/2/22/SpongeBob_SquarePants_logo_by_Nickelodeon.svg/500px-SpongeBob_SquarePants_logo_by_Nickelodeon.svg.png',
  image_source_url = 'https://en.wikipedia.org/wiki/SpongeBob_SquarePants',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: SpongeBob SquarePants',
  image_verified = false
WHERE id = 'e479f771-99d2-4a18-bc97-5751190e5e82' AND (image_url IS NULL OR btrim(image_url) = '');

-- cartoon-characters / Tom Cat
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/f/f6/Tom_Tom_and_Jerry.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Tom_Cat',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Tom Cat',
  image_verified = false
WHERE id = '6726e057-4769-481d-96be-f6e20887affc' AND (image_url IS NULL OR btrim(image_url) = '');

-- fictional-villains / Darth Vader
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/0/0b/Darth_Vader_in_The_Empire_Strikes_Back.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Darth_Vader',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Darth Vader',
  image_verified = false
WHERE id = '72296885-9325-4058-8d63-b821a600faae' AND (image_url IS NULL OR btrim(image_url) = '');

-- fictional-villains / Deadshot
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/2/2d/DC_Deadshot.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Deadshot',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Deadshot',
  image_verified = false
WHERE id = '888e9c2d-5c2b-4d7c-b956-ae456160ac18' AND (image_url IS NULL OR btrim(image_url) = '');

-- fictional-villains / Doctor Doom
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/e/e1/Doctor_Doom_%28circa_2019%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Doctor_Doom',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Doctor Doom',
  image_verified = false
WHERE id = '9db049b8-b7b9-4895-a5a5-97069e26d438' AND (image_url IS NULL OR btrim(image_url) = '');

-- fictional-villains / Green Goblin
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/3/35/Green_Goblin_Comic_Art_by_Miguel_Mercado.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Green_Goblin',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Green Goblin',
  image_verified = false
WHERE id = 'c6690a3e-f7e9-47d4-aa0b-f05e1e9bb4bf' AND (image_url IS NULL OR btrim(image_url) = '');

-- fictional-villains / Harley Quinn
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/c/c9/HarleyQuinn_Various_incarnations.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Harley_Quinn',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Harley Quinn',
  image_verified = false
WHERE id = 'c54b8df6-f069-4ace-9afd-3062b6017df6' AND (image_url IS NULL OR btrim(image_url) = '');

-- fictional-villains / Homelander
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/d/dc/Homelander-comic-vs-tv-series.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Homelander',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Homelander',
  image_verified = false
WHERE id = 'fa44176d-df73-43bc-8d25-11373e4928ee' AND (image_url IS NULL OR btrim(image_url) = '');

-- fictional-villains / Jafar
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/6/69/Jafar_Panahi%2C_Cines_del_Sur_2007-1_%28cropped%29.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Jafar_Panahi,_Cines_del_Sur_2007-1_(cropped).jpg',
  image_author = 'Jafar_Panahi,_Cines_del_Sur_2007-1.jpg: Cines del Sur Granada Film Festival from Spain
derivative work: César',
  image_licence = 'CC BY-SA 2.0',
  image_attribution = 'Jafar_Panahi,_Cines_del_Sur_2007-1.jpg: Cines del Sur Granada Film Festival from Spain
derivative work: César · CC BY-SA 2.0',
  image_verified = false
WHERE id = 'adccda9d-51b2-4d71-a3d8-fb80ce01b19f' AND (image_url IS NULL OR btrim(image_url) = '');

-- fictional-villains / Kang the Conqueror
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/0/06/Kang_the_Conqueror.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Kang_the_Conqueror',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Kang the Conqueror',
  image_verified = false
WHERE id = '913f4c95-8380-4b2d-abbe-7f56e5ecdc48' AND (image_url IS NULL OR btrim(image_url) = '');

-- fictional-villains / Kefka Palazzo
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/5/5e/FF6_Kefkaart.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Kefka_Palazzo',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Kefka Palazzo',
  image_verified = false
WHERE id = 'a7ad6c0e-ae86-4712-aa3e-fbe7029fd855' AND (image_url IS NULL OR btrim(image_url) = '');

-- fictional-villains / Lex Luthor
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/9/9b/Lex_Luthor_%28comic_book_supervillain%29_infobox_image.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Lex_Luthor',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Lex Luthor',
  image_verified = false
WHERE id = '1b679ff0-a995-46ee-82a7-9e569adb6ccd' AND (image_url IS NULL OR btrim(image_url) = '');

-- fictional-villains / Light Yagami
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/0/0c/Light_from_Death_Note.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Light_Yagami',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Light Yagami',
  image_verified = false
WHERE id = 'fc8d7695-63bc-4508-bf59-d9b2ad55014e' AND (image_url IS NULL OR btrim(image_url) = '');

-- fictional-villains / Loki (MCU)
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/4/40/Processed_SAM_loki.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Loki',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Loki',
  image_verified = false
WHERE id = '91faccdf-6ba3-4112-8864-90bc8c5f739c' AND (image_url IS NULL OR btrim(image_url) = '');

-- fictional-villains / Megatron
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/6f/Megatron_%28Decepticon%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Megatron',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Megatron',
  image_verified = false
WHERE id = '7573ba71-b792-4470-842c-e9b9b7d4b607' AND (image_url IS NULL OR btrim(image_url) = '');

-- fictional-villains / Sauron
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/f/f8/Sauron_Tolkien_illustration.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Sauron',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Sauron',
  image_verified = false
WHERE id = 'addbeaa3-f52d-4f64-85a7-1b1342f3806f' AND (image_url IS NULL OR btrim(image_url) = '');

-- fictional-villains / Scar
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/5/58/Scar_%28xndr%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Scar',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Scar',
  image_verified = false
WHERE id = '2a41d1c6-8899-4a65-a55f-271942dc221d' AND (image_url IS NULL OR btrim(image_url) = '');

-- fictional-villains / Ultron
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/7/74/Ultron_%28Marvel_Comics_character%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Ultron',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Ultron',
  image_verified = false
WHERE id = 'ccfcd77a-fe57-4ce1-8a5c-3f1987c322ca' AND (image_url IS NULL OR btrim(image_url) = '');

-- fictional-villains / Voldemort
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/2/2a/Voldemort_book_and_film.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Voldemort',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Voldemort',
  image_verified = false
WHERE id = 'f8da263b-7113-4267-b24a-7712e586468e' AND (image_url IS NULL OR btrim(image_url) = '');

-- tiktok-brainrot / Skibidi Toilet
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/60/Skibidi_Toilet_Logo.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Skibidi_Toilet',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Skibidi Toilet',
  image_verified = false
WHERE id = '2915506d-adf5-4e21-b716-3e37e00229aa' AND (image_url IS NULL OR btrim(image_url) = '');

-- italian-brainrot / Lirili Larila
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/d/df/Italian_brainrot_characters.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Italian_brainrot',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Italian brainrot',
  image_verified = false
WHERE id = '9bc931fa-35b2-4805-9db0-cde04a3fb1f7' AND (image_url IS NULL OR btrim(image_url) = '');

-- barclays-legends / Andy Carroll
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/0/02/AndyCarrollSeptember2015.JPG',
  image_source_url = 'https://en.wikipedia.org/wiki/Andy_Carroll',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Andy Carroll',
  image_verified = false
WHERE id = '65c658e0-d9cc-4145-8c94-1c350a1b9a80' AND (image_url IS NULL OR btrim(image_url) = '');

-- barclays-legends / Ashley Cole
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/d/d5/ACole.JPG',
  image_source_url = 'https://en.wikipedia.org/wiki/Ashley_Cole',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Ashley Cole',
  image_verified = false
WHERE id = 'd9ed7bee-0984-4c80-b02d-f4f5155d22e5' AND (image_url IS NULL OR btrim(image_url) = '');

-- barclays-legends / Carlos Tevez
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/3/31/Carlos_Tevez_with_Argentina_November_2014_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Carlos_Tevez',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Carlos Tevez',
  image_verified = false
WHERE id = 'abfafc53-29cd-4d92-a948-cc94f3db4f0c' AND (image_url IS NULL OR btrim(image_url) = '');

-- barclays-legends / Cristiano Ronaldo (Man United)
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/2/26/Cristiano_Ronaldo_Croatia_v_Portugal_2_July_2026-075_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Cristiano_Ronaldo',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Cristiano Ronaldo',
  image_verified = false
WHERE id = '719c9111-1859-4fb9-a928-30984dda5f46' AND (image_url IS NULL OR btrim(image_url) = '');

-- barclays-legends / David Beckham
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/7/73/David_Beckham_UNICEF_%28cropped2%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/David_Beckham',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: David Beckham',
  image_verified = false
WHERE id = 'd3101498-8855-4131-a411-b169da7f2dcb' AND (image_url IS NULL OR btrim(image_url) = '');

-- barclays-legends / Didier Drogba
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/7/77/Didier_Drogba_%282019%29_%28cropped2%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Didier_Drogba',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Didier Drogba',
  image_verified = false
WHERE id = 'c234b2db-35df-4e18-895e-3f1cd4bd89d3' AND (image_url IS NULL OR btrim(image_url) = '');

-- barclays-legends / Djibril Cissé
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/d/d9/Djibril_Ciss%C3%A9_1.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Djibril_Ciss%C3%A9',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Djibril Cissé',
  image_verified = false
WHERE id = '01d11dfd-cea1-46a9-9f4c-151df8678597' AND (image_url IS NULL OR btrim(image_url) = '');

-- barclays-legends / Eden Hazard
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/4/46/Eden_Hazard_at_Baku_before_2019_UEFA_Europe_League_Final.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Eden_Hazard',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Eden Hazard',
  image_verified = false
WHERE id = 'efbb2dac-badf-4296-87cc-edf66dc174ea' AND (image_url IS NULL OR btrim(image_url) = '');

-- barclays-legends / Edwin van der Sar
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/a/a1/Edwin_van_der_Sar_2015.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Edwin_van_der_Sar',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Edwin van der Sar',
  image_verified = false
WHERE id = '7b81406a-ecb3-46c5-8e6f-001ee22f3d9b' AND (image_url IS NULL OR btrim(image_url) = '');

-- barclays-legends / Gary Neville
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/c/c9/Gary_Neville_2014_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Gary_Neville',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Gary Neville',
  image_verified = false
WHERE id = 'ba96d335-f895-4c61-bdec-b567055bdb88' AND (image_url IS NULL OR btrim(image_url) = '');

-- barclays-legends / Jamie Carragher
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/c/c8/Football_against_poverty_2014_-_Jamie_Carragher_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Jamie_Carragher',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Jamie Carragher',
  image_verified = false
WHERE id = 'c961d291-b3f0-4932-a60e-ac274d4e7b54' AND (image_url IS NULL OR btrim(image_url) = '');

-- barclays-legends / Juan Mata
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/5/57/Juan_Mata_Melbourne_Victory_Signing_Press_Conference_%28cropped%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Juan_Mata',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Juan Mata',
  image_verified = false
WHERE id = 'ff9a8c52-b9c9-4f8e-9158-a0a9d4aefce2' AND (image_url IS NULL OR btrim(image_url) = '');

-- barclays-legends / Patrick Vieira
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/6/6c/Patrick_Vieira_NYCFC_%28cropped%29.JPG',
  image_source_url = 'https://en.wikipedia.org/wiki/Patrick_Vieira',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Patrick Vieira',
  image_verified = false
WHERE id = '7d4f605c-7e29-4a1c-923f-c62e8d3bb6da' AND (image_url IS NULL OR btrim(image_url) = '');

-- barclays-legends / Ruud van Nistelrooy
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/9d/Ruud_van_Nistelrooy_2017.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Ruud_van_Nistelrooy',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Ruud van Nistelrooy',
  image_verified = false
WHERE id = 'b014fc44-932d-43c2-927a-6e2155522c38' AND (image_url IS NULL OR btrim(image_url) = '');

-- barclays-legends / Sol Campbell
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/1/1f/Sol_Campbell_%2854921202604%29_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Sol_Campbell',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Sol Campbell',
  image_verified = false
WHERE id = '3191cf6d-cc19-4733-8dc1-c27cf2c1defb' AND (image_url IS NULL OR btrim(image_url) = '');

-- barclays-legends / Wayne Rooney
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/9d/Wayne_Rooney_%2850121495731%29_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Wayne_Rooney',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Wayne Rooney',
  image_verified = false
WHERE id = '542c297b-a627-4555-bf0d-a5289809c729' AND (image_url IS NULL OR btrim(image_url) = '');

-- childhood-crushes / Aurora
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/d/d3/Aurora_borealis_over_Eielson_Air_Force_Base%2C_Alaska.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Aurora',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Aurora',
  image_verified = false
WHERE id = '95c819b7-2b80-4243-9242-fd5b4c6176d9' AND (image_url IS NULL OR btrim(image_url) = '');

-- childhood-crushes / Catwoman
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/e/e4/Catwoman_Infobox.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Catwoman',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Catwoman',
  image_verified = false
WHERE id = '7e21857d-db91-4246-97ab-cb25daebcb75' AND (image_url IS NULL OR btrim(image_url) = '');

-- childhood-crushes / Flynn Rider
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/4/48/Flynn_Rider_Eugene_Fitzherbert_Tangled.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Flynn_Rider',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Flynn Rider',
  image_verified = false
WHERE id = 'daf10f39-5115-443b-ba16-97045fc2110f' AND (image_url IS NULL OR btrim(image_url) = '');

-- childhood-crushes / Jack Frost
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/9b/Jack-frost.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Jack_Frost',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Jack Frost',
  image_verified = false
WHERE id = 'c2b84317-3dff-424e-96fc-c8d317b7935c' AND (image_url IS NULL OR btrim(image_url) = '');

-- childhood-crushes / James Bond
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/c/c5/Fleming007impression.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/James_Bond',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: James Bond',
  image_verified = false
WHERE id = '44ad3624-c3a8-4190-b3fd-d1a3e3684a93' AND (image_url IS NULL OR btrim(image_url) = '');

-- childhood-crushes / Jasmine
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/4/42/Common_Jasmine.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Jasmine',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Jasmine',
  image_verified = false
WHERE id = '4073da37-55eb-4d9d-ba39-da9db0f1950d' AND (image_url IS NULL OR btrim(image_url) = '');

-- childhood-crushes / Kim Possible
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a9/Kim_Possible_%28Disney_television_logo%29.svg/1280px-Kim_Possible_%28Disney_television_logo%29.svg.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Kim_Possible',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Kim Possible',
  image_verified = false
WHERE id = 'f0088741-af11-40a7-898c-6efc354d0e4c' AND (image_url IS NULL OR btrim(image_url) = '');

-- childhood-crushes / Prince Eric
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/9/92/Disney_Little_Mermaid_characters.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/List_of_The_Little_Mermaid_characters',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: List of The Little Mermaid characters',
  image_verified = false
WHERE id = '253774c9-9713-4634-adcb-e55917f9f0ff' AND (image_url IS NULL OR btrim(image_url) = '');

-- childhood-crushes / Prince Naveen
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/8/81/The_Princess_and_the_Frog_poster.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/The_Princess_and_the_Frog',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: The Princess and the Frog',
  image_verified = false
WHERE id = '3cf85325-ae0b-4750-8805-385eb1c16ec4' AND (image_url IS NULL OR btrim(image_url) = '');

-- childhood-crushes / Princess Fiona
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/b/b9/Princess_Fiona.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Princess_Fiona',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Princess Fiona',
  image_verified = false
WHERE id = '4db829a7-4516-4c5f-868a-a223e85e6cdd' AND (image_url IS NULL OR btrim(image_url) = '');

-- childhood-crushes / Robin Hood (Disney)
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/90/Robin_Hood_on_a_Horse.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Robin_Hood',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Robin Hood',
  image_verified = false
WHERE id = '94f29b1d-85c0-4835-9e41-0f8ce728b217' AND (image_url IS NULL OR btrim(image_url) = '');

-- childhood-crushes / Roxanne Ritchi
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/8/89/Megamind2010Poster.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Megamind',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Megamind',
  image_verified = false
WHERE id = 'b22299ba-815a-420b-b31b-69583a1061ba' AND (image_url IS NULL OR btrim(image_url) = '');

-- childhood-crushes / Sam Spade
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/e/e2/CreditBogartMaltFalc1941Trailer.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Sam_Spade',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Sam Spade',
  image_verified = false
WHERE id = '9d6a3df5-9673-4ba8-a158-1a2cffa21199' AND (image_url IS NULL OR btrim(image_url) = '');

-- childhood-crushes / Sandy Olsson
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/e/e2/Grease_ver2.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Grease_(film)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Grease (film)',
  image_verified = false
WHERE id = '61d08c14-5e3e-4a0b-bd00-d9007d607a2f' AND (image_url IS NULL OR btrim(image_url) = '');

-- childhood-crushes / Sarah Connor
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/7/7e/Sarah_Connor_Typi.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Sarah_Connor_Typi.jpg',
  image_author = 'Licht in Sicht',
  image_licence = 'CC BY 2.0',
  image_attribution = 'Licht in Sicht · CC BY 2.0',
  image_verified = false
WHERE id = '147f5622-66d7-4382-a79e-a22c416d1c65' AND (image_url IS NULL OR btrim(image_url) = '');

-- childhood-crushes / Shego
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/e/e6/Kim_Possible_Cast.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/List_of_Kim_Possible_characters',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: List of Kim Possible characters',
  image_verified = false
WHERE id = '04a05a0a-930b-485c-96e5-93ecef9f5d51' AND (image_url IS NULL OR btrim(image_url) = '');

-- childhood-crushes / Tarzan
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/4/48/Tarzan_of_the_Apes_in_color.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Tarzan',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Tarzan',
  image_verified = false
WHERE id = '8d909593-fb97-4049-868c-c3f423694913' AND (image_url IS NULL OR btrim(image_url) = '');

-- childhood-crushes / Trinity
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b3/Shield-Trinity-Scutum-Fidei-English.svg/960px-Shield-Trinity-Scutum-Fidei-English.svg.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Trinity',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Trinity',
  image_verified = false
WHERE id = 'ed7b59ca-86d6-4d45-a65f-38183e9f4cfd' AND (image_url IS NULL OR btrim(image_url) = '');

-- childhood-crushes / Wonder Woman
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/6b/Wonder_Woman_750.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Wonder_Woman',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Wonder Woman',
  image_verified = false
WHERE id = '436b3924-4a1e-45bf-a8be-6970566779e9' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-shows / A.N.T. Farm
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/5/5f/A.N.T.Farm.png',
  image_source_url = 'https://en.wikipedia.org/wiki/A.N.T._Farm',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: A.N.T. Farm',
  image_verified = false
WHERE id = '9577f137-3f3d-4d3b-b9be-f40f7a471309' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-shows / Andi Mack
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/b/ba/Andi_Mack_Logo.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Andi_Mack',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Andi Mack',
  image_verified = false
WHERE id = 'ecc97fa9-dd3f-4a01-9edf-1319d72e7ea3' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-shows / Best Friends Whenever
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/60/Best-Friends-Whenever.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Best_Friends_Whenever',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Best Friends Whenever',
  image_verified = false
WHERE id = 'aa363f50-23d1-430b-a257-e0570c98e11c' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-shows / Brandy & Mr. Whiskers
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/e/e4/Brandy%26Mr.WhiskersTitleCard.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Brandy_%26_Mr._Whiskers',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Brandy & Mr. Whiskers',
  image_verified = false
WHERE id = '3898d4bf-ac9a-4534-ac27-398cac2038ef' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-shows / Cory in the House
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/c/c3/Cory_in_the_House.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Cory_in_the_House',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Cory in the House',
  image_verified = false
WHERE id = '9e3d0fa7-3fe3-4cf6-9378-6a4810ef75c9' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-shows / Dog with a Blog
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/3/37/Dog_with_a_Blog_Logo.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Dog_with_a_Blog',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Dog with a Blog',
  image_verified = false
WHERE id = 'ffc9685c-c8a2-4240-a4f8-b8dd9d8934b6' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-shows / Fillmore!
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/5/57/Fillmore%21.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Fillmore!',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Fillmore!',
  image_verified = false
WHERE id = '307afe79-2bc5-4d86-b4f2-0cb6f4add8ed' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-shows / Good Luck Charlie
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/51/Goodluck_charly_logo.svg/330px-Goodluck_charly_logo.svg.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Good_Luck_Charlie',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Good Luck Charlie',
  image_verified = false
WHERE id = 'e46069c9-70a3-4ea0-b155-97fee9577c69' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-shows / Gravity Falls
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/c/c2/Gravity_Falls_logo.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Gravity_Falls',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Gravity Falls',
  image_verified = false
WHERE id = 'b43619cf-7090-4adb-9583-52f4e6ec24e9' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-shows / Hannah Montana
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/2/2b/Hannah_Montana_Logo.PNG',
  image_source_url = 'https://en.wikipedia.org/wiki/Hannah_Montana',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Hannah Montana',
  image_verified = false
WHERE id = 'fbae48e0-104a-48a0-aefb-f8239e61e3cf' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-shows / I'm in the Band
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/2/26/I%27mInTheBandcast.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/I''m_in_the_Band',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: I''m in the Band',
  image_verified = false
WHERE id = '7e903427-38c3-4ee7-b6e1-72d358f5b4b6' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-shows / Kickin' It
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/0/03/Disney_Kickin%27_It.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Kickin''_It',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Kickin'' It',
  image_verified = false
WHERE id = 'db6a341b-6dad-48e1-a1bf-085ec2f47acf' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-shows / Kim Possible
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a9/Kim_Possible_%28Disney_television_logo%29.svg/1280px-Kim_Possible_%28Disney_television_logo%29.svg.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Kim_Possible',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Kim Possible',
  image_verified = false
WHERE id = '2a870656-fffc-4f0f-aa72-ec26e418e96a' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-shows / Lizzie McGuire
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a3/Lizzie_McGuire_logo.svg/1920px-Lizzie_McGuire_logo.svg.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Lizzie_McGuire',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Lizzie McGuire',
  image_verified = false
WHERE id = '673a2e96-f246-418a-b3f8-30949aa41de4' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-shows / Pair of Kings
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/7/72/Pair_Of_Kings_3.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Pair_of_Kings',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Pair of Kings',
  image_verified = false
WHERE id = 'b865cdf3-e8e0-40ec-8401-6e487cc905d3' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-shows / Phil of the Future
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/4/48/PhilOfTheFuturelogo.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Phil_of_the_Future',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Phil of the Future',
  image_verified = false
WHERE id = '0f1363f6-944b-4fb1-a7cc-c2b4f857d3fd' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-shows / Phineas and Ferb
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/en/thumb/6/6e/Phineas_and_Ferb_logo.svg/500px-Phineas_and_Ferb_logo.svg.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Phineas_and_Ferb',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Phineas and Ferb',
  image_verified = false
WHERE id = '609e1397-8925-41de-ab88-21b19935b220' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-shows / Sonny with a Chance
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/4/4c/Sonnywithachance-logo.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Sonny_with_a_Chance',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Sonny with a Chance',
  image_verified = false
WHERE id = '27ede9ec-5d03-4c28-be4f-a3680f7b4090' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-shows / That's So Raven
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/60/That%27s_So_Raven_logo.svg/3840px-That%27s_So_Raven_logo.svg.png',
  image_source_url = 'https://en.wikipedia.org/wiki/That''s_So_Raven',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: That''s So Raven',
  image_verified = false
WHERE id = '6466aee9-d85e-4cf8-9ee9-a8e64061436a' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-shows / The Emperor's New School
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/91/Disney_The_Emperor%27s_New_School_logo.png',
  image_source_url = 'https://en.wikipedia.org/wiki/The_Emperor''s_New_School',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: The Emperor''s New School',
  image_verified = false
WHERE id = '748335ba-e426-420e-a2ae-753f4cc74a41' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-shows / The Suite Life of Zack & Cody
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/8/88/The_Suite_Life_of_Zack_%26_Cody_logo.png',
  image_source_url = 'https://en.wikipedia.org/wiki/The_Suite_Life_of_Zack_%26_Cody',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: The Suite Life of Zack & Cody',
  image_verified = false
WHERE id = '4759f99e-51ab-4cc2-bc43-89b2a267c2d2' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-shows / The Suite Life on Deck
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/2/26/The_Suite_Life_on_Deck_logo.png',
  image_source_url = 'https://en.wikipedia.org/wiki/The_Suite_Life_on_Deck',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: The Suite Life on Deck',
  image_verified = false
WHERE id = '16499b5e-79c7-4d39-b23d-48a0de6ff93c' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-shows / Wizards of Waverly Place
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/5/55/Disney_Wizards_of_Waverly_Place_%28television_series_logo%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Wizards_of_Waverly_Place',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Wizards of Waverly Place',
  image_verified = false
WHERE id = '6c44a202-2239-4bc9-91b0-db2f317a6bbc' AND (image_url IS NULL OR btrim(image_url) = '');

-- dream-garage / Aston Martin DB11
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/92/2018_Aston_Martin_DB11_V8_Automatic_4.0_Front.jpg/3840px-2018_Aston_Martin_DB11_V8_Automatic_4.0_Front.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Aston_Martin_DB11',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Aston Martin DB11',
  image_verified = false
WHERE id = 'ce51dd3e-3a21-42c2-8166-9fe438900b90' AND (image_url IS NULL OR btrim(image_url) = '');

-- dream-garage / Batmobile
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/2/27/Batmobile_%28circa_2018%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Batmobile',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Batmobile',
  image_verified = false
WHERE id = '861b4e44-c345-426a-a37d-72ef6bb5e476' AND (image_url IS NULL OR btrim(image_url) = '');

-- dream-garage / Bentley Continental GT
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/e/e1/Bentley_Continental_GT_First_Edition_%2849919050697%29_%28cropped%29_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Bentley_Continental_GT',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Bentley Continental GT',
  image_verified = false
WHERE id = '8d9a976b-1b90-45c8-b273-9d8864728904' AND (image_url IS NULL OR btrim(image_url) = '');

-- dream-garage / BMW M4
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e2/2021_BMW_M4_Competition_Automatic_3.0_Front.jpg/3840px-2021_BMW_M4_Competition_Automatic_3.0_Front.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/BMW_M4',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: BMW M4',
  image_verified = false
WHERE id = '60d44259-aacf-435d-855d-5a99658ab5e1' AND (image_url IS NULL OR btrim(image_url) = '');

-- dream-garage / Ferrari F40
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/c/cb/F40_Ferrari_20090509.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Ferrari_F40',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Ferrari F40',
  image_verified = false
WHERE id = '5d3aafe7-6d57-489b-8a53-5f5d2861d4c4' AND (image_url IS NULL OR btrim(image_url) = '');

-- dream-garage / Jeep Wrangler
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/b/b9/2018_Jeep_Wrangler_Sahara_Unlimited_Multijet_2.1_Front.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Jeep_Wrangler',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Jeep Wrangler',
  image_verified = false
WHERE id = '60124aaf-c1a3-470d-8bf9-9d7c1b22759c' AND (image_url IS NULL OR btrim(image_url) = '');

-- dream-garage / Lamborghini Huracán
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/ca/2017_Lamborghini_Huracan_LP610.jpg/3840px-2017_Lamborghini_Huracan_LP610.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Lamborghini_Hurac%C3%A1n',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Lamborghini Huracán',
  image_verified = false
WHERE id = '22b93cfe-4625-4f69-aadc-a1ac6ef7e5c4' AND (image_url IS NULL OR btrim(image_url) = '');

-- dream-garage / Mazda MX-5
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/95/Mazda_Roadster_%28MX-5%29_by_Negawa_Bridge_%28cropped%29.jpg/3840px-Mazda_Roadster_%28MX-5%29_by_Negawa_Bridge_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Mazda_MX-5',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Mazda MX-5',
  image_verified = false
WHERE id = '7a7e03d7-bdac-4dff-9406-7540f2e7afb4' AND (image_url IS NULL OR btrim(image_url) = '');

-- dream-garage / Nissan 350Z
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/2c/2004_Nissan_350Z_3.5_Front.jpg/3840px-2004_Nissan_350Z_3.5_Front.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Nissan_350Z',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Nissan 350Z',
  image_verified = false
WHERE id = 'e23bff03-4f3c-4c2b-8e4d-1d6b0cacc286' AND (image_url IS NULL OR btrim(image_url) = '');

-- dream-garage / Pagani Huayra
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/3/36/Pagani%2C_GIMS_2019%2C_Le_Grand-Saconnex_%28GIMS0023%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Pagani_Huayra',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Pagani Huayra',
  image_verified = false
WHERE id = '01b50a59-5c51-49e9-bbf5-eede8384bf1a' AND (image_url IS NULL OR btrim(image_url) = '');

-- dream-garage / Rolls-Royce Phantom
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1c/2019_Rolls-Royce_Phantom_V12_Automatic_6.75.jpg/3840px-2019_Rolls-Royce_Phantom_V12_Automatic_6.75.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Rolls-Royce_Phantom',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Rolls-Royce Phantom',
  image_verified = false
WHERE id = '6cc1fca6-adce-4a6c-b9dc-c5ae35f023f1' AND (image_url IS NULL OR btrim(image_url) = '');

-- dream-garage / Subaru WRX STI
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/30/Geneva_MotorShow_2013_-_Subaru_WRX_STI_tyre.jpg/960px-Geneva_MotorShow_2013_-_Subaru_WRX_STI_tyre.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Geneva_MotorShow_2013_-_Subaru_WRX_STI_tyre.jpg',
  image_author = 'Clément Bucco-Lechat',
  image_licence = 'CC BY-SA 3.0',
  image_attribution = 'Clément Bucco-Lechat · CC BY-SA 3.0',
  image_verified = false
WHERE id = 'e15a5764-a5d0-4e6f-a151-16edea18e999' AND (image_url IS NULL OR btrim(image_url) = '');

-- dream-garage / Tesla Model S Plaid
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/9e/Tesla_Model_S_%28Facelift_ab_04-2016%29_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Tesla_Model_S',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Tesla Model S',
  image_verified = false
WHERE id = '49b7fcd8-1f7d-470c-a0e8-7515d06962be' AND (image_url IS NULL OR btrim(image_url) = '');

-- dream-garage / Toyota AE86
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b9/1983_Toyota_Corolla_Levin.jpg/3840px-1983_Toyota_Corolla_Levin.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Toyota_AE86',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Toyota AE86',
  image_verified = false
WHERE id = 'b03f9e4d-3d63-4f60-baa8-7898cb98ef58' AND (image_url IS NULL OR btrim(image_url) = '');

-- dream-garage / Toyota Hilux
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/81/Toyota_HiLux_GR_Sport_1X7A7281.jpg/960px-Toyota_HiLux_GR_Sport_1X7A7281.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Toyota_HiLux_GR_Sport_1X7A7281.jpg',
  image_author = 'Alexander-93',
  image_licence = 'CC BY-SA 4.0',
  image_attribution = 'Alexander-93 · CC BY-SA 4.0',
  image_verified = false
WHERE id = 'dbe022b1-e044-4439-a657-19af33066a68' AND (image_url IS NULL OR btrim(image_url) = '');

-- dream-garage / VW Golf GTI
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8a/2020_Volkswagen_Golf_Style_1.5_Front.jpg/3840px-2020_Volkswagen_Golf_Style_1.5_Front.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Volkswagen_Golf',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Volkswagen Golf',
  image_verified = false
WHERE id = '6e1e91f5-182d-48b9-9087-22d342a9840d' AND (image_url IS NULL OR btrim(image_url) = '');

-- fast-food / Apple Pie (Fried)
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/2f/Apple_pie_14.jpg/3840px-Apple_pie_14.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Apple_pie',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Apple pie',
  image_verified = false
WHERE id = '9f498856-a91b-4abc-a812-2b945fb96bdd' AND (image_url IS NULL OR btrim(image_url) = '');

-- fast-food / Big Mac
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/4/4d/Big_Mac.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Big_Mac',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Big Mac',
  image_verified = false
WHERE id = '60ed21ab-485c-45f6-b054-d123adc88129' AND (image_url IS NULL OR btrim(image_url) = '');

-- fast-food / Buffalo Wings
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/5/51/Buffalo_wings-01.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Buffalo_wing',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Buffalo wing',
  image_verified = false
WHERE id = '93f7e1b9-e8ca-4704-af87-7123f264f7cf' AND (image_url IS NULL OR btrim(image_url) = '');

-- fast-food / Burrito
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/6/60/Burrito.JPG',
  image_source_url = 'https://en.wikipedia.org/wiki/Burrito',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Burrito',
  image_verified = false
WHERE id = 'e6eef095-5158-4da5-8d6f-0ed3ae6087aa' AND (image_url IS NULL OR btrim(image_url) = '');

-- fast-food / Donut
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/a/a5/Glazed-Donut.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Doughnut',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Doughnut',
  image_verified = false
WHERE id = 'fb6bad94-17f4-4cf5-acbe-af542c0d8ed3' AND (image_url IS NULL OR btrim(image_url) = '');

-- fast-food / Filet-O-Fish
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/f/f7/McDonald%27s_Filet-O-Fish_sandwich_%281%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Filet-O-Fish',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Filet-O-Fish',
  image_verified = false
WHERE id = '2ad1141b-ce25-47e0-8708-749e119faafc' AND (image_url IS NULL OR btrim(image_url) = '');

-- fast-food / Milkshake
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/6/68/Strawberry_milk_shake_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Milkshake',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Milkshake',
  image_verified = false
WHERE id = '69c11c16-3ddd-4032-8e0f-61ced2afb9f6' AND (image_url IS NULL OR btrim(image_url) = '');

-- fast-food / Poutine
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/c/cc/Food_at_WIkimanian_2017_02.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Poutine',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Poutine',
  image_verified = false
WHERE id = 'bd8a4d0a-343d-4dfd-8b2d-e6b064cc573b' AND (image_url IS NULL OR btrim(image_url) = '');

-- fast-food / Tacos
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/73/001_Tacos_de_carnitas%2C_carne_asada_y_al_pastor.jpg/3840px-001_Tacos_de_carnitas%2C_carne_asada_y_al_pastor.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Taco',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Taco',
  image_verified = false
WHERE id = '31b2ea0a-ed5f-48f8-861d-00a48e238ba1' AND (image_url IS NULL OR btrim(image_url) = '');

-- internet-memes / Big Chungus
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/9/99/Wabbit_Twouble_Title_Card.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Wabbit_Twouble',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Wabbit Twouble',
  image_verified = false
WHERE id = 'e550f5e5-835e-4535-aac4-6757658751e5' AND (image_url IS NULL OR btrim(image_url) = '');

-- internet-memes / Disaster Girl
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/1/11/Disaster_Girl.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Disaster_Girl',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Disaster Girl',
  image_verified = false
WHERE id = 'de1ceb14-c482-4756-ba96-dea2fe2a6b04' AND (image_url IS NULL OR btrim(image_url) = '');

-- internet-memes / Grumpy Cat
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/d/dc/Grumpy_Cat_%2814556024763%29_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Grumpy_Cat',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Grumpy Cat',
  image_verified = false
WHERE id = 'bd04c49d-6902-4a35-b94c-2a9d1ba88586' AND (image_url IS NULL OR btrim(image_url) = '');

-- internet-memes / Pepe the Frog
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/63/Feels_good_man.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Pepe_the_Frog',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Pepe the Frog',
  image_verified = false
WHERE id = '67e68c3a-44ae-4a33-b039-5dec1e873e33' AND (image_url IS NULL OR btrim(image_url) = '');

-- internet-memes / Skibidi Toilet
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/60/Skibidi_Toilet_Logo.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Skibidi_Toilet',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Skibidi Toilet',
  image_verified = false
WHERE id = '3e818edd-b1f9-49b6-a1d1-3834b26215bb' AND (image_url IS NULL OR btrim(image_url) = '');

-- internet-memes / Success Kid
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/f/ff/SuccessKid.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Success_Kid',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Success Kid',
  image_verified = false
WHERE id = 'b2da7fad-ce5b-40b5-ae86-af859b2591dc' AND (image_url IS NULL OR btrim(image_url) = '');

-- psl-legends / Aaron Mokoena
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/2/2a/Aaron_Mokoena.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Aaron_Mokoena',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Aaron Mokoena',
  image_verified = false
WHERE id = 'bcf23fcf-d571-4399-b86d-64c885f49b5a' AND (image_url IS NULL OR btrim(image_url) = '');

-- psl-legends / Benni McCarthy
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/1/13/BenniMcCarthy.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Benni_McCarthy',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Benni McCarthy',
  image_verified = false
WHERE id = '297b9384-5a30-4691-aeb6-57851013b98c' AND (image_url IS NULL OR btrim(image_url) = '');

-- psl-legends / Bernard Parker
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/d/d7/Bernard_Parker_FC_Twente.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Bernard_Parker',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Bernard Parker',
  image_verified = false
WHERE id = '675db03a-5fa8-4227-9e03-c7c12845fb59' AND (image_url IS NULL OR btrim(image_url) = '');

-- psl-legends / Itumeleng Khune
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/f/f6/Khune.JPG',
  image_source_url = 'https://en.wikipedia.org/wiki/Itumeleng_Khune',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Itumeleng Khune',
  image_verified = false
WHERE id = 'c0bb930f-aa42-4997-9978-d4c84ecd32eb' AND (image_url IS NULL OR btrim(image_url) = '');

-- psl-legends / Jabu Mahlangu
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/22/JabuMahlangu.jpg/960px-JabuMahlangu.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:JabuMahlangu.jpg',
  image_author = '(Joacim Nilsson) (Pechblande (talk))',
  image_licence = 'CC BY-SA 3.0',
  image_attribution = '(Joacim Nilsson) (Pechblande (talk)) · CC BY-SA 3.0',
  image_verified = false
WHERE id = '905b4bf2-5ef9-48fe-b49c-77d0fdbdc238' AND (image_url IS NULL OR btrim(image_url) = '');

-- psl-legends / Kermit Erasmus
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/7/74/Saint-L%C3%B4_-_Rennes_CFA2_20160409_-_Kermit_Erasmus_2.JPG',
  image_source_url = 'https://en.wikipedia.org/wiki/Kermit_Erasmus',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Kermit Erasmus',
  image_verified = false
WHERE id = '2819128c-30bd-4d54-b2c0-002607c6a182' AND (image_url IS NULL OR btrim(image_url) = '');

-- psl-legends / Lucas Radebe
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/8/82/Lucas_radebe_cropped.JPG',
  image_source_url = 'https://en.wikipedia.org/wiki/Lucas_Radebe',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Lucas Radebe',
  image_verified = false
WHERE id = 'c9a16ea1-8194-46a7-b87d-9e32f29ab013' AND (image_url IS NULL OR btrim(image_url) = '');

-- psl-legends / Mark Fish
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/7/7a/Mark_Fish.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Mark_Fish.jpg',
  image_author = 'Paul from United Kingdom',
  image_licence = 'CC BY 2.0',
  image_attribution = 'Paul from United Kingdom · CC BY 2.0',
  image_verified = false
WHERE id = 'e10d5157-61cc-4057-92f3-034e8a4a14dd' AND (image_url IS NULL OR btrim(image_url) = '');

-- psl-legends / Mothobi Mvala
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/2/24/Mothobi_Mvala_%282023%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Mothobi_Mvala',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Mothobi Mvala',
  image_verified = false
WHERE id = '6490434b-9f36-482d-a1e9-3cf550d7ed5c' AND (image_url IS NULL OR btrim(image_url) = '');

-- psl-legends / Percy Tau
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/f/f7/Percy_Tau_in_2019_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Percy_Tau',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Percy Tau',
  image_verified = false
WHERE id = '56ce38cd-78ea-45c1-ab7f-eae804b897f0' AND (image_url IS NULL OR btrim(image_url) = '');

-- psl-legends / Peter Shalulile
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e0/Peter_Shalulile.webp/960px-Peter_Shalulile.webp',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Peter_Shalulile.webp',
  image_author = 'Mhanimhani',
  image_licence = 'CC BY-SA 4.0',
  image_attribution = 'Mhanimhani · CC BY-SA 4.0',
  image_verified = false
WHERE id = '1d748d16-8aad-480d-86b2-8cfd29ae9b03' AND (image_url IS NULL OR btrim(image_url) = '');

-- snacks / Biltong
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/9f/Sliced_Biltong.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Biltong',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Biltong',
  image_verified = false
WHERE id = '77fe3571-4fbd-4e48-bdee-57398d0982ac' AND (image_url IS NULL OR btrim(image_url) = '');

-- snacks / Cheetos
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/24/Cheetos_logo.svg/250px-Cheetos_logo.svg.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Cheetos',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Cheetos',
  image_verified = false
WHERE id = 'f7ed4866-0e6e-41b1-913c-67357575d45c' AND (image_url IS NULL OR btrim(image_url) = '');

-- snacks / Doritos
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/9/9a/Doritos_Logo_%282013%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Doritos',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Doritos',
  image_verified = false
WHERE id = '4231a101-c2cb-4e63-93d3-f68a4936cbb5' AND (image_url IS NULL OR btrim(image_url) = '');

-- snacks / Popcorn
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d6/Popcorn_-_Studio_-_2011.jpg/3840px-Popcorn_-_Studio_-_2011.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Popcorn',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Popcorn',
  image_verified = false
WHERE id = 'eb6fe6b1-f3a3-4fcf-836b-64251f644412' AND (image_url IS NULL OR btrim(image_url) = '');

-- snacks / Pringles
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/en/thumb/f/f6/Pringles_2021.svg/330px-Pringles_2021.svg.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Pringles',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Pringles',
  image_verified = false
WHERE id = 'a6a58de5-07e1-405c-9845-7433ca153aea' AND (image_url IS NULL OR btrim(image_url) = '');

-- south-african-food / Biltong
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/9f/Sliced_Biltong.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Biltong',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Biltong',
  image_verified = false
WHERE id = 'a0937aea-f7cb-4a86-b3d3-9525dde0c5c2' AND (image_url IS NULL OR btrim(image_url) = '');

-- south-african-food / Bobotie
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f1/Bobotie%2C_South_African_dish.jpg/3840px-Bobotie%2C_South_African_dish.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Bobotie',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Bobotie',
  image_verified = false
WHERE id = '3fd87887-00c0-421e-913a-47bf1f3d1b5e' AND (image_url IS NULL OR btrim(image_url) = '');

-- south-african-food / Chakalaka
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/d/d0/Chakalaka.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Chakalaka',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Chakalaka',
  image_verified = false
WHERE id = '58160ec3-ccc3-4a45-b3b3-37b8a0fa37fd' AND (image_url IS NULL OR btrim(image_url) = '');

-- south-african-food / Melktert
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/6/69/Melktert.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Melktert',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Melktert',
  image_verified = false
WHERE id = '62d9bcbd-ea6b-4179-94c9-08fcceef0925' AND (image_url IS NULL OR btrim(image_url) = '');

-- south-african-food / Ouma Rusks
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/d/d3/Ouma_rusks_logo.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Ouma_Rusks',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Ouma Rusks',
  image_verified = false
WHERE id = '1c2e78b8-0287-47ad-ae23-85a74c1a3d9f' AND (image_url IS NULL OR btrim(image_url) = '');

-- south-african-food / Pap & Chakalaka
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/69/Putu_pap_and_beans_with_chakalaka.JPG/960px-Putu_pap_and_beans_with_chakalaka.JPG',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Putu_pap_and_beans_with_chakalaka.JPG',
  image_author = 'Lucinda jolly',
  image_licence = 'CC BY-SA 4.0',
  image_attribution = 'Lucinda jolly · CC BY-SA 4.0',
  image_verified = false
WHERE id = 'd9ea4cc8-0335-42da-b5d3-b56823708c13' AND (image_url IS NULL OR btrim(image_url) = '');

-- south-african-food / Pickled Fish
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/5/55/Dave_Abbruzzese_Bix_Stuttgart.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Dave_Abbruzzese',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Dave Abbruzzese',
  image_verified = false
WHERE id = '0d77080a-f13a-4b86-878a-bf27e0a12183' AND (image_url IS NULL OR btrim(image_url) = '');

-- south-african-food / Potjiekos
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/d/d4/Beef_Potjie_Kos.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Potjiekos',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Potjiekos',
  image_verified = false
WHERE id = '045fc5f0-8136-4078-aa08-448ab38c909f' AND (image_url IS NULL OR btrim(image_url) = '');

-- south-african-food / Samoosas
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/70/Snoek_Samoosas.jpg/960px-Snoek_Samoosas.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Snoek_Samoosas.jpg',
  image_author = 'Craigfraser',
  image_licence = 'CC BY-SA 4.0',
  image_attribution = 'Craigfraser · CC BY-SA 4.0',
  image_verified = false
WHERE id = 'bfa70dce-91d6-451e-8f5f-602e187eb337' AND (image_url IS NULL OR btrim(image_url) = '');

-- south-african-food / Simba Chips
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/8/87/Simba_Chips_logo.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Simba_Chips',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Simba Chips',
  image_verified = false
WHERE id = 'dc5fe2d8-c623-4e0c-a03f-899500dac0cd' AND (image_url IS NULL OR btrim(image_url) = '');

-- south-african-food / Smiley
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/85/Smiley.svg/960px-Smiley.svg.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Smiley',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Smiley',
  image_verified = false
WHERE id = '42b8bb17-3d92-4df9-af35-30b8c3dff3d5' AND (image_url IS NULL OR btrim(image_url) = '');

-- south-african-slang / Bra
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/94/Modern_bra_fullcup.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Bra',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Bra',
  image_verified = false
WHERE id = '807a3967-ee4e-4a56-a25a-30380038f130' AND (image_url IS NULL OR btrim(image_url) = '');

-- superpowers / Invisibility
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/9b/INVIS_MIRROR.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Invisibility',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Invisibility',
  image_verified = false
WHERE id = 'ca46feb4-d57f-4f5b-bf6d-0d3adf6de338' AND (image_url IS NULL OR btrim(image_url) = '');

-- superpowers / Time Control
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/4/4b/Time_Control_%28Hiromi_Uehara_album_cover%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Time_Control',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Time Control',
  image_verified = false
WHERE id = '21d2ae72-f74c-413d-b029-3539683053f5' AND (image_url IS NULL OR btrim(image_url) = '');

-- superpowers / Weather Control
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/2/2f/A_tornado_near_Anadarko%2C_Oklahoma%2C_on_May_3%2C_1999.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Weather_modification',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Weather modification',
  image_verified = false
WHERE id = 'e1e8ae76-316f-4141-b3e5-7f2f283972e0' AND (image_url IS NULL OR btrim(image_url) = '');

-- superpowers / X-Ray Vision
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/9a/X-ray_vision%2C_peeking_into_the_atomic_world.jpg/960px-X-ray_vision%2C_peeking_into_the_atomic_world.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:X-ray_vision,_peeking_into_the_atomic_world.jpg',
  image_author = 'Ezazul Haque',
  image_licence = 'CC BY 4.0',
  image_attribution = 'Ezazul Haque · CC BY 4.0',
  image_verified = false
WHERE id = 'a0b8ca04-3dd8-49d3-b478-a658aeccb573' AND (image_url IS NULL OR btrim(image_url) = '');

-- video-game-characters / Akuma
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/e/eb/Gran_Akuma_at_a_Chikara_show_in_2008.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Gran_Akuma_at_a_Chikara_show_in_2008.jpg',
  image_author = 'shstrng',
  image_licence = 'CC BY 2.0',
  image_attribution = 'shstrng · CC BY 2.0',
  image_verified = false
WHERE id = '021964f4-4f67-4f1b-9706-c4742e438ec1' AND (image_url IS NULL OR btrim(image_url) = '');

-- video-game-characters / Bayonetta
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/d/d5/Logo_for_Bayonetta.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Bayonetta',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Bayonetta',
  image_verified = false
WHERE id = '41d5ff66-627c-425a-8fc4-11dab0cf25bb' AND (image_url IS NULL OR btrim(image_url) = '');

-- video-game-characters / Doomguy
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/f/fc/Doom_Slayer.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Doomguy',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Doomguy',
  image_verified = false
WHERE id = '79ec208f-9283-4f45-9254-521eef53b2a1' AND (image_url IS NULL OR btrim(image_url) = '');

-- video-game-characters / Geralt of Rivia
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/8/87/Geralt.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Geralt_of_Rivia',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Geralt of Rivia',
  image_verified = false
WHERE id = 'cb0429ae-b851-431c-a725-271f543fc615' AND (image_url IS NULL OR btrim(image_url) = '');

-- video-game-characters / Gordon Freeman
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/2/20/Gordon_Freeman.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Gordon_Freeman',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Gordon Freeman',
  image_verified = false
WHERE id = 'cbde2a52-1801-4d4d-8fce-54507321f806' AND (image_url IS NULL OR btrim(image_url) = '');

-- video-game-characters / Lara Croft
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/a/a8/LaraCroftInfobox.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Lara_Croft',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Lara Croft',
  image_verified = false
WHERE id = 'f90398f4-effa-496f-9a1f-a1bbb65b2995' AND (image_url IS NULL OR btrim(image_url) = '');

-- video-game-characters / Mario
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/5/5c/Mario_by_Shigehisa_Nakaue.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Mario',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Mario',
  image_verified = false
WHERE id = 'e53457d5-3fbe-4037-bca0-45e317e9a8b6' AND (image_url IS NULL OR btrim(image_url) = '');

-- video-game-characters / Pikachu
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/a/a6/Pok%C3%A9mon_Pikachu_art.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Pikachu',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Pikachu',
  image_verified = false
WHERE id = 'fa1e3a39-82a2-44e3-81ce-947fa30880b1' AND (image_url IS NULL OR btrim(image_url) = '');

-- video-game-characters / Samus Aran
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/d/d6/Samus_Aran.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Samus_Aran',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Samus Aran',
  image_verified = false
WHERE id = '8affb6dd-8843-4c27-be9e-d86ab84fe732' AND (image_url IS NULL OR btrim(image_url) = '');

-- video-game-characters / Scorpion
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/f/fe/Scorpion_Photograph_By_Shantanu_Kuveskar.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Scorpion',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Scorpion',
  image_verified = false
WHERE id = '6b7fd606-14eb-47d6-9dd8-75cf0cd87001' AND (image_url IS NULL OR btrim(image_url) = '');

-- video-game-characters / Solid Snake
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/8/80/SolidSnakerendercollection1.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Solid_Snake',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Solid Snake',
  image_verified = false
WHERE id = '396ca7b0-b1d7-4fe2-a3fe-73c1916918c5' AND (image_url IS NULL OR btrim(image_url) = '');

-- video-game-characters / Wario
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/8/81/Wario.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Wario',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Wario',
  image_verified = false
WHERE id = 'c16a2ed5-c5bf-4911-ae53-6465a6a01e63' AND (image_url IS NULL OR btrim(image_url) = '');

-- Prepared matches: 443/1194. Still missing after this batch: 751
-- Status: PREPARED only. Production stays at prior coverage until you apply this script.