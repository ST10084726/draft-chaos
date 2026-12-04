CREATE EXTENSION IF NOT EXISTS pgcrypto;

/*
 # SETUP_IMAGE_MANAGEMENT.sql
 # Permanent image registry, admin RPCs, and seed-safe catalog rules.
 # Apply in Supabase SQL Editor after prior V3.0 / V3.1 scripts.
 # Safe to re-run (additive). Does not delete items or storage objects.
 #
 # 1. Run this script (default: no admin token required — see require_admin_token).
 # 2. Enable UI: Vercel env VITE_IMAGE_ADMIN_ENABLED=true → /admin/images
 # 3. Optional hardening: set require_admin_token=true and token_sha256 (see end of file).
 # 4. Optional: storage bucket "game-images" (public read) in Dashboard → Storage.
 # 5. Confirm: SELECT public.image_management_rules_version();
 #
 # Rollback reference: tag rollback-pre-image-management — drop new tables/functions only if needed.
*/

-- ---------------------------------------------------------------------------
-- Schema: central assets + item review state
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.image_assets (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  canonical_subject_id text NOT NULL,
  subject_name text NOT NULL,
  subject_type text NOT NULL DEFAULT 'other',
  franchise text,
  external_provider_id text,
  source_page_url text,
  original_image_url text,
  storage_path text,
  image_version integer NOT NULL DEFAULT 1,
  attribution text,
  licence text,
  width integer,
  height integer,
  file_size_bytes integer,
  content_hash text,
  perceptual_hash text,
  technical_status text NOT NULL DEFAULT 'pending',
  identity_status text NOT NULL DEFAULT 'pending',
  visual_quality_status text NOT NULL DEFAULT 'pending',
  review_status text NOT NULL DEFAULT 'pending',
  approval_date timestamptz,
  last_verified_at timestamptz,
  rejection_reason text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT image_assets_review_status_chk CHECK (
    review_status IN ('pending', 'approved', 'rejected', 'archived')
  )
);

CREATE INDEX IF NOT EXISTS image_assets_canonical_subject_id_idx
  ON public.image_assets (canonical_subject_id);
CREATE INDEX IF NOT EXISTS image_assets_content_hash_idx
  ON public.image_assets (content_hash)
  WHERE content_hash IS NOT NULL;

CREATE TABLE IF NOT EXISTS public.image_asset_candidates (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  category_item_id uuid NOT NULL REFERENCES public.category_items (id) ON DELETE CASCADE,
  asset_id uuid REFERENCES public.image_assets (id) ON DELETE SET NULL,
  candidate_url text NOT NULL,
  source_label text,
  rank_score numeric,
  technical_status text NOT NULL DEFAULT 'pending',
  identity_status text NOT NULL DEFAULT 'pending',
  visual_quality_status text NOT NULL DEFAULT 'pending',
  notes text,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS image_asset_candidates_item_idx
  ON public.image_asset_candidates (category_item_id);

ALTER TABLE public.category_items
  ADD COLUMN IF NOT EXISTS approved_asset_id uuid REFERENCES public.image_assets (id),
  ADD COLUMN IF NOT EXISTS image_review_status text NOT NULL DEFAULT 'pending';

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint WHERE conname = 'category_items_image_review_status_chk'
  ) THEN
    ALTER TABLE public.category_items
      ADD CONSTRAINT category_items_image_review_status_chk CHECK (
        image_review_status IN ('pending', 'approved', 'rejected', 'excluded', 'missing')
      );
  END IF;
END $$;

