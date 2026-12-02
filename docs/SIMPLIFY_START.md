# Simplify Start Game

## Required SQL (run in Supabase SQL Editor)

After `SETUP_LIVE_AUCTION.sql` is applied, run:

**`scripts/SETUP_SIMPLIFY_START.sql`**

This adds `start_live_auction` and updates `start_game` so:

- Ready-up is **not** required
- Start needs ≥2 **connected** players + host
- Modes: `random` | `choose` | `wheel`
- Random/Choose → shared auction immediately
- Wheel → wheel phase (client auto-spins) → auction
- Duplicate Start is idempotent if already past lobby

Then: `npm run backend:check` — expect `start_live_auction.exists: true`.
