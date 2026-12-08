# P0 image rendering regression (post V3.15)

## Root cause

Commit **`d1cac19`** (Mobile MP V3.15) changed `ItemImage` to use `resolveGameImageUrl` plus a session-wide failed-URL cache and an **initials overlay during the loading skeleton**.

Production URLs for characters such as **Gon Freecss** and **Yusuke Urameshi** remain valid in `category_items` (`image_review_status = approved`, HTTP 200 from AniList). The regression was client-side:

1. **`isImageUrlFailed`** — one failed or timed-out load marked the URL failed for the whole session, so `resolveGameImageUrl` was never attempted again on other cards.
2. **Initials during skeleton** — while `opacity-0` waited for `onLoad`, initials sat on top, so gameplay looked like a permanent placeholder (worse on cache hits where `onLoad` can be flaky in Strict Mode).
3. **Strict approval gate** — when review metadata was missing on a payload, `resolveCatalogImage` could skip an otherwise valid legacy `image_url` (fixed via `canUseCategoryItemImageUrl`).

## Fix

- `canUseCategoryItemImageUrl` / updated `resolveCatalogImage` — approved, verified, storage-hosted, or **legacy missing metadata** URLs; block `rejected` / `excluded`; block unverified `pending`.
- `ItemImage` — removed failed-url pre-block; initials only when failed or no URL; `img.complete` / `naturalWidth` sync; clear failure on identity change; optional `imageVersion` cache-bust.
- `preloadGameplayImages` — no longer skips URLs solely because another card failed.

## SQL

None required for this hotfix (V3.15 `get_auction_state` already returns `image_url` + review fields).

Optional later: add `image_version` to auction/squad JSON for cache busting after admin swaps.

## Deploy

```bash
npm run typecheck
npm run test:unit
npm run build
```

Push to `main` when ready (not auto-deployed from this pass).

## Verify

Multiplayer: auction item + squad slots show real art (`naturalWidth > 0` in devtools). Examples: Gon Freecss, Yusuke Urameshi (`anime-characters`).