-- Verify Singers & Artists pending image staging
-- Category slug: singers-artists

SELECT c.slug, c.name AS category_name, count(ci.*) AS item_count,
       count(*) FILTER (WHERE ci.image_review_status = 'approved') AS approved,
       count(*) FILTER (WHERE ci.image_review_status = 'pending') AS pending
FROM public.categories c
LEFT JOIN public.category_items ci ON ci.category_id = c.id
WHERE c.slug = 'singers-artists'
GROUP BY c.slug, c.name;

SELECT ci.name, ci.image_review_status, ci.image_verified,
       ci.approved_asset_id IS NOT NULL AS has_approved_asset,
       left(ci.image_url, 100) AS image_url_prefix,
       left(ci.image_source_url, 80) AS source_prefix,
       left(ci.image_licence, 60) AS licence,
       ci.image_version
FROM public.category_items ci
JOIN public.categories c ON c.id = ci.category_id
WHERE c.slug = 'singers-artists'
  AND ci.name IN ('ABBA', 'KATSEYE', 'OutKast', 'Arctic Monkeys', 'Skillet', 'Maroon 5', 'Imagine Dragons', 'Nirvana', 'Radiohead', 'Oasis', 'The Beatles', 'Black Coffee', 'Logic', 'Gunna', 'Leon Thomas', 'Artemas', 'Childish Gambino', 'Papa Roach', 'Tame Impala', 'Future', 'Steve Lacy', 'Pitbull', 'Lorde', 'Liquiddeep')
ORDER BY ci.name;

-- Existing approved catalog members must remain approved
SELECT count(*) AS approved_unchanged
FROM public.category_items ci
JOIN public.categories c ON c.id = ci.category_id
WHERE c.slug = 'singers-artists'
  AND ci.image_review_status = 'approved';

SELECT ci.name, left(ci.image_url, 120) AS image_url
FROM public.category_items ci
JOIN public.categories c ON c.id = ci.category_id
WHERE c.slug = 'singers-artists'
  AND ci.name IN ('ABBA', 'KATSEYE', 'OutKast', 'Arctic Monkeys', 'Skillet', 'Maroon 5', 'Imagine Dragons', 'Nirvana', 'Radiohead', 'Oasis', 'The Beatles', 'Black Coffee', 'Logic', 'Gunna', 'Leon Thomas', 'Artemas', 'Childish Gambino', 'Papa Roach', 'Tame Impala', 'Future', 'Steve Lacy', 'Pitbull', 'Lorde')
  AND ci.image_review_status = 'pending'
ORDER BY ci.name;