CREATE TABLE IF NOT EXISTS public.image_admin_settings (
  id smallint PRIMARY KEY,
  token_sha256 text,
  require_admin_token boolean NOT NULL DEFAULT false,
  enforcement_enabled boolean NOT NULL DEFAULT false,
  updated_at timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE public.image_admin_settings
  ADD COLUMN IF NOT EXISTS require_admin_token boolean NOT NULL DEFAULT false;

ALTER TABLE public.image_admin_settings
  ALTER COLUMN token_sha256 DROP NOT NULL;

INSERT INTO public.image_admin_settings (id, token_sha256, require_admin_token, enforcement_enabled)
VALUES (1, NULL, false, false)
ON CONFLICT (id) DO NOTHING;

COMMENT ON TABLE public.image_admin_settings IS
  'Admin policy: require_admin_token + token_sha256 optional. enforcement_enabled gates drafts on approved images.';

COMMENT ON COLUMN public.category_items.approved_asset_id IS
  'Approved image_assets row; ordinary seed upserts must not clear this.';

-- Direct PostgREST access denied; reads/writes go through SECURITY DEFINER RPCs only.
ALTER TABLE public.image_assets ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.image_asset_candidates ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.image_admin_settings ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE public.image_assets FROM anon, authenticated;
REVOKE ALL ON TABLE public.image_asset_candidates FROM anon, authenticated;
REVOKE ALL ON TABLE public.image_admin_settings FROM anon, authenticated;

-- ---------------------------------------------------------------------------
-- Seed protection: batch upsert never touches image columns (re-assert RPC)
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.upsert_category_items_batch(p_rows jsonb)
RETURNS integer
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_count integer := 0;
BEGIN
  IF auth.uid() IS NULL THEN
    RAISE EXCEPTION 'NOT_AUTHENTICATED';
  END IF;

  INSERT INTO category_items (category_id, name, price, description, meme_tag, family)
  SELECT c.id,
         r->>'name',
         (r->>'price')::integer,
         coalesce(r->>'description', ''),
         r->>'meme_tag',
         NULLIF(r->>'family', '')
  FROM jsonb_array_elements(p_rows) r
  JOIN categories c ON c.slug = r->>'slug'
  ON CONFLICT (category_id, name) DO UPDATE SET
    price = EXCLUDED.price,
    description = EXCLUDED.description,
    meme_tag = EXCLUDED.meme_tag,
    family = EXCLUDED.family,
    is_active = true;
    -- image_url, approved_asset_id, image_review_status, image_verified intentionally unchanged

  GET DIAGNOSTICS v_count = ROW_COUNT;
  RETURN v_count;
END;
$$;

GRANT EXECUTE ON FUNCTION public.upsert_category_items_batch(jsonb) TO authenticated;

-- ---------------------------------------------------------------------------
-- Admin auth helper (token → SHA256 compare)
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.assert_image_admin(p_token text)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_expected text;
  v_require boolean;
BEGIN
  SELECT token_sha256, require_admin_token
  INTO v_expected, v_require
  FROM image_admin_settings
  WHERE id = 1;

  IF NOT FOUND OR coalesce(v_require, false) = false THEN
    RETURN;
  END IF;

  IF v_expected IS NULL OR length(trim(v_expected)) = 0 THEN
    RAISE EXCEPTION 'IMAGE_ADMIN_TOKEN_NOT_SET';
  END IF;

  IF length(trim(coalesce(p_token, ''))) = 0 THEN
    RAISE EXCEPTION 'IMAGE_ADMIN_FORBIDDEN';
  END IF;

  IF encode(digest(p_token, 'sha256'), 'hex') <> v_expected THEN
    RAISE EXCEPTION 'IMAGE_ADMIN_FORBIDDEN';
  END IF;
END;
$$;

CREATE OR REPLACE FUNCTION public.image_admin_auth_mode()
RETURNS jsonb
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT coalesce(
    (
      SELECT jsonb_build_object(
        'require_token', require_admin_token,
        'enforcement_enabled', enforcement_enabled,
        'token_configured', token_sha256 IS NOT NULL AND length(trim(token_sha256)) > 0
      )
      FROM image_admin_settings
      WHERE id = 1
    ),
    jsonb_build_object('require_token', false, 'enforcement_enabled', false, 'token_configured', false)
  );
$$;

REVOKE ALL ON FUNCTION public.assert_image_admin(text) FROM PUBLIC;

-- ---------------------------------------------------------------------------
-- Catalog queries for admin UI + audits
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.image_management_rules_version()
RETURNS text
LANGUAGE sql
STABLE
AS $$
  SELECT 'v1.1'::text;
$$;

CREATE OR REPLACE FUNCTION public.image_management_enforcement_enabled()
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT coalesce(
    (SELECT enforcement_enabled FROM image_admin_settings WHERE id = 1),
    false
  );
$$;

CREATE OR REPLACE FUNCTION public.get_image_catalog_summary(p_token text)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v jsonb;
BEGIN
  PERFORM assert_image_admin(p_token);
  SELECT jsonb_build_object(
    'categories', (SELECT count(*) FROM categories),
    'items_total', (SELECT count(*) FROM category_items),
    'items_active', (SELECT count(*) FROM category_items WHERE is_active),
    'approved', (SELECT count(*) FROM category_items WHERE is_active AND image_review_status = 'approved'),
    'missing', (SELECT count(*) FROM category_items WHERE is_active AND (image_url IS NULL OR length(trim(image_url)) = 0)),
    'pending', (SELECT count(*) FROM category_items WHERE is_active AND image_review_status = 'pending'),
    'rejected', (SELECT count(*) FROM category_items WHERE is_active AND image_review_status IN ('rejected', 'excluded')),
    'enforcement_enabled', (SELECT enforcement_enabled FROM image_admin_settings WHERE id = 1)
  ) INTO v;
  RETURN v;
END;
$$;

CREATE OR REPLACE FUNCTION public.list_image_catalog_admin(
  p_token text,
  p_category_slug text DEFAULT NULL,
  p_search text DEFAULT NULL,
  p_limit integer DEFAULT 48,
  p_offset integer DEFAULT 0
)
RETURNS TABLE (
  item_id uuid,
  item_name text,
  category_slug text,
  category_name text,
  image_url text,
  image_review_status text,
  image_verified boolean,
  approved_asset_id uuid,
  canonical_entity_key text,
  is_active boolean
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  PERFORM assert_image_admin(p_token);
  RETURN QUERY
  SELECT
    ci.id,
    ci.name,
    c.slug,
    c.name,
    ci.image_url,
    ci.image_review_status,
    ci.image_verified,
    ci.approved_asset_id,
    ci.canonical_entity_key,
    ci.is_active
  FROM category_items ci
  JOIN categories c ON c.id = ci.category_id
  WHERE (p_category_slug IS NULL OR c.slug = p_category_slug)
    AND (p_search IS NULL OR ci.name ILIKE '%' || p_search || '%')
  ORDER BY c.name, ci.name
  LIMIT greatest(1, least(p_limit, 200))
  OFFSET greatest(0, p_offset);
END;
$$;

CREATE OR REPLACE FUNCTION public.admin_approve_item_image(
  p_token text,
  p_item_id uuid,
  p_image_url text,
  p_source_url text DEFAULT NULL,
  p_attribution text DEFAULT NULL,
  p_licence text DEFAULT NULL,
  p_canonical_entity_key text DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_asset_id uuid;
  v_name text;
  v_key text;
BEGIN
  PERFORM assert_image_admin(p_token);
  SELECT name, coalesce(p_canonical_entity_key, canonical_entity_key, 'item:' || id::text)
  INTO v_name, v_key
  FROM category_items WHERE id = p_item_id FOR UPDATE;
  IF v_name IS NULL THEN
    RAISE EXCEPTION 'ITEM_NOT_FOUND';
  END IF;

  INSERT INTO image_assets (
    canonical_subject_id, subject_name, subject_type,
    original_image_url, source_page_url, attribution, licence,
    technical_status, identity_status, visual_quality_status,
    review_status, approval_date, last_verified_at
  ) VALUES (
    v_key, v_name, 'catalog_item',
    p_image_url, p_source_url, p_attribution, p_licence,
    'passed', 'human_approved', 'human_approved',
    'approved', now(), now()
  )
  RETURNING id INTO v_asset_id;

  UPDATE category_items SET
    image_url = p_image_url,
    image_source_url = coalesce(p_source_url, image_source_url),
    image_attribution = coalesce(p_attribution, image_attribution),
    image_licence = coalesce(p_licence, image_licence),
    canonical_entity_key = v_key,
    approved_asset_id = v_asset_id,
    image_review_status = 'approved',
    image_verified = true,
    image_version = image_version + 1
  WHERE id = p_item_id;

  RETURN jsonb_build_object('ok', true, 'asset_id', v_asset_id);
END;
$$;

CREATE OR REPLACE FUNCTION public.admin_reject_item_image(
  p_token text,
  p_item_id uuid,
  p_reason text DEFAULT 'rejected_by_admin'
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  PERFORM assert_image_admin(p_token);
  UPDATE category_items SET
    image_review_status = 'rejected',
    image_verified = false,
    image_attribution = coalesce(image_attribution, '') || ' | REJECT: ' || left(p_reason, 200)
  WHERE id = p_item_id;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'ITEM_NOT_FOUND';
  END IF;
  RETURN jsonb_build_object('ok', true);
END;
$$;

CREATE OR REPLACE FUNCTION public.admin_set_item_excluded(
  p_token text,
  p_item_id uuid,
  p_exclude boolean DEFAULT true
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  PERFORM assert_image_admin(p_token);
  UPDATE category_items SET
    is_active = NOT p_exclude,
    image_review_status = CASE WHEN p_exclude THEN 'excluded' ELSE 'pending' END
  WHERE id = p_item_id;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'ITEM_NOT_FOUND';
  END IF;
  RETURN jsonb_build_object('ok', true, 'is_active', NOT p_exclude);
END;
$$;

CREATE OR REPLACE FUNCTION public.category_image_playable_counts(p_category_slug text)
RETURNS jsonb
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  WITH eligible AS (
    SELECT DISTINCT coalesce(ci.family, ci.name) AS fam
    FROM category_items ci
    JOIN categories c ON c.id = ci.category_id
    WHERE c.slug = p_category_slug
      AND ci.is_active
      AND ci.image_review_status = 'approved'
      AND ci.image_url IS NOT NULL
      AND length(trim(ci.image_url)) > 0
  ),
  n AS (SELECT count(*)::int AS cnt FROM eligible)
  SELECT jsonb_build_object(
    'slug', p_category_slug,
    'approved_unique_families', (SELECT cnt FROM n),
    'playable_2p', (SELECT cnt FROM n) >= 10,
    'playable_3p', (SELECT cnt FROM n) >= 15,
    'playable_4p', (SELECT cnt FROM n) >= 20,
    'playable_5p', (SELECT cnt FROM n) >= 25,
    'playable_6p', (SELECT cnt FROM n) >= 30
  );
$$;

GRANT EXECUTE ON FUNCTION public.image_admin_auth_mode() TO authenticated, anon;
GRANT EXECUTE ON FUNCTION public.image_management_rules_version() TO authenticated, anon;
GRANT EXECUTE ON FUNCTION public.image_management_enforcement_enabled() TO authenticated, anon;
GRANT EXECUTE ON FUNCTION public.get_image_catalog_summary(text) TO authenticated, anon;
GRANT EXECUTE ON FUNCTION public.list_image_catalog_admin(text, text, text, integer, integer) TO authenticated, anon;
GRANT EXECUTE ON FUNCTION public.admin_approve_item_image(text, uuid, text, text, text, text, text) TO authenticated, anon;
GRANT EXECUTE ON FUNCTION public.admin_reject_item_image(text, uuid, text) TO authenticated, anon;
GRANT EXECUTE ON FUNCTION public.admin_set_item_excluded(text, uuid, boolean) TO authenticated, anon;
GRANT EXECUTE ON FUNCTION public.category_image_playable_counts(text) TO authenticated, anon;

-- Backfill: verified legacy rows → approved review status (idempotent)
UPDATE public.category_items
SET image_review_status = 'approved'
WHERE image_verified = true
  AND image_url IS NOT NULL
  AND length(trim(image_url)) > 0
  AND image_review_status = 'pending';

/*
 Optional: require a shared secret for /admin/images RPCs (recommended before making the route widely known).

 UPDATE public.image_admin_settings
 SET require_admin_token = true,
     token_sha256 = encode(digest('YOUR_LONG_SECRET', 'sha256'), 'hex'),
     updated_at = now()
 WHERE id = 1;
*/