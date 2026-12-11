# P0 Chaos Recap export regression

## Root cause

Approved character art (e.g. AniList CDN) loads in `<img>` during gameplay but **does not send `Access-Control-Allow-Origin`**. Recap export used `crossOrigin = 'anonymous'` and drew those bitmaps to a canvas.

In many browsers the image `onload` still fires, which **taints the canvas**. `canvas.toBlob()` then returns `null` → `BLOB_FAILED` → UI showed the generic *“check connection”* message.

This worsened after V3.15 because more picks resolve to live external URLs via `resolveGameImageUrl`, increasing taint risk versus SVG-only fallbacks.

## Browser-level failure

`SecurityError` / silent `toBlob(null)` on tainted canvas (not a network outage).

## Fix

- `isExportCorsFriendlyUrl` — only attempt raster export for `data:`, `blob:`, and Supabase Storage URLs.
- `canvasProbeSafe` — verify an image is safe before drawing.
- Non-CORS URLs → `resolveGameImageDisplay` (styled SVG) per pick; export continues.
- `Promise.allSettled` workers — one pick cannot reject the batch.
- `canvasToPngBlob` — `toDataURL` fallback when `toBlob` fails.
- Story format **1080×1920** fixed height with scaled squad cards when needed.
- Clearer export progress + errors in `FinalResults`.

## Optional SQL

`scripts/SETUP_RECAP_LINEUP_IMAGE_META.sql` adds `image_verified` / `image_review_status` to lineup picks for resolver accuracy.

## Deploy

1. Optional: run SQL on Supabase.
2. `npm run typecheck && npm run test:unit && npm run build`
3. Push frontend to `main` / Vercel.

## Real photos in recap PNG

Full-quality AniList/Wikimedia art in **exported** PNGs requires CORS-capable hosting (approved Supabase Storage assets). Gameplay `<img>` is unchanged. Migrating approved assets to Storage improves recap fidelity without a public proxy.

## Verify

- Save Image / Preview / Share on Story 1080×1920 after an 8-player game.
- PNG non-empty, dimensions 2160×3840 (@2x scale) or 1080×1920 logical.
- One broken URL still downloads with initials fallback for that slot.