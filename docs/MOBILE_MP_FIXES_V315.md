# Mobile multiplayer fixes (V3.15)

## Root causes

| Report | Root cause |
|--------|------------|
| Blank squad images on mobile | `get_auction_state` omitted `image_verified` / `image_review_status`; `ItemImage` tried unapproved Wikimedia URLs; no referrer policy / timeout fallback; squad UI hid names on small screens |
| Cannot see squad | Mobile strip showed price-only thumbnails without names, budget, or fill count |
| Free pick not obvious | Generic toast copy; no persistent FREE badge or self banner with squad/budget |
| Auction stalls when player leaves | `auction_incomplete_players` counted disconnected players; heartbeats only in lobby; no server grace sweep |
| Slowness at 5–8 players | Unscoped Realtime on `auction_bids` / `auction_passes` plus 2.5s polling caused full `get_auction_state` on every event |

## Files changed (frontend)

- `src/components/ItemImage.tsx` — approved URL resolution, skeleton, initials, load cache, `no-referrer`
- `src/lib/imageLoadCache.ts`, `src/lib/preloadGameplayImages.ts`
- `src/hooks/useAuctionState.ts` — debounced refresh, scoped channels, 5s fallback poll
- `src/hooks/useRoomPresence.ts`, `src/components/game/GamePhaseRouter.tsx`
- `src/components/game/ArenaPersonalSquadStrip.tsx`, `ArenaSquadPanel.tsx`, `ArenaCompactOpponentCard.tsx`
- `src/components/game/AuctionBoard.tsx` — image props, preload, free-pick banner
- `src/lib/gameTypes.ts` — image metadata on auction views
- `src/hooks/useGameNotifications.ts` — optional TTL override

## Database (requires approval)

Run on Supabase **after review** (not auto-deployed):

1. `scripts/SETUP_MOBILE_MP_V315.sql`  
   or migration `supabase/migrations/20261208160000_mobile_mp_v315.sql`

### RPC / function changes

- `room_presence_grace_seconds()` → 18
- `apply_room_presence_stale(room_id)` — marks `is_connected = false` when `last_seen_at` is stale
- `auction_incomplete_players` — requires `is_connected = true` (after sweep)
- `auction_try_close_early`, `finalize_auction`, `place_auction_bid`, `pass_auction`, `get_auction_state` — call presence sweep
- `get_auction_state` — returns `image_verified`, `image_review_status` on current item and all squad picks

### Index

- `auction_passes_auction_room_player_idx` on `(auction_id, room_player_id)` — speeds pass lookups inside `auction_competitors_remaining` / unanimous pass checks

## Applying the migration

1. Open Supabase → SQL Editor.
2. Paste full contents of `SETUP_MOBILE_MP_V315.sql`.
3. Run once; confirm `SELECT gameplay_rules_version();` returns `v3.15`.
4. Deploy frontend build that includes this branch.

## Deployment (app only)

```bash
npm ci
npm run typecheck
npm run test:unit
npm run build
```

Host the `dist/` bundle per your usual pipeline. No production DB change until SQL is applied.

## Performance

**Before (code review baseline):** `useAuctionState` refreshed on every bid/pass row globally (~2.5s poll + unfiltered Realtime).

**After:** 120ms debounce, ignore bids/passes for other auctions, 5s safety poll; timer remains client-side from `ends_at`.

Measured RPC latencies under local/staging network are **environment-dependent** — capture before/after with Playwright or browser devtools once staging has V3.15 SQL.

Targets (staging): bid/pass p95 &lt; 500ms; peer update &lt; 1s.

## Automated tests

```bash
npm run test:unit
# includes tests/mobileMpV315.test.mjs
```

Full Playwright matrix (2–8 players, mobile viewports, disconnect scenarios) is **not** fully automated in this drop — see `tests/multiplayer.rooms.spec.ts` / `draft.gameplay.spec.ts` as starting points.

## Physical mobile verification still recommended

- Wikimedia loads on real iOS Safari / Android Chrome
- Background tab heartbeat + 18s grace during live auction
- Slow 3G image preload behaviour

## Restrictions preserved

$20 budget, 5 slots, $1 start bid, 2 group skips, RLS unchanged, no reaction UI, approved images not downgraded in SQL.