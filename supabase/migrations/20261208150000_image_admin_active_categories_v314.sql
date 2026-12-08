-- Image admin (/admin/images): only list categories with categories.is_active = true.
-- Run after SETUP_DEACTIVATE_CATEGORIES_V3_14.sql (or anytime; idempotent).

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
    'categories', (SELECT count(*) FROM categories WHERE is_active),
    'items_total', (
      SELECT count(*)
      FROM category_items ci
      JOIN categories c ON c.id = ci.category_id
      WHERE c.is_active
    ),
    'items_active', (
      SELECT count(*)
      FROM category_items ci
      JOIN categories c ON c.id = ci.category_id
      WHERE c.is_active AND ci.is_active
    ),
    'approved', (
      SELECT count(*)
      FROM category_items ci
      JOIN categories c ON c.id = ci.category_id
      WHERE c.is_active AND ci.is_active AND ci.image_review_status = 'approved'
    ),
    'missing', (
      SELECT count(*)
      FROM category_items ci
      JOIN categories c ON c.id = ci.category_id
      WHERE c.is_active AND ci.is_active AND (ci.image_url IS NULL OR length(trim(ci.image_url)) = 0)
    ),
    'pending', (
      SELECT count(*)
      FROM category_items ci
      JOIN categories c ON c.id = ci.category_id
      WHERE c.is_active AND ci.is_active AND ci.image_review_status = 'pending'
    ),
    'rejected', (
      SELECT count(*)
      FROM category_items ci
      JOIN categories c ON c.id = ci.category_id
      WHERE c.is_active AND ci.is_active AND ci.image_review_status IN ('rejected', 'excluded')
    ),
    'enforcement_enabled', (SELECT enforcement_enabled FROM image_admin_settings WHERE id = 1)
  ) INTO v;
  RETURN v;
END;
$$;

