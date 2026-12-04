# Image management v1 — operator guide

## Apply database changes

1. In Supabase SQL Editor, run `scripts/SETUP_IMAGE_MANAGEMENT.sql`.
2. Verify: `SELECT public.image_management_rules_version();` → `v1.1`.
3. **No admin token is required by default.** The script inserts `image_admin_settings` with `require_admin_token = false`.

## Vercel (admin UI)

Set:

- `VITE_IMAGE_ADMIN_ENABLED=true`

Redeploy and open `/admin/images`. The dashboard loads without a login step unless you enable token mode (below).

Ordinary players do not get this route unless the env flag is set on production.

## CLI audit and release gate

```bash
npm run images:audit
npm run images:audit:full
npm run images:validate
npm run images:check
node scripts/image-management/check.mjs --strict
```

Reports land in `reports/`.

## Approving images

Use `/admin/images` to approve, reject, disable items, or paste replacement URLs. Each approval creates an `image_assets` row and sets `approved_asset_id` on the item.

Ordinary `npm run seed:push` does **not** modify image fields.

## Optional: require an admin token

Use this if the admin URL might leak or you want defense in depth (anyone with the anon key could otherwise call admin RPCs while `require_admin_token` is false):

```sql
UPDATE public.image_admin_settings
SET require_admin_token = true,
    token_sha256 = encode(digest('YOUR_LONG_SECRET', 'sha256'), 'hex'),
    updated_at = now()
WHERE id = 1;
```

Then sign in on `/admin/images` with that secret, or set `VITE_IMAGE_ADMIN_TOKEN` in Vercel (note: `VITE_*` values are visible in the built JS — prefer typing the token at login for production).

## Enabling strict draft eligibility

When categories have enough approved items for your largest rooms:

```sql
UPDATE public.image_admin_settings SET enforcement_enabled = true WHERE id = 1;
```

Draft deck RPC filtering on `image_review_status = 'approved'` may still need a follow-up SQL patch when enforcement is on.

## Storage bucket (optional)

Create a public-read `game-images` bucket in Supabase Storage for uploaded WebP assets (`600×800`, 3:4). v1 admin flow accepts HTTPS URLs.