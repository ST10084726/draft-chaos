# Catalog Manager v2.3

## SQL (run in Supabase after V2.2)

`scripts/SETUP_CATALOG_MANAGER_V2_3.sql` — adds `source_franchise`, `admin_create_catalog_item`, `admin_update_catalog_item`, extended list columns, Childhood Crushes migration, rules **v2.3**.

## New functionality

- **+ Add item** modal: name, category, franchise, price, description, image URL/upload/paste/find, approve + active flags.
- **Edit** on each grid card.
- **Save & add another** for batch entry.
- **Solo mode** prefers live `category_items` deck when ≥5 active rows exist (multiplayer already uses DB RPCs).

## Childhood Crushes migration

- Category description updated.
- **21 male / out-of-scope names** set `is_active = false` (not deleted; approved URLs preserved on row).
- **~52 new female characters** inserted inactive/pending (no image overwrite on conflict).
- Retained eligible females stay active unless manually disabled.

## Files changed

- `scripts/SETUP_CATALOG_MANAGER_V2_3.sql`
- `src/components/admin/AdminCatalogItemModal.tsx`
- `src/pages/admin/AdminImagesPage.tsx`
- `src/lib/imageAdminApi.ts`
- `src/lib/catalogItemForm.ts`
- `src/lib/catalogPlayableApi.ts`
- `src/lib/soloDraft.ts`
- `src/pages/SoloPage.tsx`
- `src/data/categories.ts` (fallback roster + copy)
- `scripts/check-backend.mjs`
- `tests/catalog-item-form.test.mjs`

## Deploy order

1. Apply SQL in Supabase; confirm `image_manager_rules_version()` → **v2.3**.
2. Deploy frontend (`VITE_IMAGE_ADMIN_ENABLED=true` unchanged).

## Limitations

- New Childhood Crushes rows need images via Image Manager before `is_active` + approve for games.
- Bundled `categories.ts` is fallback only when DB has &lt;5 active items.
- Category moves on edit reset duplicate checks only within target category.