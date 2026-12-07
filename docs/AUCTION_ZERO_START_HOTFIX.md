# Auction zero-start hotfix (V2.8.1)

## Root cause

`open_next_auction` (V2.8) inserts `starting_price = 0`, but the original `live_auction` schema still had:

```sql
starting_price integer NOT NULL CHECK (starting_price BETWEEN 1 AND 5)
```

PostgreSQL **23514** on `start_live_auction` → `start_auction_round` → `open_next_auction`.

Secondary: `auction_bids.amount CHECK (amount >= 1)` would block a **$0 opening bid** row.

## Fix (run in Supabase SQL Editor)

**File (latest idempotent reconcile):** [`scripts/SETUP_AUCTION_ZERO_START_V2_8_2.sql`](../scripts/SETUP_AUCTION_ZERO_START_V2_8_2.sql)

After apply: `select gameplay_rules_version();` → **`v2.8.2`**

Production manual constraint change is equivalent to step 1 of that script; V2.8.2 is safe to run again.

## Frontend (same deploy)

- RPC errors logged via `logSupabaseRpcError('start_live_auction', …)` + lobby `console.error`
- `AUCTION_SCHEMA_MISMATCH` user hint if a CHECK error still occurs
- Bid stepper min **$0** when no bid on item

## Verify

1. Lobby → **Start Game** (2+ players) — must not 400.
2. First lot shows **$0** / waiting for first bid.
3. Bid **$0** or **$1+**; timer resets on accept.