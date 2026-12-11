# Multiplayer sync + concurrent bidding (V3.16)

## Problems

1. **Lag at 6+ players** — every bid/pass triggered broad Realtime refreshes (including other rooms’ bids when local auction id was unset).
2. **Simultaneous submits** — two players bidding the same minimum: one wins, the other saw a generic error and could stay on a stale min bid.
3. **Players on different lots** — concurrent `finalize` / `open_next_auction` could raise `AUCTION_ALREADY_OPEN`, and clients sometimes rejected newer state when only `ends_at` was compared.

## Fixes

### Database (`SETUP_MP_SYNC_V316.sql`)

- `open_next_auction` is **idempotent**: if a lot is already open, return `get_auction_state` (no error).
- `place_auction_bid` locks the round row, re-checks min bid under lock, raises **`OUTBID`** when another bid landed first.
- `get_auction_state` returns **`state_version`** for ordered client sync.
- Indexes on `auction_bids (auction_id, room_player_id)` and `auctions (round_id, sequence_index DESC)`.

### Frontend

- Richer `shouldAcceptAuctionState` (sequence, status, bid, version, passes).
- Single-flight `get_auction_state` + forced resync after bid/pass errors and on tab focus / reconnect.
- Ignore Realtime bid/pass events unless they match the **current** auction id.
- Debounce 180ms, poll 6s safety net.

## Apply

1. Supabase SQL Editor → run **`scripts/SETUP_MP_SYNC_V316.sql`**.
2. Confirm: `SELECT gameplay_rules_version();` → `v3.16`.
3. Deploy frontend build that includes this branch.

## Verify

- 6 players: simultaneous $1 open bids → one leader, others see “Someone bid first” and updated min.
- All clients show the **same item name / sequence** within ~1s of a sale.
- Tab background → foreground resyncs without stuck previous lot.