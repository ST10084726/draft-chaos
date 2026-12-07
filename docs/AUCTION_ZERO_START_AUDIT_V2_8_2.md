# Auction zero-start audit (V2.8.2)

## Production incident (resolved)

| Item | Detail |
| --- | --- |
| Symptom | `start_live_auction` → 400, Postgres **23514** |
| Cause | `auctions.starting_price CHECK (1..5)` vs V2.8 `open_next_auction` inserting **0** |
| Manual fix | `auctions_starting_price_check` relaxed to **0..5** |
| Canonical SQL | `scripts/SETUP_AUCTION_ZERO_START_V2_8_2.sql` (idempotent reconcile) |

Verify after optional apply: `select gameplay_rules_version();` → `v2.8.2`

## Bidding logic audit

| Area | Status | Notes |
| --- | --- | --- |
| **New auction start** | OK with V2.8 + constraint fix | V2.8.2 trigger `auctions_enforce_zero_start_ins` forces `starting_price = 0` on INSERT |
| **Min next bid (SQL)** | OK after V2.8.1/2 | `auction_min_next_bid`: NULL current → **0**, else current+1 |
| **Min next bid (TS)** | OK | `auctionFeasibility.nextBidAmount` matches SQL |
| **Negative bids** | Blocked | RPC `p_amount < 0` → `INVALID_BID`; DB `amount >= 0` |
| **Over budget** | Blocked | `INSUFFICIENT_FUNDS` + frontend clamp |
| **$0 opening bid** | Allowed | First bid on item may be 0; `auction_can_afford_bid` skipped when amount = 0 |
| **Auto pass (cannot afford)** | OK (V2.8) | `cannot_afford` status; no `auction_passes` row; protected passes untouched |
| **Free allocation** | OK (V2.7–V2.9) | `assign_auction_item(..., 0, 'forced')`; never charges catalog price on forced |
| **Simultaneous bids** | Server-authoritative | `FOR UPDATE` on auction row; loser gets `INVALID_BID` / stale state refresh |
| **Return to lobby / replay** | OK (V2.4) | `return_to_lobby` + `start_live_auction` next `round_number`; not retested live here |
| **Solo** | N/A auction table | Uses deck prices + protected skips; not `auctions` inserts |
| **Battle** | Same as multiplayer | Shared `affordability.ts`; room auction RPCs |
| **Legacy scripts** | Informational only | `SETUP_LIVE_AUCTION.sql` still documents 1..5; **do not re-run** whole file |

## Outdated assumptions removed in repo (not historical migrations)

- Frontend no longer assumes random $1–$5 start or min-first-bid $1 only.
- Historical migration files under `supabase/migrations/202611*` unchanged by design.

## Remaining issues (before further deploy)

1. **Production may lack V2.8.1 bid constraints** — If only `starting_price` was patched, `$0` **bid rows** can still fail until `auction_bids_amount_check` allows `>= 0`. V2.8.2 applies this idempotently.
2. **`auction_min_next_bid` in DB** — If production still has V2.8 body (min **1** when no bid), UI (min **0**) can disagree until V2.8.2 SQL is applied. Game can work if players bid ≥ $1.
3. **Live 6-player / latency matrix** — Covered by unit tests only; not re-run in this pass.
4. **No Vercel deploy required** for V2.8.2 unless you want the migration file in git only; gameplay frontend already on `709299b`.

## Recommended operator action

1. Optional but recommended: run `SETUP_AUCTION_ZERO_START_V2_8_2.sql` in Supabase (safe if constraint already fixed).
2. **Do not** redeploy frontend unless you pull new commits from this audit.
3. Smoke: Start Game → $0 lot → bid 0 or 1+ → Return to lobby → Start Game again.