# Draft Chaos V2.8 — Image Catalog Overhaul

## Root cause of prior failures

Previous enrichment pipelines preferred Wikipedia page thumbnails using bare item names first. That produced:

1. **Wrong entity** — e.g. Christian → religious artwork; Khal Drogo → Khaldoon Al Mubarak; Rey → Rey Mysterio; Finn → Finland flag.
2. **Franchise posters / group art** — first Commons hit for Tekken / Dragon Ball / Civil War / Slime was cast collage or movie poster, then reused across many characters.
3. **Missing characters** — AniList was never consulted; Wikipedia had no thumbnail (Anos, Levi, Jiren).
4. **Solo always `image_url: null`** — multiplayer RPCs returned DB images, Solo Practice never loaded them, so Declan Rice (and others) looked like placeholders in Solo even when DB was correct.
5. **No duplicate / unsafe URL rejection** — the same `Tekken_Characters.jpg` was accepted for 17 Tekken fighters.
6. **Confidence without visual verification** — HTTP 200 + franchise keyword counted as success.

## What V2.8 changes

- Canonical client registry (`src/data/imageRegistry.ts`) with entity keys and provisional fills.
- Unsafe URL snippet rejection (group/poster fingerprints).
- AniList individual character portraits for anime / DBZ fills.
- Hard clears of duplicate group URLs; hard overrides for Cap America, Batgirl, Christian, priority anime.
- Shared `resolveCatalogImage` / `ItemImage` across Solo, Arena, squads.
- Solo loads `category_items` images from Supabase after draft start.
- Dev-only gallery: `/dev/image-audit` (`import.meta.env.DEV` only).
- SQL: `scripts/UPDATE_CATALOG_IMAGES_V2_8.sql` (manual apply — do not auto-run on production).

## Apply order

1. Review `scripts/UPDATE_CATALOG_IMAGES_V2_8.sql`.
2. Apply in Supabase SQL editor.
3. Confirm here → merge `feature/images-v2.8` → deploy existing Vercel project.

**Waiting on SQL** — do not merge/deploy production until `UPDATE_CATALOG_IMAGES_V2_8.sql` is applied.

- Branch: `feature/images-v2.8` @ `fe5541b`
- Rollback tag: `rollback-pre-images-v28`
- Preview: https://project-8me10dob0-syuren187-4330.vercel.app
- Local gallery: http://127.0.0.1:5173/dev/image-audit

## Rollback

Git tag: `rollback-pre-images-v28` (points at pre-branch main).

## Coverage honesty

- **Availability coverage** = item has a non-placeholder URL after clear+fill.
- **Identity verification** = visual human review (gallery).
- **Licence verification** = source/licence metadata reviewed for redistribution.

Placeholders and HTTP 200 alone do **not** count as verified identity coverage.
