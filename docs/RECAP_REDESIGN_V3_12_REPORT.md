# Premium recap + export images V3.12 — report

## Root cause: Robert De Niro / grey “R” in export

| Layer | Live auction | Recap export (before) |
|--------|----------------|------------------------|
| Rendering | `<img>` via `ItemImage` → can show hotlinked URLs without canvas | Canvas `drawImage` |
| CORS | Not required for **display** | `crossOrigin = anonymous` required for **paint** |
| Failure mode | `resolveGameImageDisplay` → SVG data URI fallback | `loadImage` returned `null` → **grey box + first letter** |
| Identity | `category_item_id` on picks | Same fields, but preload keyed only by URL |

**Primary root cause:** External URLs (e.g. Wikimedia) often load in the DOM but **fail CORS taint checks** when drawn to canvas. The recap treated any failed load as an initials placeholder instead of using the same deterministic data-URI fallback as gameplay.

**Robert De Niro** is representative: not a one-off ID bug — any celebrity with CORS-blocked or slow CDN URLs hit the same path. Live auction looked correct; export did not.

## Root cause: excessive recap spacing

- Fixed canvas heights (`1080×1350`, etc.).
- Squad row height = `(canvasHeight - padding) / rows` → **equal row cells** with `Math.min(cellH, 320)` cards floating in tall rows.
- Footer slogan duplicated in header + footer.
- Item names hard-truncated at 13 characters.

## Fixes delivered (V3.12)

### Layout (`draftRecap.ts`, `recapLayout.ts`)

- **Dynamic export height** from header + measured grid + footer (no `space-between` stretch).
- Grids for **2–8 players** per spec (2-col for 5+ portrait).
- Larger portrait slots, **two-line wrapped** celebrity names.
- Compact header: branding, category, player count, **TWO-WAY TIE / JOINT WINNERS / WINNER / DRAW**.
- Single slogan in footer; URL left, tagline right.
- **2× PNG scale** for sharper shares.

### Images (`recapImagePrep.ts`)

- Shared preload: resolve URL → retry CORS load → **`resolveGameImageDisplay` data URI** for canvas-safe fallback.
- Keyed by **`stableImageCacheKey`** (`itemId` + name + url).
- `renderDraftRecapDetailed` returns `failedImages` for user-visible retry messaging.
- **“Preparing your recap…”** while preloading (`FinalResults.tsx`).

### SQL (optional, for FREE labels on results)

- `scripts/SETUP_RECAP_LINEUP_V3_12.sql` — `build_draft_lineup_json` includes `allocation_kind`.

### Storage pipeline (phase 5 — scaffold only)

- `scripts/image-management/migrate-approved-to-storage.mjs` — **dry-run by default**, `--approve-full-catalog` gated.
- Existing admin approve + storage RPCs in `SETUP_IMAGE_MANAGER_V2.sql` remain the production path; full server-side ingest not auto-run.

## Apply SQL

After V3.11:

`scripts/SETUP_RECAP_LINEUP_V3_12.sql`

## Files changed

- `src/lib/draftRecap.ts`, `src/lib/recapLayout.ts`, `src/lib/recapImagePrep.ts`
- `src/components/game/FinalResults.tsx`, `src/lib/gameTypes.ts`
- `scripts/SETUP_RECAP_LINEUP_V3_12.sql`, `supabase/migrations/20261208120000_recap_lineup_v312.sql`
- `scripts/image-management/migrate-approved-to-storage.mjs`
- `tests/draftRecapV312.test.mjs`, `docs/RECAP_REDESIGN_V3_12_REPORT.md`

## Deploy

**Not deployed** (per request).

## Testing

Run: `npm run typecheck`, `npm run test:unit`, `npm run build`

**Automated (2025-12-08):** typecheck OK · unit tests **173/173 pass** (includes `draftRecapV312.test.mjs`) · production build OK.

Migration dry-run:

```bash
node scripts/image-management/migrate-approved-to-storage.mjs --dry-run --limit=5
```

Manual: export recaps at 2/4/6/8 players in browser (Preview PNG); confirm photos match arena; retry after throttled network. Capture before/after screenshots locally — not generated in CI.

## Outstanding

- Before/after PNG samples not captured in CI (manual screenshots required).
- Full storage migration for all approved images awaits operator approval + service-role run.
- Hosted Supabase Storage URLs with CORS configured remain the long-term fix for photo-quality exports (not initials/SVG fallback).