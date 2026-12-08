# Premium mobile-first auction UI — V3.13

## Root cause of layout problems

| Issue | Cause |
|--------|--------|
| **Duplicate headers / sound / menu** | Global `Navbar` (sticky, z-40) stacked with `AuctionBoard` mobile header — two Draft Chaos brands, `MuteButton` + unlock-only Volume, two overflow menus. |
| **Group skips shown twice** | Counter in sticky squad header **and** inside live-pick card (`center`, `lg:hidden`). |
| **Item name hidden / overlap** | Tall **sticky** header (5× aspect-square squad + skips) scrolled over auction content; item title lived inside bordered `center` below fold; duplicate title blocks. |
| **Bid controls off-screen** | Live card + duplicated bid panel inside scroll; **fixed** bottom tab bar without flex `100dvh` shell — content height exceeded viewport on 568–667px heights. |
| **Excess vertical space** | Mobile reused desktop `center` card (padding, border, image-before-name column) instead of a dedicated stack. |

## Redesign summary

1. **One app header** — mobile auction hides global `Navbar` via `arenaChrome`; arena header has logo, `MuteButton`, menu (leave arena).
2. **Dedicated vertical stack** — category/progress/timer → budget + **single** group skips → squad strip → opponents → name → image → price/leader → **docked** bid/pass → tab nav.
3. **`100dvh` flex column** — scrollable middle; bid dock + nav are shrink-0 (not overlapping fixed layers).
4. **Squad strip** — `clamp(3rem, 14vw, 3.75rem)` slots, prices on thumbnails.
5. **Opponents** — wrapped row (2–4 players) or horizontal scroll (5–8).
6. **Bid UX** — compact selector; **Bid $N** label; 44px touch targets.

No gameplay, SQL, or RPC changes.

## Files modified

- `src/components/game/AuctionBoard.tsx`
- `src/components/game/ArenaPersonalSquadStrip.tsx` (new)
- `src/components/game/ArenaMobileOpponentStrip.tsx` (new)
- `src/components/game/BidAmountSelector.tsx`
- `src/components/game/ArenaOpponentBudgetChip.tsx`
- `src/lib/arenaChrome.ts` (new)
- `src/App.tsx`
- `src/pages/LobbyPage.tsx`
- `tests/arenaMobileV313.test.mjs` (new)

## Screenshots

Not captured in CI — verify manually at 320×568 … 430×932 in Safari/Chrome (toolbar expand/collapse).

## Deploy

**Not deployed** (per request).

## V3.13.1 viewport refinement (not deployed)

### Root cause: black gap below bottom nav

The mobile shell used `h-[100dvh]` **inside** `App` → `main.flex-1` → `LobbyPage` with `min-h-screen`, while the **document** could still scroll (`html/body` not locked). Scrolling the page moved past the 100dvh shell into empty `flex-1` space — appearing as a large black area under the tab bar. The auction tab also used `overflow-y-auto` on the whole middle column, encouraging page-level scroll instead of shrinking the item image.

### Fix

- `html.arena-mobile-chrome` CSS locks `html`, `body`, `#root`, and `main` to a single flex column with `overflow: hidden`.
- Mobile arena uses `flex-1` + `grid-rows-[auto_1fr_auto_auto]` (header | content | bid | nav) — **no nested `100dvh`**.
- Auction tab: `min-h-0` flex column; image area `flex-1`; price row fixed above bid dock; squads tab alone scrolls.
- Compact header timer (`CountdownRing` `size="compact"`), 40–48px squad slots, single-line opponent chips.

## Outstanding

- Capture before/after auction screenshots in a live room (local dev at :5180 verified app boot; auction needs multiplayer session).
- Optional Playwright `document.documentElement.scrollHeight === innerHeight` assert when `arena-mobile-chrome` is active.