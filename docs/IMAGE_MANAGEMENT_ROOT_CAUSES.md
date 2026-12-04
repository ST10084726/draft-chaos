# Draft Chaos — image system root causes (evidence)

This documents why catalog images keep appearing wrong after one-off SQL fixes, and what the permanent management system changes.

## Confirmed root causes

### 1. Bare-name Wikipedia / first-hit sourcing (historical generators)

Bulk scripts under `scripts/generate-v28-catalog-images.mjs` (and V2.5–V2.7 variants) resolved images from **display name only** against Wikipedia/Wikimedia. Common failure modes:

- Homonyms (e.g. person vs fictional character).
- Group cast images instead of individual portraits.
- Movie posters instead of character art.

Evidence: `docs/IMAGE_RELIABILITY_V3_0.md`, `UNSAFE_IMAGE_URL_SNIPPETS` in `src/data/imageRegistry.ts`, and production audit counts (hundreds missing, duplicate URL groups).

### 2. HTTP 200 treated as “correct subject”

`scripts/validate-category-images-v3.mjs` only checked reachability and a small unsafe-url fingerprint list — **not** decode, dimensions, identity, or human approval.

A URL can return 200 while showing the wrong person, a logo, or an HTML error page.

The new pipeline in `scripts/image-management/audit-full.mjs` adds content-type checks, magic-byte dimension probes, SHA-256 hashing, and explicit `approval_status` separate from fetch success.

### 3. Client registry vs database divergence

Gameplay payloads from Supabase RPCs still carry `image_url` from `category_items`. The React layer (`resolveCatalogImage` / `preferRegistry: true`) can show **different** URLs than the DB for the ~100 registry entries in `src/data/imageRegistry.ts` + `foodImageRegistry.ts`.

Symptoms:

- Fixed in UI locally but recap/share still wrong until SQL is applied.
- Opposite: SQL fixed DB but stale registry overrides in client.

**Unified entry point:** `src/lib/imageService.ts` (`resolveGameImageUrl`) used by `ItemImage`, `draftRecap`, and admin UI.

### 4. Partial SQL application

Large `UPDATE_CATALOG_IMAGES_V2_8.sql` / V3 patches are category-scoped. Production can sit **between** versions — some categories updated, others still on V2.7 URLs.

### 5. Seed push does **not** wipe images (ruled out as overwrite source)

`scripts/seed_push_rpc.sql` `ON CONFLICT` updates only `price`, `description`, `meme_tag`, `family`, `is_active` — **not** `image_url`.

Re-running `npm run seed:push` should not revert approved URLs. `SETUP_IMAGE_MANAGEMENT.sql` re-asserts this RPC.

### 6. No enforced approval workflow before play

`image_verified` exists (V3.0) but was not a hard gate for new drafts. Most rows remain `image_verified = false` with `image_review_status = pending` until admin approval.

`image_admin_settings.enforcement_enabled` (default **false**) controls strict draft eligibility after you migrate.

### 7. Browser / CDN caching

Vercel ships new JS bundles on deploy; image hosts (Wikimedia, AniList CDN) cache aggressively. Fixing a URL does not instantly fix every user viewport until cache expires — **versioned** `image_version` + optional Supabase Storage paths reduce this.

## What does **not** explain regressions

- Ordinary seed upserts overwriting `image_url` (see #5).
- Live Wikipedia search during gameplay (not implemented in client; only static URLs).

## Permanent system components (this branch)

| Layer | Location |
| --- | --- |
| DB registry + admin RPCs | `scripts/SETUP_IMAGE_MANAGEMENT.sql` |
| Full audit + reports | `scripts/image-management/audit-full.mjs` → `reports/*` |
| Release gate | `scripts/image-management/check.mjs` (`--strict` after enforcement) |
| Canonical runtime URL | `src/lib/imageService.ts` |
| Admin UI | `/admin/images` when `VITE_IMAGE_ADMIN_ENABLED=true` |
| Seed protection | `upsert_category_items_batch` (no image columns) |

## Operator order

1. Apply `scripts/SETUP_IMAGE_MANAGEMENT.sql`.
2. Set admin token in `image_admin_settings`.
3. Enable Vercel env: `VITE_IMAGE_ADMIN_ENABLED=true` (and optional storage bucket `game-images`).
4. Run `npm run images:audit` / `images:validate`.
5. Approve categories via `/admin/images`.
6. When coverage is sufficient, set `enforcement_enabled = true` in `image_admin_settings`.
7. Run `npm run images:check -- --strict` (or `validate.mjs --strict`) before release.