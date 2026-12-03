/*
 # UPDATE_MISSING_CATEGORY_IMAGES_V2_3.sql
 # Fills category_items that still lack image_url after V2.2.
 # Safe to re-run: only updates rows where image_url IS NULL or blank.
 # Preserves existing URLs. image_verified stays false until manual review.
 # Generated: 2026-12-03T06:20:41.991Z
 */

ALTER TABLE category_items
  ADD COLUMN IF NOT EXISTS image_source_url text,
  ADD COLUMN IF NOT EXISTS image_author text,
  ADD COLUMN IF NOT EXISTS image_licence text,
  ADD COLUMN IF NOT EXISTS image_verified boolean NOT NULL DEFAULT false;

-- premier-league-players / Anthony Gordon
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/d/dc/Anthony_Gordon_England_v_Ghana_23_June_2026-017_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Anthony_Gordon_(footballer)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Anthony Gordon (footballer)',
  image_verified = false
WHERE id = '073a4119-c382-4c6f-a5e8-539f7ef58a25' AND (image_url IS NULL OR btrim(image_url) = '');

-- premier-league-players / Chris Wood
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/6/67/Chris_Wood_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Chris_Wood_(footballer%2C_born_1991)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Chris Wood (footballer, born 1991)',
  image_verified = false
WHERE id = '586d6aed-0f11-47ce-8deb-2311bc88af62' AND (image_url IS NULL OR btrim(image_url) = '');

-- premier-league-players / Daniel Muñoz
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/a/ab/Daniel_Mu%C3%B1oz%2C_Colombia_NT_presidential_send-off%2C_Jun_2026.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Daniel_Mu%C3%B1oz_(footballer)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Daniel Muñoz (footballer)',
  image_verified = false
WHERE id = '78b2950d-c651-46c3-afbe-0ff64d6e7be7' AND (image_url IS NULL OR btrim(image_url) = '');

-- premier-league-players / Declan Rice
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/5/5d/Declan_Rice_England_v_Ghana_23_June_2026-150.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Declan_Rice',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Declan Rice',
  image_verified = false
WHERE id = 'a9b58a9e-76da-418a-9810-ac281b1618a3' AND (image_url IS NULL OR btrim(image_url) = '');

-- greatest-footballers / George Best
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/a/a5/George_best_1976.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/George_Best',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: George Best',
  image_verified = false
WHERE id = '544fe6c9-d29f-4412-bb64-8ff4ffc15b02' AND (image_url IS NULL OR btrim(image_url) = '');

-- greatest-footballers / Gianluigi Buffon
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/d/d7/Norway_Italy_-_June_2025_A_44_%28Gianluigi_Buffon%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Gianluigi_Buffon',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Gianluigi Buffon',
  image_verified = false
WHERE id = '34fd055b-6f30-42c7-b4f6-3c9ce5a5f7c7' AND (image_url IS NULL OR btrim(image_url) = '');

-- greatest-footballers / Johan Cruyff
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/c/cb/Johan_Cruijff_%281974%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Johan_Cruyff',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Johan Cruyff',
  image_verified = false
WHERE id = '53fd5dc6-5d0e-44cd-ad71-c00f76a134ac' AND (image_url IS NULL OR btrim(image_url) = '');

-- greatest-footballers / Kaká
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/6/6d/Kak%C3%A1_visited_Stadium_St._Petersburg.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Kak%C3%A1',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Kaká',
  image_verified = false
WHERE id = '5b7b5008-f4b4-421c-b402-70239fb315d4' AND (image_url IS NULL OR btrim(image_url) = '');

-- greatest-footballers / Lionel Messi
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/c/c8/Leo_Messi_Argentina_v_Egypt_7_July_2026-1.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Lionel_Messi',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Lionel Messi',
  image_verified = false
WHERE id = 'f6ba230e-f8fa-4d65-bfd6-42a51ad7534d' AND (image_url IS NULL OR btrim(image_url) = '');

-- greatest-footballers / Marco van Basten
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/7/7e/Marco_van_Basten_%282%29_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Marco_van_Basten',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Marco van Basten',
  image_verified = false
WHERE id = '061f38c6-cd80-4f76-8943-9d4f609bfa55' AND (image_url IS NULL OR btrim(image_url) = '');

-- greatest-footballers / Rivaldo
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/8/8e/Rivaldo.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Rivaldo',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Rivaldo',
  image_verified = false
WHERE id = '1b757ebb-28f0-403a-b7bb-a30311af4594' AND (image_url IS NULL OR btrim(image_url) = '');

-- greatest-footballers / Ronaldo Nazário
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b2/Placa_Huellas_de_Ronaldo_Naz%C3%A1rio_A74277020241123.jpg/960px-Placa_Huellas_de_Ronaldo_Naz%C3%A1rio_A74277020241123.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Placa_Huellas_de_Ronaldo_Naz%C3%A1rio_A74277020241123.jpg',
  image_author = 'Rjcastillo',
  image_licence = 'CC BY-SA 4.0',
  image_attribution = 'Rjcastillo · CC BY-SA 4.0',
  image_verified = false
WHERE id = '1f8b44b4-d070-4f7e-b4ef-0286750f4d64' AND (image_url IS NULL OR btrim(image_url) = '');

-- greatest-footballers / Thierry Henry
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/b/b9/Thierry_Henry_%2851649035951%29_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Thierry_Henry',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Thierry Henry',
  image_verified = false
WHERE id = '38c9cc61-fa79-4c78-b90c-ff8f183137ba' AND (image_url IS NULL OR btrim(image_url) = '');

-- greatest-footballers / Xavi
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/db/Franciscus_de_Xabier.jpg/3840px-Franciscus_de_Xabier.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Francis_Xavier',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Francis Xavier',
  image_verified = false
WHERE id = '5ef5a9ca-0e23-4cb7-a19c-4deb58966d00' AND (image_url IS NULL OR btrim(image_url) = '');

-- greatest-footballers / Zinedine Zidane
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/f/f3/Zinedine_Zidane_by_Tasnim_03.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Zinedine_Zidane',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Zinedine Zidane',
  image_verified = false
WHERE id = 'bcd2df74-fe3a-4819-b243-46e94c3899d9' AND (image_url IS NULL OR btrim(image_url) = '');

-- barclays-legends / Benni McCarthy
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/1/13/BenniMcCarthy.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Benni_McCarthy',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Benni McCarthy',
  image_verified = false
WHERE id = '68022678-c19c-4ee1-a470-29570abd91a7' AND (image_url IS NULL OR btrim(image_url) = '');

-- barclays-legends / Claude Makélélé
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/a/ac/Claude_Mak%C3%A9l%C3%A9l%C3%A9_%2853557564951%29_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Claude_Mak%C3%A9l%C3%A9l%C3%A9',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Claude Makélélé',
  image_verified = false
WHERE id = 'd2c4c6da-b0db-406d-b69e-aabd06ba30fd' AND (image_url IS NULL OR btrim(image_url) = '');

-- barclays-legends / David Silva
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/a/a6/David_Silva_2017.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/David_Silva',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: David Silva',
  image_verified = false
WHERE id = 'e179847e-0118-41c7-b509-9de073d06c1e' AND (image_url IS NULL OR btrim(image_url) = '');

-- barclays-legends / Dennis Bergkamp
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/7/75/Dennis_Bergkamp_2014_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Dennis_Bergkamp',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Dennis Bergkamp',
  image_verified = false
WHERE id = '82b04462-1bd9-4954-b508-1a919a3ef4ad' AND (image_url IS NULL OR btrim(image_url) = '');

-- barclays-legends / Emile Heskey
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/7/74/Emile_Heskey_as_a_player_of_England_national_football_team.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Emile_Heskey',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Emile Heskey',
  image_verified = false
WHERE id = '8860fa87-2f6d-4e6b-9aa8-8068b36b94b0' AND (image_url IS NULL OR btrim(image_url) = '');

-- barclays-legends / Emmanuel Adebayor
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/4/47/Emmanuel_Adebayor_-_Lech_-_Manchester_026.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Emmanuel_Adebayor',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Emmanuel Adebayor',
  image_verified = false
WHERE id = 'aaae77c9-4176-4ead-8fb2-dba3c0d6c8c0' AND (image_url IS NULL OR btrim(image_url) = '');

-- barclays-legends / John Terry
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/91/John_Terry_4540.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:John_Terry_4540.jpg',
  image_author = 'Amarhgil',
  image_licence = 'Attribution',
  image_attribution = 'Amarhgil · Attribution',
  image_verified = false
WHERE id = 'a328bff5-9831-44fc-b7fb-d3ef22a0ccd2' AND (image_url IS NULL OR btrim(image_url) = '');

-- barclays-legends / Luis Suárez
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/f/f7/Luis_Su%C3%A1rez_2026_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Luis_Su%C3%A1rez_(Uruguayan_footballer)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Luis Suárez (Uruguayan footballer)',
  image_verified = false
WHERE id = '7b9a3c06-147f-4bae-b701-e04545ded16c' AND (image_url IS NULL OR btrim(image_url) = '');

-- barclays-legends / Michael Essien
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/e/ea/Chelsea_Legends_1_Inter_Forever_4_%2828453496098%29_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Michael_Essien',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Michael Essien',
  image_verified = false
WHERE id = 'e5e375a7-09cf-447f-8fe7-6f9d561cbdb3' AND (image_url IS NULL OR btrim(image_url) = '');

-- barclays-legends / Nemanja Vidić
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/6/63/Vidi%C4%87_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Nemanja_Vidi%C4%87',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Nemanja Vidić',
  image_verified = false
WHERE id = '68e162a7-bffd-4a8f-bcbf-0ae9998732e2' AND (image_url IS NULL OR btrim(image_url) = '');

-- barclays-legends / Peter Crouch
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/7/74/Chelsea_3_Stoke_0_%2813677350585%29_-_Peter_Crouch_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Peter_Crouch',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Peter Crouch',
  image_verified = false
WHERE id = '3ea6d7a1-d176-4e35-88a2-d907c8824a7e' AND (image_url IS NULL OR btrim(image_url) = '');

-- barclays-legends / Petr Čech
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/7/75/Arsenal_players_training_before_2019_UEFA_Europa_League_final_07_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Petr_%C4%8Cech',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Petr Čech',
  image_verified = false
WHERE id = '34e1d8a5-684b-4c33-8ad5-e8c83a835c4f' AND (image_url IS NULL OR btrim(image_url) = '');

-- barclays-legends / Rio Ferdinand
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/4/4c/Web_Summit_2015_-_Dublin%2C_Ireland_-_22183056474_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Rio_Ferdinand',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Rio Ferdinand',
  image_verified = false
WHERE id = '2383d6d2-3e6f-4cb5-987d-c0a1d3d4d6fb' AND (image_url IS NULL OR btrim(image_url) = '');

-- barclays-legends / Robin van Persie
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/6/65/Loco-Fener_%2810%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Robin_van_Persie',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Robin van Persie',
  image_verified = false
WHERE id = '997704d6-3ae7-46ab-a23c-19f6cd19387e' AND (image_url IS NULL OR btrim(image_url) = '');

-- barclays-legends / Sergio Agüero
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/7/7b/Ag%C3%BCero_in_2018.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Sergio_Ag%C3%BCero',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Sergio Agüero',
  image_verified = false
WHERE id = 'b26409bd-cdb5-42a4-8e5c-97b019945454' AND (image_url IS NULL OR btrim(image_url) = '');

-- barclays-legends / Steven Gerrard
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/d/d5/Steven_Gerrard_2018.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Steven_Gerrard',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Steven Gerrard',
  image_verified = false
WHERE id = '840fa735-1081-4fbb-9160-d7ec2a61f4bc' AND (image_url IS NULL OR btrim(image_url) = '');

-- barclays-legends / Thierry Henry
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/b/b9/Thierry_Henry_%2851649035951%29_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Thierry_Henry',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Thierry Henry',
  image_verified = false
WHERE id = 'bc45dc47-1fba-433d-9aa6-5e50a81595bf' AND (image_url IS NULL OR btrim(image_url) = '');

-- barclays-legends / Yaya Touré
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/b/b7/Yaya_Tour%C3%A9_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Yaya_Tour%C3%A9',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Yaya Touré',
  image_verified = false
WHERE id = 'bce5b63b-45ea-4a8d-854c-17749805f4e8' AND (image_url IS NULL OR btrim(image_url) = '');

-- male-celebrities / Chris Evans
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/d/d5/Chris_Evans_at_the_2025_Toronto_International_Film_Festival_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Chris_Evans_(actor)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Chris Evans (actor)',
  image_verified = false
WHERE id = '6d419021-ead4-4c0d-9b4a-8385eb94fa23' AND (image_url IS NULL OR btrim(image_url) = '');

-- male-celebrities / Ryan Gosling
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/0/08/GoslingBFI081223_%2810_of_30%29_%2853389077811%29_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Ryan_Gosling',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Ryan Gosling',
  image_verified = false
WHERE id = '39bb1656-92f2-4a33-86d1-7998601c3712' AND (image_url IS NULL OR btrim(image_url) = '');

-- female-celebrities / Emma Watson
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/7/7f/Emma_Watson_2013.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Emma_Watson',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Emma Watson',
  image_verified = false
WHERE id = '1763ca19-d707-4ad6-a210-c86cafec5b81' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / Batista
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ad/Fulg%C3%AAncio_Batista_1955_%283x4_cropped%29.tif/lossless-page1-330px-Fulg%C3%AAncio_Batista_1955_%283x4_cropped%29.tif.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Fulgencio_Batista',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Fulgencio Batista',
  image_verified = false
WHERE id = 'c3fa42a4-b5df-4b8c-941e-bb97542087b3' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / Bayley
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/9b/Bayley%2C_WrestleMania_XL_in_2024_2.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Bayley_(wrestler)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Bayley (wrestler)',
  image_verified = false
WHERE id = 'd000e6bb-2c2e-488b-8781-cfbfed6cb40f' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / Bianca Belair
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/e/e8/Bianca_Belair_Texas_2023.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Bianca_Belair',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Bianca Belair',
  image_verified = false
WHERE id = '22d74b9e-bc69-42a8-8a61-ecdb0f5660c7' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / Booker T
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/1/1b/Booker_T_Washington_retouched_flattened-crop.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Booker_T._Washington',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Booker T. Washington',
  image_verified = false
WHERE id = '730ccad0-f189-424a-865b-5a58c7324bf8' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / Brock Lesnar
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/7/71/Brock_Lesnar_-_WWE_Champion.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Brock_Lesnar_-_WWE_Champion.jpg',
  image_author = 'RJL20',
  image_licence = 'CC BY-SA 2.0',
  image_attribution = 'RJL20 · CC BY-SA 2.0',
  image_verified = false
WHERE id = '3e31a385-e5c3-4947-9c2a-d8d0a5ff1473' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / Bruno Sammartino
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/c/c8/Bruno_WWWF_Champion.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Bruno_Sammartino',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Bruno Sammartino',
  image_verified = false
WHERE id = 'b67bbda8-91c5-467c-9b05-3239ff5c37f7' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / Chris Jericho
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/b/bd/Chris_Jericho_GalaxyCon_Raleigh_July%2C_25%2C_2026_681.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Chris_Jericho',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Chris Jericho',
  image_verified = false
WHERE id = '9a3919a2-cf95-41eb-b9fe-f4b5fe3c252f' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / Cody Rhodes
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/3/37/Cody_Rhodes_Fort_Bragg_Army_250_Birthday_Celebration_%28headshot%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Cody_Rhodes',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Cody Rhodes',
  image_verified = false
WHERE id = 'e923ca41-3b95-4e89-8b1d-e4beb38bcdc1' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / Daniel Bryan
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/3/39/Bryan_Danielson_2022-03-23_%283x4_cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Bryan_Danielson',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Bryan Danielson',
  image_verified = false
WHERE id = 'fd4dd24d-c2e0-4d18-a9b3-c38b1bd06a19' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / Edge
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/97/Edgar_Allan_Poe%2C_circa_1849%2C_restored%2C_squared_off.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Edgar_Allan_Poe',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Edgar Allan Poe',
  image_verified = false
WHERE id = 'e319227a-cf0c-42fa-842e-cde01d7cc600' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / Goldberg
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/d/d2/Siegelmarke_Magistrat_zu_Goldberg_in_Schlesien_W0226357.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Siegelmarke_Magistrat_zu_Goldberg_in_Schlesien_W0226357.jpg',
  image_author = 'Unknown authorUnknown author',
  image_licence = 'Public domain',
  image_attribution = 'Unknown authorUnknown author · Public domain',
  image_verified = false
WHERE id = '56b83b4d-f2db-4d3e-9346-067af9f22396' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / Gunther
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/e/ee/Peter_von_Cornelius_Hagen_versenkt_den_Nibelungenhort_1859.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Gunther',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Gunther',
  image_verified = false
WHERE id = '2a2d0e70-ced9-4d09-8304-69108182062a' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / Jeff Hardy
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/6/61/Jeff_Hardy_GalaxyCon_Des_Moines_September%2C11%2C20262107.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Jeff_Hardy',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Jeff Hardy',
  image_verified = false
WHERE id = '4b95338c-d402-4f99-9aed-0d26af1ca4f8' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / Jey Uso
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/0/03/Jey_Uso_RR25_%281%29_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Jey_Uso',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Jey Uso',
  image_verified = false
WHERE id = '228926d4-77fb-435c-8ad1-5fced588934f' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / Jimmy Uso
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/5/5c/Jimmy_Uso_2024_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Jimmy_Uso',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Jimmy Uso',
  image_verified = false
WHERE id = '629549ff-4dc1-458b-9970-b37317411bdd' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / Kane
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/f/f0/GlennJacobs2024.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Kane_(wrestler)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Kane (wrestler)',
  image_verified = false
WHERE id = '96c1b9f1-d7ea-4047-a50b-de0c9061aba0' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / Lita
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/5/50/Amy_Dumas_at_CCR_Ontario_2024.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Lita_(wrestler)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Lita (wrestler)',
  image_verified = false
WHERE id = '4b386fbf-f16d-4a83-81b3-7ffbc7e06997' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / Rhea Ripley
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/f/fc/Rhea_Ripley%2C_April_2024_%28cropped%29_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Rhea_Ripley',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Rhea Ripley',
  image_verified = false
WHERE id = '6eabf694-660c-47c4-98fb-6dbfbbded6dc' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / Sami Zayn
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/7/7a/Sami_Zayn_March_2023.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Sami_Zayn',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Sami Zayn',
  image_verified = false
WHERE id = '9c73442d-7148-4a72-b00a-de6e948e2b1a' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / The Rock
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/c/c2/Original_Rocky_Horror_Picture_Show_poster.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/The_Rocky_Horror_Picture_Show',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: The Rocky Horror Picture Show',
  image_verified = false
WHERE id = '8244211e-7917-4c29-a7ca-4eed8dbed549' AND (image_url IS NULL OR btrim(image_url) = '');

-- wwe-wrestlers / Triple H
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/a/a0/P20250731DT-0076_Paul_Levesque_2025.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Triple_H',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Triple H',
  image_verified = false
WHERE id = '3f244cd1-c72f-43fa-b508-a0653c8b5a9e' AND (image_url IS NULL OR btrim(image_url) = '');

-- singers-artists / A$AP Rocky
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/c/ce/A%24AP_Rocky_performing_at_Hovefestivalen_2013.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:A$AP_Rocky_performing_at_Hovefestivalen_2013.jpg',
  image_author = 'Jørund Føreland Pedersen',
  image_licence = 'CC BY-SA 3.0',
  image_attribution = 'Jørund Føreland Pedersen · CC BY-SA 3.0',
  image_verified = false
WHERE id = '2be55e02-0926-4966-99f7-6f0a115eda8a' AND (image_url IS NULL OR btrim(image_url) = '');

-- singers-artists / AKA
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/8/88/Parure_et_mode_africaine_famille_akan.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Akan_people',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Akan people',
  image_verified = false
WHERE id = 'dd424846-8b33-448a-b5aa-ff94d512ffe7' AND (image_url IS NULL OR btrim(image_url) = '');

-- singers-artists / Bruno Mars
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/b/b0/BrunoMars24KMagicWorldTourLive_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Bruno_Mars',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Bruno Mars',
  image_verified = false
WHERE id = 'c20eeda0-0a91-430d-9c00-37a1259acee8' AND (image_url IS NULL OR btrim(image_url) = '');

-- singers-artists / Burna Boy
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/c/ce/Untold_2024_-Burna_Boy_%2853926047977%29_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Burna_Boy',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Burna Boy',
  image_verified = false
WHERE id = '6e96723d-6df7-45fe-8f78-76f7ef3bf8a1' AND (image_url IS NULL OR btrim(image_url) = '');

-- singers-artists / Drake
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/1/15/Drake_at_The_Carter_Effect_2017_%2836818935200%29_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Drake_(musician)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Drake (musician)',
  image_verified = false
WHERE id = 'd41019b8-9561-42d9-a766-52149285ea25' AND (image_url IS NULL OR btrim(image_url) = '');

-- singers-artists / Wizkid
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/b/b6/Artworks-UWHjOik17qMFy0Sb-64tibA-t500x500.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Wizkid',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Wizkid',
  image_verified = false
WHERE id = '83ad1187-6bb9-4504-94a5-a5ae09cb0c5e' AND (image_url IS NULL OR btrim(image_url) = '');

