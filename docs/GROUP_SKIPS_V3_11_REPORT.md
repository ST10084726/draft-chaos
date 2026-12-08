# Group shared skips V3.11 — report

## Root cause: incorrect shield consumption

V3.10 reintroduced per-player shield burn **on individual `pass_auction`**:

```sql
IF v_used_prot THEN
  UPDATE player_round_states SET protected_passes = GREATEST(0, protected_passes - 1) ...
```

That ran **whenever one player pressed Pass**, even while others were still bidding. V2.7 explicitly documented that **pass recording must not consume `protected_passes`**; only unanimous no-bid resolution should discard/skip. V2.8+ then conflated shields with voluntary passes again.

Players also saw shields drop because `used_protected_pass` was set from remaining `protected_passes` on each first pass per item.

## Corrected behaviour

| Action | Group skips | Money | Player state |
|--------|-------------|-------|----------------|
| One player Pass | unchanged | none | That player `passed` for this item |
| Win after others pass | unchanged | winner pays | award + next item |
| All incomplete passed, no bid, skips > 0 | −1 | none | item skipped |
| All incomplete passed, no bid, skips = 0 | unchanged | free $0 pick | force allocation + next item |

- **`protected_passes` column** remains in DB for history; gameplay ignores it.
- **`group_skips_remaining`** on `rounds` (0–2), reset to **2** in `start_auction_round`.
- Early close with **no bid** requires **`auction_unanimous_pass`** (every incomplete player has a pass row), not merely “no one can afford to bid”.

## SQL to run (after V3.10)

`scripts/SETUP_GROUP_SKIPS_V3_11.sql`  
or `supabase/migrations/20261208100000_group_skips_v311.sql`

Probe:

```sql
select public.gameplay_rules_version(), public.pass_rules_version(), public.arena_rules_version();
```

→ **v3.11**

## Files changed

- `scripts/SETUP_GROUP_SKIPS_V3_11.sql`, `supabase/migrations/20261208100000_group_skips_v311.sql`
- `src/lib/groupSkips.ts`, `src/components/game/GroupSkipsCounter.tsx`
- `src/components/game/AuctionBoard.tsx`, `ArenaSquadPanel.tsx`, `ArenaCompactOpponentCard.tsx`
- `src/lib/auctionStatus.ts`, `src/lib/gameTypes.ts`, `src/lib/soloDraft.ts`, `src/pages/SoloPage.tsx`, `src/pages/HowToPlayPage.tsx`
- `tests/groupSkipsV311.test.mjs`, `docs/GROUP_SKIPS_V3_11_REPORT.md`

## Deploy

**Not deployed** per request. Apply SQL, then ship frontend.

## Outstanding

- Live multiplayer acceptance matrix (2–8 players) still manual.
- In-progress rounds mid-migration: `group_skips_remaining` defaults to **2** on column add (may not match partial draft intent).