/*
 # SETUP_IMAGE_MANAGER_V2_1.sql
 # Queue pagination/count fixes (full 1,524+ catalog). Run after SETUP_IMAGE_MANAGER_V2.sql
*/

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
    (p_offset + row_number() OVER (ORDER BY c.name, ci.name))::bigint AS queue_position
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
  LIMIT greatest(1, least(p_limit, 5000))
  OFFSET greatest(0, p_offset);
END;
$$;

CREATE OR REPLACE FUNCTION public.count_image_review_queue(
  p_token text,
  p_category_slug text DEFAULT NULL,
  p_status text DEFAULT 'pending'
)
RETURNS bigint
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  PERFORM assert_image_admin(p_token);
  RETURN (
    SELECT count(*)::bigint
    FROM category_items ci
    JOIN categories c ON c.id = ci.category_id
    WHERE ci.is_active
      AND (p_category_slug IS NULL OR c.slug = p_category_slug)
      AND (
        p_status = 'all'
        OR ci.image_review_status = p_status
        OR (p_status = 'pending' AND ci.image_review_status IN ('pending', 'missing'))
      )
  );
END;
$$;

CREATE OR REPLACE FUNCTION public.image_manager_rules_version()
RETURNS text
LANGUAGE sql
STABLE
AS $$
  SELECT 'v2.1'::text;
$$;

GRANT EXECUTE ON FUNCTION public.count_image_review_queue(text, text, text) TO authenticated, anon;