-- anime-characters / Ainz Ooal Gown
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a6/Cosplay_of_Ainz_Ooal_Gown_at_Made_in_Asia_2019_%2846442448815%29.jpg/960px-Cosplay_of_Ainz_Ooal_Gown_at_Made_in_Asia_2019_%2846442448815%29.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Cosplay_of_Ainz_Ooal_Gown_at_Made_in_Asia_2019_(46442448815).jpg',
  image_author = 'Miguel Discart',
  image_licence = 'CC BY-SA 2.0',
  image_attribution = 'Miguel Discart · CC BY-SA 2.0',
  image_verified = false
WHERE id = '5e281c26-2baa-4a4c-888c-24f81e0e4792' AND (image_url IS NULL OR btrim(image_url) = '');

-- anime-characters / Alucard (Hellsing)
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/e/eb/Alucard-sotn.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Alucard_(Castlevania)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Alucard (Castlevania)',
  image_verified = false
WHERE id = 'eb0b2dcf-3489-481b-b34e-4b9adffb4e46' AND (image_url IS NULL OR btrim(image_url) = '');

-- anime-characters / Edward Elric
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/b/b5/Edward85as.JPG',
  image_source_url = 'https://en.wikipedia.org/wiki/Edward_Elric',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Edward Elric',
  image_verified = false
WHERE id = 'd1ffcf2e-34c2-4fba-9771-a77df06f3a37' AND (image_url IS NULL OR btrim(image_url) = '');

-- anime-characters / Eren Yeager
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c4/Cosplay_of_Eren_Yeager_and_The_Female_Titan_%28Annie_Leonhart%29_from_Attack_on_Titan_at_FanimeCon_2023_%2853055638546%29.jpg/960px-Cosplay_of_Eren_Yeager_and_The_Female_Titan_%28Annie_Leonhart%29_from_Attack_on_Titan_at_FanimeCon_2023_%2853055638546%29.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Cosplay_of_Eren_Yeager_and_The_Female_Titan_(Annie_Leonhart)_from_Attack_on_Titan_at_FanimeCon_2023_(53055638546).jpg',
  image_author = 'LX-Designs from SF Bay Area, CA',
  image_licence = 'CC BY-SA 2.0',
  image_attribution = 'LX-Designs from SF Bay Area, CA · CC BY-SA 2.0',
  image_verified = false
WHERE id = '268a6250-8fa9-4420-9354-b4538114527d' AND (image_url IS NULL OR btrim(image_url) = '');

-- anime-characters / Gojo Satoru
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/9/96/SatoruGojomanga.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Satoru_Gojo',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Satoru Gojo',
  image_verified = false
WHERE id = '7a507e14-9967-428e-b9e4-11e31206854d' AND (image_url IS NULL OR btrim(image_url) = '');

-- anime-characters / Gon Freecss
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/a/a1/GonFreecsmanga.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Gon_Freecss',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Gon Freecss',
  image_verified = false
WHERE id = '2380dcdc-7297-4e98-9154-9a09bbbccd62' AND (image_url IS NULL OR btrim(image_url) = '');

-- anime-characters / Ichigo Kurosaki
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/1/1e/IchigoKurosakiBleach.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Ichigo_Kurosaki',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Ichigo Kurosaki',
  image_verified = false
WHERE id = '804fbf6b-94b5-40c2-89b9-b28fffac37ad' AND (image_url IS NULL OR btrim(image_url) = '');

-- anime-characters / Kaguya Otsutsuki
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/4/44/Major_Konoha.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/List_of_Naruto_characters',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: List of Naruto characters',
  image_verified = false
WHERE id = 'cfa9a0ad-b06d-4de4-8079-a697113333ea' AND (image_url IS NULL OR btrim(image_url) = '');

-- anime-characters / Kaneki
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/5/56/Kimberly_Kane_2010_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Kimberly_Kane',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Kimberly Kane',
  image_verified = false
WHERE id = '71b6d764-c2c8-4f8d-b7de-da428f2dcf4d' AND (image_url IS NULL OR btrim(image_url) = '');

-- anime-characters / Light Yagami
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/0/0c/Light_from_Death_Note.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Light_Yagami',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Light Yagami',
  image_verified = false
WHERE id = 'a91a44f5-acfb-4ccd-a9ce-85f5a4cdbb0d' AND (image_url IS NULL OR btrim(image_url) = '');

-- anime-characters / Luffy
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/c/cb/Monkey_D_Luffy.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Monkey_D._Luffy',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Monkey D. Luffy',
  image_verified = false
WHERE id = '92871990-2eb5-4868-bc3f-aa206693c801' AND (image_url IS NULL OR btrim(image_url) = '');

-- anime-characters / Madara Uchiha
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/e/eb/Madara_Uchiha.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Madara_Uchiha',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Madara Uchiha',
  image_verified = false
WHERE id = 'd7b1f793-d2b9-4556-9a7d-8994fb9eb6eb' AND (image_url IS NULL OR btrim(image_url) = '');

-- anime-characters / Rengoku
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/2/2f/Rengoku_Box_Art.jpeg',
  image_source_url = 'https://en.wikipedia.org/wiki/Rengoku%3A_The_Tower_of_Purgatory',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Rengoku: The Tower of Purgatory',
  image_verified = false
WHERE id = 'e73cb9d7-205c-461c-b198-0e802b675b51' AND (image_url IS NULL OR btrim(image_url) = '');

-- anime-characters / Ryomen Sukuna
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/9/90/Sukuna_%28chapter_117%29.webp',
  image_source_url = 'https://en.wikipedia.org/wiki/Ryomen_Sukuna',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Ryomen Sukuna',
  image_verified = false
WHERE id = '265b27d8-1795-4a03-bd4e-09d1c12bebfd' AND (image_url IS NULL OR btrim(image_url) = '');

-- anime-characters / Sasuke Uchiha
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/4/42/SasukeKishimoto.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Sasuke_Uchiha',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Sasuke Uchiha',
  image_verified = false
WHERE id = '825d2c8d-bf93-4cd3-a6c5-1b824a0788b0' AND (image_url IS NULL OR btrim(image_url) = '');

-- anime-characters / Tanjiro Kamado
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/e/ea/Tanjirou_manga.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Tanjiro_Kamado',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Tanjiro Kamado',
  image_verified = false
WHERE id = '10ffb630-6086-44eb-adfb-8ef356cd4c2d' AND (image_url IS NULL OR btrim(image_url) = '');

-- anime-characters / Thorfinn
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/3/38/Thorfinn_Karlsefni_1918.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Thorfinn_Karlsefni',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Thorfinn Karlsefni',
  image_verified = false
WHERE id = 'f26de484-ca6c-4698-9682-276dc826d1e6' AND (image_url IS NULL OR btrim(image_url) = '');

-- anime-characters / Vegeta
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/8/88/Vegeta_Dragon_Ball.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Vegeta',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Vegeta',
  image_verified = false
WHERE id = '671a0e02-3533-49e8-bcce-81d7e2bf4215' AND (image_url IS NULL OR btrim(image_url) = '');

-- anime-characters / Whis
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/68/Dragon_Ball_Cast.PNG',
  image_source_url = 'https://en.wikipedia.org/wiki/List_of_Dragon_Ball_characters',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: List of Dragon Ball characters',
  image_verified = false
WHERE id = '4dbcf2ce-033f-432c-a4c6-481325dcdc30' AND (image_url IS NULL OR btrim(image_url) = '');

-- anime-characters / Zoro
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/5/5d/Faravahar_on_Fire_Temple%2C_Yazd.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Zoroastrianism',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Zoroastrianism',
  image_verified = false
WHERE id = '6b210b62-7baf-48f7-bb9b-c9168ed7a1d6' AND (image_url IS NULL OR btrim(image_url) = '');

-- waifus / Aerith Gainsborough
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/2/2f/Aerith_Gainsborough.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Aerith_Gainsborough',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Aerith Gainsborough',
  image_verified = false
WHERE id = '60739488-1b62-4c1e-ad84-70fce01251ae' AND (image_url IS NULL OR btrim(image_url) = '');

-- waifus / Chi-Chi
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/5/57/Chichijima-retto.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Chichijima',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Chichijima',
  image_verified = false
WHERE id = 'df4c1877-3715-4cc3-9bc7-9d8705398cbd' AND (image_url IS NULL OR btrim(image_url) = '');

-- waifus / Chun-Li
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/1/1c/Nicki_Minaj_-_Chun-Li.jpeg',
  image_source_url = 'https://en.wikipedia.org/wiki/Chun-Li_(song)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Chun-Li (song)',
  image_verified = false
WHERE id = '1e2792d8-861f-49da-aff6-e22678c1e1dd' AND (image_url IS NULL OR btrim(image_url) = '');

-- waifus / Ciri
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0f/Cirith_Ungol_-_2022216160616_2022-08-04_Wacken_-_Sven_-_5DS_R_-_0316_-_5DSR7403.jpg/3840px-Cirith_Ungol_-_2022216160616_2022-08-04_Wacken_-_Sven_-_5DS_R_-_0316_-_5DSR7403.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Cirith_Ungol_(band)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Cirith Ungol (band)',
  image_verified = false
WHERE id = '8f888b61-66ad-4a71-8938-d64128052b06' AND (image_url IS NULL OR btrim(image_url) = '');

-- waifus / Faye Valentine
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/dc/Anime_Expo_2011_-_Cowboy_Beebop_characters.jpg/960px-Anime_Expo_2011_-_Cowboy_Beebop_characters.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Anime_Expo_2011_-_Cowboy_Beebop_characters.jpg',
  image_author = 'Doug Kline',
  image_licence = 'CC BY 2.0',
  image_attribution = 'Doug Kline · CC BY 2.0',
  image_verified = false
WHERE id = '8ad5d6b6-202f-4964-ba27-94bf6445b82c' AND (image_url IS NULL OR btrim(image_url) = '');

-- waifus / Himeno
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d8/Himeno_Sakatsume_%282026_US_Open%29_01_%28cropped%29.jpg/1920px-Himeno_Sakatsume_%282026_US_Open%29_01_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Himeno_Sakatsume',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Himeno Sakatsume',
  image_verified = false
WHERE id = '8c3ca920-acb5-4add-8708-e091c4c6681b' AND (image_url IS NULL OR btrim(image_url) = '');

-- waifus / Juri Han
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/3/37/Juri.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Juri_(Street_Fighter)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Juri (Street Fighter)',
  image_verified = false
WHERE id = 'bbd2f767-7c65-494a-b720-6198f16ae961' AND (image_url IS NULL OR btrim(image_url) = '');

-- waifus / Mei Terumi
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/4/44/Major_Konoha.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/List_of_Naruto_characters',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: List of Naruto characters',
  image_verified = false
WHERE id = '658170af-cc9f-4505-9361-15ba6d6185e2' AND (image_url IS NULL OR btrim(image_url) = '');

-- waifus / Mileena
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/e/ec/Mileena_-_MK1_render.webp',
  image_source_url = 'https://en.wikipedia.org/wiki/Mileena',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Mileena',
  image_verified = false
WHERE id = '4cebb9fe-f122-49c6-99a1-93c5358df206' AND (image_url IS NULL OR btrim(image_url) = '');

-- waifus / Nami
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/00/Flag_of_Namibia.svg/960px-Flag_of_Namibia.svg.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Namibia',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Namibia',
  image_verified = false
WHERE id = '37f3f855-5edc-488d-a497-87b7245d68ca' AND (image_url IS NULL OR btrim(image_url) = '');

-- dragon-ball-z-characters / Android 16
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/2/2d/Android_16_home_screen_screenshot.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Android_16',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Android 16',
  image_verified = false
WHERE id = 'f261c47b-f929-4413-ae0a-36f28c608265' AND (image_url IS NULL OR btrim(image_url) = '');

-- dragon-ball-z-characters / Android 18
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1a/Android_phone.jpg/3840px-Android_phone.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/List_of_Android_smartphones',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: List of Android smartphones',
  image_verified = false
WHERE id = '689b3f4f-ec15-4648-9929-297133760484' AND (image_url IS NULL OR btrim(image_url) = '');

-- dragon-ball-z-characters / Bardock
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/2/24/BardockSaiyan.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Bardock',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Bardock',
  image_verified = false
WHERE id = 'd7fa4c26-7f78-4b2b-8e3a-fd4cdf2ff1cb' AND (image_url IS NULL OR btrim(image_url) = '');

-- dragon-ball-z-characters / Broly
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/3/34/Broly_DBS_Movie.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Broly',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Broly',
  image_verified = false
WHERE id = '146d5a6a-f8a7-46a6-b418-489672fa80c0' AND (image_url IS NULL OR btrim(image_url) = '');

-- dragon-ball-z-characters / Captain Ginyu
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/68/Dragon_Ball_Cast.PNG',
  image_source_url = 'https://en.wikipedia.org/wiki/List_of_Dragon_Ball_characters',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: List of Dragon Ball characters',
  image_verified = false
WHERE id = 'acb37330-3fc8-48b2-a700-c47cab7a27d9' AND (image_url IS NULL OR btrim(image_url) = '');

-- dragon-ball-z-characters / Chi-Chi
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/5/57/Chichijima-retto.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Chichijima',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Chichijima',
  image_verified = false
WHERE id = '0a1ffe2b-1045-42a0-bea6-b544507067c7' AND (image_url IS NULL OR btrim(image_url) = '');

-- dragon-ball-z-characters / Cooler
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/6/6d/PortableIceChestPatent1955.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Cooler',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Cooler',
  image_verified = false
WHERE id = '32d1282f-e8b9-48dd-af9d-a9c05d82108d' AND (image_url IS NULL OR btrim(image_url) = '');

-- dragon-ball-z-characters / Dabura
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/68/Dragon_Ball_Cast.PNG',
  image_source_url = 'https://en.wikipedia.org/wiki/List_of_Dragon_Ball_characters',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: List of Dragon Ball characters',
  image_verified = false
WHERE id = '9872f740-f958-4d93-ae32-b8951022f671' AND (image_url IS NULL OR btrim(image_url) = '');

-- dragon-ball-z-characters / Dende
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/3/3c/Dendera_7_977.PNG',
  image_source_url = 'https://en.wikipedia.org/wiki/Dendera_temple_complex',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Dendera temple complex',
  image_verified = false
WHERE id = '7f178023-e3db-4342-8cb9-a2c2b34996a9' AND (image_url IS NULL OR btrim(image_url) = '');

-- dragon-ball-z-characters / Dodoria
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/68/Dragon_Ball_Cast.PNG',
  image_source_url = 'https://en.wikipedia.org/wiki/List_of_Dragon_Ball_characters',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: List of Dragon Ball characters',
  image_verified = false
WHERE id = '101e19e7-5f8f-4e5d-a448-6bdb161ae258' AND (image_url IS NULL OR btrim(image_url) = '');

-- dragon-ball-z-characters / Dr. Gero
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/a/ab/Red_Ribbon_Army_Logo.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Red_Ribbon_Army',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Red Ribbon Army',
  image_verified = false
WHERE id = 'f836335d-6663-43d4-b7c9-70798ebd80da' AND (image_url IS NULL OR btrim(image_url) = '');

-- dragon-ball-z-characters / Final Form Frieza
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/4/4a/As_Friends_Rust_at_The_Fest_2015.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/As_Friends_Rust_discography',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: As Friends Rust discography',
  image_verified = false
WHERE id = 'd6b1221b-0643-43c1-8201-d7d0aceff223' AND (image_url IS NULL OR btrim(image_url) = '');

-- dragon-ball-z-characters / Frieza
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/d/dc/Freeza_title_page.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Frieza',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Frieza',
  image_verified = false
WHERE id = '6b000fd8-112c-4cf9-b8ac-7b2e2817562a' AND (image_url IS NULL OR btrim(image_url) = '');

-- dragon-ball-z-characters / Gogeta
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/68/Dragon_Ball_Cast.PNG',
  image_source_url = 'https://en.wikipedia.org/wiki/List_of_Dragon_Ball_characters',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: List of Dragon Ball characters',
  image_verified = false
WHERE id = '575fcd9a-2bf4-43c9-ae93-702066974882' AND (image_url IS NULL OR btrim(image_url) = '');

-- dragon-ball-z-characters / Gohan
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/b/bf/AdultSonGohan.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Gohan',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Gohan',
  image_verified = false
WHERE id = 'cb5aa2bd-92c0-46da-a936-1a80664da84f' AND (image_url IS NULL OR btrim(image_url) = '');

-- dragon-ball-z-characters / Goten
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/68/Dragon_Ball_Cast.PNG',
  image_source_url = 'https://en.wikipedia.org/wiki/List_of_Dragon_Ball_characters',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: List of Dragon Ball characters',
  image_verified = false
WHERE id = '5a0461a5-c6c0-4b79-bdf6-a7a046eb46ec' AND (image_url IS NULL OR btrim(image_url) = '');

-- dragon-ball-z-characters / Gotenks
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/68/Dragon_Ball_Cast.PNG',
  image_source_url = 'https://en.wikipedia.org/wiki/List_of_Dragon_Ball_characters',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: List of Dragon Ball characters',
  image_verified = false
WHERE id = 'f1e02802-f9d6-4c4d-bb47-265059b5d667' AND (image_url IS NULL OR btrim(image_url) = '');

-- dragon-ball-z-characters / Grandpa Gohan
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/68/Dragon_Ball_Cast.PNG',
  image_source_url = 'https://en.wikipedia.org/wiki/List_of_Dragon_Ball_characters',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: List of Dragon Ball characters',
  image_verified = false
WHERE id = 'd6b048af-d843-4eaa-9d82-1331ae0fff80' AND (image_url IS NULL OR btrim(image_url) = '');

-- dragon-ball-z-characters / Kid Buu
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/6c/MajinBooDaizenshuu.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Majin_Buu',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Majin Buu',
  image_verified = false
WHERE id = 'b42972df-98b7-4756-8897-1dc540b16485' AND (image_url IS NULL OR btrim(image_url) = '');

-- dragon-ball-z-characters / Korin
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/e/ec/Harmony_Korine_at_81st_Venice_Film_Festival_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Harmony_Korine',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Harmony Korine',
  image_verified = false
WHERE id = '9df89469-2749-4509-bfb7-3bc011bba785' AND (image_url IS NULL OR btrim(image_url) = '');

-- dragon-ball-z-characters / Krillin
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/0/04/Kuririn.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Krillin',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Krillin',
  image_verified = false
WHERE id = '934d59ef-21ee-4828-bb58-00de6f7052ac' AND (image_url IS NULL OR btrim(image_url) = '');

-- dragon-ball-z-characters / Majin Buu
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/6c/MajinBooDaizenshuu.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Majin_Buu',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Majin Buu',
  image_verified = false
WHERE id = 'ec83cf29-302b-4948-b8ce-da2cf86f6dc3' AND (image_url IS NULL OR btrim(image_url) = '');

-- dragon-ball-z-characters / Majin Vegeta
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/8/88/Vegeta_Dragon_Ball.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Vegeta',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Vegeta',
  image_verified = false
WHERE id = '26facf2e-8b3a-494c-80c0-242b77956ade' AND (image_url IS NULL OR btrim(image_url) = '');

-- dragon-ball-z-characters / Master Roshi
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/e/e0/Kame-Sennin_First_Appearance.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Master_Roshi',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Master Roshi',
  image_verified = false
WHERE id = '54ba5cbc-8aef-490c-9f2d-b5d892614cfc' AND (image_url IS NULL OR btrim(image_url) = '');

-- dragon-ball-z-characters / Mr. Popo
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/b/b8/MrPopoDragonBall.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Mr._Popo',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Mr. Popo',
  image_verified = false
WHERE id = '5b32950a-53de-4114-b680-1307313a7d5d' AND (image_url IS NULL OR btrim(image_url) = '');

-- dragon-ball-z-characters / Nappa
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/95/Napa_cabbages.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Napa_cabbage',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Napa cabbage',
  image_verified = false
WHERE id = 'e34cbc51-0b2c-4056-9b5f-041ee34a0227' AND (image_url IS NULL OR btrim(image_url) = '');

-- dragon-ball-z-characters / Oolong
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/a/a1/Oolong_tea_leaf.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Oolong',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Oolong',
  image_verified = false
WHERE id = '4d0740e3-ca28-47b0-84ed-26a686b5c977' AND (image_url IS NULL OR btrim(image_url) = '');

-- dragon-ball-z-characters / Perfect Cell
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/7/70/Cell_lithograph.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Cell_(Dragon_Ball)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Cell (Dragon Ball)',
  image_verified = false
WHERE id = 'a651cf42-dcb3-467f-9f71-80703c81eb3a' AND (image_url IS NULL OR btrim(image_url) = '');

-- dragon-ball-z-characters / Piccolo
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/b/b6/Piccolo.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Piccolo',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Piccolo',
  image_verified = false
WHERE id = '9caaac10-8470-4fb7-8e01-ff294c17936c' AND (image_url IS NULL OR btrim(image_url) = '');

-- dragon-ball-z-characters / Pikkon
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/68/Dragon_Ball_Cast.PNG',
  image_source_url = 'https://en.wikipedia.org/wiki/List_of_Dragon_Ball_characters',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: List of Dragon Ball characters',
  image_verified = false
WHERE id = '588ad5b1-b6ba-4b9a-be24-b336941996a8' AND (image_url IS NULL OR btrim(image_url) = '');

-- dragon-ball-z-characters / Super Buu
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/6c/MajinBooDaizenshuu.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Majin_Buu',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Majin Buu',
  image_verified = false
WHERE id = '5ccd405a-0dbd-48a5-be15-1ecd6cf14343' AND (image_url IS NULL OR btrim(image_url) = '');

-- dragon-ball-z-characters / Super Saiyan Goku
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/45/NYCC_2016_-_Super_Saiyan_Blue_Goku_%2830227483945%29.jpg/960px-NYCC_2016_-_Super_Saiyan_Blue_Goku_%2830227483945%29.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:NYCC_2016_-_Super_Saiyan_Blue_Goku_(30227483945).jpg',
  image_author = 'istolethetv from NYC, USA',
  image_licence = 'CC BY 2.0',
  image_attribution = 'istolethetv from NYC, USA · CC BY 2.0',
  image_verified = false
