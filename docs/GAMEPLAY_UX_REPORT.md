# Gameplay UX Improvement Phase — Implementation Report

## Root causes identified

| Issue | Root cause |
| --- | --- |
| Random $1–$5 starting prices | `open_next_auction` used `v_start := 1 + floor(random() * 5)` (V2.1/V2.2), so `get_auction_state` exposed `next_bid = starting_price` before any bid. |
| No custom bids | `place_auction_bid` required `p_amount = current + 1` exactly (`INVALID_BID` otherwise); UI only called `bid()` with `auction.next_bid`. |
| Stale auction UI during bids | `useAuctionState` skipped Realtime/poll refresh while `pendingRef` was true, so competing bids arrived late. |
| Commentary clutter | `chaosCommentary`, bidding-war hooks, and ragebait lane in `AuctionBoard.tsx`. |
| Protected pass vs affordability | All passes wrote `auction_passes`; affordability was indistinguishable from voluntary pass in the UI. |

## Gameplay changes (V2.8 SQL)

- **$0 starts**: `starting_price = 0`, `display_price = 0`, first legal paid bid **$1**.
- **Flexible bids**: `p_amount >= min_next` and `<= budget` (not only minimum increment).
- **`auction_min_next_bid` / `auction_player_live_status`** helpers.
- **Pass**: voluntary pass consumes `protected_passes` when available; `used_protected_pass` on `auction_passes`.
- **Affordability**: `cannot_afford` status; no auto-insert into `auction_passes`; `can_pass` false when cannot afford.
- **`resolve_no_bid_auction`**: skip when everyone opted out with protected pass; $0 assign among `protected_passes = 0`; legacy “all still protected” skip with shield burn.

**Apply in production (Supabase SQL Editor):**

1. `scripts/SETUP_GAMEPLAY_UX_V2_8.sql` (mirror of `supabase/migrations/20261207120000_gameplay_ux_v28.sql`)
2. Verify: `select gameplay_rules_version();` → `v2.8`

## UI changes

- **Bid stepper** (`BidAmountSelector`): − / amount / +, **Bid** + **Pass**, “Submitting bid…”.
- **Desktop**: fixed **You | Live auction | Opponent rail** (`arena-three-column`).
- **Opponent cards** with live `auction_status`, expandable squads.
- **Removed**: ragebait lane, bidding-war banners, commentary menu, chaos captions on outcomes.
- **Kept**: short status flash (sold, skipped, free pick, outbid), reactions, timer, branding.

## Files modified (main)

| Area | Paths |
| --- | --- |
| SQL | `supabase/migrations/20261207120000_gameplay_ux_v28.sql`, `scripts/SETUP_GAMEPLAY_UX_V2_8.sql` |
| Arena UI | `src/components/game/AuctionBoard.tsx`, `BidAmountSelector.tsx`, `ArenaOpponentCard.tsx` |
| State | `src/hooks/useAuctionState.ts`, `src/lib/gameTypes.ts`, `src/lib/auctionFeasibility.ts`, `src/lib/auctionStatus.ts` |
| Tests | `tests/auctionFeasibility.test.mjs`, `tests/arenaV30.test.mjs` |
| Docs | `docs/GAMEPLAY_UX_REPORT.md` |

## Test results

Run locally after pulling:

```bash
npm run typecheck
npm run test:unit
```

Automated **multiplayer** latency matrices (2–6 players, 100/300/1000ms) require applied V2.8 SQL plus multi-client Playwright/manual rooms — **not executed in CI without live Supabase**.

## Deployment

1. **Supabase**: run `SETUP_GAMEPLAY_UX_V2_8.sql` on production.
2. **Vercel**: redeploy frontend after merge (`npm run build` must pass). Backend RPCs are on Supabase only.
3. **Optional**: `npm run backend:check` (expects `gameplay_rules_version` = `v2.8` once SQL is applied).

## Remaining issues / follow-up

- Live six-player simultaneous bidding under artificial latency not regression-tested in this pass.
- Mobile “opponents bottom sheet” is partially covered by **Squads** tab + sticky bid bar; dedicated sheet can be added if testers want one-tap status without leaving auction.
- Existing open auctions mid-migration keep old `starting_price` until the next item opens.

## Before / after

- **Before**: random $1–$5 start, single “Bid $X” button, auction-above-grid for 3–6p, ragebait lane.
- **After**: $0 + “Waiting for first bid”, stepper bids, 3-column desktop, opponent status chips, functional toasts only.