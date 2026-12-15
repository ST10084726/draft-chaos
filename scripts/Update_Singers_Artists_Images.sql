/*
# Update_Singers_Artists_Images.sql
# Category slug: singers-artists (Famous Singers & Artists)
#
# Inserts newly added artists (if missing) and stages pending Wikimedia Commons
# portraits / group photos. Does NOT auto-approve. Does NOT overwrite approved rows
# (guard: image_review_status IS DISTINCT FROM 'approved' AND approved_asset_id IS NULL).
#
# Childish Gambino reuses the Male Celebrities approved Donald Glover Commons URL
# (image fields only — approved_asset_id is NOT copied).
#
# Manual apply in Supabase SQL Editor. Do not execute from CI / production automation.
*/

BEGIN;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM public.categories WHERE slug = 'singers-artists') THEN
    RAISE EXCEPTION 'Category singers-artists not found';
  END IF;
END $$;

DROP TABLE IF EXISTS _singers_artists_images_rollback;
CREATE TEMP TABLE _singers_artists_images_rollback AS
SELECT ci.id, ci.name, ci.image_url, ci.image_source_url, ci.image_attribution,
       ci.image_licence, ci.image_author, ci.image_verified, ci.image_review_status,
       ci.approved_asset_id, ci.image_version, ci.is_active, ci.price, ci.description, ci.meme_tag
FROM public.category_items ci
JOIN public.categories c ON c.id = ci.category_id
WHERE c.slug = 'singers-artists'
  AND ci.name IN ('ABBA', 'KATSEYE', 'OutKast', 'Arctic Monkeys', 'Skillet', 'Maroon 5', 'Imagine Dragons', 'Nirvana', 'Radiohead', 'Oasis', 'The Beatles', 'Black Coffee', 'Logic', 'Gunna', 'Leon Thomas', 'Artemas', 'Childish Gambino', 'Papa Roach', 'Tame Impala', 'Future', 'Steve Lacy', 'Pitbull', 'Lorde');

INSERT INTO public.category_items (
  category_id, name, price, description, meme_tag, family,
  image_url, image_source_url, image_attribution, image_author, image_licence,
  image_verified, image_review_status, image_version, is_active
)
SELECT
  c.id,
  v.name,
  v.price,
  v.description,
  v.meme_tag,
  NULL,
  NULL, NULL, NULL, NULL, NULL,
  false,
  'pending',
  1,
  true
