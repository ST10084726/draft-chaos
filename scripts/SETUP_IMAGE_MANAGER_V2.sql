/*
 # SETUP_IMAGE_MANAGER_V2.sql
 # Admin review workflow, undo, bulk approve, storage upload grants.
 # Run after SETUP_IMAGE_MANAGEMENT.sql. Safe to re-run.
 #
 # Create bucket in Dashboard if insert fails: public bucket "game-images".
*/

CREATE EXTENSION IF NOT EXISTS pgcrypto;

INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'game-images',
  'game-images',
  true,
  524288,
  ARRAY['image/webp', 'image/jpeg', 'image/png']::text[]
)
ON CONFLICT (id) DO UPDATE SET
  public = EXCLUDED.public,
  file_size_limit = EXCLUDED.file_size_limit,
  allowed_mime_types = EXCLUDED.allowed_mime_types;

CREATE TABLE IF NOT EXISTS public.category_item_image_history (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  category_item_id uuid NOT NULL REFERENCES public.category_items (id) ON DELETE CASCADE,
  previous_image_url text,
  previous_review_status text,
  previous_verified boolean,
  previous_asset_id uuid,
  change_kind text NOT NULL DEFAULT 'approve',
  changed_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS category_item_image_history_item_idx
  ON public.category_item_image_history (category_item_id, changed_at DESC);

CREATE TABLE IF NOT EXISTS public.image_storage_upload_grants (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  category_item_id uuid NOT NULL REFERENCES public.category_items (id) ON DELETE CASCADE,
  object_path text NOT NULL UNIQUE,
  expires_at timestamptz NOT NULL DEFAULT (now() + interval '20 minutes'),
  created_at timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE public.image_storage_upload_grants ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.category_item_image_history ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.image_storage_upload_grants FROM anon, authenticated;
REVOKE ALL ON TABLE public.category_item_image_history FROM anon, authenticated;

-- Snapshot helper used by approve / undo flows
CREATE OR REPLACE FUNCTION public._snapshot_item_image_before_change(p_item_id uuid, p_kind text)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  INSERT INTO category_item_image_history (
    category_item_id,
    previous_image_url,
    previous_review_status,
    previous_verified,
    previous_asset_id,
    change_kind
  )
  SELECT
    id,
    image_url,
    image_review_status,
    image_verified,
    approved_asset_id,
    p_kind
  FROM category_items
  WHERE id = p_item_id;
END;
$$;

REVOKE ALL ON FUNCTION public._snapshot_item_image_before_change(uuid, text) FROM PUBLIC;

CREATE OR REPLACE FUNCTION public.admin_approve_item_image(
  p_token text,
  p_item_id uuid,
  p_image_url text,
  p_source_url text DEFAULT NULL,
  p_attribution text DEFAULT NULL,
  p_licence text DEFAULT NULL,
  p_canonical_entity_key text DEFAULT NULL,
  p_storage_path text DEFAULT NULL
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
  v_final_url text;
BEGIN
  PERFORM assert_image_admin(p_token);
  PERFORM _snapshot_item_image_before_change(p_item_id, 'approve');

  SELECT name, coalesce(p_canonical_entity_key, canonical_entity_key, 'item:' || id::text)
  INTO v_name, v_key
  FROM category_items WHERE id = p_item_id FOR UPDATE;
  IF v_name IS NULL THEN
    RAISE EXCEPTION 'ITEM_NOT_FOUND';
  END IF;

  v_final_url := trim(p_image_url);

  INSERT INTO image_assets (
    canonical_subject_id, subject_name, subject_type,
    original_image_url, source_page_url, attribution, licence,
    storage_path, technical_status, identity_status, visual_quality_status,
    review_status, approval_date, last_verified_at
  ) VALUES (
    v_key, v_name, 'catalog_item',
    v_final_url, p_source_url, p_attribution, p_licence,
    p_storage_path,
    'passed', 'human_approved', 'human_approved',
    'approved', now(), now()
  )
  RETURNING id INTO v_asset_id;

  UPDATE category_items SET
    image_url = v_final_url,
    image_source_url = coalesce(p_source_url, image_source_url),
    image_attribution = coalesce(p_attribution, image_attribution),
    image_licence = coalesce(p_licence, image_licence),
    canonical_entity_key = v_key,
    approved_asset_id = v_asset_id,
    image_review_status = 'approved',
    image_verified = true,
    image_version = image_version + 1
  WHERE id = p_item_id;

  RETURN jsonb_build_object('ok', true, 'asset_id', v_asset_id, 'image_url', v_final_url);
END;
$$;

CREATE OR REPLACE FUNCTION public.admin_undo_item_image(
  p_token text,
  p_item_id uuid
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  h category_item_image_history%ROWTYPE;
BEGIN
  PERFORM assert_image_admin(p_token);
  SELECT * INTO h
  FROM category_item_image_history
  WHERE category_item_id = p_item_id
  ORDER BY changed_at DESC
  LIMIT 1;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'NO_UNDO_HISTORY';
  END IF;

  UPDATE category_items SET
    image_url = h.previous_image_url,
    image_review_status = coalesce(h.previous_review_status, 'pending'),
    image_verified = coalesce(h.previous_verified, false),
    approved_asset_id = h.previous_asset_id,
    image_version = image_version + 1
  WHERE id = p_item_id;

  DELETE FROM category_item_image_history WHERE id = h.id;

  RETURN jsonb_build_object('ok', true, 'restored_image_url', h.previous_image_url);
END;
$$;

CREATE OR REPLACE FUNCTION public.admin_bulk_approve_item_images(
  p_token text,
  p_items jsonb
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  r jsonb;
  v_count integer := 0;
BEGIN
  PERFORM assert_image_admin(p_token);
  FOR r IN SELECT * FROM jsonb_array_elements(p_items)
  LOOP
    PERFORM public.admin_approve_item_image(
      p_token,
      (r->>'item_id')::uuid,
      r->>'image_url',
      r->>'source_url',
      coalesce(r->>'attribution', 'Bulk admin approval'),
      r->>'licence',
      NULL,
      r->>'storage_path'
    );
    v_count := v_count + 1;
  END LOOP;
  RETURN jsonb_build_object('ok', true, 'approved', v_count);
END;
$$;

CREATE OR REPLACE FUNCTION public.list_image_review_queue(
  p_token text,
  p_category_slug text DEFAULT NULL,
  p_status text DEFAULT 'pending',
  p_limit integer DEFAULT 500,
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
  is_active boolean,
  queue_position bigint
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
    ci.is_active,
    row_number() OVER (ORDER BY c.name, ci.name)::bigint AS queue_position
  FROM category_items ci
  JOIN categories c ON c.id = ci.category_id
  WHERE ci.is_active
    AND (p_category_slug IS NULL OR c.slug = p_category_slug)
    AND (
      p_status = 'all'
      OR ci.image_review_status = p_status
      OR (p_status = 'pending' AND ci.image_review_status IN ('pending', 'missing'))
    )
  ORDER BY c.name, ci.name
  LIMIT greatest(1, least(p_limit, 2000))
  OFFSET greatest(0, p_offset);
END;
$$;

CREATE OR REPLACE FUNCTION public.get_category_review_progress(p_token text)
RETURNS TABLE (
  category_slug text,
  category_name text,
  total_active bigint,
  approved bigint,
  pending bigint,
  missing bigint,
  rejected bigint
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  PERFORM assert_image_admin(p_token);
  RETURN QUERY
  SELECT
    c.slug,
    c.name,
    count(*) FILTER (WHERE ci.is_active),
    count(*) FILTER (WHERE ci.is_active AND ci.image_review_status = 'approved'),
    count(*) FILTER (WHERE ci.is_active AND ci.image_review_status = 'pending'),
    count(*) FILTER (WHERE ci.is_active AND (ci.image_url IS NULL OR length(trim(ci.image_url)) = 0)),
    count(*) FILTER (WHERE ci.is_active AND ci.image_review_status IN ('rejected', 'excluded'))
  FROM categories c
  JOIN category_items ci ON ci.category_id = c.id
  GROUP BY c.slug, c.name
  ORDER BY c.name;
END;
$$;

CREATE OR REPLACE FUNCTION public.admin_prepare_storage_upload(
  p_token text,
  p_item_id uuid,
  p_extension text DEFAULT 'webp'
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_ver integer;
  v_path text;
  v_grant_id uuid;
  v_ext text;
BEGIN
  PERFORM assert_image_admin(p_token);
  IF NOT EXISTS (SELECT 1 FROM category_items WHERE id = p_item_id) THEN
    RAISE EXCEPTION 'ITEM_NOT_FOUND';
  END IF;
  v_ext := lower(coalesce(nullif(trim(p_extension), ''), 'webp'));
  IF v_ext NOT IN ('webp', 'jpg', 'jpeg', 'png') THEN
    v_ext := 'webp';
  END IF;
  SELECT image_version + 1 INTO v_ver FROM category_items WHERE id = p_item_id;
  v_path := 'catalog/' || p_item_id::text || '/v' || v_ver || '.' || v_ext;

  DELETE FROM image_storage_upload_grants
  WHERE category_item_id = p_item_id AND expires_at < now();

  INSERT INTO image_storage_upload_grants (category_item_id, object_path)
  VALUES (p_item_id, v_path)
  RETURNING id INTO v_grant_id;

  RETURN jsonb_build_object(
    'ok', true,
    'bucket', 'game-images',
    'object_path', v_path,
    'grant_id', v_grant_id,
    'expires_in_seconds', 1200
  );
END;
$$;

CREATE OR REPLACE FUNCTION public.image_manager_rules_version()
RETURNS text
LANGUAGE sql
STABLE
AS $$
  SELECT 'v2.0'::text;
$$;

GRANT EXECUTE ON FUNCTION public.admin_undo_item_image(text, uuid) TO authenticated, anon;
GRANT EXECUTE ON FUNCTION public.admin_bulk_approve_item_images(text, jsonb) TO authenticated, anon;
GRANT EXECUTE ON FUNCTION public.list_image_review_queue(text, text, text, integer, integer) TO authenticated, anon;
GRANT EXECUTE ON FUNCTION public.get_category_review_progress(text) TO authenticated, anon;
GRANT EXECUTE ON FUNCTION public.admin_prepare_storage_upload(text, uuid, text) TO authenticated, anon;
GRANT EXECUTE ON FUNCTION public.image_manager_rules_version() TO authenticated, anon;

-- Storage policies (may require storage admin; skip if already exists)
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies WHERE policyname = 'game_images_public_read' AND tablename = 'objects'
  ) THEN
    CREATE POLICY game_images_public_read ON storage.objects
      FOR SELECT TO public
      USING (bucket_id = 'game-images');
  END IF;
EXCEPTION
  WHEN insufficient_privilege THEN
    RAISE NOTICE 'Create storage SELECT policy for game-images in Dashboard if uploads fail.';
END $$;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies WHERE policyname = 'game_images_grant_insert' AND tablename = 'objects'
  ) THEN
    CREATE POLICY game_images_grant_insert ON storage.objects
      FOR INSERT TO authenticated
      WITH CHECK (
        bucket_id = 'game-images'
        AND EXISTS (
          SELECT 1 FROM public.image_storage_upload_grants g
          WHERE g.object_path = name AND g.expires_at > now()
        )
      );
  END IF;
EXCEPTION
  WHEN insufficient_privilege THEN
    RAISE NOTICE 'Create storage INSERT policy for game-images uploads in Dashboard.';
END $$;