WHERE id = '584495df-3a44-406c-9e53-1addee300171' AND (image_url IS NULL OR btrim(image_url) = '');

-- dragon-ball-z-characters / Supreme Kai
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/68/Dragon_Ball_Cast.PNG',
  image_source_url = 'https://en.wikipedia.org/wiki/List_of_Dragon_Ball_characters',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: List of Dragon Ball characters',
  image_verified = false
WHERE id = '4d4a50e8-22ad-4121-94be-180d72e7916f' AND (image_url IS NULL OR btrim(image_url) = '');

-- dragon-ball-z-characters / Tien
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c8/Learner_Tien_%282024_US_Open%29_04.jpg/1280px-Learner_Tien_%282024_US_Open%29_04.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Learner_Tien',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Learner Tien',
  image_verified = false
WHERE id = 'f6d6beb0-15f6-40e3-939a-f80d1f97ed6c' AND (image_url IS NULL OR btrim(image_url) = '');

-- dragon-ball-z-characters / Vegeta
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/8/88/Vegeta_Dragon_Ball.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Vegeta',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Vegeta',
  image_verified = false
WHERE id = 'f2b36976-76a6-4f5a-9681-72b3ed71cfeb' AND (image_url IS NULL OR btrim(image_url) = '');

-- dragon-ball-z-characters / Vegito
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/68/Dragon_Ball_Cast.PNG',
  image_source_url = 'https://en.wikipedia.org/wiki/List_of_Dragon_Ball_characters',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: List of Dragon Ball characters',
  image_verified = false
WHERE id = '05beb14e-d00a-45bf-b3e0-08415dcaedbd' AND (image_url IS NULL OR btrim(image_url) = '');

-- dragon-ball-z-characters / Zarbon
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/68/Dragon_Ball_Cast.PNG',
  image_source_url = 'https://en.wikipedia.org/wiki/List_of_Dragon_Ball_characters',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: List of Dragon Ball characters',
  image_verified = false
WHERE id = 'db0f31ed-9ab9-4396-9c03-c21f34ace891' AND (image_url IS NULL OR btrim(image_url) = '');

-- tekken-characters / Alisa Bosconovitch
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/5/5c/Tekken_Characters.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Characters_of_the_Tekken_series',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Characters of the Tekken series',
  image_verified = false
WHERE id = '875ca6ea-f85a-418d-b868-93a7a9c3ddf3' AND (image_url IS NULL OR btrim(image_url) = '');

-- tekken-characters / Anna Williams
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/a/ae/Anna_Williamson_London_2015.JPG',
  image_source_url = 'https://en.wikipedia.org/wiki/Anna_Williamson',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Anna Williamson',
  image_verified = false
WHERE id = '6d30dda0-e8d1-4c15-8d69-c85931d8286d' AND (image_url IS NULL OR btrim(image_url) = '');

-- tekken-characters / Armor King
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/5/5c/Tekken_Characters.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Characters_of_the_Tekken_series',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Characters of the Tekken series',
  image_verified = false
WHERE id = '59ffc46d-b3f0-4a3f-a0db-f5334a712715' AND (image_url IS NULL OR btrim(image_url) = '');

-- tekken-characters / Asuka Kazama
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/5/5c/Tekken_Characters.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Characters_of_the_Tekken_series',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Characters of the Tekken series',
  image_verified = false
WHERE id = 'fcda2237-a835-4b6e-8440-489544e2a32b' AND (image_url IS NULL OR btrim(image_url) = '');

-- tekken-characters / Bob
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/2/2a/DylanYoungKilkenny140719v2_%2850_of_52%29_%2852246124397%29_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Bob_Dylan',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Bob Dylan',
  image_verified = false
WHERE id = '1ec16bec-d4c7-4a76-82a4-db60927794d4' AND (image_url IS NULL OR btrim(image_url) = '');

-- tekken-characters / Bryan Fury
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/5/5c/Tekken_Characters.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Characters_of_the_Tekken_series',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Characters of the Tekken series',
  image_verified = false
WHERE id = 'edfe0a58-7c98-4beb-adf8-1d3dc00ca818' AND (image_url IS NULL OR btrim(image_url) = '');

-- tekken-characters / Heihachi Mishima
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/4/4b/Heihachi_Mishima_%28T7%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Heihachi_Mishima',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Heihachi Mishima',
  image_verified = false
WHERE id = '495bd2fe-4541-45ad-9896-d89a0336a8f9' AND (image_url IS NULL OR btrim(image_url) = '');

-- tekken-characters / Hwoarang
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/5/5c/Tekken_Characters.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Characters_of_the_Tekken_series',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Characters of the Tekken series',
  image_verified = false
WHERE id = '56b25163-2f09-47d8-9f0a-30248ce286bb' AND (image_url IS NULL OR btrim(image_url) = '');

-- tekken-characters / Julia Chang
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/b/b7/Michelle_and_Julia_Chang_%28Native_American_attire%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Michelle_and_Julia_Chang',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Michelle and Julia Chang',
  image_verified = false
WHERE id = 'b5dd92bd-b242-456f-a99b-d984f7dae5d1' AND (image_url IS NULL OR btrim(image_url) = '');

-- tekken-characters / Kazuya Mishima
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ab/Kazuya_Mishima.jpg/960px-Kazuya_Mishima.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Kazuya_Mishima.jpg',
  image_author = 'Bandai Namco Entertainment America',
  image_licence = 'CC BY 3.0',
  image_attribution = 'Bandai Namco Entertainment America · CC BY 3.0',
  image_verified = false
WHERE id = '4b14279d-bdb7-468c-bfed-fec64c65b8aa' AND (image_url IS NULL OR btrim(image_url) = '');

-- tekken-characters / Kuma
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/2/2a/Akshay_Kumar_National_Award_for_Padman_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Akshay_Kumar',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Akshay Kumar',
  image_verified = false
WHERE id = '092ffeb6-49a9-4b95-8e89-e7f6a3304b33' AND (image_url IS NULL OR btrim(image_url) = '');

-- tekken-characters / Lars Alexandersson
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/2/2b/Larstekkensix.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Lars_Alexandersson',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Lars Alexandersson',
  image_verified = false
WHERE id = '47186eba-c9b0-410e-b5e7-14222b26b1c5' AND (image_url IS NULL OR btrim(image_url) = '');

-- tekken-characters / Lee Chaolan
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/5/5c/Tekken_Characters.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Characters_of_the_Tekken_series',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Characters of the Tekken series',
  image_verified = false
WHERE id = '9e2b65e3-b600-4a25-ba63-447028e50291' AND (image_url IS NULL OR btrim(image_url) = '');

-- tekken-characters / Lei Wulong
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/5/5c/Tekken_Characters.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Characters_of_the_Tekken_series',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Characters of the Tekken series',
  image_verified = false
WHERE id = '0818037f-5e3c-4ccd-8c1d-4a208193806e' AND (image_url IS NULL OR btrim(image_url) = '');

-- tekken-characters / Lidia Sobieska
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8d/Lidia_Sobieska_captura_2.jpg/960px-Lidia_Sobieska_captura_2.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Lidia_Sobieska_captura_2.jpg',
  image_author = 'Bandai Namco Entertainment America',
  image_licence = 'CC BY 3.0',
  image_attribution = 'Bandai Namco Entertainment America · CC BY 3.0',
  image_verified = false
WHERE id = '431abf78-6088-4990-8b00-e4a645e66085' AND (image_url IS NULL OR btrim(image_url) = '');

-- tekken-characters / Lili
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/64/Liliuokalani%2C_c._1891.jpg/3840px-Liliuokalani%2C_c._1891.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Lili%CA%BBuokalani',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Liliʻuokalani',
  image_verified = false
WHERE id = 'cd8cc8c7-84ce-4824-a0a1-95908a293919' AND (image_url IS NULL OR btrim(image_url) = '');

-- tekken-characters / Ling Xiaoyu
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/3/3c/Tekken_8_Xiaoyu.webp',
  image_source_url = 'https://en.wikipedia.org/wiki/Ling_Xiaoyu',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Ling Xiaoyu',
  image_verified = false
WHERE id = 'dea7ccd8-b704-4040-89e6-7d286f26180a' AND (image_url IS NULL OR btrim(image_url) = '');

-- tekken-characters / Lucky Chloe
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/5/5c/Tekken_Characters.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Characters_of_the_Tekken_series',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Characters of the Tekken series',
  image_verified = false
WHERE id = 'e950f7b9-971d-4dcc-9414-a07339c0e6e9' AND (image_url IS NULL OR btrim(image_url) = '');

-- tekken-characters / Marshall Law
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/5/5c/Tekken_Characters.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Characters_of_the_Tekken_series',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Characters of the Tekken series',
  image_verified = false
WHERE id = 'd142b3d1-dce0-4828-8399-82234241d485' AND (image_url IS NULL OR btrim(image_url) = '');

-- tekken-characters / Mokujin
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/5/5c/Tekken_Characters.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Characters_of_the_Tekken_series',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Characters of the Tekken series',
  image_verified = false
WHERE id = 'b60b8593-bea4-413c-b2b4-a1715beb87b5' AND (image_url IS NULL OR btrim(image_url) = '');

-- tekken-characters / Nina Williams
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/3/31/Nina_Williams_%28T8%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Nina_Williams',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Nina Williams',
  image_verified = false
WHERE id = '6eb9d2eb-7418-4403-9278-8bfcc9e65a1d' AND (image_url IS NULL OR btrim(image_url) = '');

-- tekken-characters / Ogre
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/b/b5/Giovanni_Lanfranco_-_Norandino_and_Lucina_Discovered_by_the_Ogre_-_WGA12455.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Ogre',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Ogre',
  image_verified = false
WHERE id = '22b9bc56-8e54-4fe8-b08b-7e58ec145b6d' AND (image_url IS NULL OR btrim(image_url) = '');

-- tekken-characters / Paul Phoenix
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/5/5c/Tekken_Characters.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Characters_of_the_Tekken_series',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Characters of the Tekken series',
  image_verified = false
WHERE id = 'c7cb2fc5-2727-4cbc-9ea1-e65887bedae9' AND (image_url IS NULL OR btrim(image_url) = '');

-- tekken-characters / Reina
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/5/52/Pepe_Reina_2017.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Pepe_Reina',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Pepe Reina',
  image_verified = false
WHERE id = 'a1e675a2-ab08-41a5-8821-0078d665ee3b' AND (image_url IS NULL OR btrim(image_url) = '');

-- tekken-characters / Shaheen
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/52/Shaheen_Senate_Portrait.jpg/3840px-Shaheen_Senate_Portrait.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Jeanne_Shaheen',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Jeanne Shaheen',
  image_verified = false
WHERE id = 'b0c1a1fe-7ca6-4615-a460-5529e29f8d26' AND (image_url IS NULL OR btrim(image_url) = '');

-- tekken-characters / Wang Jinrei
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/5/5c/Tekken_Characters.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Characters_of_the_Tekken_series',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Characters of the Tekken series',
  image_verified = false
WHERE id = 'f561ee0f-a168-4a73-a68d-1fc53b198e63' AND (image_url IS NULL OR btrim(image_url) = '');

-- tekken-characters / Yoshimitsu
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/d/da/Yoshimitsu_Banno.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Yoshimitsu_Banno',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Yoshimitsu Banno',
  image_verified = false
WHERE id = '1f71035d-bca1-4285-8281-199e158878c0' AND (image_url IS NULL OR btrim(image_url) = '');

-- tekken-characters / Zafina
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/5/5c/Tekken_Characters.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Characters_of_the_Tekken_series',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Characters of the Tekken series',
  image_verified = false
WHERE id = '81801ab7-64b7-413e-8606-7504baf4c52c' AND (image_url IS NULL OR btrim(image_url) = '');

-- gta-women / Asuka Kasen
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/b/be/GTA3boxcover.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Grand_Theft_Auto_III',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Grand Theft Auto III',
  image_verified = false
WHERE id = 'b9461848-721c-4e8a-a2f9-a25e24e047ed' AND (image_url IS NULL OR btrim(image_url) = '');

-- gta-women / Cheryl
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/0/01/Cheryl_Cole_Cannes_2014.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Cheryl_(singer)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Cheryl (singer)',
  image_verified = false
WHERE id = '9838ddcd-525a-4808-bbaa-0768797aac1e' AND (image_url IS NULL OR btrim(image_url) = '');

-- gta-women / Denise Robinson
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/d/d2/Denise_Robinson_DA_MP.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Denise_Robinson',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Denise Robinson',
  image_verified = false
WHERE id = 'e6bc293a-0715-4df8-97da-1735e606827b' AND (image_url IS NULL OR btrim(image_url) = '');

-- gta-women / Elizabeta Torres
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/b/b7/Grand_Theft_Auto_IV_cover.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Grand_Theft_Auto_IV',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Grand Theft Auto IV',
  image_verified = false
WHERE id = '9f2bebe7-0e52-4483-9602-f1cc5f85c5bc' AND (image_url IS NULL OR btrim(image_url) = '');

-- gta-women / Franca Forelli
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/65/Franco_Corelli_in_Tosca%2C_1956_-_collezione_Tino_Barindelli.jpg/3840px-Franco_Corelli_in_Tosca%2C_1956_-_collezione_Tino_Barindelli.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Franco_Corelli',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Franco Corelli',
  image_verified = false
WHERE id = '6cb33cb1-4f14-4f75-875e-bca8726c954c' AND (image_url IS NULL OR btrim(image_url) = '');

-- gta-women / Karen Daniels
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/a/a2/KarenDaniels-May2022.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Karen_E._Daniels',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Karen E. Daniels',
  image_verified = false
WHERE id = '65936650-d001-4c65-8c63-199c651e6b84' AND (image_url IS NULL OR btrim(image_url) = '');

-- gta-women / Kate McReary
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/7/7c/Charles_Edward_Perugini_-_Kate.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Kate_Perugini',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Kate Perugini',
  image_verified = false
WHERE id = '720746d0-1e6f-4cb8-9e5a-036532f857e7' AND (image_url IS NULL OR btrim(image_url) = '');

-- gta-women / Katie Zhan
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/9a/Press_Secretary_Katie_Zacharia_holds_first_press_briefing_in_the_James_S_Brady_Press_Briefing_Room%2C_October_13%2C_2026_%28P20261013AH-0626%29_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Katie_Zacharia',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Katie Zacharia',
  image_verified = false
WHERE id = '889101ac-9df5-4733-850c-be5836e1ab13' AND (image_url IS NULL OR btrim(image_url) = '');

-- gta-women / Maria Latore
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/b/be/GTA3boxcover.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Grand_Theft_Auto_III',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Grand Theft Auto III',
  image_verified = false
WHERE id = '83bdf993-7dff-400c-a6fd-3317ed7ef3f0' AND (image_url IS NULL OR btrim(image_url) = '');

-- gta-women / Marnie Allen
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/d/d2/MartinAllenESPN.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Martin_Allen',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Martin Allen',
  image_verified = false
WHERE id = '640913f2-7fc2-4704-8ff7-a5113f7073c1' AND (image_url IS NULL OR btrim(image_url) = '');

-- gta-women / Mercedes Cortez
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/c/ce/Vice-city-cover.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Grand_Theft_Auto%3A_Vice_City',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Grand Theft Auto: Vice City',
  image_verified = false
WHERE id = '0d73b357-e10c-4788-8934-8cf139e8c3a2' AND (image_url IS NULL OR btrim(image_url) = '');

-- gta-women / Michelle Cannes
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/a/a3/Michelle_Connor.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Michelle_Connor',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Michelle Connor',
  image_verified = false
WHERE id = 'e668a4a0-f917-4ce8-8344-4a498857ced1' AND (image_url IS NULL OR btrim(image_url) = '');

-- gta-women / Misty
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/7d/Misty_morning02.jpg/960px-Misty_morning02.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Misty_morning02.jpg',
  image_author = '





	
		
		fir0002  flagstaffotos [at] gmail.com
		Canon 20D + Tamron 28-75mm f/2.8

		
                    
                         
                         
                 ',
  image_licence = 'GFDL 1.2',
  image_attribution = '





	
		
		fir0002  flagstaffotos [at] gmail.com
		Canon 20D + Tamron 28-75mm f/2.8

		
                    
                         
                         
                  · GFDL 1.2',
  image_verified = false
WHERE id = 'b339b7b5-0aaa-439a-863d-52953729a0f3' AND (image_url IS NULL OR btrim(image_url) = '');

-- gta-women / Molly Schultz
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/1/14/Margarethe_Schurz.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Margarethe_Schurz',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Margarethe Schurz',
  image_verified = false
WHERE id = '0a8ab51f-c86b-4e61-8c24-d18b8f8953c4' AND (image_url IS NULL OR btrim(image_url) = '');

-- gta-women / Natalia
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/1/1f/Natalie_Imbruglia_Cannes.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Natalie_Imbruglia',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Natalie Imbruglia',
  image_verified = false
WHERE id = '102e6d79-00d9-493b-a5be-befb1785bf82' AND (image_url IS NULL OR btrim(image_url) = '');

-- gta-women / Rosa Beltrán
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/1/12/Rosa-beltran.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Rosa_Beltr%C3%A1n',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Rosa Beltrán',
  image_verified = false
WHERE id = '16f1fb3e-6567-4f93-8e44-378f0b559feb' AND (image_url IS NULL OR btrim(image_url) = '');

-- gta-women / Toshiko Kasen
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/e/ea/Grand_Theft_Auto_Liberty_City_Stories_box.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Grand_Theft_Auto%3A_Liberty_City_Stories',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Grand Theft Auto: Liberty City Stories',
  image_verified = false
WHERE id = 'b028d19f-1c77-4935-930c-72ba6bead9b3' AND (image_url IS NULL OR btrim(image_url) = '');

-- marvel-villains / Abomination
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/8/83/Abomination_%28Emil_Blonsky%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Abomination_(character)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Abomination (character)',
  image_verified = false
WHERE id = '9a7d6796-bbbc-488c-aa77-04e25940e5d2' AND (image_url IS NULL OR btrim(image_url) = '');

-- marvel-villains / Apocalypse
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/0/0d/Orthodox-Apocalypse-Fresco.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Apocalypse',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Apocalypse',
  image_verified = false
WHERE id = 'fd727c22-99aa-4664-b37e-c70467641764' AND (image_url IS NULL OR btrim(image_url) = '');

-- marvel-villains / Bullseye
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/c/c7/Bullseye_%28Marvel_Comics_character%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Bullseye_(Marvel_Comics)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Bullseye (Marvel Comics)',
  image_verified = false
WHERE id = '9a280aac-65ea-4cdc-be96-8ddf53fd161a' AND (image_url IS NULL OR btrim(image_url) = '');

-- marvel-villains / Carnage
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/3/3a/Carnage_film_poster.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Carnage_(2011_film)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Carnage (2011 film)',
  image_verified = false
WHERE id = '62a7c9b4-88cf-4a2f-b2ca-dd7bf510e323' AND (image_url IS NULL OR btrim(image_url) = '');

-- marvel-villains / Galactus
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/a/a7/Galactus_%282018%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Galactus',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Galactus',
  image_verified = false
WHERE id = '6436eec8-500b-4b2f-b165-0d3aafd95749' AND (image_url IS NULL OR btrim(image_url) = '');

-- marvel-villains / Gorr the God Butcher
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/7/79/Gorr_the_god_butcher.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Gorr_the_God_Butcher',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Gorr the God Butcher',
  image_verified = false
WHERE id = '1de98528-24aa-43ad-8f3c-2975c94ffef1' AND (image_url IS NULL OR btrim(image_url) = '');

-- marvel-villains / Hela
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/9b/Chaos_Company_strikes_back_with_Operation_Viper_Strike_130410-A-PV892-016.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Helmand_Province',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Helmand Province',
  image_verified = false
WHERE id = '90724d47-ead2-43a3-8d6f-2eb599136541' AND (image_url IS NULL OR btrim(image_url) = '');

-- marvel-villains / Jigsaw
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/4/48/Sawiii.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Jigsaw_(Saw_character)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Jigsaw (Saw character)',
  image_verified = false
WHERE id = 'ca4821d3-7c76-4364-b2bc-240412a2cac3' AND (image_url IS NULL OR btrim(image_url) = '');

-- marvel-villains / Kang the Conqueror
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/0/06/Kang_the_Conqueror.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Kang_the_Conqueror',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Kang the Conqueror',
  image_verified = false
WHERE id = 'ba96affe-0f93-4aad-bf12-553e819d4715' AND (image_url IS NULL OR btrim(image_url) = '');

-- marvel-villains / Killmonger
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/e/e6/Black_Panther_Vol4_37.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Erik_Killmonger',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Erik Killmonger',
  image_verified = false
WHERE id = '867848eb-3a3f-4144-a6f4-9907e898a482' AND (image_url IS NULL OR btrim(image_url) = '');

-- marvel-villains / Magneto
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/4e/Magneto-electric_machine-MHS_642-IMG_3851-gradient.jpg/3840px-Magneto-electric_machine-MHS_642-IMG_3851-gradient.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Magneto',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Magneto',
  image_verified = false
WHERE id = 'ba8cf9d9-96c6-4dc7-91b5-9f31716c5dea' AND (image_url IS NULL OR btrim(image_url) = '');

-- marvel-villains / Modok
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/b/ba/M.O.D.O.K_%28Marvel_Comics_character%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/MODOK',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: MODOK',
  image_verified = false
