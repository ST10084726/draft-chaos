# Image Manager v2 — operator notes

Apply **`scripts/SETUP_IMAGE_MANAGER_V2.sql`** after `SETUP_IMAGE_MANAGEMENT.sql`.

## Features

- **Find images** — Wikimedia Commons + AniList (anime categories), contextual query from franchise/category.
- **Upload** — file picker, drag-and-drop, clipboard paste; optional mirror external URLs to **WebP** in `game-images` bucket.
- **Review** — side-by-side preview, URL validation, Save & next, keyboard shortcuts, undo, category progress, bulk approve (checkbox + staged URL).
- **Gameplay** — approved / storage URLs in DB override client registry; **no Vercel redeploy** for new images.

## Storage bucket

If SQL bucket insert fails, create **public** bucket `game-images` in Supabase Storage. Ensure INSERT policy allows authenticated uploads when `image_storage_upload_grants` row exists (see SQL notices).

## Limitations

- External URL ingest may fail on CORS; use **Find** + pick, **upload**, or paste.
- WebP encoding requires a browser with `canvas.toBlob('image/webp')`.
- Bulk approve uses staged URLs only (checkbox selects items; set URL via review flow).
- AniList/Wikimedia terms apply; verify identity before approving.