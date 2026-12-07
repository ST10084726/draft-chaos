# Multiplayer UX, Mobile & Ranking — V2.9 Report

**Date:** 2025-12-07  
**Scope:** Adaptive desktop arena, competition session ranking, mobile auction layout, live statuses, recap images.  
**Deploy:** Not pushed/deployed from this pass — verify locally and apply SQL before production.

---

## Root causes (confirmed)

| Issue | Root cause | Fix |
|--------|------------|-----|
| Unequal ranks for equal session scores | `SessionLeaderboard` used `index + 1`; `FinalResults` only highlighted `leaderboard[0]` | `competitionRanksByScore` + joint-winner UI |
| Hidden tie-break on round placements | `computePlacements` sorted tied votes by `moneySpent` | Sort by votes/placement only (prior turn) |
| Opponent squads hidden in dropdowns | `ArenaOpponentCard` chevron expansions | `ArenaCompactOpponentCard` + `ArenaSquadDetailModal` on click |
| Mobile overlap / hidden item name | Fixed bid bar + image-first layout | In-flow bid controls, name above image, `dvh`-scaled image, timer in sticky header |
| Recap blank thumbnails | `renderDraftRecap` resolved images without `category_item_id` / approved catalog | Pass `itemId` into `resolveGameImageUrl` in recap pipeline |
| Stale / incomplete “outbid” | Server status had no `has_bid_this_auction`; client inferred only when field present | **SQL V2.9** adds `has_bid_this_auction` + `outbid` in `auction_player_live_status` |

**Not changed:** Zero-start bidding, pass protection rules, points formulas, catalog/approved images.

**Leaderboard API order:** `get_post_draft_state` still returns `ORDER BY score DESC, joined_at` for stable listing only — **display rank** is computed on the client (and round placements in SQL unchanged).

---

## Files modified / added

### Frontend
- `src/components/game/AuctionBoard.tsx` — adaptive desktop, mobile layout, no History tab
- `src/components/game/ArenaCompactOpponentCard.tsx` — **new** compact opponent cards
- `src/components/game/SessionLeaderboard.tsx` — competition ranks
- `src/components/game/FinalResults.tsx` — joint winners, recap `itemId` on lineup thumbs
- `src/components/game/RoundResults.tsx` — joint-winner headline copy
- `src/lib/arenaLayout.ts` — layout modes (`duel` / `sidebar` / `grid` / `dense`)
- `src/lib/sessionRanking.ts` — **new** ranking helpers
- `src/lib/auctionStatus.ts` — status normalization + outbid when `has_bid_this_auction`
- `src/lib/draftRecap.ts` — `category_item_id` on recap picks
- `src/lib/scoring.ts` — removed money-spent sort tie-break (earlier in branch)
- `src/lib/gameTypes.ts` — `has_bid_this_auction?` on player strip (earlier)

### Tests
- `tests/sessionRanking.test.mjs` — **new**
- `tests/arenaV30.test.mjs` — no History tab, compact cards

### Database (manual apply)
- `scripts/SETUP_ARENA_UX_V2_9.sql`
- `supabase/migrations/20261207153000_arena_ux_v29.sql` (mirror)

---

## Desktop layout

| Players | Layout (`data-arena-layout`) | Opponents |
|--------|------------------------------|-----------|
| 2 | `duel` | Full vertical squad panel (no dropdown) |
| 3–4 | `sidebar` | Compact cards, single column |
| 5–6 | `grid` | Compact cards, 2-column grid (xl) |
| 7–8 | `dense` | Compact cards, 2–3 column grid |

Your squad stays fixed left; auction center sticky; click opponent card opens detail modal without pausing the auction.

---

## Mobile layout

- Tabs: **Auction** | **Squads** only.
- Sticky header: budget, timer (all tabs), 5-slot thumb strip.
- Auction tab: item name above image, scaled image, live status list, in-flow bid/pass (no overlapping fixed bid bar).
- Squads tab: your squad first, then opponent compact cards.

---

## Ranking behaviour

Example scores `300,300,200,200,150,100,100,50` → ranks `1,1,3,3,5,6,6,8`.

- Single leader → “Overall winner”
- Multiple rank-1 → “Joint winners”
- All tied → “Complete draw” (session headline helper)

---

## Live status sync

- Realtime: `auctions`, `auction_bids`, `auction_passes`, `draft_picks`, `rounds` → `refresh()` (unchanged hook).
- **After V2.9 SQL:** server returns `has_bid_this_auction` and `auction_status: outbid` when appropriate.
- **Before SQL:** client can still infer outbid from `has_bid_this_auction` when present; otherwise falls back to server `auction_status`.

---

## Automated verification

| Check | Result |
|-------|--------|
| `npm run typecheck` | Pass |
| `npm run lint` | Pass (1 pre-existing admin warning) |
| `npm run test:unit` | **162/162** pass |
| `npm run build` | Pass |
| Playwright / multi-client live | **Not run** in this environment |
| Layout screenshots | **Not captured** — verify in browser at listed breakpoints |

---

## Apply order (production Supabase)

1. `SETUP_AUCTION_ZERO_START_V2_8_2.sql` (if not already)
2. **`SETUP_ARENA_UX_V2_9.sql`** — live status + `get_auction_state` v2.9

---

## Remaining blockers / limitations

1. **V2.9 SQL must be applied** for authoritative server-side `outbid` and `has_bid_this_auction` on all clients.
2. **Manual QA** still required: 2/3/4/6/8-player rooms, mobile Safari chrome, simultaneous bids, reconnect, recap export on device.
3. **Screenshots** for acceptance should be taken after deploy to staging or local production build.
4. `ArenaOpponentCard.tsx` remains in the repo but is unused — safe to delete in a cleanup PR.

---

## Suggested QA checklist

- [ ] 2-player duel flanks
- [ ] 8-player dense grid + modal squads
- [ ] Mobile 390×844 — name, timer, bid, controls visible without scroll fight
- [ ] Tab switch during open auction — timer/state unchanged
- [ ] Session tie → joint winners on Final + leaderboard ranks
- [ ] Recap PNG — all five slots show catalog images