FROM (VALUES
  ('ABBA', 8, 'ABBA — a draft-board staple from the Famous Singers & Artists pool.', 'fan-favourite'),
  ('KATSEYE', 6, 'KATSEYE — a draft-board staple from the Famous Singers & Artists pool.', 'underrated'),
  ('OutKast', 7, 'OutKast — a draft-board staple from the Famous Singers & Artists pool.', 'sleeper'),
  ('Arctic Monkeys', 7, 'Arctic Monkeys — a draft-board staple from the Famous Singers & Artists pool.', 'sleeper'),
  ('Skillet', 5, 'Skillet — a draft-board staple from the Famous Singers & Artists pool.', 'wildcard'),
  ('Maroon 5', 6, 'Maroon 5 — a draft-board staple from the Famous Singers & Artists pool.', 'underrated'),
  ('Imagine Dragons', 6, 'Imagine Dragons — a draft-board staple from the Famous Singers & Artists pool.', 'underrated'),
  ('Nirvana', 9, 'Nirvana — a draft-board staple from the Famous Singers & Artists pool.', 'certified'),
  ('Radiohead', 7, 'Radiohead — a draft-board staple from the Famous Singers & Artists pool.', 'sleeper'),
  ('Oasis', 8, 'Oasis — a draft-board staple from the Famous Singers & Artists pool.', 'fan-favourite'),
  ('The Beatles', 10, 'The Beatles — a draft-board staple from the Famous Singers & Artists pool.', 'main-character'),
  ('Black Coffee', 7, 'Black Coffee — a draft-board staple from the Famous Singers & Artists pool.', 'sleeper'),
  ('Logic', 5, 'Logic — a draft-board staple from the Famous Singers & Artists pool.', 'wildcard'),
  ('Gunna', 5, 'Gunna — a draft-board staple from the Famous Singers & Artists pool.', 'wildcard'),
  ('Leon Thomas', 5, 'Leon Thomas — a draft-board staple from the Famous Singers & Artists pool.', 'wildcard'),
  ('Artemas', 4, 'Artemas — a draft-board staple from the Famous Singers & Artists pool.', 'solid-value'),
  ('Childish Gambino', 8, 'Childish Gambino — a draft-board staple from the Famous Singers & Artists pool.', 'fan-favourite'),
  ('Papa Roach', 5, 'Papa Roach — a draft-board staple from the Famous Singers & Artists pool.', 'wildcard'),
  ('Tame Impala', 6, 'Tame Impala — a draft-board staple from the Famous Singers & Artists pool.', 'underrated'),
  ('Future', 7, 'Future — a draft-board staple from the Famous Singers & Artists pool.', 'sleeper'),
  ('Steve Lacy', 6, 'Steve Lacy — a draft-board staple from the Famous Singers & Artists pool.', 'underrated'),
  ('Pitbull', 6, 'Pitbull — a draft-board staple from the Famous Singers & Artists pool.', 'underrated'),
  ('Lorde', 7, 'Lorde — a draft-board staple from the Famous Singers & Artists pool.', 'sleeper')
) AS v(name, price, description, meme_tag)
JOIN public.categories c ON c.slug = 'singers-artists'
WHERE NOT EXISTS (
  SELECT 1 FROM public.category_items ci
  WHERE ci.category_id = c.id AND ci.name = v.name
);


-- ABBA ← File:ABBA - TopPop 1974 5.png
-- https://commons.wikimedia.org/wiki/File:ABBA_-_TopPop_1974_5.png
UPDATE public.category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/c/cb/ABBA_-_TopPop_1974_5.png',
  image_source_url = 'https://en.wikipedia.org/wiki/ABBA',
  image_attribution = 'AVRO — ABBA - TopPop 1974 5.png',
  image_author = 'AVRO',
  image_licence = 'CC BY-SA 3.0 nl',
  image_verified = false,
  image_review_status = 'pending',
  image_version = coalesce(ci.image_version, 1) + 1
FROM public.categories c
WHERE ci.category_id = c.id
  AND c.slug = 'singers-artists'
  AND ci.name = 'ABBA'
  AND coalesce(ci.image_review_status, 'pending') IS DISTINCT FROM 'approved'
  AND ci.approved_asset_id IS NULL;


-- KATSEYE ← File:Katseye at Wango Tango 2025 (cropped).jpg
-- https://commons.wikimedia.org/wiki/File:Katseye_at_Wango_Tango_2025_(cropped).jpg
UPDATE public.category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/1/13/Katseye_at_Wango_Tango_2025_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Katseye',
  image_attribution = 'Warmtoned — Katseye at Wango Tango 2025 (cropped).jpg',
  image_author = 'Warmtoned',
  image_licence = 'CC BY 4.0',
  image_verified = false,
  image_review_status = 'pending',
  image_version = coalesce(ci.image_version, 1) + 1
FROM public.categories c
WHERE ci.category_id = c.id
  AND c.slug = 'singers-artists'
  AND ci.name = 'KATSEYE'
  AND coalesce(ci.image_review_status, 'pending') IS DISTINCT FROM 'approved'
  AND ci.approved_asset_id IS NULL;


