# Live Auction Redesign

Branch: `feature/live-auction-redesign`

## What changed
- Multiplayer default is a **shared live auction** (not buy/skip drafting).
- Host starts → **Choose Category** or **Spin Wheel** → auction loop → reveal → vote → results.
- Solo Practice still uses local buy/skip; visual language matched.
- Additive SQL only — prior draft tables remain.

## Locked rules
- Budget $20, 5 picks, start price $1–$5, bid step $1, 10s timer (extend to ≥3s on late bids).
- Default 1 round, 2–8 players (room max still configurable).
- Wins write into `draft_picks` + `player_round_states` so reveal/voting reuse M5.

## Migration (manual)
1. Open Supabase SQL Editor.
2. Run `scripts/SETUP_LIVE_AUCTION.sql` (same as `supabase/migrations/20261127160000_live_auction.sql`).
3. Confirm with `npm run backend:check` — auction RPCs/tables should report `exists` / `ok`.

### Free-tier timer note
There is **no `pg_cron`**. Auction close is **idempotent** via `finalize_auction` — any connected client (or host) calls it when `now() >= ends_at`. Refresh mid-auction still recovers.

## Manual checklist
- [ ] 2 players: bid war, pass while not leading, timeout award
- [ ] 3 players: pass-all skip, budget / feasibility block
- [ ] Up to 8 players: shared lot sync, spectator after 5/5
- [ ] Refresh mid-auction reconnects to same open lot
- [ ] Endgame autofill when catalog runs thin
- [ ] Vote draw + Play Again → lobby

## Deploy (not automatic)
1. Merge `feature/live-auction-redesign` when ready.
2. Apply SQL on the target Supabase project.
3. Set Vercel env (`VITE_SUPABASE_URL`, `VITE_SUPABASE_ANON_KEY`).
4. Deploy preview/production intentionally — this branch does not auto-ship.