CREATE OR REPLACE FUNCTION public.get_category_review_progress(p_token text)
RETURNS TABLE (
  category_id uuid,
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
    c.id,
    c.slug,
    c.name,
    count(*) FILTER (WHERE ci.is_active),
    count(*) FILTER (WHERE ci.is_active AND ci.image_review_status = 'approved'),
    count(*) FILTER (WHERE ci.is_active AND ci.image_review_status = 'pending'),
    count(*) FILTER (WHERE ci.is_active AND (ci.image_url IS NULL OR length(trim(ci.image_url)) = 0)),
    count(*) FILTER (WHERE ci.is_active AND ci.image_review_status IN ('rejected', 'excluded'))
  FROM categories c
  JOIN category_items ci ON ci.category_id = c.id
  WHERE c.is_active
  GROUP BY c.id, c.slug, c.name
  ORDER BY c.name;
END;
$$;

CREATE OR REPLACE FUNCTION public.list_image_catalog_admin(
  p_token text,
  p_category_slug text DEFAULT NULL,
  p_category_id uuid DEFAULT NULL,
  p_search text DEFAULT NULL,
  p_status text DEFAULT 'all',
  p_limit integer DEFAULT 30,
  p_offset integer DEFAULT 0
)
RETURNS TABLE (
  item_id uuid,
  item_name text,
  category_id uuid,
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
    c.id,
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
  WHERE c.is_active
    AND (p_category_id IS NULL OR c.id = p_category_id)
    AND (p_category_id IS NOT NULL OR p_category_slug IS NULL OR c.slug = p_category_slug)
    AND (p_search IS NULL OR p_search = '' OR ci.name ILIKE '%' || p_search || '%')
    AND (
      p_status = 'disabled' AND NOT ci.is_active
      OR p_status <> 'disabled' AND (
        CASE
          WHEN p_status = 'all' THEN ci.is_active
          WHEN p_status = 'approved' THEN ci.is_active AND ci.image_review_status = 'approved'
          WHEN p_status = 'pending' THEN ci.is_active AND ci.image_review_status IN ('pending', 'missing')
          WHEN p_status = 'missing' THEN ci.is_active AND (
            ci.image_url IS NULL OR length(trim(ci.image_url)) = 0 OR ci.image_review_status = 'missing'
          )
          WHEN p_status = 'rejected' THEN ci.is_active AND ci.image_review_status IN ('rejected', 'excluded')
          ELSE ci.is_active
        END
      )
    )
  ORDER BY c.slug, lower(ci.name), ci.id
  LIMIT greatest(1, least(p_limit, 100))
  OFFSET greatest(0, p_offset);
END;
$$;

CREATE OR REPLACE FUNCTION public.count_image_catalog_admin(
  p_token text,
  p_category_slug text DEFAULT NULL,
  p_category_id uuid DEFAULT NULL,
  p_search text DEFAULT NULL,
  p_status text DEFAULT 'all'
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
    WHERE c.is_active
      AND (p_category_id IS NULL OR c.id = p_category_id)
      AND (p_category_id IS NOT NULL OR p_category_slug IS NULL OR c.slug = p_category_slug)
      AND (p_search IS NULL OR p_search = '' OR ci.name ILIKE '%' || p_search || '%')
      AND (
        p_status = 'disabled' AND NOT ci.is_active
        OR p_status <> 'disabled' AND (
          CASE
            WHEN p_status = 'all' THEN ci.is_active
            WHEN p_status = 'approved' THEN ci.is_active AND ci.image_review_status = 'approved'
            WHEN p_status = 'pending' THEN ci.is_active AND ci.image_review_status IN ('pending', 'missing')
            WHEN p_status = 'missing' THEN ci.is_active AND (
              ci.image_url IS NULL OR length(trim(ci.image_url)) = 0 OR ci.image_review_status = 'missing'
            )
            WHEN p_status = 'rejected' THEN ci.is_active AND ci.image_review_status IN ('rejected', 'excluded')
            ELSE ci.is_active
          END
        )
      )
  );
END;
$$;

CREATE OR REPLACE FUNCTION public.list_image_review_queue(
  p_token text,
  p_category_slug text DEFAULT NULL,
  p_category_id uuid DEFAULT NULL,
  p_search text DEFAULT NULL,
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
    (p_offset + row_number() OVER (ORDER BY c.slug, lower(ci.name), ci.id))::bigint AS queue_position
  FROM category_items ci
  JOIN categories c ON c.id = ci.category_id
  WHERE c.is_active
    AND (p_category_id IS NULL OR c.id = p_category_id)
    AND (p_category_id IS NOT NULL OR p_category_slug IS NULL OR c.slug = p_category_slug)
    AND (p_search IS NULL OR p_search = '' OR ci.name ILIKE '%' || p_search || '%')
    AND (
      p_status = 'disabled' AND NOT ci.is_active
      OR p_status <> 'disabled' AND ci.is_active AND (
        p_status = 'all'
        OR ci.image_review_status = p_status
        OR (p_status = 'pending' AND ci.image_review_status IN ('pending', 'missing'))
        OR (p_status = 'missing' AND (
          ci.image_url IS NULL OR length(trim(ci.image_url)) = 0 OR ci.image_review_status = 'missing'
        ))
        OR (p_status = 'rejected' AND ci.image_review_status IN ('rejected', 'excluded'))
      )
    )
  ORDER BY c.slug, lower(ci.name), ci.id
  LIMIT greatest(1, least(p_limit, 5000))
  OFFSET greatest(0, p_offset);
END;
$$;

CREATE OR REPLACE FUNCTION public.count_image_review_queue(
  p_token text,
  p_category_slug text DEFAULT NULL,
  p_category_id uuid DEFAULT NULL,
  p_search text DEFAULT NULL,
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
    WHERE c.is_active
      AND (p_category_id IS NULL OR c.id = p_category_id)
      AND (p_category_id IS NOT NULL OR p_category_slug IS NULL OR c.slug = p_category_slug)
      AND (p_search IS NULL OR p_search = '' OR ci.name ILIKE '%' || p_search || '%')
      AND (
        p_status = 'disabled' AND NOT ci.is_active
        OR p_status <> 'disabled' AND ci.is_active AND (
          p_status = 'all'
          OR ci.image_review_status = p_status
          OR (p_status = 'pending' AND ci.image_review_status IN ('pending', 'missing'))
          OR (p_status = 'missing' AND (
            ci.image_url IS NULL OR length(trim(ci.image_url)) = 0 OR ci.image_review_status = 'missing'
          ))
          OR (p_status = 'rejected' AND ci.image_review_status IN ('rejected', 'excluded'))
        )
      )
  );
END;
$$;