-- OutKast ← File:2014227235242 2014-08-15 Rock'n'Heim - Sven - 5D MK II - 250 - IMG 0063 mod.jpg
-- https://commons.wikimedia.org/wiki/File:2014227235242_2014-08-15_Rock%27n%27Heim_-_Sven_-_5D_MK_II_-_250_-_IMG_0063_mod.jpg
UPDATE public.category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/c/cb/2014227235242_2014-08-15_Rock%27n%27Heim_-_Sven_-_5D_MK_II_-_250_-_IMG_0063_mod.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Outkast',
  image_attribution = 'Sven Mandel — 2014227235242 2014-08-15 Rock''n''Heim - Sven - 5D MK II - 250 - IMG 0063 mod.jpg',
  image_author = 'Sven Mandel',
  image_licence = 'CC BY-SA 3.0',
  image_verified = false,
  image_review_status = 'pending',
  image_version = coalesce(ci.image_version, 1) + 1
FROM public.categories c
WHERE ci.category_id = c.id
  AND c.slug = 'singers-artists'
  AND ci.name = 'OutKast'
  AND coalesce(ci.image_review_status, 'pending') IS DISTINCT FROM 'approved'
  AND ci.approved_asset_id IS NULL;


-- Arctic Monkeys ← File:Arctic Monkeys - Orange Stage - Roskilde Festival 2014.jpg
-- https://commons.wikimedia.org/wiki/File:Arctic_Monkeys_-_Orange_Stage_-_Roskilde_Festival_2014.jpg
UPDATE public.category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/0/04/Arctic_Monkeys_-_Orange_Stage_-_Roskilde_Festival_2014.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Arctic_Monkeys',
  image_attribution = 'Bill Ebbesen — Arctic Monkeys - Orange Stage - Roskilde Festival 2014.jpg',
  image_author = 'Bill Ebbesen',
  image_licence = 'CC BY 3.0',
  image_verified = false,
  image_review_status = 'pending',
  image_version = coalesce(ci.image_version, 1) + 1
FROM public.categories c
WHERE ci.category_id = c.id
  AND c.slug = 'singers-artists'
  AND ci.name = 'Arctic Monkeys'
  AND coalesce(ci.image_review_status, 'pending') IS DISTINCT FROM 'approved'
  AND ci.approved_asset_id IS NULL;


-- Skillet ← File:Skillet zurich komplex.jpg
-- https://commons.wikimedia.org/wiki/File:Skillet_zurich_komplex.jpg
UPDATE public.category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/d/de/Skillet_zurich_komplex.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Skillet_(band)',
  image_attribution = 'Jdd2405 — Skillet zurich komplex.jpg',
  image_author = 'Jdd2405',
  image_licence = 'CC BY-SA 4.0',
  image_verified = false,
  image_review_status = 'pending',
  image_version = coalesce(ci.image_version, 1) + 1
FROM public.categories c
WHERE ci.category_id = c.id
  AND c.slug = 'singers-artists'
  AND ci.name = 'Skillet'
  AND coalesce(ci.image_review_status, 'pending') IS DISTINCT FROM 'approved'
  AND ci.approved_asset_id IS NULL;


-- Maroon 5 ← File:Maroon 5, 2011.jpg
-- https://commons.wikimedia.org/wiki/File:Maroon_5,_2011.jpg
UPDATE public.category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/1/19/Maroon_5%2C_2011.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Maroon_5',
  image_attribution = 'Eva Rinaldi — Maroon 5, 2011.jpg',
  image_author = 'Eva Rinaldi',
  image_licence = 'CC BY-SA 2.0',
  image_verified = false,
  image_review_status = 'pending',
  image_version = coalesce(ci.image_version, 1) + 1
FROM public.categories c
WHERE ci.category_id = c.id
  AND c.slug = 'singers-artists'
  AND ci.name = 'Maroon 5'
  AND coalesce(ci.image_review_status, 'pending') IS DISTINCT FROM 'approved'
  AND ci.approved_asset_id IS NULL;


