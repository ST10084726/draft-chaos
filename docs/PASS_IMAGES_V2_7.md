# Pass System + Catalog Images V2.7

## Image root causes (confirmed in production DB)

| Item | Category | Issue | Cause |
|------|----------|-------|-------|
| Christian | WWE | Religious artwork | Bare-name Wikipedia → **Christians** |
| Khal Drogo | Westeros | Wrong person | Bare-name → **Khaldoon Al Mubarak** |
| Baela Targaryen | Westeros | Dice fallback | No `image_url` (enrichment miss) |
| Rey / Finn | Star Wars | Wrong subjects | → Rey Mysterio / Flag of Finland |

Matcher bug: V2.2–V2.5 preferred **name-only** Wikipedia before category hints.

## Fix

- `scripts/generate-v27-catalog-images.mjs` — category hints first + title overrides
- `scripts/UPDATE_CATALOG_IMAGES_V2_7.sql` — safe UPDATEs by item id
- Gallery: `docs/IMAGE_GALLERY_V2_7.html` (local visual review)

## Protected passes

- Every draft starts with **2** protected passes (server `protected_passes`)
- All-pass + everyone protected → skip item, consume 1 each
- All-pass + any unprotected → free force to one unprotected (rotation)
- Competitive withdraw does **not** consume protection
- Solo mirrors the same discard-then-force rules

## Preview / git

- Branch: `feature/pass-images-v2.7` @ `96ab7ba`
- Preview: https://project-86h9l2c9h-syuren187-4330.vercel.app
- Production: V2.6 already on `main` — V2.7 waits on SQL

## Apply order (manual)

1. `scripts/SETUP_PASS_SYSTEM_V2_7.sql`
2. `scripts/UPDATE_CATALOG_IMAGES_V2_7.sql`
3. `npm run backend:check` → `ready_for_pass_v27: true`
4. Merge `feature/pass-images-v2.7` → `main`

## Rollback

Tag: `rollback-pre-pass-images-v27`
