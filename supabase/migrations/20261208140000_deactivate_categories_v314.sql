-- Mirror: scripts/SETUP_DEACTIVATE_CATEGORIES_V3_14.sql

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