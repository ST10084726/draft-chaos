# Image Manager filter & pagination repair

## Root cause

`AdminImagesPage` only loaded the catalog **once on mount** (`useEffect` with `[]`). Changing category, search, or page updated React state but **never called** `fetchImageCatalogPage` again, so the grid stayed on the first page of data while controls appeared to change.

## Fixes

- `useEffect` keyed on `catalogFilterKey` refetches list **and** `count_image_catalog_admin` with race-guard (`catalogLoadSeq`).
- Debounced search (300ms); page resets when filters change.
- Status filter: all, approved, pending, missing, rejected, disabled.
- Category filter uses **`category_id`** from `get_category_review_progress` (V2.2 SQL).
- Searchable category combobox with counts.
- Pagination: range label, page numbers, page size 30/60/90.
- Review queue respects active category, search, and status; Save & Next drops approved rows from queue.

## SQL (run in Supabase)

`scripts/SETUP_IMAGE_MANAGER_V2_2.sql` after V2.1.

## Files changed

- `src/pages/admin/AdminImagesPage.tsx`
- `src/components/admin/AdminCategoryCombobox.tsx`
- `src/lib/catalogAdminFilters.ts`
- `src/lib/imageAdminApi.ts`
- `src/components/admin/AdminReviewModal.tsx`
- `scripts/SETUP_IMAGE_MANAGER_V2_2.sql`
- `scripts/check-backend.mjs`
- `tests/catalog-admin-filters.test.mjs`