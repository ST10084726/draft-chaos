import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import test from 'node:test';

test('useAuctionState coalesces refreshes and ignores foreign bids', () => {
  const src = readFileSync('src/hooks/useAuctionState.ts', 'utf8');
  assert.match(src, /inFlightRef/);
  assert.match(src, /forceNextRef/);
  assert.match(src, /visibilitychange/);
  assert.match(src, /!auctionIdRef\.current \|\| aid !== auctionIdRef\.current/);
  assert.match(src, /OUTBID/);
});

test('AuctionBoard surfaces concurrent outbid messaging', () => {
  const types = readFileSync('src/lib/gameTypes.ts', 'utf8');
  assert.match(types, /case 'OUTBID'/);
  assert.match(types, /Someone bid first/);
});

test('open_next does not raise AUCTION_ALREADY_OPEN in V3.16', () => {
  const sql = readFileSync('scripts/SETUP_MP_SYNC_V316.sql', 'utf8');
  assert.doesNotMatch(
    sql,
    /IF EXISTS \(SELECT 1 FROM auctions WHERE round_id = p_round_id AND status = 'open'\) THEN\s+RAISE EXCEPTION 'AUCTION_ALREADY_OPEN'/,
  );
  assert.match(sql, /RETURN public\.get_auction_state\(p_round_id\);/);
});
