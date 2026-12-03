# Gameplay Stability V2.6

## Root cause — Solo $12 / $10 “insufficient funds”

Solo (and legacy draft buy checks) used **remaining-slot feasibility reservation** in `canBuyCard` (`FEASIBILITY_BLOCK`): after paying `$10` from `$12`, leftover `$2` could not cover the cheapest remaining cards needed to finish five slots. Raw balance was fine (`12 >= 10`); the reserve blocked the buy. Users often paraphrase that as “insufficient funds.”

Arena multiplayer already defaults to **bid-to-zero** (no reserve) unless Advanced → Keep a reserve is enabled. There is no separate “Battle” mode — live multiplayer is The Arena.

## Fixes

- Shared affordability helpers (`src/lib/affordability.ts`): `price <= balance`, integer dollars only.
- Solo / draft: remove money reservation on buy; free `$0` auto-fills when broke.
- Auction client helpers aligned with bid-to-zero + optional `keepReserve`.
- Voting: self-votes allowed; 30s deadline enforced server-side; changeable UPSERT; Final Showdown UI; 6-player grid; results show totals / % / abstentions / no-votes.
- Category start: require `players × 5` **items and unique families**.
- SQL: `scripts/SETUP_GAMEPLAY_STABILITY_V2_6.sql` (apply manually before merging DB-dependent prod).

## Preview

- Branch: `feature/gameplay-stability-v2.6` @ `6745737`
- Preview: https://project-9fci2tbuj-syuren187-4330.vercel.app
- Production (`main` / draft-chaos.vercel.app): **not updated** — waiting on SQL confirmation

## Apply order

1. Confirm Arena V2.4 + Categories V2.5 already applied.
2. Run `scripts/SETUP_GAMEPLAY_STABILITY_V2_6.sql` in Supabase SQL Editor.
3. `npm run backend:check` → `ready_for_gameplay_v26: true`.
4. Merge `feature/gameplay-stability-v2.6` → `main` and deploy.

## Rollback

Tag: `rollback-pre-gameplay-v26` (`b255b2e`).