WHERE id = 'e98b03ce-fd80-49f9-9f54-43586816321e' AND (image_url IS NULL OR btrim(image_url) = '');

-- marvel-villains / Mr. Sinister
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/9/96/X-Men_-_Mister_Sinister_Cover.webp',
  image_source_url = 'https://en.wikipedia.org/wiki/Mister_Sinister',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Mister Sinister',
  image_verified = false
WHERE id = '5ebbe6c9-723a-409d-b855-32140b1d5587' AND (image_url IS NULL OR btrim(image_url) = '');

-- marvel-villains / Mysterio
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/4/45/Mysterio.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Mysterio',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Mysterio',
  image_verified = false
WHERE id = 'e0e500f5-b9e7-4489-b91d-3dd5db4f81e1' AND (image_url IS NULL OR btrim(image_url) = '');

-- marvel-villains / Mystique
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/68/Mystique_%28circa_2020%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Mystique_(character)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Mystique (character)',
  image_verified = false
WHERE id = 'aef81323-08ab-4bd3-81e3-2f9efa9607c8' AND (image_url IS NULL OR btrim(image_url) = '');

-- marvel-villains / Rhino
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/ff/081_White_rhinoceros_%28male%29_in_the_Kalahari_Desert_of_Namibia_Photo_by_Giles_Laurent.jpg/3840px-081_White_rhinoceros_%28male%29_in_the_Kalahari_Desert_of_Namibia_Photo_by_Giles_Laurent.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Rhinoceros',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Rhinoceros',
  image_verified = false
WHERE id = 'a13723bd-1f57-452d-87d5-7c11e4f0e6e5' AND (image_url IS NULL OR btrim(image_url) = '');

-- marvel-villains / Ronan the Accuser
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/f/f2/Ronan_the_Accuser_design.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Ronan_the_Accuser',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Ronan the Accuser',
  image_verified = false
WHERE id = '7575e266-f192-4597-866f-2acc0eb63cc7' AND (image_url IS NULL OR btrim(image_url) = '');

-- marvel-villains / Super-Skrull
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/8/87/Super_Skrull.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Super-Skrull',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Super-Skrull',
  image_verified = false
WHERE id = '3812d8dd-4bf3-4182-8745-eebf1ecfebeb' AND (image_url IS NULL OR btrim(image_url) = '');

-- marvel-villains / Taskmaster
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/9/9c/Taskmaster_logo.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Taskmaster_(TV_series)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Taskmaster (TV series)',
  image_verified = false
WHERE id = 'b2e1700d-2702-4b6e-87cd-b9ab228f8527' AND (image_url IS NULL OR btrim(image_url) = '');

-- marvel-villains / Thanos
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/b/b7/Thanos_%28Infobox_image%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Thanos',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Thanos',
  image_verified = false
WHERE id = '4b42cfb9-c2db-458f-b221-44568004003b' AND (image_url IS NULL OR btrim(image_url) = '');

-- marvel-villains / The Vulture
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/29/Vulture_Cosplay_at_the_2021_New_York_Comic_Con.jpg/960px-Vulture_Cosplay_at_the_2021_New_York_Comic_Con.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Vulture_Cosplay_at_the_2021_New_York_Comic_Con.jpg',
  image_author = 'LostplanetKD73',
  image_licence = 'CC BY-SA 4.0',
  image_attribution = 'LostplanetKD73 · CC BY-SA 4.0',
  image_verified = false
WHERE id = 'f6f15cb8-1a16-4376-8569-f9c7fae21cfd' AND (image_url IS NULL OR btrim(image_url) = '');

-- marvel-villains / Whiplash
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/0/01/Whiplash_poster.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Whiplash_(2014_film)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Whiplash (2014 film)',
  image_verified = false
WHERE id = '918b4dc5-34ad-4978-b7b8-e24a52c7f6b0' AND (image_url IS NULL OR btrim(image_url) = '');

-- marvel-villains / Yellowjacket
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/93/European_wasp_white_bg.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Yellowjacket',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Yellowjacket',
  image_verified = false
WHERE id = 'a3db9267-d985-417f-b415-965b5959af37' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / Aladdin
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/6/66/Alad.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Aladdin',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Aladdin',
  image_verified = false
WHERE id = 'fa8c5e54-1c04-4c04-949e-55d34ad31a22' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / Anna
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/a/aa/Annasarchivehome_1.15.25.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Anna''s_Archive',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Anna''s Archive',
  image_verified = false
WHERE id = '2b1ac274-9fa2-4761-b0ad-ff2ed97eed26' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / Baloo
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/9f/The_second_jungle_book_%281895%29_%28Baloo%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Baloo',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Baloo',
  image_verified = false
WHERE id = 'b55867d8-897b-458c-9ee2-9dcb546f930c' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / Baymax
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/36/Madrid_Comic_Pop_2021_Baymax_%28Disney%29.jpg/960px-Madrid_Comic_Pop_2021_Baymax_%28Disney%29.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Madrid_Comic_Pop_2021_Baymax_(Disney).jpg',
  image_author = 'Artistosteles',
  image_licence = 'CC BY-SA 4.0',
  image_attribution = 'Artistosteles · CC BY-SA 4.0',
  image_verified = false
WHERE id = 'ab72fe5d-985e-45af-ab75-e3fa620012f8' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / Belle
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/3/37/Bell_hooks%2C_October_2014.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Bell_hooks',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Bell hooks',
  image_verified = false
WHERE id = '0179829f-1a5b-45bc-9f9a-3bf8dc35d750' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / Cinderella
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/b/bd/Cendrillon.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Cinderella',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Cinderella',
  image_verified = false
WHERE id = '89c6a5ca-d85d-4d86-96c8-27c56f344fd6' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / Elastigirl
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/e/ef/Helen_Parr.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Elastigirl',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Elastigirl',
  image_verified = false
WHERE id = '6ce10a77-d8e9-400e-a75c-329fbe68a783' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / Elsa
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/5/5e/Elsa_from_Disney%27s_Frozen.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Elsa_(Frozen)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Elsa (Frozen)',
  image_verified = false
WHERE id = '2b5a4f71-a5d5-46cd-8f2b-1d64bd9e8b41' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / Genie
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/f/f6/Shah_Namah%2C_the_Persian_Epic_of_the_Kings_Wellcome_L0035191.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Jinn',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Jinn',
  image_verified = false
WHERE id = '3a924b71-8726-4155-a513-ab9d7713b80c' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / Goofy
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/5/50/Goofy_Duckipedia.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Goofy',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Goofy',
  image_verified = false
WHERE id = 'cd7c0d7f-2cb6-4a0b-bd78-7bcbd4830935' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / Hercules
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/9a/Hercules_combatant_Achelous_%288655488835%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Hercules',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Hercules',
  image_verified = false
WHERE id = '49125db7-523f-437f-bde0-d159c55e6d4b' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / Jafar
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/4/4a/Jafar_Panahi_at_2025_Cannes_Film_Festival_Photocall_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Jafar_Panahi',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Jafar Panahi',
  image_verified = false
WHERE id = 'b8698c97-ce8e-473f-b133-851854838b8f' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / Joy
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/1/12/A_Smiling_boy_from_Bangladesh.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Joy',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Joy',
  image_verified = false
WHERE id = 'b0631560-8e90-41c6-bc72-8aad1103cb7a' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / Lightning McQueen
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/0/0e/Lightning_McQueen_at_Disney%27s_Hollywood_Studios_%286746004967%29_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Lightning_McQueen',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Lightning McQueen',
  image_verified = false
WHERE id = 'c09179f9-7506-45ce-a4b6-f47061c21126' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / Maleficent
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/7/7e/Malefica.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Maleficent',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Maleficent',
  image_verified = false
WHERE id = 'e9336dc4-ba83-451a-bade-1e283e497953' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / Mike Wazowski
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/6a/Mike_Wazowski.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Mike_Wazowski',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Mike Wazowski',
  image_verified = false
WHERE id = '67ed89a8-ec08-4b5d-aa6b-6cc7e999b3a4' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / Mirabel Madrigal
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/e/e7/Mirabel_Madrigal.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Mirabel_Madrigal',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Mirabel Madrigal',
  image_verified = false
WHERE id = '98e22c0f-8e68-4b7b-a2ff-cbe565e1eb72' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / Mr. Incredible
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/2/22/Mr._Incredible.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Mr._Incredible',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Mr. Incredible',
  image_verified = false
WHERE id = 'cd4be6de-6d49-44d1-8465-132b7f1512b4' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / Mufasa
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/a/a0/Mufasa_promotional_image.webp',
  image_source_url = 'https://en.wikipedia.org/wiki/Mufasa',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Mufasa',
  image_verified = false
WHERE id = '759979b9-bc6e-4aba-a53d-a84371fc171a' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / Mulan
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/a/a3/Movie_poster_mulan.JPG',
  image_source_url = 'https://en.wikipedia.org/wiki/Mulan_(1998_film)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Mulan (1998 film)',
  image_verified = false
WHERE id = '1e56ab81-07de-48b9-a62e-c6af2b8cbf48' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / Nemo
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/6/6a/CelegansGoldsteinLabUNC.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Nematode',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Nematode',
  image_verified = false
WHERE id = 'd0563d49-5ab0-449d-b570-ec1e23592c19' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / Olaf
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/8/8c/Olav_der_Heilige07.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Olaf_Haraldsson',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Olaf Haraldsson',
  image_verified = false
WHERE id = '27966e85-3ed7-4065-adc1-219d61038f01' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / Pascal
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/5/56/Pedro_Pascal_at_the_2026_New_York_Film_Festival-042.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Pedro_Pascal',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Pedro Pascal',
  image_verified = false
WHERE id = '48f42abc-8597-443e-bf47-5750f7c7710f' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / Pumbaa
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/0/0b/Ireland_cliffs_of_moher3_Pumbaa80.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Ireland_cliffs_of_moher3_Pumbaa80.jpg',
  image_author = 'Photograph Tobias Helfrich, March 27th, 2004. Modified by Pumbaa, 09:09, 7 April 2006 (UTC)',
  image_licence = 'CC BY-SA 3.0',
  image_attribution = 'Photograph Tobias Helfrich, March 27th, 2004. Modified by Pumbaa, 09:09, 7 April 2006 (UTC) · CC BY-SA 3.0',
  image_verified = false
WHERE id = '1382f10b-c5b8-4c5f-add8-29f0c4b083e1' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / Rafiki
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/9/9c/Rafiki_poster.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Rafiki_(film)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Rafiki (film)',
  image_verified = false
WHERE id = '103dbaa2-b59d-4414-83da-322141879e55' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / Rapunzel
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/8/8c/Rapunzel-Paul-Hey.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Rapunzel',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Rapunzel',
  image_verified = false
WHERE id = '31a5e848-10df-43ff-8fbf-684ce31bea18' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / Remy (Ratatouille)
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/c/c7/RemyMaJul05.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Remy_Ma',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Remy Ma',
  image_verified = false
WHERE id = '1d064f25-f9cf-4bff-91b3-133dc59529a3' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / Robin Hood (Disney)
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/90/Robin_Hood_on_a_Horse.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Robin_Hood',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Robin Hood',
  image_verified = false
WHERE id = '27730f0c-c72d-46ca-ba40-6503fa38da14' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-characters / Simba
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/9/94/Simba_%28_Disney_character_-_adult%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Simba',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Simba',
  image_verified = false
WHERE id = '405a200c-96ed-4744-9eac-69b9e4b558f7' AND (image_url IS NULL OR btrim(image_url) = '');

-- cartoon-characters / Arnold Shortman
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/b/b7/Arnoldcharacter.png',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Arnoldcharacter.png',
  image_author = 'Craig Bartlett',
  image_licence = 'Public domain',
  image_attribution = 'Craig Bartlett · Public domain',
  image_verified = false
WHERE id = '09c80a1b-3cb5-4645-bfee-6fe1536317e1' AND (image_url IS NULL OR btrim(image_url) = '');

-- cartoon-characters / Ben Tennyson
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/b/bf/Ben_Tennyson.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Ben_Tennyson',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Ben Tennyson',
  image_verified = false
WHERE id = '2f5c0b8d-42d0-423b-b859-8174c112b9a1' AND (image_url IS NULL OR btrim(image_url) = '');

-- cartoon-characters / Bubbles (PPG)
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/83/Bubblesort-edited-color.svg/960px-Bubblesort-edited-color.svg.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Bubble_sort',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Bubble sort',
  image_verified = false
WHERE id = 'fd15fdbf-3f8d-4c6d-8b01-6bda9f0f9799' AND (image_url IS NULL OR btrim(image_url) = '');

-- cartoon-characters / Bugs Bunny
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/en/thumb/1/17/Bugs_Bunny.svg/250px-Bugs_Bunny.svg.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Bugs_Bunny',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Bugs Bunny',
  image_verified = false
WHERE id = '9e7cf966-f3c4-485d-834e-ed556f243462' AND (image_url IS NULL OR btrim(image_url) = '');

-- cartoon-characters / Chowder
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/b/b8/Shrimp_and_corn_chowder.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Chowder',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Chowder',
  image_verified = false
WHERE id = '8dc95751-24bf-4248-afbc-71d3428eb276' AND (image_url IS NULL OR btrim(image_url) = '');

-- cartoon-characters / Daffy Duck
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/en/thumb/f/f4/Daffy_Duck.svg/330px-Daffy_Duck.svg.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Daffy_Duck',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Daffy Duck',
  image_verified = false
WHERE id = 'ef6ead57-495c-405b-aeb4-e3faff69cbc5' AND (image_url IS NULL OR btrim(image_url) = '');

-- cartoon-characters / Darwin Watterson
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/2/26/Amazing_World_of_Gumball_Wattersons.png',
  image_source_url = 'https://en.wikipedia.org/wiki/List_of_The_Amazing_World_of_Gumball_characters',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: List of The Amazing World of Gumball characters',
  image_verified = false
WHERE id = '321e90d9-db20-4599-a0b7-2d94480b82f2' AND (image_url IS NULL OR btrim(image_url) = '');

-- cartoon-characters / Dexter
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/bd/Dexter_Logo.svg/1920px-Dexter_Logo.svg.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Dexter_(TV_series)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Dexter (TV series)',
  image_verified = false
WHERE id = '5eca7e5f-8031-45c7-8f12-d64550228e3f' AND (image_url IS NULL OR btrim(image_url) = '');

-- cartoon-characters / Ed (Ed, Edd n Eddy)
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/5/56/King-Edward-VII_%28cropped%29_%28b%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Edward_VII',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Edward VII',
  image_verified = false
WHERE id = '02b0ce8e-0c53-4d5f-abe8-8edd9aa53937' AND (image_url IS NULL OR btrim(image_url) = '');

-- cartoon-characters / Father (KND)
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/8/85/Father%27s_love_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Father',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Father',
  image_verified = false
WHERE id = '99d281f5-3532-419c-88a0-0140c652a832' AND (image_url IS NULL OR btrim(image_url) = '');

-- cartoon-characters / GIR
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/15/220728_GG_poleposition_266_%2853595169645%29.jpg/3840px-220728_GG_poleposition_266_%2853595169645%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Girls''_Generation',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Girls'' Generation',
  image_verified = false
WHERE id = '7079bede-b7dc-4a7b-aa64-f8d571a6f525' AND (image_url IS NULL OR btrim(image_url) = '');

-- cartoon-characters / Gumball Watterson
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f1/Gumball_Watterson.svg/250px-Gumball_Watterson.svg.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Gumball_Watterson',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Gumball Watterson',
  image_verified = false
WHERE id = 'b1c60bc5-c300-4475-800f-0223fcd30030' AND (image_url IS NULL OR btrim(image_url) = '');

-- cartoon-characters / Heffer Wolfe
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/6/6f/Rocko%27s_Modern_Life_Heffer_Wolfe.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Heffer_Wolfe',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Heffer Wolfe',
  image_verified = false
WHERE id = '31753776-89f4-42fc-9383-cc10e570da44' AND (image_url IS NULL OR btrim(image_url) = '');

-- cartoon-characters / Ickis
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/en/thumb/b/ba/Aaahh_Real_Monsters_Logo.svg/500px-Aaahh_Real_Monsters_Logo.svg.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Aaahh!!!_Real_Monsters',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Aaahh!!! Real Monsters',
  image_verified = false
WHERE id = '4ac32b19-3afb-4244-998b-3a71b06f9f70' AND (image_url IS NULL OR btrim(image_url) = '');

-- cartoon-characters / Jake the Dog
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d8/Jake_the_Dog_character.svg/500px-Jake_the_Dog_character.svg.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Jake_the_Dog',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Jake the Dog',
  image_verified = false
WHERE id = 'a52b8268-4870-4f74-ae5f-37c166c8d334' AND (image_url IS NULL OR btrim(image_url) = '');

-- cartoon-characters / Jimmy Neutron
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/5/57/Jimmy_Neutron.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Jimmy_Neutron',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Jimmy Neutron',
  image_verified = false
WHERE id = 'fef0fc57-94e0-4f75-8724-d4a60b1f3e77' AND (image_url IS NULL OR btrim(image_url) = '');

-- cartoon-characters / Johnny Bravo
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/b/be/Johnny_Bravo_series_logo.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Johnny_Bravo',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Johnny Bravo',
  image_verified = false
WHERE id = '892bd293-0e28-4be9-a3fe-66bb578d109d' AND (image_url IS NULL OR btrim(image_url) = '');

-- cartoon-characters / Lazlo
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/4/44/Lazlow_Jones_HOPE_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Lazlow_Jones',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Lazlow Jones',
  image_verified = false
WHERE id = '7ee8aca9-abdf-476d-a616-a58a326228a2' AND (image_url IS NULL OR btrim(image_url) = '');

-- cartoon-characters / Marco Diaz
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/7/7e/Marco_Di_Vaio_Montreal_Impact.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Marco_Di_Vaio',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Marco Di Vaio',
  image_verified = false
WHERE id = '38555e92-ad4e-40e6-ae6d-b0185d81be8e' AND (image_url IS NULL OR btrim(image_url) = '');

-- cartoon-characters / Numbuh 1
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/a/a9/KNDLogo.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Codename%3A_Kids_Next_Door',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Codename: Kids Next Door',
  image_verified = false
WHERE id = '2f187fe3-4a15-41a8-a24a-3fd3f2e5c5cd' AND (image_url IS NULL OR btrim(image_url) = '');

-- cartoon-characters / Numbuh 2
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/a/a9/KNDLogo.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Codename%3A_Kids_Next_Door',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Codename: Kids Next Door',
  image_verified = false
WHERE id = '86101c50-a8fb-4b90-b19c-4d020a07dac5' AND (image_url IS NULL OR btrim(image_url) = '');

-- cartoon-characters / Numbuh 3
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/a/a9/KNDLogo.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Codename%3A_Kids_Next_Door',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Codename: Kids Next Door',
  image_verified = false
WHERE id = 'ee65aff7-d785-4347-8f11-4b97f11fe5e1' AND (image_url IS NULL OR btrim(image_url) = '');

-- cartoon-characters / Numbuh 4
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/a/a9/KNDLogo.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Codename%3A_Kids_Next_Door',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Codename: Kids Next Door',
  image_verified = false
WHERE id = '8c7e9f53-ac47-4f97-b518-1ea3d5e768c4' AND (image_url IS NULL OR btrim(image_url) = '');

-- cartoon-characters / Numbuh 5
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/a/a9/KNDLogo.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Codename%3A_Kids_Next_Door',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Codename: Kids Next Door',
  image_verified = false
WHERE id = 'd051b508-f84c-4623-a3a2-fda50f809b49' AND (image_url IS NULL OR btrim(image_url) = '');

-- cartoon-characters / Samurai Jack
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/e/e9/Samurai_Jack_Season_5_DVD.jpeg',
  image_source_url = 'https://en.wikipedia.org/wiki/Samurai_Jack_season_5',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Samurai Jack season 5',
  image_verified = false
WHERE id = '99708b5c-7172-43c3-b288-f10e7ea76fe9' AND (image_url IS NULL OR btrim(image_url) = '');

-- cartoon-characters / Scooby-Doo
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/9a/Scooby_doo_logo.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Scooby-Doo',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Scooby-Doo',
  image_verified = false
WHERE id = 'd724ac71-e628-4ee9-a1cf-65360a74ef12' AND (image_url IS NULL OR btrim(image_url) = '');

-- cartoon-characters / Shaggy Rogers
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/8/87/ShaggyRogers.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Shaggy_Rogers',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Shaggy Rogers',
  image_verified = false
WHERE id = '5f53af2b-465e-4d7a-ab5f-813f998a0485' AND (image_url IS NULL OR btrim(image_url) = '');

-- cartoon-characters / Wanda
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/2/20/WandaVision_logo.png',
  image_source_url = 'https://en.wikipedia.org/wiki/WandaVision',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: WandaVision',
  image_verified = false
WHERE id = '59f12fe0-e5f5-403d-9156-a69d1a37e755' AND (image_url IS NULL OR btrim(image_url) = '');

-- cartoon-characters / Zim
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/8/8b/Zim_self_caricature_1900.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Zim_self_caricature_1900.jpg',
  image_author = 'Eugene Zimmerman',
  image_licence = 'Public domain',
  image_attribution = 'Eugene Zimmerman · Public domain',
  image_verified = false
WHERE id = '3f0e15ab-ba3a-4a20-b745-02342be55a5e' AND (image_url IS NULL OR btrim(image_url) = '');

-- fictional-villains / Agent Smith
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/1/1f/Agent_Smith_%28The_Matrix_series_character%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Agent_Smith',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Agent Smith',
  image_verified = false
