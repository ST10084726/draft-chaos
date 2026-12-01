/*
# One-time helper: allow authenticated clients to upsert catalog items via RPC

Use when the SQL Editor cannot ingest the full seed VALUES list.
1. Run this file once in the SQL Editor.
2. From the project root: npm run seed:push
3. Optional: DROP FUNCTION public.upsert_category_items_batch(jsonb); after seeding.
*/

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

  GET DIAGNOSTICS v_count = ROW_COUNT;
  RETURN v_count;
END;
$$;

GRANT EXECUTE ON FUNCTION public.upsert_category_items_batch(jsonb) TO authenticated;
