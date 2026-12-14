/*
# Draft Chaos V3.20 — Make Dream Cast publicly selectable

Root cause (codebase):
- Public solo/lobby/host-pick UI uses hardcoded PLAYABLE_CATEGORY_LIBRARY.
  dream-cast was missing from src/data/categories.ts (frontend fix shipped separately).
- Wheel / random start use categories.is_active via eligible_category_rows.
  If the Supabase row is inactive or mis-grouped, it stays hidden from Image Admin
  peers that appear in wheel but not the site, or vice versa.

This script (manual):
- Does NOT create a duplicate category
- Does NOT delete/recreate items
- Does NOT copy approved_asset_id between rows
- Activates existing dream-cast metadata to match Male/Female Celebrities patterns
- Reports eligibility counts for operator verification

Apply in Supabase SQL Editor. Safe to re-run.
*/

BEGIN;

-- Diagnose before mutate
DO $$
DECLARE
  v_cat categories%ROWTYPE;
  v_items integer;
  v_active_items integer;
  v_approved integer;
BEGIN
  SELECT * INTO v_cat FROM categories WHERE slug = 'dream-cast' LIMIT 1;
  IF NOT FOUND THEN
    RAISE NOTICE 'dream-cast category NOT FOUND — aborting without changes. Create/import catalog first.';
    RETURN;
  END IF;

  SELECT
    count(*),
    count(*) FILTER (WHERE is_active),
    count(*) FILTER (WHERE is_active AND image_review_status = 'approved')
  INTO v_items, v_active_items, v_approved
  FROM category_items
  WHERE category_id = v_cat.id;

  RAISE NOTICE 'dream-cast id=% is_active=% group=% items=% active=% approved=%',
    v_cat.id, v_cat.is_active, v_cat.group_name, v_items, v_active_items, v_approved;
END;
$$;

-- Activate + align metadata with other Celebrities catalogs (no item mutation)
UPDATE public.categories
SET
  is_active = true,
  group_name = coalesce(nullif(trim(group_name), ''), 'Celebrities'),
  name = coalesce(nullif(trim(name), ''), 'Dream Cast'),
  emoji = coalesce(nullif(trim(emoji), ''), '🎭'),
  accent = coalesce(nullif(trim(accent), ''), 'lime'),
  objective = coalesce(
    nullif(trim(objective), ''),
    'Assemble the ultimate all-star cast.'
  ),
  description = coalesce(
    nullif(trim(description), ''),
    'Your fantasy ensemble — mix icons across film, TV and music into one dream cast.'
  )
WHERE slug = 'dream-cast';

-- Ensure catalog items under dream-cast are active (do not touch image URLs / assets)
-- categories / category_items have created_at only (no updated_at column).
UPDATE public.category_items ci
SET is_active = true
FROM public.categories c
WHERE c.id = ci.category_id
  AND c.slug = 'dream-cast'
  AND ci.is_active = false
  AND coalesce(ci.image_review_status, 'pending') NOT IN ('rejected', 'excluded');

-- Verification
SELECT
  c.slug,
  c.name,
  c.is_active,
  c.group_name,
  count(ci.*) AS items,
  count(ci.*) FILTER (WHERE ci.is_active) AS active_items,
  count(ci.*) FILTER (WHERE ci.is_active AND ci.image_review_status = 'approved') AS approved_items
FROM categories c
LEFT JOIN category_items ci ON ci.category_id = c.id
WHERE c.slug IN ('dream-cast', 'male-celebrities', 'female-celebrities')
GROUP BY c.slug, c.name, c.is_active, c.group_name
ORDER BY c.slug;

COMMIT;