WHERE id = '62981933-601f-490c-9c0d-ed422b7d3757' AND (image_url IS NULL OR btrim(image_url) = '');

-- fictional-villains / Bane
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/4/4d/Official_portrait_of_Mamata_Banerjee.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Mamata_Banerjee',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Mamata Banerjee',
  image_verified = false
WHERE id = 'b3c87829-eab3-4be0-9ead-33affc3048d6' AND (image_url IS NULL OR btrim(image_url) = '');

-- fictional-villains / Bowser
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/d/d1/Bowser_by_Shigehisa_Nakaue.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Bowser',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Bowser',
  image_verified = false
WHERE id = '0363e8a3-a48f-4bbc-9d86-c5ec189f9124' AND (image_url IS NULL OR btrim(image_url) = '');

-- fictional-villains / Cell
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/02/Typical_human_cell.tif/lossy-page1-500px-Typical_human_cell.tif.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Cell_(biology)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Cell (biology)',
  image_verified = false
WHERE id = '44e06376-9718-45dd-96ae-1efebf25c768' AND (image_url IS NULL OR btrim(image_url) = '');

-- fictional-villains / Darkseid
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/7/7b/Darkseid_%28circa_2026%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Darkseid',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Darkseid',
  image_verified = false
WHERE id = 'a7896c9a-877a-4ef2-859d-6a39984ea75a' AND (image_url IS NULL OR btrim(image_url) = '');

-- fictional-villains / Davy Jones
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/e/e1/The_Monkees_1966_-_Jones.JPG',
  image_source_url = 'https://en.wikipedia.org/wiki/Davy_Jones_(musician)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Davy Jones (musician)',
  image_verified = false
WHERE id = '946bf107-82b1-4ef9-96f0-be904655530f' AND (image_url IS NULL OR btrim(image_url) = '');

-- fictional-villains / Dr. Doofenshmirtz
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/e/eb/Heinz_Doofenshmirtz.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Dr._Doofenshmirtz',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Dr. Doofenshmirtz',
  image_verified = false
WHERE id = 'b0705fe9-d57c-43e2-8f11-a3f2ae6b449b' AND (image_url IS NULL OR btrim(image_url) = '');

-- fictional-villains / Emperor Palpatine
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/8/8f/Emperor_RotJ.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Palpatine',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Palpatine',
  image_verified = false
WHERE id = '66e4f18e-e48f-44d4-a095-cb1ded36fdfb' AND (image_url IS NULL OR btrim(image_url) = '');

-- fictional-villains / Frieza
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/d/dc/Freeza_title_page.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Frieza',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Frieza',
  image_verified = false
WHERE id = '133fcb37-a38a-4ffb-8f3f-fc3d1f782de4' AND (image_url IS NULL OR btrim(image_url) = '');

-- fictional-villains / Galactus
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/a/a7/Galactus_%282018%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Galactus',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Galactus',
  image_verified = false
WHERE id = '39876a78-2dd7-42a4-b6ce-1ade3608c788' AND (image_url IS NULL OR btrim(image_url) = '');

-- fictional-villains / General Zod
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/da/ZOD_Brni%C5%A1t%C4%9B_7.jpg/960px-ZOD_Brni%C5%A1t%C4%9B_7.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:ZOD_Brni%C5%A1t%C4%9B_7.jpg',
  image_author = 'Zákupák',
  image_licence = 'Public domain',
  image_attribution = 'Zákupák · Public domain',
  image_verified = false
WHERE id = '3fc546fb-b25e-4c8b-a6b5-5ce684317416' AND (image_url IS NULL OR btrim(image_url) = '');

-- fictional-villains / Handsome Jack
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/0/0a/Handsome_Lake_cropped_portrait.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Handsome_Lake',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Handsome Lake',
  image_verified = false
WHERE id = '911248ae-287c-42d6-97af-113f47a07cf9' AND (image_url IS NULL OR btrim(image_url) = '');

-- fictional-villains / Hela
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/9b/Chaos_Company_strikes_back_with_Operation_Viper_Strike_130410-A-PV892-016.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Helmand_Province',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Helmand Province',
  image_verified = false
WHERE id = '3e6fbad3-e365-4128-8795-92760e162753' AND (image_url IS NULL OR btrim(image_url) = '');

-- fictional-villains / HIM
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/c/c8/Himalayas_and_allied_ranges_NASA_Landsat_showing_the_eight_thousanders%2C_annotated_with_major_rivers.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Himalayas',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Himalayas',
  image_verified = false
WHERE id = 'ed417644-883b-4b94-86eb-3e5e97483089' AND (image_url IS NULL OR btrim(image_url) = '');

-- fictional-villains / Joker
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/55/Joker_tattoo_%283261809991%29.jpg/960px-Joker_tattoo_%283261809991%29.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Joker_tattoo_(3261809991).jpg',
  image_author = 'istolethetv from Hong Kong, China',
  image_licence = 'CC BY 2.0',
  image_attribution = 'istolethetv from Hong Kong, China · CC BY 2.0',
  image_verified = false
WHERE id = '0b844e90-eb2f-485e-a072-f4a17c1378c7' AND (image_url IS NULL OR btrim(image_url) = '');

-- fictional-villains / Kingpin
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/5/54/Kingpin_%28Wilson_Grant_Fisk%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Kingpin_(character)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Kingpin (character)',
  image_verified = false
WHERE id = '9650f684-a14a-4b39-8cfe-8914d1c72dc5' AND (image_url IS NULL OR btrim(image_url) = '');

-- fictional-villains / Madara Uchiha
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/e/eb/Madara_Uchiha.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Madara_Uchiha',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Madara Uchiha',
  image_verified = false
WHERE id = '5d9274c3-c3ad-44fe-9a88-39d57c15eeea' AND (image_url IS NULL OR btrim(image_url) = '');

-- fictional-villains / Majin Buu
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/6c/MajinBooDaizenshuu.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Majin_Buu',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Majin Buu',
  image_verified = false
WHERE id = 'e93cbfe8-f238-4f72-9f6d-c9f8e8191372' AND (image_url IS NULL OR btrim(image_url) = '');

-- fictional-villains / Maleficent
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/7/7e/Malefica.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Maleficent',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Maleficent',
  image_verified = false
WHERE id = '04d262db-5c53-4d0f-b074-5060e13ebd1e' AND (image_url IS NULL OR btrim(image_url) = '');

-- fictional-villains / Mojo Jojo
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/a/a1/Moro_Ojomo_Philadelphia_Eagles_White_House_Visit_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Moro_Ojomo',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Moro Ojomo',
  image_verified = false
WHERE id = '14b2280d-0d06-4351-9a78-d2a0f77ec075' AND (image_url IS NULL OR btrim(image_url) = '');

-- fictional-villains / Plankton
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/2/2f/Marine_microplankton.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Plankton',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Plankton',
  image_verified = false
WHERE id = '521bebf5-5952-473c-ae83-f8073ffd693b' AND (image_url IS NULL OR btrim(image_url) = '');

-- fictional-villains / Saruman
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0a/Escudo_Isengard.svg/250px-Escudo_Isengard.svg.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Saruman',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Saruman',
  image_verified = false
WHERE id = '7988fb8b-bb5a-4ef4-923e-e72d163a0559' AND (image_url IS NULL OR btrim(image_url) = '');

-- fictional-villains / Sephiroth
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/d/d5/Ktreewnames.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Sefirot',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Sefirot',
  image_verified = false
WHERE id = '3b347f54-4dab-4cd6-9a8a-e6c57f6fe0b3' AND (image_url IS NULL OR btrim(image_url) = '');

-- fictional-villains / Steppenwolf
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/a/aa/Steppenwolf_%281971%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Steppenwolf_(band)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Steppenwolf (band)',
  image_verified = false
WHERE id = 'f32756bb-493c-42f4-b155-1c05269d5e2b' AND (image_url IS NULL OR btrim(image_url) = '');

-- fictional-villains / Thanos
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/b/b7/Thanos_%28Infobox_image%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Thanos',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Thanos',
  image_verified = false
WHERE id = '2b1ae610-4fcf-4edd-bce3-239a096b7b99' AND (image_url IS NULL OR btrim(image_url) = '');

-- fictional-villains / The Lich
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/9/92/Adventure_Time_-_The_Lich.png',
  image_source_url = 'https://en.wikipedia.org/wiki/The_Lich',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: The Lich',
  image_verified = false
WHERE id = '559abebe-92e3-4b78-abb4-754eefd00b08' AND (image_url IS NULL OR btrim(image_url) = '');

-- fictional-villains / Two-Face
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/0/02/TwoFaceYearOne.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Two-Face',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Two-Face',
  image_verified = false
WHERE id = '00a5bb18-8cfb-4a19-aeda-768c7cb65e72' AND (image_url IS NULL OR btrim(image_url) = '');

-- fictional-villains / Uka Uka
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/2/22/Crash_bandicoot_logo.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Crash_Bandicoot',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Crash Bandicoot',
  image_verified = false
WHERE id = 'b529b760-cf51-49dc-8c00-96748ad06740' AND (image_url IS NULL OR btrim(image_url) = '');

-- tiktok-brainrot / Aura Points
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1a/Air_New_Zealand%2C_Boeing_787-9%2C_ZK-NZF_NRT_%2818139364859%29.jpg/3840px-Air_New_Zealand%2C_Boeing_787-9%2C_ZK-NZF_NRT_%2818139364859%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Air_New_Zealand',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Air New Zealand',
  image_verified = false
WHERE id = '1b2e60aa-8834-486f-98f6-286dea45421d' AND (image_url IS NULL OR btrim(image_url) = '');

-- tiktok-brainrot / Backrooms
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/3/3d/Backrooms_%28film%29_poster.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Backrooms_(film)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Backrooms (film)',
  image_verified = false
WHERE id = 'b7c67bdb-b4a4-4976-9a8c-309e19c9cd3e' AND (image_url IS NULL OR btrim(image_url) = '');

-- tiktok-brainrot / Corecore
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f8/L%27Ex%C3%A9cution_de_la_Punition_de_Fouet_by_Jean-Baptiste_Debret.jpg/3840px-L%27Ex%C3%A9cution_de_la_Punition_de_Fouet_by_Jean-Baptiste_Debret.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Corporal_punishment',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Corporal punishment',
  image_verified = false
WHERE id = 'b75e299a-e5e6-43b2-8de9-465701b1ac81' AND (image_url IS NULL OR btrim(image_url) = '');

-- tiktok-brainrot / Delulu
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/d/d7/KiiiKiii_-_Delulu_Pack.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Delulu_Pack',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Delulu Pack',
  image_verified = false
WHERE id = 'ad7c8d6f-5438-4836-a7e7-0e2253ffada9' AND (image_url IS NULL OR btrim(image_url) = '');

-- tiktok-brainrot / Girl Dinner
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/b/b7/Girl%2C_Interrupted_%281999%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Girl%2C_Interrupted_(film)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Girl, Interrupted (film)',
  image_verified = false
WHERE id = '6b4e7c22-fec1-48ca-9b87-7ac90f2da373' AND (image_url IS NULL OR btrim(image_url) = '');

-- tiktok-brainrot / Girl Math
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/8/80/The_Girl_with_the_Dragon_Tattoo_Poster.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/The_Girl_with_the_Dragon_Tattoo_(2011_film)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: The Girl with the Dragon Tattoo (2011 film)',
  image_verified = false
WHERE id = 'c2480d55-e54c-4900-845a-6e93c25a8f3d' AND (image_url IS NULL OR btrim(image_url) = '');

-- tiktok-brainrot / Hawk Tuah
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/1/19/Hawk_tuah.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Hawk_tuah',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Hawk tuah',
  image_verified = false
WHERE id = '8c1bc6c2-3cac-4d23-88b3-f53b893f2fd6' AND (image_url IS NULL OR btrim(image_url) = '');

-- tiktok-brainrot / Live Laugh Love Lore
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/17/Poet_Lore%2C_volume_28%2C_1917.djvu/page1-960px-Poet_Lore%2C_volume_28%2C_1917.djvu.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Poet_Lore,_volume_28,_1917.djvu',
  image_author = 'Collective of authors',
  image_licence = 'Public domain',
  image_attribution = 'Collective of authors · Public domain',
  image_verified = false
WHERE id = '9ed35125-4c1e-4f6c-a9fc-4401f1eaf9fb' AND (image_url IS NULL OR btrim(image_url) = '');

-- tiktok-brainrot / Looksmaxxing
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/c/cc/Looksmaxxing.png',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Looksmaxxing.png',
  image_author = 'Looksmaxxinww',
  image_licence = 'CC0',
  image_attribution = 'Looksmaxxinww · CC0',
  image_verified = false
WHERE id = 'fe6b4e28-8b5e-48bd-9bf3-25429507b601' AND (image_url IS NULL OR btrim(image_url) = '');

-- tiktok-brainrot / Mogging
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/90/Cars_disembarking_into_Moggill_from_the_Moggill_ferry_while_other_cars_wait_to_board%2C_2021_01.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Moggill',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Moggill',
  image_verified = false
WHERE id = '4b8ca6e5-cc9a-46b1-bdad-18b1acdc0c92' AND (image_url IS NULL OR btrim(image_url) = '');

-- tiktok-brainrot / Only in Ohio Memes
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/21/Saint_Patrick_Catholic_Church_%28Junction_City%2C_Ohio%29_-_stained_glass%2C_Saint_Patrick_-_detail.jpg/960px-Saint_Patrick_Catholic_Church_%28Junction_City%2C_Ohio%29_-_stained_glass%2C_Saint_Patrick_-_detail.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Saint_Patrick_Catholic_Church_(Junction_City,_Ohio)_-_stained_glass,_Saint_Patrick_-_detail.jpg',
  image_author = 'Nheyob',
  image_licence = 'CC BY-SA 4.0',
  image_attribution = 'Nheyob · CC BY-SA 4.0',
  image_verified = false
WHERE id = 'cdce370d-ea9d-40c6-bf51-63cee3ff36ee' AND (image_url IS NULL OR btrim(image_url) = '');

-- tiktok-brainrot / Pink Sauce
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/e/e0/Pink_Sauce_logo.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Pink_Sauce',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Pink Sauce',
  image_verified = false
WHERE id = 'f409ea17-8363-4e19-987b-ff9eff90689a' AND (image_url IS NULL OR btrim(image_url) = '');

-- tiktok-brainrot / Quiet Luxury
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/f/fe/Loro_Piana.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Quiet_luxury',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Quiet luxury',
  image_verified = false
WHERE id = '8972586c-535e-4a43-86ff-562a4b393128' AND (image_url IS NULL OR btrim(image_url) = '');

-- tiktok-brainrot / Rizz
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/f/f2/Frank_Rizzo_1972_%281%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Frank_Rizzo',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Frank Rizzo',
  image_verified = false
WHERE id = 'be430a33-db5d-410e-94a8-ef662136fc65' AND (image_url IS NULL OR btrim(image_url) = '');

-- tiktok-brainrot / Situationship
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/7f/Hilt_Boling_and_Family_Tour_NASA%27s_Kennedy_Space_Center_%28NHQ20260403_admin_0004%29.jpg/3840px-Hilt_Boling_and_Family_Tour_NASA%27s_Kennedy_Space_Center_%28NHQ20260403_admin_0004%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Glossary_of_2020s_slang',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Glossary of 2020s slang',
  image_verified = false
WHERE id = 'd65e08d7-5ac4-46dc-9b0f-437432b68b7d' AND (image_url IS NULL OR btrim(image_url) = '');

-- tiktok-brainrot / Yes King
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/1/1b/Yes_Minister_opening_titles.gif',
  image_source_url = 'https://en.wikipedia.org/wiki/Yes_Minister',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Yes Minister',
  image_verified = false
WHERE id = 'eb181260-d26b-45b2-b372-f72994dde19f' AND (image_url IS NULL OR btrim(image_url) = '');

-- italian-brainrot / Ballerina Cappuccina
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/d/df/Italian_brainrot_characters.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Italian_brainrot',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Italian brainrot',
  image_verified = false
WHERE id = 'f5e0cc3a-aeee-40f0-8c85-82174797f75a' AND (image_url IS NULL OR btrim(image_url) = '');

-- italian-brainrot / Boneca Ambalabu
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/9d/Boneca_Ambalabu.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Boneca_Ambalabu.jpg',
  image_author = 'Unknown authorUnknown author',
  image_licence = 'Public domain',
  image_attribution = 'Unknown authorUnknown author · Public domain',
  image_verified = false
WHERE id = '3202c001-bf9f-4d20-b04c-755ec2bfd21d' AND (image_url IS NULL OR btrim(image_url) = '');

-- italian-brainrot / Brr Brr Patapim
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/1/14/Brr_brr_patapim.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Brr_brr_patapim.jpg',
  image_author = 'Unknown (TikTok anonymous users)',
  image_licence = 'Public domain',
  image_attribution = 'Unknown (TikTok anonymous users) · Public domain',
  image_verified = false
WHERE id = '0a9fbfd7-e8ef-4278-a581-e07e66273f23' AND (image_url IS NULL OR btrim(image_url) = '');

-- italian-brainrot / Cappuccino Assassino
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/d/df/Italian_brainrot_characters.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Italian_brainrot',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Italian brainrot',
  image_verified = false
WHERE id = '8ce38b27-6a32-47e2-a733-74183e812b28' AND (image_url IS NULL OR btrim(image_url) = '');

-- italian-brainrot / Carbonara Capo
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/46/Villa_Bisighini_nella_nebbia_%28Carbonara_di_Po%29.JPG/3840px-Villa_Bisighini_nella_nebbia_%28Carbonara_di_Po%29.JPG',
  image_source_url = 'https://en.wikipedia.org/wiki/Carbonara_di_Po',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Carbonara di Po',
  image_verified = false
WHERE id = '57e20e48-6e14-469e-a450-c4f695a471c1' AND (image_url IS NULL OR btrim(image_url) = '');

-- italian-brainrot / Chimpanzini Bananini
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/d/df/Italian_brainrot_characters.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Italian_brainrot',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Italian brainrot',
  image_verified = false
WHERE id = '5efd9eb1-cc03-4186-96f0-0d11e127bd39' AND (image_url IS NULL OR btrim(image_url) = '');

-- italian-brainrot / Frigo Camelo
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/f/ff/Frigo_Camelo.png',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Frigo_Camelo.png',
  image_author = 'Unknown authorUnknown author',
  image_licence = 'Public domain',
  image_attribution = 'Unknown authorUnknown author · Public domain',
  image_verified = false
WHERE id = '9ea869db-2f7f-4794-b09d-d3f34f24e12d' AND (image_url IS NULL OR btrim(image_url) = '');

-- italian-brainrot / Tralalero Tralala
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/d/df/Italian_brainrot_characters.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Italian_brainrot',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Italian brainrot',
  image_verified = false
WHERE id = 'e059fc8a-d367-479f-b84b-5571e7cffac9' AND (image_url IS NULL OR btrim(image_url) = '');

-- italian-brainrot / Trippi Troppi
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/d/df/Italian_brainrot_characters.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Italian_brainrot',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Italian brainrot',
  image_verified = false
WHERE id = '05f883ab-748d-4403-9bf9-96dd14fd0764' AND (image_url IS NULL OR btrim(image_url) = '');

-- italian-brainrot / Tung Tung Tung Sahur
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/1/12/Full_image_of_Tung_Tung_Tung_Sahur.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Tung_Tung_Tung_Sahur',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Tung Tung Tung Sahur',
  image_verified = false
WHERE id = 'fe2a5d47-961b-4aba-84c1-b4b43e3f1967' AND (image_url IS NULL OR btrim(image_url) = '');

-- psl-legends / Grant Kekana
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/01/Go_Ahead_Eagles_-_Mamelodi_Sundowns_FC_-_53066348125.jpg/3840px-Go_Ahead_Eagles_-_Mamelodi_Sundowns_FC_-_53066348125.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Grant_Kekana',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Grant Kekana',
  image_verified = false
WHERE id = '15fbe2aa-872e-4c19-a135-451b47ba8bd2' AND (image_url IS NULL OR btrim(image_url) = '');

-- psl-legends / Lelo Mbele
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/e/ef/Anthropometric_photograph_of_L%C3%A9on_Lacombe.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/L%C3%A9on_Lacombe',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Léon Lacombe',
  image_verified = false
WHERE id = 'e953b990-7d74-41d1-a038-adaa0dd12e0f' AND (image_url IS NULL OR btrim(image_url) = '');

-- psl-legends / Quinton Fortune
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/a/a1/Quinton_Fortune.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Quinton_Fortune.jpg',
  image_author = 'en:User:Jonesy702',
  image_licence = 'CC BY-SA 2.5',
  image_attribution = 'en:User:Jonesy702 · CC BY-SA 2.5',
  image_verified = false
WHERE id = 'cc87007f-6598-4bed-b595-7ec346213053' AND (image_url IS NULL OR btrim(image_url) = '');

-- psl-legends / Ronwen Williams
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/89/Ronwen_Williams_AFCON2025Q_35.jpg/3840px-Ronwen_Williams_AFCON2025Q_35.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Ronwen_Williams',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Ronwen Williams',
  image_verified = false
WHERE id = 'a1a7b87e-ba2c-4e5a-b1e5-b9ad1e277c1e' AND (image_url IS NULL OR btrim(image_url) = '');

-- psl-legends / Shaun Bartlett
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/3d/OVI_3739.jpg/3840px-OVI_3739.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Shaun_Bartlett_(singer)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Shaun Bartlett (singer)',
  image_verified = false
WHERE id = '28a5bffd-cd79-4753-8746-6a1373da9a07' AND (image_url IS NULL OR btrim(image_url) = '');