-- Imagine Dragons ← File:Imagine Dragons - Uncasville CT - November 2017 - 2.jpg
-- https://commons.wikimedia.org/wiki/File:Imagine_Dragons_-_Uncasville_CT_-_November_2017_-_2.jpg
UPDATE public.category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/a/a2/Imagine_Dragons_-_Uncasville_CT_-_November_2017_-_2.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Imagine_Dragons',
  image_attribution = 'Danazar — Imagine Dragons - Uncasville CT - November 2017 - 2.jpg',
  image_author = 'Danazar',
  image_licence = 'CC BY-SA 4.0',
  image_verified = false,
  image_review_status = 'pending',
  image_version = coalesce(ci.image_version, 1) + 1
FROM public.categories c
WHERE ci.category_id = c.id
  AND c.slug = 'singers-artists'
  AND ci.name = 'Imagine Dragons'
  AND coalesce(ci.image_review_status, 'pending') IS DISTINCT FROM 'approved'
  AND ci.approved_asset_id IS NULL;


-- Nirvana ← File:Nirvana around 1992.jpg
-- https://commons.wikimedia.org/wiki/File:Nirvana_around_1992.jpg
UPDATE public.category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/1/19/Nirvana_around_1992.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Nirvana_(band)',
  image_attribution = 'P.B. Rage from USA — Nirvana around 1992.jpg',
  image_author = 'P.B. Rage from USA',
  image_licence = 'CC BY-SA 2.0',
  image_verified = false,
  image_review_status = 'pending',
  image_version = coalesce(ci.image_version, 1) + 1
FROM public.categories c
WHERE ci.category_id = c.id
  AND c.slug = 'singers-artists'
  AND ci.name = 'Nirvana'
  AND coalesce(ci.image_review_status, 'pending') IS DISTINCT FROM 'approved'
  AND ci.approved_asset_id IS NULL;


-- Radiohead ← File:Outside Lands 2017 IMG 8911 (36440091741).jpg
-- https://commons.wikimedia.org/wiki/File:Outside_Lands_2017_IMG_8911_(36440091741).jpg
UPDATE public.category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/6/6b/Outside_Lands_2017_IMG_8911_%2836440091741%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Radiohead',
  image_attribution = 'friedoxygen — Outside Lands 2017 IMG 8911 (36440091741).jpg',
  image_author = 'friedoxygen',
  image_licence = 'CC BY 2.0',
  image_verified = false,
  image_review_status = 'pending',
  image_version = coalesce(ci.image_version, 1) + 1
FROM public.categories c
WHERE ci.category_id = c.id
  AND c.slug = 'singers-artists'
  AND ci.name = 'Radiohead'
  AND coalesce(ci.image_review_status, 'pending') IS DISTINCT FROM 'approved'
  AND ci.approved_asset_id IS NULL;


-- Oasis ← File:Oasis Liam and Noel.jpg
-- https://commons.wikimedia.org/wiki/File:Oasis_Liam_and_Noel.jpg
UPDATE public.category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/7/73/Oasis_Liam_and_Noel.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Oasis_(band)',
  image_attribution = 'Will Fresch — Oasis Liam and Noel.jpg',
  image_author = 'Will Fresch',
  image_licence = 'CC BY-SA 2.0',
  image_verified = false,
  image_review_status = 'pending',
  image_version = coalesce(ci.image_version, 1) + 1
FROM public.categories c
WHERE ci.category_id = c.id
  AND c.slug = 'singers-artists'
  AND ci.name = 'Oasis'
  AND coalesce(ci.image_review_status, 'pending') IS DISTINCT FROM 'approved'
  AND ci.approved_asset_id IS NULL;


-- The Beatles ← File:The Beatles 1963 Dezo Hoffman Capitol Records press photo 2.jpg
-- https://commons.wikimedia.org/wiki/File:The_Beatles_1963_Dezo_Hoffman_Capitol_Records_press_photo_2.jpg
UPDATE public.category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/4/42/The_Beatles_1963_Dezo_Hoffman_Capitol_Records_press_photo_2.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/The_Beatles',
  image_attribution = 'Dezo Hoffmann, Distributed by Capitol Records — The Beatles 1963 Dezo Hoffman Capitol Records press photo 2.jpg',
  image_author = 'Dezo Hoffmann, Distributed by Capitol Records',
  image_licence = 'Public domain',
  image_verified = false,
  image_review_status = 'pending',
  image_version = coalesce(ci.image_version, 1) + 1
