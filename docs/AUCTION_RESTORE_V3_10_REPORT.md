# Auction restore V3.10 — report

## Root cause: passing regression

| Symptom | Cause (introduced in) |
|--------|------------------------|
| Pass disabled when broke | `get_auction_state` set `can_pass` only when live status ≠ `cannot_afford` (V2.8 / V2.9) |
| Shields consumed twice / non-idempotent pass | V2.8 `pass_auction` decremented `protected_passes` before deduping duplicate pass rows |
| Auctions stuck until timer | Early close did not treat **cannot afford min bid** as “out of bidding” |
| `$0` first bids / random-feel starts | V2.8+ `open_next_auction` + `auction_min_next_bid` allowed `starting_price = 0` and min bid `0` |
| `no_passes` as live status | `auction_player_live_status` surfaced shield exhaustion as a bidding status |
| UI hid Pass entirely | `AuctionBoard` replaced bid/pass with a full-width “Cannot afford” panel when `cannot_afford_next_bid` |

Reference behaviour (shields vs pass, free allocation, early close) aligns with [Draft for 20](https://www.draftfor20.com/) while keeping Draft Chaos’s shared 2–8 player auction.

## Restored behaviour (V3.10)

### Pass & shields

- Any non-full, non-leading, not-yet-passed player may **Pass** (budget and shields do not gate the button).
- Two **protected** passes per draft; pass recording is **idempotent** (double-click / duplicate RPC does not double-decrement).
- Auto-pass from insufficient funds does **not** consume manual pass protections (shield decrement only on first protected manual pass insert).
- Shield count is shown separately (`PassShields`); live status no longer uses `no_passes`.

### Auction resolution

- `auction_try_close_early` closes when there is a valid high bidder and no remaining competitor who has not passed **and** can afford `min_next_bid`, or when everyone eligible is out and free/skip rules apply (existing V2.7+ allocation paths preserved in migration).
- New auctions: **starting price $1**, first bid **$1**, increments **+$1**; free allocations remain **$0**.
- Historical rows with `starting_price = 0` and historical **`auction_bids.amount = 0`** are not rewritten.
- Table check stays `amount >= 0`; **`place_auction_bid`** rejects `amount < 1` for all new bids.

### Client

- **STARTING BID $1** until first bid; then **CURRENT BID $X**; leader shown only after a valid bid.
- Cannot afford: compact message, bid controls disabled, **Pass still enabled** when `can_pass`.
- Mobile: compact header (logo, sound, menu, category/pick, timer, budget), personal squad strip with prices + shields, horizontal **opponent budget strip** on the Auction tab.
- Desktop: three-column layout unchanged.

## Required SQL (apply in Supabase after V2.9)

Run **one** of:

- `scripts/SETUP_AUCTION_RESTORE_V3_10.sql`
- `supabase/migrations/20261207170000_auction_restore_v310.sql`

Probe: `select public.gameplay_rules_version(), public.pass_rules_version(), public.arena_rules_version();` → expect **v3.10**.

**Do not** reset or reseed production data.

## Files changed (this restore)

| Area | Files |
|------|--------|
| Backend | `scripts/SETUP_AUCTION_RESTORE_V3_10.sql`, `supabase/migrations/20261207170000_auction_restore_v310.sql` |
| Client rules | `src/lib/auctionFeasibility.ts`, `src/lib/auctionStatus.ts` |
| Arena UI | `src/components/game/AuctionBoard.tsx`, `src/components/game/ArenaOpponentBudgetChip.tsx` (new) |
| Tests | `tests/auctionFeasibility.test.mjs`, `tests/auctionRestoreV310.test.mjs` (new) |
| Docs | `docs/AUCTION_RESTORE_V3_10_REPORT.md` |

## Automated verification (local)

| Command | Result |
|---------|--------|
| `npm run typecheck` | Pass |
| `npm run lint` | Pass |
| `npm run test:unit` | Pass |
| `npm run build` | Pass |

## Manual / multiplayer test matrix

**Not run in this session** (requires live Supabase with V3.10 SQL + multi-browser). Recommended before deploy:

1. All pass (with / without shields), mixed shields, single bidder + passes, $0 budgets, full squads, simultaneous bid/pass, timer edge, refresh/reconnect, duplicate pass RPC, free pick $0, $1 starts, budget strip updates, squad thumbnails, full draft completion.
2. Viewports: mobile 320×568 … 412×915; desktop 1366×768 … 1920×1080.

## Screenshots

Not captured here. After applying SQL locally, screenshot mobile Auction tab (header + opponent strip + bidding) and desktop three-column arena for the deliverable set.

## Outstanding issues

1. **SQL must be applied** on the target Supabase project; frontend alone will not fix pass/`can_pass` or $1 starts.
2. Full **2–8 player** scenario suite and Playwright e2e (`npm run test:e2e`) still recommended.
3. If squad thumbnails remain blank after V3.10, verify `get_auction_state` pick `image_url` and catalog URLs; `ItemImage` + registry already used on arena slots—likely stale/null `image_url` from RPC for specific allocations (investigate per pick in network tab).
4. **Not deployed** per request.

## Deploy note

Ship frontend + run V3.10 migration together. Older production without migration will still expose V2.9 `can_pass` rules and $0 starts.