-- psl-legends / Siphiwe Tshabalala
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/a/a7/Siphiwe_Tshabalala.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Siphiwe_Tshabalala.jpg',
  image_author = 'Patrick de Laive',
  image_licence = 'CC BY-SA 2.0',
  image_attribution = 'Patrick de Laive · CC BY-SA 2.0',
  image_verified = false
WHERE id = '6f0df8f1-88d5-41cd-ab34-0dba4ce32b2a' AND (image_url IS NULL OR btrim(image_url) = '');

-- psl-legends / Steven Pienaar
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/6/61/Steven_Pienaar.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Steven_Pienaar.jpg',
  image_author = 'Paul Blank',
  image_licence = 'CC BY 2.5',
  image_attribution = 'Paul Blank · CC BY 2.5',
  image_verified = false
WHERE id = 'ac9d11e8-0405-4360-bc1d-f8d9ef177a33' AND (image_url IS NULL OR btrim(image_url) = '');

-- psl-legends / Teboho Mokoena
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/2/2a/Aaron_Mokoena.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Aaron_Mokoena.jpg',
  image_author = 'Patrick de Laive',
  image_licence = 'CC BY-SA 2.0',
  image_attribution = 'Patrick de Laive · CC BY-SA 2.0',
  image_verified = false
WHERE id = '75ac7e60-4cbd-4785-a1eb-2807a947eb55' AND (image_url IS NULL OR btrim(image_url) = '');

-- psl-legends / Teko Modise
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/2/25/Teko_Modise.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Teko_Modise',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Teko Modise',
  image_verified = false
WHERE id = '32067128-19c6-46d5-b06d-33669e3aa506' AND (image_url IS NULL OR btrim(image_url) = '');

-- psl-legends / Themba Zwane
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/f/fe/Red_Card_M%C3%A9xico_vs_South_Africa_2026_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Themba_Zwane',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Themba Zwane',
  image_verified = false
WHERE id = 'd484c27b-129a-4331-9c81-c5db0621b205' AND (image_url IS NULL OR btrim(image_url) = '');

-- childhood-crushes / Aladdin
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/6/66/Alad.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Aladdin',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Aladdin',
  image_verified = false
WHERE id = '303cd372-78e0-4e83-adb3-c0e6dc1af35e' AND (image_url IS NULL OR btrim(image_url) = '');

-- childhood-crushes / Anastasia
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/4/49/St.Anastasia%2C_Zadar_Polyptych_by_Vittore_Carpaccio.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Anastasia',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Anastasia',
  image_verified = false
WHERE id = '60879a5c-c602-4c78-b2c4-d3aa9f552aba' AND (image_url IS NULL OR btrim(image_url) = '');

-- childhood-crushes / Chel
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/en/thumb/c/cc/Chelsea_FC.svg/330px-Chelsea_FC.svg.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Chelsea_F.C.',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Chelsea F.C.',
  image_verified = false
WHERE id = 'cbd06312-9649-4a40-a2df-ad3a26b3bb98' AND (image_url IS NULL OR btrim(image_url) = '');

-- childhood-crushes / Danny Zuko
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/8/8d/Grease_%28Original_Broadway_cast_recording_-_cover_art%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Grease_(musical)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Grease (musical)',
  image_verified = false
WHERE id = '77f6f85c-497c-44d0-ac00-8a06c3642f8c' AND (image_url IS NULL OR btrim(image_url) = '');

-- childhood-crushes / Ellen Ripley
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/1/17/Ellen_ripley.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Ellen_Ripley',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Ellen Ripley',
  image_verified = false
WHERE id = '93c13687-2f8d-42db-8ac2-4d7b70fc0265' AND (image_url IS NULL OR btrim(image_url) = '');

-- childhood-crushes / Ferris Bueller
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/9/9b/Ferris_Bueller%27s_Day_Off.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Ferris_Bueller''s_Day_Off',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Ferris Bueller''s Day Off',
  image_verified = false
WHERE id = '6ab5a6cb-fc05-4ced-81f6-99e7af5aae89' AND (image_url IS NULL OR btrim(image_url) = '');

-- childhood-crushes / Furiosa
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/3/34/Furiosa_A_Mad_Max_Saga.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Furiosa%3A_A_Mad_Max_Saga',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Furiosa: A Mad Max Saga',
  image_verified = false
WHERE id = '296178f5-1884-416c-9949-2c7c8113613d' AND (image_url IS NULL OR btrim(image_url) = '');

-- childhood-crushes / Gaston
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/f/f8/Portrait_of_Gaston_Lachaise_LCCN2004663153.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Portrait_of_Gaston_Lachaise_LCCN2004663153.jpg',
  image_author = 'Carl Van Vechten',
  image_licence = 'Public domain',
  image_attribution = 'Carl Van Vechten · Public domain',
  image_verified = false
WHERE id = 'd5f7e7bc-3c2f-4f00-9ae9-326a7fb3e45b' AND (image_url IS NULL OR btrim(image_url) = '');

-- childhood-crushes / Hercules
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/9a/Hercules_combatant_Achelous_%288655488835%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Hercules',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Hercules',
  image_verified = false
WHERE id = '3036224e-7c4c-4e47-b9e2-4c63b8ee5f17' AND (image_url IS NULL OR btrim(image_url) = '');

-- childhood-crushes / Jessica Rabbit
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/8/8f/Sleigh_Bells_-_Jessica_Rabbit.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Jessica_Rabbit_(album)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Jessica Rabbit (album)',
  image_verified = false
WHERE id = 'e2fb87b1-986c-4e98-b774-db3a389d599e' AND (image_url IS NULL OR btrim(image_url) = '');

-- childhood-crushes / Lara Croft
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/a/a8/LaraCroftInfobox.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Lara_Croft',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Lara Croft',
  image_verified = false
WHERE id = '5c414de5-c468-49de-9dbf-9022fa333fd0' AND (image_url IS NULL OR btrim(image_url) = '');

-- childhood-crushes / Li Shang
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/1/1f/Tang_dynasty_poet_Li_Shangyin.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Li_Shangyin',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Li Shangyin',
  image_verified = false
WHERE id = '95ae6356-26e7-4508-82c0-8323737bb014' AND (image_url IS NULL OR btrim(image_url) = '');

-- childhood-crushes / Max Goof
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/c/c1/Max_Goof.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Max_Goof',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Max Goof',
  image_verified = false
WHERE id = '900636be-a780-4ecd-b161-ff83dc93efae' AND (image_url IS NULL OR btrim(image_url) = '');

-- childhood-crushes / Megara
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/4/43/2011_Dimos_Megareon.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Megara',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Megara',
  image_verified = false
WHERE id = 'a823b3ed-a54a-403b-af42-6ff28dd7d2fb' AND (image_url IS NULL OR btrim(image_url) = '');

-- childhood-crushes / Metro Man
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/8/89/Megamind2010Poster.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Megamind',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Megamind',
  image_verified = false
WHERE id = '9773665f-851e-4147-b506-6798b3d04681' AND (image_url IS NULL OR btrim(image_url) = '');

-- childhood-crushes / Mulan
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/c/c8/%E7%95%AB%E9%BA%97%E7%8F%A0%E8%90%83%E7%A7%80_Gathering_Gems_of_Beauty_%28%E6%A2%81%E6%9C%A8%E8%98%AD%29_2.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Hua_Mulan',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Hua Mulan',
  image_verified = false
WHERE id = '41192463-4570-407e-8034-62df09aba2db' AND (image_url IS NULL OR btrim(image_url) = '');

-- childhood-crushes / Neo
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/7/72/Evangelion_retouched.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Neon_Genesis_Evangelion',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Neon Genesis Evangelion',
  image_verified = false
WHERE id = '04377c78-3b6a-4851-9816-65547fd401e8' AND (image_url IS NULL OR btrim(image_url) = '');

-- childhood-crushes / Powerline
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/98/PLC%E4%BD%BF%E7%94%A8%E9%A2%A8%E6%99%AF.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Power-line_communication',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Power-line communication',
  image_verified = false
WHERE id = 'cf21a215-356f-4108-8182-b32e217d8169' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-shows / American Dragon: Jake Long
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/e/ee/American_Dragon_Jake_Long_logo.png',
  image_source_url = 'https://en.wikipedia.org/wiki/American_Dragon%3A_Jake_Long',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: American Dragon: Jake Long',
  image_verified = false
WHERE id = 'f7381d46-11d9-4085-8e49-9c9d5c3deab7' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-shows / Austin & Ally
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/c/c9/Austin_%26_ally_tv_series_logo.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Austin_%26_Ally',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Austin & Ally',
  image_verified = false
WHERE id = '5554c88e-5136-45b9-b25d-ae36b2e49d19' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-shows / Bizaardvark
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/9/9e/Bizaardvark_logo.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Bizaardvark',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Bizaardvark',
  image_verified = false
WHERE id = '8d63465a-c6b2-4ff8-a73d-6f3410ee013f' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-shows / Bunk'd
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/8/8f/Bunk%27d_logo.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Bunk''d',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Bunk''d',
  image_verified = false
WHERE id = '5c4b85a8-5473-4c87-8427-3a27f3453242' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-shows / Dave the Barbarian
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/6d/Dave_the_barbarian_Cover.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Dave_the_Barbarian',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Dave the Barbarian',
  image_verified = false
WHERE id = 'c3ac6122-6e53-4f5d-96d5-5454ce0ff3c5' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-shows / Even Stevens
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/6d/The_Even_Stevens_Movie_poster.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/The_Even_Stevens_Movie',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: The Even Stevens Movie',
  image_verified = false
WHERE id = 'eb187a45-96d8-4330-a69e-158c493b5015' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-shows / Fish Hooks
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/8/88/Fish_Hooks_logo.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Fish_Hooks',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Fish Hooks',
  image_verified = false
WHERE id = '7df31268-fa5a-47f5-8d2a-9bcff18fc553' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-shows / Girl Meets World
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/en/thumb/d/dd/Girl_Meets_World_Logo.svg/500px-Girl_Meets_World_Logo.svg.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Girl_Meets_World',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Girl Meets World',
  image_verified = false
WHERE id = '5f533a94-67a7-4723-9d2a-344c38b96384' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-shows / Jonas L.A.
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/5/52/JONAS_LA.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Jonas_(TV_series)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Jonas (TV series)',
  image_verified = false
WHERE id = '415970c4-8d7a-426b-9134-ff33aa972462' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-shows / K.C. Undercover
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/1/14/K.C._Undercover_logo.png',
  image_source_url = 'https://en.wikipedia.org/wiki/K.C._Undercover',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: K.C. Undercover',
  image_verified = false
WHERE id = '8af06029-77eb-4166-89d6-68044b9985d3' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-shows / Lab Rats
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/63/Lab_Rats_Logo.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Lab_Rats_(American_TV_series)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Lab Rats (American TV series)',
  image_verified = false
WHERE id = '52863a1a-7c06-4a56-846a-5b06cceb48be' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-shows / Liv and Maddie
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/a/a2/Liv_and_maddie_soundtrack_disney.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Liv_and_Maddie%3A_Music_from_the_TV_Series',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Liv and Maddie: Music from the TV Series',
  image_verified = false
WHERE id = '3fd338e9-a0c1-45df-8cdb-fddfa616b40c' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-shows / Mighty Med
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/d/dd/MightyMed.jpeg',
  image_source_url = 'https://en.wikipedia.org/wiki/Mighty_Med',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Mighty Med',
  image_verified = false
WHERE id = '6713ef95-b330-4092-8d5c-821c1eb722aa' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-shows / My Babysitter's a Vampire
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/a/a4/My_Babysitters_a_Vampire_Logo.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/My_Babysitter''s_a_Vampire_(TV_series)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: My Babysitter''s a Vampire (TV series)',
  image_verified = false
WHERE id = '7d6ee3c2-bd22-4c98-a0a5-f4049df21ce0' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-shows / Pepper Ann
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/9/91/Pepper_Ann_-_logo_%28English%29.jpeg',
  image_source_url = 'https://en.wikipedia.org/wiki/Pepper_Ann',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Pepper Ann',
  image_verified = false
WHERE id = 'aab6f6d2-f205-4036-9a22-6e81fd3daed1' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-shows / PrankStars
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/1/1a/PrankStars.PNG',
  image_source_url = 'https://en.wikipedia.org/wiki/PrankStars',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: PrankStars',
  image_verified = false
WHERE id = '7b9a8248-9fd7-45ae-a549-0f6eece7dae8' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-shows / Recess
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/61/Disney%27s_Recess_logo.svg/960px-Disney%27s_Recess_logo.svg.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Recess_(TV_series)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Recess (TV series)',
  image_verified = false
WHERE id = 'f058acf7-8be3-4a6b-9b8f-e2e19f555b69' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-shows / So Random!
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/0/0e/So_Random%21.png',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:So_Random!.png',
  image_author = 'The Walt Disney Company',
  image_licence = 'Public domain',
  image_attribution = 'The Walt Disney Company · Public domain',
  image_verified = false
WHERE id = 'c1dc935e-db5e-4221-bb81-6f23f8072f97' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-shows / Sydney to the Max
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/9/96/Sydney_to_the_Max_Logo.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Sydney_to_the_Max',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Sydney to the Max',
  image_verified = false
WHERE id = '8ad51049-3c6b-4f6b-b0ab-633b2b72b26d' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-shows / Teacher's Pet
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/a/ab/Broadside_with_48_scenes_relating_to_the_lives_of_the_good_student_and_the_bad_student_MET_DP875664_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Teacher''s_pet',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Teacher''s pet',
  image_verified = false
WHERE id = 'd1c910d1-73cc-4c0f-a814-27e854b7abe3' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-shows / The Buzz on Maggie
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/3/3f/The_Buzz_on_Maggie.png',
  image_source_url = 'https://en.wikipedia.org/wiki/The_Buzz_on_Maggie',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: The Buzz on Maggie',
  image_verified = false
WHERE id = '555cc661-ad1e-4470-b7a4-69c81d866f05' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-shows / The Proud Family
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c6/The_Proud_Family_logo.svg/3840px-The_Proud_Family_logo.svg.png',
  image_source_url = 'https://en.wikipedia.org/wiki/The_Proud_Family',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: The Proud Family',
  image_verified = false
WHERE id = '877cb35f-41ad-4818-9e3e-09f578e378a3' AND (image_url IS NULL OR btrim(image_url) = '');

-- disney-shows / The Replacements
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/e/e7/The_Replacements_%281984_Laura_Levine_portrait%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/The_Replacements_(band)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: The Replacements (band)',
  image_verified = false
WHERE id = 'e7241940-6b9e-4346-96ab-c84c8a222c12' AND (image_url IS NULL OR btrim(image_url) = '');

-- dream-garage / Bugatti Chiron
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/1/18/Bugatti_Chiron_1.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Bugatti_Chiron',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Bugatti Chiron',
  image_verified = false
WHERE id = 'f6800422-ef88-429d-9b12-8de35491f503' AND (image_url IS NULL OR btrim(image_url) = '');

-- dream-garage / Chevrolet Corvette C8
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/5b/2023_6_Hours_of_Spa-Francorchamps_Corvette_Racing_Chevrolet_Corvette_C8.R_No.33_%28DSC00037%29.jpg/3840px-2023_6_Hours_of_Spa-Francorchamps_Corvette_Racing_Chevrolet_Corvette_C8.R_No.33_%28DSC00037%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Chevrolet_Corvette_C8.R',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Chevrolet Corvette C8.R',
  image_verified = false
WHERE id = 'de50312b-5268-4c61-8202-598c3c6c4678' AND (image_url IS NULL OR btrim(image_url) = '');

-- dream-garage / DeLorean Time Machine
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/0/0f/DeLorean_Replica_Kovacs_Time_Machine.png',
  image_source_url = 'https://en.wikipedia.org/wiki/DeLorean_time_machine',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: DeLorean time machine',
  image_verified = false
WHERE id = 'b63d2ee2-c09d-4b22-9802-adad74dc7dbe' AND (image_url IS NULL OR btrim(image_url) = '');

-- dream-garage / Ford Mustang GT
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/9c/Ford_Mustang_VII_GT_Rutesheimer_Autoschau_2025_DSC_9234.jpg/3840px-Ford_Mustang_VII_GT_Rutesheimer_Autoschau_2025_DSC_9234.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Ford_Mustang',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Ford Mustang',
  image_verified = false
WHERE id = 'ec3ef5e0-f039-494a-b927-d8c9d1bc9c65' AND (image_url IS NULL OR btrim(image_url) = '');

-- dream-garage / Ford Raptor
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/ee/Edit_-1-19_%2854248040892%29_%28cropped%29.jpg/3840px-Edit_-1-19_%2854248040892%29_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Ford_Raptor',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Ford Raptor',
  image_verified = false
WHERE id = '22aada89-f3d3-4706-a8de-25af11187df1' AND (image_url IS NULL OR btrim(image_url) = '');

-- dream-garage / Honda Civic Type R
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/71/2024_Honda_Civic_Type_R%2C_front_right%2C_06-15-2024.jpg/3840px-2024_Honda_Civic_Type_R%2C_front_right%2C_06-15-2024.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Honda_Civic_Type_R',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Honda Civic Type R',
  image_verified = false
WHERE id = '9afd87d5-d681-445d-b3ab-a01ecf774ff4' AND (image_url IS NULL OR btrim(image_url) = '');

-- dream-garage / KITT from Knight Rider
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/ed/Wizard_World_Anaheim_2011_-_K.I.T.T.%27s_license_plate_from_Knight_Rider_%285674405559%29.jpg/960px-Wizard_World_Anaheim_2011_-_K.I.T.T.%27s_license_plate_from_Knight_Rider_%285674405559%29.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Wizard_World_Anaheim_2011_-_K.I.T.T.%27s_license_plate_from_Knight_Rider_(5674405559).jpg',
  image_author = 'The Conmunity -  Pop Culture Geek from Los Angeles, CA, USA',
  image_licence = 'CC BY 2.0',
  image_attribution = 'The Conmunity -  Pop Culture Geek from Los Angeles, CA, USA · CC BY 2.0',
  image_verified = false
WHERE id = '3cfe78e9-5334-4fe5-8480-56358bd4265b' AND (image_url IS NULL OR btrim(image_url) = '');

-- dream-garage / Mercedes G-Wagon
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/3/30/Mercedes-Benz_W463_G_350_BlueTEC_01_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Mercedes-Benz_G-Class',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Mercedes-Benz G-Class',
  image_verified = false
WHERE id = '541054ac-af11-4e52-ab87-23047837e3cd' AND (image_url IS NULL OR btrim(image_url) = '');

-- dream-garage / Mini Cooper S
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/2/2f/Morris_Mini-Minor_1959_%28621_AOK%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Mini',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Mini',
  image_verified = false
WHERE id = '0b06bd8e-4960-4836-9af9-a3f40c900362' AND (image_url IS NULL OR btrim(image_url) = '');

-- dream-garage / Mitsubishi Lancer Evo
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/91/2017-04-02_Mitsubishi_Lancer_Evolution_X_MR_SST_14_%282%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Mitsubishi_Lancer_Evolution',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Mitsubishi Lancer Evolution',
  image_verified = false
WHERE id = 'ae921dd8-3151-4c54-899f-eb3bf7491d91' AND (image_url IS NULL OR btrim(image_url) = '');

-- dream-garage / Nissan GTR R35
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/e/ef/2009-2010_Nissan_GT-R_%28R35%29_coupe_01.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Nissan_GT-R',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Nissan GT-R',
  image_verified = false
WHERE id = 'ff95e161-6777-4784-bf72-948d205d0e9e' AND (image_url IS NULL OR btrim(image_url) = '');

-- dream-garage / Porsche 911 GT3
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c1/Porsche_992_GT3_1X7A0323.jpg/3840px-Porsche_992_GT3_1X7A0323.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Porsche_911_GT3',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Porsche 911 GT3',
  image_verified = false
WHERE id = 'c9cf1e66-208b-48f9-a0ca-7d80f617a467' AND (image_url IS NULL OR btrim(image_url) = '');

-- dream-garage / Range Rover Sport
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/aa/2015_Land_Rover_Range_Rover_Sport_HSE_3.0_Front.jpg/3840px-2015_Land_Rover_Range_Rover_Sport_HSE_3.0_Front.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Range_Rover_Sport',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Range Rover Sport',
  image_verified = false
WHERE id = '19cf2c80-f288-4354-871c-9216ba23b410' AND (image_url IS NULL OR btrim(image_url) = '');

-- dream-garage / Toyota Supra MK4
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/e/e5/2020_Toyota_GR_Supra_%28United_States%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Toyota_Supra',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Toyota Supra',
  image_verified = false
WHERE id = '0584da48-a307-4cce-a42b-2887ee5c4f28' AND (image_url IS NULL OR btrim(image_url) = '');

-- fast-food / Chicken Nuggets
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/6/64/Chicken_Nuggets.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Chicken_nugget',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Chicken nugget',
  image_verified = false
WHERE id = '6a49f148-12fd-426e-b970-0293e0d6b286' AND (image_url IS NULL OR btrim(image_url) = '');

-- fast-food / Corn Dog
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/c/c1/CornDog.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Corn_dog',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Corn dog',
  image_verified = false
WHERE id = '82ee2f7f-77b5-4ed9-9fac-823bfe621aca' AND (image_url IS NULL OR btrim(image_url) = '');

-- fast-food / Double Cheeseburger
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/4/4d/Cheeseburger.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Cheeseburger',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Cheeseburger',
  image_verified = false
WHERE id = '0bd33aee-f384-48f7-8839-595f4038aaa1' AND (image_url IS NULL OR btrim(image_url) = '');

