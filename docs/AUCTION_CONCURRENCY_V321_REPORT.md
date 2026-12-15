# Draft Chaos — P0 Name Truncation + Auction Concurrency (V3.21)

## 1. Confirmed root cause — server timeouts

Concurrent bids held `auctions` + `rounds` `FOR UPDATE` while `place_auction_bid` also ran `apply_room_presence_stale` → `sync_auction_connection_pause` (extra `rooms`/`auctions` locks) and then built a full `get_auction_state` (which ran presence/pause **again**). Rival bids waited past the client soft timeout; the winning insert often committed anyway, so Realtime showed “You’re winning” while reconcile still painted “Server took too long.”

## 2. Confirmed cause — auction stuck at 0s

`finalize_auction` effect depended on `clockOffsetMs`. Every refresh updated the offset → effect re-armed → every client hammered finalize on a still-`open` past-`ends_at` lot under the same locks → `FINALIZE_TIMEOUT` / no advance → UI clamped at 0s.

## 3. Files modified

- `src/components/game/AuctionBoard.tsx` — wrap full item names; hide timeout while leading; Finalising banner
- `src/components/game/ArenaSquadPanel.tsx` — wrap pick names
- `src/hooks/useAuctionState.ts` — reconcile vs applied bids; finalize backoff; less refresh while pending
- `scripts/SETUP_AUCTION_CONCURRENCY_V321.sql` (+ Database/Scripts + supabase/migrations mirrors)
- `tests/auctionConcurrencyV321.test.mjs`
- `docs/AUCTION_CONCURRENCY_V321_REPORT.md`

## 4. RPC changes

| RPC | Change |
|-----|--------|
| `place_auction_bid` | No presence/pause inside lock; shorter statement/lock timeouts |
| `pass_auction` | Same |
| `get_auction_state` | Read-only (no presence/pause writes) |
| `auction_try_close_early` | No presence re-entry |
| `finalize_auction` | Presence once + single-flight claim before award |
| `open_next_auction` | Explicit presence + pause (settlement path only) |
| `heartbeat` / `mark_disconnected` | Still drive pause sync |

## 5. Required SQL / indexes (manual)

Apply: `scripts/SETUP_AUCTION_CONCURRENCY_V321.sql`

Indexes:

- `auctions_room_status_seq_idx`
- `auctions_open_ends_at_idx`
- `room_players_room_user_active_idx`

## 6. Before / after performance

| Metric | Before (observed prod) | After (expected / not live-measured here) |
|--------|------------------------|-------------------------------------------|
| Bid under 3-way contention | Client soft-timeout ~10s while DB waited on locks | Critical section no longer runs pause+heavy read under bid locks |
| Sticky “Server took too long” after win | Confirmed | Cleared when state shows leading / bid applied |
| Timer at 0s | Finalize thrash | Single-flight + backoff; Finalising UI |

**Live p95 targets (500ms bid / 1s realtime / 1s settle) were not measured in this environment** — requires SQL applied + multi-browser room. Unit contract tests pass.

## 7. Concurrent multiplayer tests

Automated: `tests/auctionConcurrencyV321.test.mjs` (SQL/FE contracts).

Playwright 2–8 player matrix: **not run** (needs safe env + V321 SQL). Recommended after apply.

## 8. Responsive name fix

- Removed `line-clamp-2` / ellipsis on desktop auction title.
- `break-words` + `clamp()` typography; narrower image column on desktop.
- Mobile title already untruncated; leader name wraps.
- Squad pick names wrap in expanded panel.

Screenshots: capture after deploy at resized desktop + mobile with “Final Form Frieza”.

## 9. Remaining blockers

1. Manual apply of V321 SQL on Supabase.
2. Live concurrency + latency measurements after apply.
3. Frontend deploy (not auto-deployed from this pass).
4. Optional: lean bid ACK payload (further latency cut) if p95 still high after V321.

## 10. Deployment instructions

1. Apply `scripts/SETUP_AUCTION_CONCURRENCY_V321.sql` in Supabase SQL Editor.
2. Deploy frontend build with name + reconcile + finalize changes.
3. Smoke: 3-player simultaneous bids; long name at narrow desktop width; let timer hit 0 once.
4. Do not increase client timeouts as the primary fix.
