-- Deactivate retired categories (V3.14). Rows and items remain for history and images.
-- Run in Supabase SQL editor (no RLS bypass required for service role / postgres).

UPDATE public.categories
SET is_active = false
WHERE slug IN (
  'south-african-slang',
  'south-african-food',
  'psl-legends',
  'italian-brainrot',
  'tiktok-brainrot',
  'internet-memes'
)
AND is_active = true;

-- Optional guard: confirm expected slugs exist (no-op if already applied)
DO $$
DECLARE
  v_missing text;
BEGIN
  SELECT string_agg(s, ', ')
  INTO v_missing
  FROM unnest(ARRAY[
    'south-african-slang',
    'south-african-food',
    'psl-legends',
    'italian-brainrot',
    'tiktok-brainrot',
    'internet-memes'
  ]) AS s
  WHERE NOT EXISTS (SELECT 1 FROM public.categories c WHERE c.slug = s);

  IF v_missing IS NOT NULL THEN
    RAISE NOTICE 'Deactivation V3.14: missing category slugs (skipped): %', v_missing;
  END IF;
END $$;