FROM public.categories c
WHERE ci.category_id = c.id
  AND c.slug = 'singers-artists'
  AND ci.name = 'The Beatles'
  AND coalesce(ci.image_review_status, 'pending') IS DISTINCT FROM 'approved'
  AND ci.approved_asset_id IS NULL;


-- Black Coffee ← File:Black Coffee perfoming at Hï Ibiza in June 2018.jpg
-- https://commons.wikimedia.org/wiki/File:Black_Coffee_perfoming_at_H%C3%AF_Ibiza_in_June_2018.jpg
UPDATE public.category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/e/eb/Black_Coffee_perfoming_at_H%C3%AF_Ibiza_in_June_2018.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Black_Coffee_(DJ)',
  image_attribution = 'DeepBluuue — Black Coffee perfoming at Hï Ibiza in June 2018.jpg',
  image_author = 'DeepBluuue',
  image_licence = 'CC0',
  image_verified = false,
  image_review_status = 'pending',
  image_version = coalesce(ci.image_version, 1) + 1
FROM public.categories c
WHERE ci.category_id = c.id
  AND c.slug = 'singers-artists'
  AND ci.name = 'Black Coffee'
  AND coalesce(ci.image_review_status, 'pending') IS DISTINCT FROM 'approved'
  AND ci.approved_asset_id IS NULL;


-- Logic ← File:Logic (53617872408).jpg
-- https://commons.wikimedia.org/wiki/File:Logic_(53617872408).jpg
UPDATE public.category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/a/a6/Logic_%2853617872408%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Logic_(rapper)',
  image_attribution = 'Tim Blackmon for Galaxy Con — Logic (53617872408).jpg',
  image_author = 'Tim Blackmon for Galaxy Con',
  image_licence = 'CC BY 2.0',
  image_verified = false,
  image_review_status = 'pending',
  image_version = coalesce(ci.image_version, 1) + 1
FROM public.categories c
WHERE ci.category_id = c.id
  AND c.slug = 'singers-artists'
  AND ci.name = 'Logic'
  AND coalesce(ci.image_review_status, 'pending') IS DISTINCT FROM 'approved'
  AND ci.approved_asset_id IS NULL;


-- Gunna ← File:Gunna - Openair Frauenfeld 2019 06.jpg
-- https://commons.wikimedia.org/wiki/File:Gunna_-_Openair_Frauenfeld_2019_06.jpg
UPDATE public.category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/e/e2/Gunna_-_Openair_Frauenfeld_2019_06.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Gunna',
  image_attribution = 'Frank Schwichtenberg — Gunna - Openair Frauenfeld 2019 06.jpg',
  image_author = 'Frank Schwichtenberg',
  image_licence = 'CC BY-SA 4.0',
  image_verified = false,
  image_review_status = 'pending',
  image_version = coalesce(ci.image_version, 1) + 1
FROM public.categories c
WHERE ci.category_id = c.id
  AND c.slug = 'singers-artists'
  AND ci.name = 'Gunna'
  AND coalesce(ci.image_review_status, 'pending') IS DISTINCT FROM 'approved'
  AND ci.approved_asset_id IS NULL;


-- Leon Thomas ← File:Leon Thomas III.jpg
-- https://commons.wikimedia.org/wiki/File:Leon_Thomas_III.jpg
UPDATE public.category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/6/62/Leon_Thomas_III.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Leon_Thomas_III',
  image_attribution = 'Jessica New — Leon Thomas III.jpg',
  image_author = 'Jessica New',
  image_licence = 'CC BY-SA 2.0',
  image_verified = false,
  image_review_status = 'pending',
  image_version = coalesce(ci.image_version, 1) + 1