-- fast-food / Fried Chicken Wings
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/69/Home-Made-Fried-Chicken-Wings-2008.jpg/960px-Home-Made-Fried-Chicken-Wings-2008.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Home-Made-Fried-Chicken-Wings-2008.jpg',
  image_author = 'Kham Tran - www.khamtran.com',
  image_licence = 'CC BY-SA 3.0',
  image_attribution = 'Kham Tran - www.khamtran.com · CC BY-SA 3.0',
  image_verified = false
WHERE id = '0e07d51c-8a86-4a22-94d3-5d21504d0263' AND (image_url IS NULL OR btrim(image_url) = '');

-- fast-food / Garlic Bread
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/59/Garlicbread.jpg/3840px-Garlicbread.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Garlic_bread',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Garlic bread',
  image_verified = false
WHERE id = 'c80fcc70-df17-477e-a03b-484af66d2ca2' AND (image_url IS NULL OR btrim(image_url) = '');

-- fast-food / Hot Dog
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/b/b1/Hot_dog_with_mustard.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Hot_dog',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Hot dog',
  image_verified = false
WHERE id = '2ba731d0-9476-499c-92d3-cd76df260dbd' AND (image_url IS NULL OR btrim(image_url) = '');

-- fast-food / KFC Bucket
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a8/Kentucky_Fried_Chicken_%28Tallulah%2C_Louisiana%29_01.jpg/3840px-Kentucky_Fried_Chicken_%28Tallulah%2C_Louisiana%29_01.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/KFC',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: KFC',
  image_verified = false
WHERE id = '299be20d-7106-4aa9-88a1-b0fcaf3729f8' AND (image_url IS NULL OR btrim(image_url) = '');

-- fast-food / McChicken
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/61/McDonald%27s_McChicken_sandwich.JPG/960px-McDonald%27s_McChicken_sandwich.JPG',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:McDonald%27s_McChicken_sandwich.JPG',
  image_author = 'BrokenSphere',
  image_licence = 'CC BY-SA 3.0',
  image_attribution = 'BrokenSphere · CC BY-SA 3.0',
  image_verified = false
WHERE id = '566c5e2c-eb19-49f6-bbf5-cef5d742eb8a' AND (image_url IS NULL OR btrim(image_url) = '');

-- fast-food / McFlurry
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/94/P365x52-346_Oreo-caramel_Solutions_%2811349610634%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/McFlurry',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: McFlurry',
  image_verified = false
WHERE id = '9c5ba725-bc7f-43f4-820e-94ba6d5e41bb' AND (image_url IS NULL OR btrim(image_url) = '');

-- fast-food / Meatball Sub
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/6/64/Mmm...meatball_sub_%285183008075%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Meatball_sandwich',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Meatball sandwich',
  image_verified = false
WHERE id = 'd7a3c06e-7662-4de3-b1fb-360cd609a6b7' AND (image_url IS NULL OR btrim(image_url) = '');

-- fast-food / Onion Rings
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/e/eb/OnionRings.JPG',
  image_source_url = 'https://en.wikipedia.org/wiki/Onion_ring',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Onion ring',
  image_verified = false
WHERE id = 'd51b51a3-fb67-4db7-9f9f-8633f3b3529a' AND (image_url IS NULL OR btrim(image_url) = '');

-- fast-food / Philly Cheesesteak
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/f/f1/PatsCheesesteak.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Cheesesteak',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Cheesesteak',
  image_verified = false
WHERE id = '1d4a07c9-043b-48af-9400-1f1a6244896c' AND (image_url IS NULL OR btrim(image_url) = '');

-- fast-food / Quesadilla
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/0/01/Empanada_flor_de_Calabaza.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Quesadilla',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Quesadilla',
  image_verified = false
WHERE id = '2fc1a384-26be-4783-99cc-eed3974aedf2' AND (image_url IS NULL OR btrim(image_url) = '');

-- fast-food / Shawarma Wrap
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/5d/Handmade_Chicken_Shawarma_Wrap_-_Lavash.jpg/960px-Handmade_Chicken_Shawarma_Wrap_-_Lavash.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Handmade_Chicken_Shawarma_Wrap_-_Lavash.jpg',
  image_author = 'Andy Li',
  image_licence = 'CC0',
  image_attribution = 'Andy Li · CC0',
  image_verified = false
WHERE id = '1b95a7cd-4a4e-4faf-bb3d-4323a7320201' AND (image_url IS NULL OR btrim(image_url) = '');

-- fast-food / Soft Serve Cone
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/a/aa/Irresistiblebliss.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Irresistible_Bliss',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Irresistible Bliss',
  image_verified = false
WHERE id = '5ef1716f-63d0-45ba-a5cc-1611b38ff3ac' AND (image_url IS NULL OR btrim(image_url) = '');

-- fast-food / Sub Sandwich
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/2b/Submarine_sandwich_sub_subway.jpg/960px-Submarine_sandwich_sub_subway.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Submarine_sandwich_sub_subway.jpg',
  image_author = 'Pixabay',
  image_licence = 'CC0',
  image_attribution = 'Pixabay · CC0',
  image_verified = false
WHERE id = '8908286c-9029-460e-a4f4-8dcfef08e80d' AND (image_url IS NULL OR btrim(image_url) = '');

-- fast-food / Whopper
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/b/b8/WHOPPER_with_Cheese%2C_at_Burger_King_%282014.05.04%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Whopper',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Whopper',
  image_verified = false
WHERE id = 'a6528e04-5f50-4693-b2b3-6526e7784404' AND (image_url IS NULL OR btrim(image_url) = '');

-- fast-food / Zinger Burger
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a8/Kentucky_Fried_Chicken_%28Tallulah%2C_Louisiana%29_01.jpg/3840px-Kentucky_Fried_Chicken_%28Tallulah%2C_Louisiana%29_01.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/KFC',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: KFC',
  image_verified = false
WHERE id = '73e95478-c3bf-4ac4-b1d2-dc55ae54e071' AND (image_url IS NULL OR btrim(image_url) = '');

-- internet-memes / Baby Yoda
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/a/a0/Grogu_%28Star_Wars%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Grogu',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Grogu',
  image_verified = false
WHERE id = '30561682-1625-4c32-9b34-a8b1ce9c22ef' AND (image_url IS NULL OR btrim(image_url) = '');

-- internet-memes / Buff Doge
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/98/Caloprymnus.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Desert_rat-kangaroo',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Desert rat-kangaroo',
  image_verified = false
WHERE id = '3bc79b0b-269a-4548-a7cc-eec58a61944a' AND (image_url IS NULL OR btrim(image_url) = '');

-- internet-memes / Distracted Boyfriend
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/b/be/Disloyal_man_with_his_girlfriend_looking_at_another_girl.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Distracted_boyfriend',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Distracted boyfriend',
  image_verified = false
WHERE id = '74a23e44-33b0-483c-80a9-1f91affabd9a' AND (image_url IS NULL OR btrim(image_url) = '');

-- internet-memes / Doge
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/00/%28Venice%29_Doge%27s_Palace_and_campanile_of_St._Mark%27s_Basilica_facing_the_sea.jpg/3840px-%28Venice%29_Doge%27s_Palace_and_campanile_of_St._Mark%27s_Basilica_facing_the_sea.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Doge''s_Palace',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Doge''s Palace',
  image_verified = false
WHERE id = '5c4edfca-caf1-4edd-8ef5-19f96498463a' AND (image_url IS NULL OR btrim(image_url) = '');

-- internet-memes / Expanding Brain
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/2/2b/Brodmann_area_10_expands_disproportionately_with_increases_in_brain_size.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Brodmann_area_10_expands_disproportionately_with_increases_in_brain_size.jpg',
  image_author = 'Gary Lynch and Christine M. Gall',
  image_licence = 'CC BY 3.0',
  image_attribution = 'Gary Lynch and Christine M. Gall · CC BY 3.0',
  image_verified = false
WHERE id = '6a7b635f-9f7d-47da-8f41-91ae86f3f6e4' AND (image_url IS NULL OR btrim(image_url) = '');

-- internet-memes / Galaxy Brain
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/f/f0/The_Galaxy_Railways%2C_DVD_Box.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/The_Galaxy_Railways',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: The Galaxy Railways',
  image_verified = false
WHERE id = '5e127b30-e33a-437d-addf-915ef75ddb85' AND (image_url IS NULL OR btrim(image_url) = '');

-- internet-memes / Gigachad
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/2/20/The_Gigachad.webp',
  image_source_url = 'https://en.wikipedia.org/wiki/Chad_(slang)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Chad (slang)',
  image_verified = false
WHERE id = '043ebe27-a08e-4740-b61c-aa66e2e2f672' AND (image_url IS NULL OR btrim(image_url) = '');

-- internet-memes / Hide the Pain Harold
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/a/a4/Hide_the_Pain_Harold_%28Andr%C3%A1s_Arat%C3%B3%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Hide_the_Pain_Harold',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Hide the Pain Harold',
  image_verified = false
WHERE id = '41a4221d-fd8a-4e95-944d-0dbe3726b9be' AND (image_url IS NULL OR btrim(image_url) = '');

-- internet-memes / Karen
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/0/05/Karen_Carpenter_in_1972_White_House.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Karen_Carpenter',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Karen Carpenter',
  image_verified = false
WHERE id = 'ac1b044e-1ae6-4bc5-ae4b-2017b5c6cf06' AND (image_url IS NULL OR btrim(image_url) = '');

-- internet-memes / Nyan Cat
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/e/ed/Nyan_cat_250px_frame.PNG',
  image_source_url = 'https://en.wikipedia.org/wiki/Nyan_Cat',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Nyan Cat',
  image_verified = false
WHERE id = 'e085698d-884b-4e5e-896c-3856d8969e9c' AND (image_url IS NULL OR btrim(image_url) = '');

-- internet-memes / Rickroll
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/3/39/First_seconds_of_Never_Gonna_Give_You_Up.gif',
  image_source_url = 'https://en.wikipedia.org/wiki/Rickrolling',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Rickrolling',
  image_verified = false
WHERE id = 'a74b22a9-34c8-437d-81c8-98ed9653886b' AND (image_url IS NULL OR btrim(image_url) = '');

-- internet-memes / Rizz God
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/0/03/Shams_Charania_%28cropped%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Shams_Charania',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Shams Charania',
  image_verified = false
WHERE id = 'ebe250f9-b289-4777-8007-6dada0ef0bf4' AND (image_url IS NULL OR btrim(image_url) = '');

-- internet-memes / Roll Safe
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/7/79/Roll_Safe_meme.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Roll_Safe',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Roll Safe',
  image_verified = false
WHERE id = 'bd39c6d9-854e-4833-b86d-e5798710029c' AND (image_url IS NULL OR btrim(image_url) = '');

-- internet-memes / Salt Bae
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/97/Salt_Bae.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Salt_Bae',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Salt Bae',
  image_verified = false
WHERE id = '3f7d498c-9222-4a76-8f71-954b253c0fa0' AND (image_url IS NULL OR btrim(image_url) = '');

-- internet-memes / Stonks Guy
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/9/96/Meme_Man_on_transparent_background.webp',
  image_source_url = 'https://en.wikipedia.org/wiki/Meme_Man',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Meme Man',
  image_verified = false
WHERE id = '09588bc9-a373-4fff-ab0d-1e4711abaa90' AND (image_url IS NULL OR btrim(image_url) = '');

-- internet-memes / Trollface
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/7/73/Trollface.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Trollface',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Trollface',
  image_verified = false
WHERE id = 'ef195b87-9d6a-43a6-a971-d70077bebd8b' AND (image_url IS NULL OR btrim(image_url) = '');

-- internet-memes / Two Buttons
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/35/Two_Buttes_Library.JPG/3840px-Two_Buttes_Library.JPG',
  image_source_url = 'https://en.wikipedia.org/wiki/Two_Buttes%2C_Colorado',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Two Buttes, Colorado',
  image_verified = false
WHERE id = '4175cf4d-a9e8-40ea-82d2-b54beadaca7b' AND (image_url IS NULL OR btrim(image_url) = '');

-- internet-memes / Ugandan Knuckles
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/0/06/Knuckles_the_Echidna.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Knuckles_the_Echidna',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Knuckles the Echidna',
  image_verified = false
WHERE id = '220ca1d9-70fa-44d4-9c2a-0d8035e9dda3' AND (image_url IS NULL OR btrim(image_url) = '');

-- internet-memes / Woman Yelling at Cat
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/32/A_woman_yelling_at_a_man_with_his_arms_raised_MET_DP874466.jpg/960px-A_woman_yelling_at_a_man_with_his_arms_raised_MET_DP874466.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:A_woman_yelling_at_a_man_with_his_arms_raised_MET_DP874466.jpg',
  image_author = 'José Guadalupe Posada / José Sanchez',
  image_licence = 'CC0',
  image_attribution = 'José Guadalupe Posada / José Sanchez · CC0',
  image_verified = false
WHERE id = 'f7eb5bc7-3faf-49cb-a936-57c4bac2fad8' AND (image_url IS NULL OR btrim(image_url) = '');

-- snacks / BBQ Chips
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/2/21/Chicken_BBQ.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Barbecue_chicken',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Barbecue chicken',
  image_verified = false
WHERE id = 'dccd345b-85f5-45c3-94aa-32ea64b114f1' AND (image_url IS NULL OR btrim(image_url) = '');

-- snacks / Cheese & Onion Crisps
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a3/Tayto_cheese_and_onion_crisps.jpg/960px-Tayto_cheese_and_onion_crisps.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Tayto_cheese_and_onion_crisps.jpg',
  image_author = 'Samuel Wiki',
  image_licence = 'CC0',
  image_attribution = 'Samuel Wiki · CC0',
  image_verified = false
WHERE id = '1f16cea9-509f-42da-a7e1-309b34fcdbed' AND (image_url IS NULL OR btrim(image_url) = '');

-- snacks / Cheese Strings
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/4/4e/%C3%9Aden%C3%BD_korb%C3%A1%C4%8Dik_%28Slovakia%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/String_cheese',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: String cheese',
  image_verified = false
WHERE id = 'c6559269-6fbe-465f-99d1-1fd358f35313' AND (image_url IS NULL OR btrim(image_url) = '');

-- snacks / Chocolate Chip Cookies
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/b/b4/Choco_chip_cookie.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Chocolate_chip_cookie',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Chocolate chip cookie',
  image_verified = false
WHERE id = '6dd96336-a10d-4d9e-ab7e-2d1051b8a09a' AND (image_url IS NULL OR btrim(image_url) = '');

-- snacks / Haribo Gummy Bears
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/66/Gummy_bears.jpg/960px-Gummy_bears.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Gummy_bears.jpg',
  image_author = 'Thomas Rosenau',
  image_licence = 'CC BY-SA 2.5',
  image_attribution = 'Thomas Rosenau · CC BY-SA 2.5',
  image_verified = false
WHERE id = 'fa189820-f228-4662-a28d-099dbc95f2c2' AND (image_url IS NULL OR btrim(image_url) = '');

-- snacks / Hula Hoops
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/5/56/Hula_Hoops_Snack_Original.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Hula_Hoops',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Hula Hoops',
  image_verified = false
WHERE id = '01c23ee4-a865-431f-a76b-cdac1759a768' AND (image_url IS NULL OR btrim(image_url) = '');

-- snacks / Ice Cream Tub
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/d/db/Blackpink_%26_Selena_Gomez_-_Ice_Cream.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Ice_Cream_(Blackpink_and_Selena_Gomez_song)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Ice Cream (Blackpink and Selena Gomez song)',
  image_verified = false
WHERE id = 'c421acaa-5955-407f-b83a-a43525087e42' AND (image_url IS NULL OR btrim(image_url) = '');

-- snacks / Lays Chips
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c4/Lay%27s_2025.svg/960px-Lay%27s_2025.svg.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Lay''s',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Lay''s',
  image_verified = false
WHERE id = '918a646f-dff1-4986-9843-85f0c1cf62db' AND (image_url IS NULL OR btrim(image_url) = '');

-- snacks / M&Ms
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/e/e5/Plain-M%26Ms-Pile.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/M%26M''s',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: M&M''s',
  image_verified = false
WHERE id = '20ecee34-0dff-4d3b-b0f8-e6ab0f7170ca' AND (image_url IS NULL OR btrim(image_url) = '');

-- snacks / Marshmallows
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/3/3d/White_Marshmallows.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Marshmallow',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Marshmallow',
  image_verified = false
WHERE id = '6508f08d-3ddf-4667-940f-fddb16e29fc7' AND (image_url IS NULL OR btrim(image_url) = '');

-- snacks / Peanut Butter Cups
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/14/Who_doesn%27t_love_peanut_butter_cups%3F.jpg/960px-Who_doesn%27t_love_peanut_butter_cups%3F.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Who_doesn%27t_love_peanut_butter_cups%3F.jpg',
  image_author = 'Bryan Ochalla',
  image_licence = 'CC BY-SA 2.0',
  image_attribution = 'Bryan Ochalla · CC BY-SA 2.0',
  image_verified = false
WHERE id = '85dd9dd7-af0a-429d-a89c-b7d2388b74de' AND (image_url IS NULL OR btrim(image_url) = '');

-- snacks / Pork Scratchings
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/0/0e/Cotiche_fresche_crude.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Pork_rind',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Pork rind',
  image_verified = false
WHERE id = 'b6af521a-d4a0-4307-93da-7ff494a12285' AND (image_url IS NULL OR btrim(image_url) = '');

-- snacks / Pretzels
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/3/30/BrezelnSalz02_%28cropped%29.JPG',
  image_source_url = 'https://en.wikipedia.org/wiki/Pretzel',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Pretzel',
  image_verified = false
WHERE id = 'b9605c38-9d09-49c3-8687-6df7c979d543' AND (image_url IS NULL OR btrim(image_url) = '');

-- snacks / Rice Cakes
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/3/3c/RiceLakeSunset.JPG',
  image_source_url = 'https://en.wikipedia.org/wiki/Rice_Lake_(Ontario)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Rice Lake (Ontario)',
  image_verified = false
WHERE id = 'c0c4e896-05c9-4990-ab65-2803c37321b2' AND (image_url IS NULL OR btrim(image_url) = '');

-- snacks / Salt & Vinegar Chips
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/60/2019-02-26_13_04_53_Lay%27s_Salt_and_Vinegar_Flavored_Potato_Chips_in_the_Dulles_section_of_Sterling%2C_Loudoun_County%2C_Virginia.jpg/960px-2019-02-26_13_04_53_Lay%27s_Salt_and_Vinegar_Flavored_Potato_Chips_in_the_Dulles_section_of_Sterling%2C_Loudoun_County%2C_Virginia.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:2019-02-26_13_04_53_Lay%27s_Salt_and_Vinegar_Flavored_Potato_Chips_in_the_Dulles_section_of_Sterling,_Loudoun_County,_Virginia.jpg',
  image_author = 'Famartin',
  image_licence = 'CC BY-SA 4.0',
  image_attribution = 'Famartin · CC BY-SA 4.0',
  image_verified = false
WHERE id = '1830e9b7-744c-4b19-9b1c-9e603f6ed310' AND (image_url IS NULL OR btrim(image_url) = '');

-- snacks / Salted Peanuts
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/95/Planters_Pennant_Salted_Peanuts_Advertisement_-_NARA_-_23806751_%28page_1%29.jpg/960px-Planters_Pennant_Salted_Peanuts_Advertisement_-_NARA_-_23806751_%28page_1%29.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Planters_Pennant_Salted_Peanuts_Advertisement_-_NARA_-_23806751_(page_1).jpg',
  image_author = '
Unknown authorUnknown author or not provided',
  image_licence = 'Public domain',
  image_attribution = '
Unknown authorUnknown author or not provided · Public domain',
  image_verified = false
WHERE id = 'b4494443-d03e-4f23-9493-e0582c7bfda3' AND (image_url IS NULL OR btrim(image_url) = '');

-- snacks / Snickers
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/97/Snickers-broken.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Snickers',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Snickers',
  image_verified = false
WHERE id = '67748c1c-0991-4fa4-a1f2-4bfe62dbe136' AND (image_url IS NULL OR btrim(image_url) = '');

-- snacks / Twix
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/4/43/Twix_brand_logo.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Twix',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Twix',
  image_verified = false
WHERE id = '42914294-3c01-430c-bda3-c838f6a303c4' AND (image_url IS NULL OR btrim(image_url) = '');

-- snacks / Wotsits
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/c/ce/Wotsits_Reallly_Cheesy.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Wotsits',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Wotsits',
  image_verified = false
WHERE id = '528b7ad3-0f9c-491e-bd7f-06106235c8cc' AND (image_url IS NULL OR btrim(image_url) = '');

-- south-african-food / Amagwinya
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/c/cd/Vetkoek_with_mince-001.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Vetkoek',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Vetkoek',
  image_verified = false
WHERE id = 'aabc487f-efe1-47eb-8b58-0a1f0bb1cbb1' AND (image_url IS NULL OR btrim(image_url) = '');

-- south-african-food / Boerewors Roll
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/2/2d/Boerewors_rolls_with_homemade_tomato_relish._Yum..jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Boerewors_rolls_with_homemade_tomato_relish._Yum..jpg',
  image_author = 'Raoul Snyman from Cape Town, South Africa',
  image_licence = 'CC BY-SA 2.0',
  image_attribution = 'Raoul Snyman from Cape Town, South Africa · CC BY-SA 2.0',
  image_verified = false
WHERE id = 'ad812df3-164c-454c-a7e8-cb1560991341' AND (image_url IS NULL OR btrim(image_url) = '');

-- south-african-food / Bunny Chow
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/7/70/Quarter_Mutton_Bunny_Chow.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Bunny_chow',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Bunny chow',
  image_verified = false
