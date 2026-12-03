/*
 # SETUP_IMAGE_RELIABILITY_V3_0.sql
 # Additive schema for image versioning + readiness probe.
 # Apply AFTER UPDATE_CATALOG_IMAGES_V3_0.sql (or together).
 # Safe to re-run. Does not delete catalog rows or overwrite verified images.
*/

ALTER TABLE public.category_items
  ADD COLUMN IF NOT EXISTS image_source_url text,
  ADD COLUMN IF NOT EXISTS image_author text,
  ADD COLUMN IF NOT EXISTS image_licence text,
  ADD COLUMN IF NOT EXISTS image_verified boolean NOT NULL DEFAULT false,
  ADD COLUMN IF NOT EXISTS image_version integer NOT NULL DEFAULT 1,
  ADD COLUMN IF NOT EXISTS canonical_entity_key text;

CREATE OR REPLACE FUNCTION public.image_rules_version()
RETURNS text
LANGUAGE sql
STABLE
AS $$
  SELECT 'v3.0'::text;
$$;

-- Keep gameplay probe on the latest combined rules label without breaking free-pick checks.
CREATE OR REPLACE FUNCTION public.gameplay_rules_version()
RETURNS text
LANGUAGE sql
STABLE
AS $$
  SELECT 'v3.0'::text;
$$;

CREATE OR REPLACE FUNCTION public.free_pick_rules_version()
RETURNS text
LANGUAGE sql
STABLE
AS $$
  SELECT 'v3.0'::text;
$$;

GRANT EXECUTE ON FUNCTION public.image_rules_version() TO authenticated, anon;
GRANT EXECUTE ON FUNCTION public.gameplay_rules_version() TO authenticated, anon;
GRANT EXECUTE ON FUNCTION public.free_pick_rules_version() TO authenticated, anon;