FROM public.categories c
WHERE ci.category_id = c.id
  AND c.slug = 'singers-artists'
  AND ci.name = 'Leon Thomas'
  AND coalesce(ci.image_review_status, 'pending') IS DISTINCT FROM 'approved'
  AND ci.approved_asset_id IS NULL;


-- Artemas ← File:ARTEMAS PARIS 2.jpg
-- https://commons.wikimedia.org/wiki/File:ARTEMAS_PARIS_2.jpg
UPDATE public.category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/7/76/ARTEMAS_PARIS_2.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Artemas',
  image_attribution = 'Loveisaknife — ARTEMAS PARIS 2.jpg',
  image_author = 'Loveisaknife',
  image_licence = 'CC BY 4.0',
  image_verified = false,
  image_review_status = 'pending',
  image_version = coalesce(ci.image_version, 1) + 1
FROM public.categories c
WHERE ci.category_id = c.id
  AND c.slug = 'singers-artists'
  AND ci.name = 'Artemas'
  AND coalesce(ci.image_review_status, 'pending') IS DISTINCT FROM 'approved'
  AND ci.approved_asset_id IS NULL;


-- Childish Gambino ← reuse Donald Glover
-- https://commons.wikimedia.org/wiki/File:Donald_Glover_TIFF_2015.jpg
UPDATE public.category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/2/2a/Donald_Glover_TIFF_2015.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Donald_Glover',
  image_attribution = 'Reused from Male Celebrities approved Donald Glover (Childish Gambino identity)',
  image_author = NULL,
  image_licence = 'Wikimedia Commons (File:Donald Glover TIFF 2015.jpg — verify licence)',
  image_verified = false,
  image_review_status = 'pending',
  image_version = coalesce(ci.image_version, 1) + 1
FROM public.categories c
WHERE ci.category_id = c.id
  AND c.slug = 'singers-artists'
  AND ci.name = 'Childish Gambino'
  AND coalesce(ci.image_review_status, 'pending') IS DISTINCT FROM 'approved'
  AND ci.approved_asset_id IS NULL;


-- Papa Roach ← File:Papa Roach performing at Caesars Windsor, 2023-07-20 01.jpg
-- https://commons.wikimedia.org/wiki/File:Papa_Roach_performing_at_Caesars_Windsor,_2023-07-20_01.jpg
UPDATE public.category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/98/Papa_Roach_performing_at_Caesars_Windsor%2C_2023-07-20_01.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Papa_Roach',
  image_attribution = 'Crisco 1492 — Papa Roach performing at Caesars Windsor, 2023-07-20 01.jpg',
  image_author = 'Crisco 1492',
  image_licence = 'CC BY-SA 4.0',
  image_verified = false,
  image_review_status = 'pending',
  image_version = coalesce(ci.image_version, 1) + 1
FROM public.categories c
WHERE ci.category_id = c.id
  AND c.slug = 'singers-artists'
  AND ci.name = 'Papa Roach'
  AND coalesce(ci.image_review_status, 'pending') IS DISTINCT FROM 'approved'
  AND ci.approved_asset_id IS NULL;


-- Tame Impala ← File:Tame Impala at Flow Festival Helsinki Aug 10 2019 -19 (cropped).jpg
-- https://commons.wikimedia.org/wiki/File:Tame_Impala_at_Flow_Festival_Helsinki_Aug_10_2019_-19_(cropped).jpg
UPDATE public.category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/3/38/Tame_Impala_at_Flow_Festival_Helsinki_Aug_10_2019_-19_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Kevin_Parker_(musician)',
  image_attribution = 'Raph_PH — Tame Impala at Flow Festival Helsinki Aug 10 2019 -19 (cropped).jpg',
  image_author = 'Raph_PH',
  image_licence = 'CC BY 2.0',
  image_verified = false,
  image_review_status = 'pending',
  image_version = coalesce(ci.image_version, 1) + 1