WHERE id = 'a106a3fc-0e1f-480d-b85e-07b280fd8eb2' AND (image_url IS NULL OR btrim(image_url) = '');

-- south-african-food / Cape Malay Curry
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/93/Curry_and_rice.png/960px-Curry_and_rice.png',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Curry_and_rice.png',
  image_author = 'Semi central mountain',
  image_licence = 'CC BY-SA 4.0',
  image_attribution = 'Semi central mountain · CC BY-SA 4.0',
  image_verified = false
WHERE id = '651112ae-83cb-4ad2-b109-7d46c7b63ed0' AND (image_url IS NULL OR btrim(image_url) = '');

-- south-african-food / Droëwors
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/54/Droewors2.jpg/3840px-Droewors2.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Dro%C3%ABwors',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Droëwors',
  image_verified = false
WHERE id = 'b8f5b092-6676-4c63-8ac6-7447cf3bfd92' AND (image_url IS NULL OR btrim(image_url) = '');

-- south-african-food / Durban Curry
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/d/d3/Duncan_Curry_CDV.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Duncan_Curry',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Duncan Curry',
  image_verified = false
WHERE id = '35dac7f2-f02b-4836-b9fa-2248c1983ff1' AND (image_url IS NULL OR btrim(image_url) = '');

-- south-african-food / Fizzer
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/d/dc/F._Scott_Fitzgerald_%281921_portrait_-_crop%29_Retouched.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/F._Scott_Fitzgerald',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: F. Scott Fitzgerald',
  image_verified = false
WHERE id = '495d50fd-6ebd-446f-a648-468cbdf030dd' AND (image_url IS NULL OR btrim(image_url) = '');

-- south-african-food / Koeksisters
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/f/f9/Koeksisters.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Koeksister',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Koeksister',
  image_verified = false
WHERE id = '19bf77d1-1cdd-42bb-a7a6-ca20b1d7428b' AND (image_url IS NULL OR btrim(image_url) = '');

-- south-african-food / Kota (Quarter)
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/9b/Panoramic_view_of_Kota_Kinabalu_City.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Kota_Kinabalu',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Kota Kinabalu',
  image_verified = false
WHERE id = '460fffc7-407f-44e4-831d-ad0fa44ae0e5' AND (image_url IS NULL OR btrim(image_url) = '');

-- south-african-food / Malva Pudding
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b1/Malva_Pudding.jpg/3840px-Malva_Pudding.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Malva_pudding',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Malva pudding',
  image_verified = false
WHERE id = '6d6a5d1e-5f2e-4e14-bd0c-8179adc30da9' AND (image_url IS NULL OR btrim(image_url) = '');

-- south-african-food / Snoek on the Braai
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a4/Out_door_braai.jpg/960px-Out_door_braai.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Out_door_braai.jpg',
  image_author = 'Goobie2slick',
  image_licence = 'CC BY-SA 4.0',
  image_attribution = 'Goobie2slick · CC BY-SA 4.0',
  image_verified = false
WHERE id = 'b41cf648-3f40-4ce1-ba3f-5e66052d8f41' AND (image_url IS NULL OR btrim(image_url) = '');

-- south-african-food / Vetkoek
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/cd/Vetkoek_with_mince-001.jpg/960px-Vetkoek_with_mince-001.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Vetkoek_with_mince-001.jpg',
  image_author = 'NJR ZA',
  image_licence = 'CC BY-SA 3.0',
  image_attribution = 'NJR ZA · CC BY-SA 3.0',
  image_verified = false
WHERE id = 'ad5bfa4d-6242-4e5d-81bb-f2970813aa3e' AND (image_url IS NULL OR btrim(image_url) = '');

-- south-african-food / Walkie Talkies
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/b/bd/Recreational_Walkie_Talkies.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Walkie-talkie',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Walkie-talkie',
  image_verified = false
WHERE id = '2110f61d-dc16-459c-879b-28fd66eb894d' AND (image_url IS NULL OR btrim(image_url) = '');

-- south-african-food / Waterblommetjie Bredie
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/d/db/Aponogeton_distachyos_-_Waterblommetjies_from_tin.JPG',
  image_source_url = 'https://en.wikipedia.org/wiki/Waterblommetjiebredie',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Waterblommetjiebredie',
  image_verified = false
WHERE id = '28852a55-6f5f-4a13-85db-0b15bb486238' AND (image_url IS NULL OR btrim(image_url) = '');

-- south-african-slang / Awuzwe
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/a/a5/2024_Titans_FA_Announcement_-_Chidobe_Awuzie_%28cropped%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Chidobe_Awuzie',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Chidobe Awuzie',
  image_verified = false
WHERE id = 'de09b7ea-5b85-4d1f-86db-f756c8fc4ffb' AND (image_url IS NULL OR btrim(image_url) = '');

-- south-african-slang / Cha
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/49/China_South_Africa_Locator.svg/960px-China_South_Africa_Locator.svg.png',
  image_source_url = 'https://en.wikipedia.org/wiki/China%E2%80%93South_Africa_relations',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: China–South Africa relations',
  image_verified = false
WHERE id = '7c71c306-4e6c-4cfd-9f2c-3c00e1b74143' AND (image_url IS NULL OR btrim(image_url) = '');

-- south-african-slang / Cherrie
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/38/Cherie_Booth_%286553559509%29.jpg/3840px-Cherie_Booth_%286553559509%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Cherie_Blair',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Cherie Blair',
  image_verified = false
WHERE id = '75a052f9-ad0a-427c-8b81-ce051b23bad3' AND (image_url IS NULL OR btrim(image_url) = '');

-- south-african-slang / Eish
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/e/eb/Eisha_Singh.jpeg',
  image_source_url = 'https://en.wikipedia.org/wiki/Eisha_Singh',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Eisha Singh',
  image_verified = false
WHERE id = 'ab1c4d22-0300-43db-a031-0f640fdd8c16' AND (image_url IS NULL OR btrim(image_url) = '');

-- south-african-slang / Heita
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/8/89/Heita_Kawakatsu_cropped_2_Heita_Kawakatsu_20140831.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Heita_Kawakatsu',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Heita Kawakatsu',
  image_verified = false
WHERE id = 'bbb8ed32-19cc-44ad-a304-ff7209b8d284' AND (image_url IS NULL OR btrim(image_url) = '');

-- south-african-slang / Howzit
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/e/e7/How_the_Grinch_Stole_Christmas_film_poster.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/How_the_Grinch_Stole_Christmas_(2000_film)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: How the Grinch Stole Christmas (2000 film)',
  image_verified = false
WHERE id = '2a6f9c40-76a4-4689-90d5-3ddf1c648c7c' AND (image_url IS NULL OR btrim(image_url) = '');

-- south-african-slang / Laaitie
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/6/6a/Anonymous_portrait_of_Jean_Lafitte%2C_early_19th_century%2C_Rosenberg_Library%2C_Galveston%2C_Texas.JPG',
  image_source_url = 'https://en.wikipedia.org/wiki/Jean_Lafitte',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Jean Lafitte',
  image_verified = false
WHERE id = 'cbc46ac8-403b-46a7-aa10-4a380c93ace9' AND (image_url IS NULL OR btrim(image_url) = '');

-- south-african-slang / Lekker
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/0/0a/Lekkerboy_by_Sticky_Fingers.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Lekkerboy',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Lekkerboy',
  image_verified = false
WHERE id = '54f5471c-e012-45e0-9be0-bf056c90be9a' AND (image_url IS NULL OR btrim(image_url) = '');

-- south-african-slang / Mara
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a0/Flag_of_Maryland.svg/960px-Flag_of_Maryland.svg.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Maryland',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Maryland',
  image_verified = false
WHERE id = '119fbb5f-1a31-422f-a781-4253b081662f' AND (image_url IS NULL OR btrim(image_url) = '');

-- south-african-slang / Now Now
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/7/79/Gorillaz_-_The_Now_Now.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/The_Now_Now',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: The Now Now',
  image_verified = false
WHERE id = '4faa8674-bea0-4a13-9370-be7cccd62f3a' AND (image_url IS NULL OR btrim(image_url) = '');

-- south-african-slang / Robben
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/d/d1/2019147183036_2019-05-27_Fussball_1.FC_Kaiserslautern_vs_FC_Bayern_M%C3%BCnchen_-_Sven_-_1D_X_MK_II_-_0196_-_B70I8495_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Arjen_Robben',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Arjen Robben',
  image_verified = false
WHERE id = '816848b1-cde2-43ed-adf2-b05b3800bded' AND (image_url IS NULL OR btrim(image_url) = '');

-- south-african-slang / Sho Sho
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1e/Shoshone_map.svg/1280px-Shoshone_map.svg.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Shoshoni_language',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Shoshoni language',
  image_verified = false
WHERE id = '687172f3-5254-400d-9818-2bb2bcfd38ec' AND (image_url IS NULL OR btrim(image_url) = '');

-- south-african-slang / Sisi
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/5/58/Nekyia_Staatliche_Antikensammlungen_1494_n2.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Sisyphus',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Sisyphus',
  image_verified = false
WHERE id = '3a88941c-21e8-4843-b6aa-6fc9ea3c2ffb' AND (image_url IS NULL OR btrim(image_url) = '');

-- south-african-slang / Uyabona
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/71/Al_Oyainah_01.JPG/3840px-Al_Oyainah_01.JPG',
  image_source_url = 'https://en.wikipedia.org/wiki/Uyayna',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Uyayna',
  image_verified = false
WHERE id = '7cadcc89-7f32-430a-b5b9-0189474811a9' AND (image_url IS NULL OR btrim(image_url) = '');

-- south-african-slang / Yoh
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/57/Oizumi_Yo_from_%22Phases_of_the_Moon%22_at_Red_Carpet_of_the_Tokyo_International_Film_Festival_2022_-_52461329295.jpg/3840px-Oizumi_Yo_from_%22Phases_of_the_Moon%22_at_Red_Carpet_of_the_Tokyo_International_Film_Festival_2022_-_52461329295.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Y%C5%8D',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Yō',
  image_verified = false
WHERE id = 'aff2464d-61f8-491a-adbf-6962e3227eb5' AND (image_url IS NULL OR btrim(image_url) = '');

-- superpowers / Electric Powers
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/05/Hyatt-Regency-Delhi-powers-up-for-an-eco-friendly-future-by-installing-electric-charging-points-for-cars-.jpg/960px-Hyatt-Regency-Delhi-powers-up-for-an-eco-friendly-future-by-installing-electric-charging-points-for-cars-.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Hyatt-Regency-Delhi-powers-up-for-an-eco-friendly-future-by-installing-electric-charging-points-for-cars-.jpg',
  image_author = 'Paranjaygulati',
  image_licence = 'CC BY-SA 4.0',
  image_attribution = 'Paranjaygulati · CC BY-SA 4.0',
  image_verified = false
WHERE id = 'a7b1149c-9f9e-4170-bd5e-f5091047165e' AND (image_url IS NULL OR btrim(image_url) = '');

-- superpowers / Flight
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e4/Canada_goose_flight_cropped_and_NR.jpg/960px-Canada_goose_flight_cropped_and_NR.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Canada_goose_flight_cropped_and_NR.jpg',
  image_author = 'Image taken by Alan D. Wilson, and modified by Diliff (cropped and noise reduction applied).',
  image_licence = 'CC BY-SA 2.5',
  image_attribution = 'Image taken by Alan D. Wilson, and modified by Diliff (cropped and noise reduction applied). · CC BY-SA 2.5',
  image_verified = false
WHERE id = '76e9209a-6071-494c-9adf-ab17705ee500' AND (image_url IS NULL OR btrim(image_url) = '');

-- superpowers / Healing Factor
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/a/a4/417_Tissue_Repair.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Healing',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Healing',
  image_verified = false
WHERE id = '55721ea7-d88b-44f7-9477-3d5475c7f68c' AND (image_url IS NULL OR btrim(image_url) = '');

-- superpowers / Immortality
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/3/3f/Fountain_of_Eternal_Life_crop.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Immortality',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Immortality',
  image_verified = false
WHERE id = '93cd4b70-8dc0-45cc-b8e4-6815ca8bc194' AND (image_url IS NULL OR btrim(image_url) = '');

-- superpowers / Invisibility to Cameras
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d2/Sousveillance-invisibility-suit.jpg/960px-Sousveillance-invisibility-suit.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Sousveillance-invisibility-suit.jpg',
  image_author = 'The original uploader was Glogger at English Wikipedia.',
  image_licence = 'CC BY-SA 3.0',
  image_attribution = 'The original uploader was Glogger at English Wikipedia. · CC BY-SA 3.0',
  image_verified = false
WHERE id = '0a98e475-d14c-40f5-af49-db736f0b2915' AND (image_url IS NULL OR btrim(image_url) = '');

-- superpowers / Perfect Sense of Direction
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/95/Austen_-_Sense_and_Sensibility%2C_vol._II%2C_1811.djvu/page1-960px-Austen_-_Sense_and_Sensibility%2C_vol._II%2C_1811.djvu.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Austen_-_Sense_and_Sensibility,_vol._II,_1811.djvu',
  image_author = 'Jane Austen',
  image_licence = 'Public domain',
  image_attribution = 'Jane Austen · Public domain',
  image_verified = false
WHERE id = '58fa59dd-24c0-45b6-adc3-10789ab59e81' AND (image_url IS NULL OR btrim(image_url) = '');

-- superpowers / Precognition
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/90/Coat_of_arms_of_the_United_Kingdom_in_Scotland.svg/1920px-Coat_of_arms_of_the_United_Kingdom_in_Scotland.svg.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Precognition_(Scots_law)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Precognition (Scots law)',
  image_verified = false
WHERE id = '66c34041-2491-402f-afd1-21b18c390c72' AND (image_url IS NULL OR btrim(image_url) = '');

-- superpowers / Shapeshifting
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/6/60/Lycaon_Transformed_into_a_Wolf_LACMA_M.71.76.9.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Shapeshifting',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Shapeshifting',
  image_verified = false
WHERE id = '605ee2f4-8601-4cfe-8fe4-8ae048d1d0f4' AND (image_url IS NULL OR btrim(image_url) = '');

-- superpowers / Size Changing
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/5/53/Alice_05a-1116x1492.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Size_change_in_fiction',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Size change in fiction',
  image_verified = false
WHERE id = 'b5b034fb-3781-4f79-a71b-291c3981cf32' AND (image_url IS NULL OR btrim(image_url) = '');

-- superpowers / Speaking Every Language
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/39/Every_Woman%27s_Encyclopedia_Volume_2.djvu/page1-960px-Every_Woman%27s_Encyclopedia_Volume_2.djvu.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Every_Woman%27s_Encyclopedia_Volume_2.djvu',
  image_author = 'Unknown authorUnknown author',
  image_licence = 'Public domain',
  image_attribution = 'Unknown authorUnknown author · Public domain',
  image_verified = false
WHERE id = 'a5af892e-11f8-4aa0-8660-7b1bd0fb9c28' AND (image_url IS NULL OR btrim(image_url) = '');

-- superpowers / Super Strength
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/9a/Beer_wuerzburger_hofbraue.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Pale_lager',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Pale lager',
  image_verified = false
WHERE id = 'ed4bd224-aec2-4496-8f3a-e5a3340477b4' AND (image_url IS NULL OR btrim(image_url) = '');

-- superpowers / Telekinesis
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/4/41/Poltergeist-Therese_Selles.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Telekinesis',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Telekinesis',
  image_verified = false
WHERE id = '15bcaf19-7069-4321-8912-b7481a61781e' AND (image_url IS NULL OR btrim(image_url) = '');

-- superpowers / Teleportation
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f1/Transporter_Room.jpg/3840px-Transporter_Room.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Teleportation_in_fiction',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Teleportation in fiction',
  image_verified = false
WHERE id = 'bc26566d-edfd-4301-88c3-0754484220a2' AND (image_url IS NULL OR btrim(image_url) = '');

-- video-game-characters / Arthur Morgan
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/6/66/Sir_Arthur_Morgan.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Sir_Arthur_Morgan.jpg',
  image_author = 'Unknown authorUnknown author',
  image_licence = 'Public domain',
  image_attribution = 'Unknown authorUnknown author · Public domain',
  image_verified = false
WHERE id = 'a45f61cf-460f-42c2-b094-b42ab39f2cbb' AND (image_url IS NULL OR btrim(image_url) = '');

-- video-game-characters / Bowser
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/d/d1/Bowser_by_Shigehisa_Nakaue.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Bowser',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Bowser',
  image_verified = false
WHERE id = 'dac143c1-4796-4ce4-951d-3e8630a40696' AND (image_url IS NULL OR btrim(image_url) = '');

-- video-game-characters / Chun-Li
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/1/1c/Nicki_Minaj_-_Chun-Li.jpeg',
  image_source_url = 'https://en.wikipedia.org/wiki/Chun-Li_(song)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Chun-Li (song)',
  image_verified = false
WHERE id = 'f7ad65cd-24c9-4ca4-ab78-2456902a0f8d' AND (image_url IS NULL OR btrim(image_url) = '');

-- video-game-characters / Cloud Strife
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/9/9e/Cloud_Strife.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Cloud_Strife',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Cloud Strife',
  image_verified = false
WHERE id = 'a9bf2d74-8edf-439d-bcb0-0f4600774ad4' AND (image_url IS NULL OR btrim(image_url) = '');

-- video-game-characters / Donkey Kong
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/1/14/Donkey_Kong_flier.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Donkey_Kong_(1981_video_game)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Donkey Kong (1981 video game)',
  image_verified = false
WHERE id = '7d62a6e4-b8a1-4e42-979e-4e9dc8468670' AND (image_url IS NULL OR btrim(image_url) = '');

-- video-game-characters / Eivor
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/5/5f/Eivor_Olson.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Eivor_Olson',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Eivor Olson',
  image_verified = false
WHERE id = 'a9e0dfbc-023b-4fe1-bafd-0185032a317c' AND (image_url IS NULL OR btrim(image_url) = '');

-- video-game-characters / Jin Kazama
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/3/3a/Jin_Kazama_Tekken_8.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Jin_Kazama',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Jin Kazama',
  image_verified = false
WHERE id = '9343cf72-4bca-43dc-a7f6-19d17ecfab0c' AND (image_url IS NULL OR btrim(image_url) = '');

-- video-game-characters / Joel Miller
UPDATE category_items SET
  image_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e1/2014_Lone_Star_Le_Mans_%2815274786246%29.jpg/3840px-2014_Lone_Star_Le_Mans_%2815274786246%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Joel_Miller_(racing_driver)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Joel Miller (racing driver)',
  image_verified = false
WHERE id = 'c5186f69-0b8b-409d-87a2-fcb00302ff85' AND (image_url IS NULL OR btrim(image_url) = '');

-- video-game-characters / Kazuya Mishima
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/a/ab/Kazuya_Mishima.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Kazuya_Mishima',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Kazuya Mishima',
  image_verified = false
WHERE id = 'c797311d-d24a-430c-accc-f6fdd07c49a4' AND (image_url IS NULL OR btrim(image_url) = '');

-- video-game-characters / Ken Masters
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/2/2f/Ken_Masters_%28SF3_-_Third_Strike%29.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Ken_Masters',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Ken Masters',
  image_verified = false
WHERE id = '7f744d34-3773-47fa-a9c1-c6b1696f843d' AND (image_url IS NULL OR btrim(image_url) = '');

-- video-game-characters / Kirby
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/e/ee/Kirby_blue_and_yellow_logo.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Kirby_(series)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Kirby (series)',
  image_verified = false
WHERE id = 'e4ae04e9-359b-4bad-a1a4-187b06c014b0' AND (image_url IS NULL OR btrim(image_url) = '');

-- video-game-characters / Luigi
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/8/87/Merged_CCTV_of_suspect_in_Thompson%27s_murder_%28no_watermark_or_cursor%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Luigi_Mangione',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Luigi Mangione',
  image_verified = false
WHERE id = '0a05c4cb-4f5e-443d-aac7-40697581f321' AND (image_url IS NULL OR btrim(image_url) = '');

-- video-game-characters / Master Chief
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/4/42/Master_chief_halo_infinite.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Master_Chief_(Halo)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Master Chief (Halo)',
  image_verified = false
WHERE id = 'b50c883c-444e-4cbb-98c2-d112791c2696' AND (image_url IS NULL OR btrim(image_url) = '');

-- video-game-characters / Raiden
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/8/8e/Raiden_Metal_Gear_Rising.webp',
  image_source_url = 'https://en.wikipedia.org/wiki/Raiden_(Metal_Gear)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Raiden (Metal Gear)',
  image_verified = false
WHERE id = '7c5a652a-e05d-4d27-8762-7a32577c7a5d' AND (image_url IS NULL OR btrim(image_url) = '');

-- video-game-characters / Sephiroth
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/d/d5/Ktreewnames.png',
  image_source_url = 'https://en.wikipedia.org/wiki/Sefirot',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Sefirot',
  image_verified = false
WHERE id = '582c3df4-d5c5-46e9-b68f-c7b86dd7ee92' AND (image_url IS NULL OR btrim(image_url) = '');

-- video-game-characters / Sub-Zero
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/7/79/Sub-Zero_John_Tobias_1996_Art.webp',
  image_source_url = 'https://en.wikipedia.org/wiki/Sub-Zero_(Mortal_Kombat)',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Sub-Zero (Mortal Kombat)',
  image_verified = false
WHERE id = 'fa7804c6-a43b-4cb9-85e0-ff968e6b7edf' AND (image_url IS NULL OR btrim(image_url) = '');

-- Prepared matches this run: 489/751. Still unmatched: 262
-- Status: PREPARED only. Live coverage rises after you apply this script in Supabase.