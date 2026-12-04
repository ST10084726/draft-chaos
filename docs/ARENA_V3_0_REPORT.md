# Arena 3.0 — Responsive Multiplayer Auction UI

## Summary

Responsive UI/UX redesign for the live auction arena. **No gameplay, Realtime, timer, or SQL changes.**

### Layout

| Players | Desktop (≥1024px) |
|--------|---------------------|
| 2 | Your squad · live auction · opponent (3-column) |
| 3–6 | Live auction centered (`max-w-4xl`), compact squad grid below (3 cols on laptop) |

| Mobile / tablet (&lt;1024px) |
|-------------------------------|
| Sticky budget header, bottom nav (**Auction · Squads · History**), sticky Bid/Pass on Auction tab, timer visible from Squads/History via header ring |

### Components

- `ArenaSquadPanel` — vertical (2p) or compact horizontal 5-slot thumbs (3–6p), gold locked squads, lime self border, connection hint, tap-to-expand modal
- Split notifications — ephemeral **status flash** (SOLD/SKIPPED/OUTBID) vs **ragebait lane**
- Outbid shake + `lose_bid` commentary; winning-bid glow; existing sold/item-enter animations retained

### Tests

- `tests/arenaV30.test.mjs` — layout helpers + source contracts
- `tests/arena.layout.spec.ts` — viewport overflow on public routes; optional `ARENA_E2E_CODE` for live arena

### Screenshots

Capture after deploy from a live 2p / 6p room at 1366×768 and 390×844 (not automated in CI without `ARENA_E2E_CODE`).

### Deployment

No new SQL. Merge to `main` → Vercel GitHub integration (`draft-chaos.vercel.app`).