FROM public.categories c
WHERE ci.category_id = c.id
  AND c.slug = 'singers-artists'
  AND ci.name = 'Tame Impala'
  AND coalesce(ci.image_review_status, 'pending') IS DISTINCT FROM 'approved'
  AND ci.approved_asset_id IS NULL;


-- Future ← File:Future - Openair Frauenfeld 2019 01 (cropped).jpg
-- https://commons.wikimedia.org/wiki/File:Future_-_Openair_Frauenfeld_2019_01_(cropped).jpg
UPDATE public.category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/93/Future_-_Openair_Frauenfeld_2019_01_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Future_(rapper)',
  image_attribution = 'Frank Schwichtenberg — Future - Openair Frauenfeld 2019 01 (cropped).jpg',
  image_author = 'Frank Schwichtenberg',
  image_licence = 'CC BY-SA 4.0',
  image_verified = false,
  image_review_status = 'pending',
  image_version = coalesce(ci.image_version, 1) + 1
FROM public.categories c
WHERE ci.category_id = c.id
  AND c.slug = 'singers-artists'
  AND ci.name = 'Future'
  AND coalesce(ci.image_review_status, 'pending') IS DISTINCT FROM 'approved'
  AND ci.approved_asset_id IS NULL;


-- Steve Lacy ← File:Steve Lacy @ Rialto Theatre.jpg
-- https://commons.wikimedia.org/wiki/File:Steve_Lacy_@_Rialto_Theatre.jpg
UPDATE public.category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/3/3e/Steve_Lacy_%40_Rialto_Theatre.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Steve_Lacy_(guitarist)',
  image_attribution = 'C Elliott — Steve Lacy @ Rialto Theatre.jpg',
  image_author = 'C Elliott',
  image_licence = 'CC0',
  image_verified = false,
  image_review_status = 'pending',
  image_version = coalesce(ci.image_version, 1) + 1
FROM public.categories c
WHERE ci.category_id = c.id
  AND c.slug = 'singers-artists'
  AND ci.name = 'Steve Lacy'
  AND coalesce(ci.image_review_status, 'pending') IS DISTINCT FROM 'approved'
  AND ci.approved_asset_id IS NULL;


-- Pitbull ← File:Pitbull (52703405994) (cropped).jpg
-- https://commons.wikimedia.org/wiki/File:Pitbull_(52703405994)_(cropped).jpg
UPDATE public.category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/f/fb/Pitbull_%2852703405994%29_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Pitbull_(rapper)',
  image_attribution = 'Zach Catanzareti Photo',
  image_author = 'Zach Catanzareti Photo',
  image_licence = 'CC BY 2.0',
  image_verified = false,
  image_review_status = 'pending',
  image_version = coalesce(ci.image_version, 1) + 1
FROM public.categories c
WHERE ci.category_id = c.id
  AND c.slug = 'singers-artists'
  AND ci.name = 'Pitbull'
  AND coalesce(ci.image_review_status, 'pending') IS DISTINCT FROM 'approved'
  AND ci.approved_asset_id IS NULL;


-- Lorde ← File:Lorde Brisbane Nov 2017 (cropped).jpg
-- https://commons.wikimedia.org/wiki/File:Lorde_Brisbane_Nov_2017_(cropped).jpg
UPDATE public.category_items ci
SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/1/14/Lorde_Brisbane_Nov_2017_%28cropped%29.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Lorde',
  image_attribution = 'DavidEye — Lorde Brisbane Nov 2017 (cropped).jpg',
  image_author = 'DavidEye',
  image_licence = 'CC BY-SA 4.0',
  image_verified = false,
  image_review_status = 'pending',
  image_version = coalesce(ci.image_version, 1) + 1
FROM public.categories c
WHERE ci.category_id = c.id
  AND c.slug = 'singers-artists'
  AND ci.name = 'Lorde'
  AND coalesce(ci.image_review_status, 'pending') IS DISTINCT FROM 'approved'
  AND ci.approved_asset_id IS NULL;


COMMIT;
