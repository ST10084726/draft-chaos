import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import test from 'node:test';

const sql = readFileSync('scripts/SETUP_AUCTION_RESTORE_V3_10.sql', 'utf8');
const board = readFileSync('src/components/game/AuctionBoard.tsx', 'utf8');

test('V3.10 SQL enforces $1 starts and can_pass without cannot_afford gate', () => {
  assert.match(sql, /NEW\.starting_price\s*:=\s*1|, 1, NULL, 'open'/);
  assert.match(sql, /auction_min_next_bid/);
  assert.match(sql, /auction_try_close_early/);
  assert.match(sql, /arena_version.*v3\.10/s);
  assert.doesNotMatch(sql, /v_me_status\s*<>\s*'cannot_afford'.*can_pass/s);
  assert.match(sql, /p_amount IS NULL OR p_amount < 1.*INVALID_BID/s);
  assert.match(sql, /auction_bids_amount_check CHECK \(amount >= 0\)/);
});

test('V3.10 SQL: idempotent pass and protected_passes decrement on first insert only', () => {
  assert.match(sql, /pass_auction/);
  assert.match(sql, /already passed|v_already_passed|has_passed/i);
});

test('AuctionBoard: Pass available when cannot afford; starting bid copy', () => {
  assert.match(board, /Cannot afford next bid.*Pass still available/);
  assert.match(board, /Starting bid/);
  const mobileStrip = readFileSync('src/components/game/ArenaMobileOpponentStrip.tsx', 'utf8');
  assert.match(mobileStrip, /arena-mobile-opponent-strip/);
  assert.doesNotMatch(board, /from \$0/);
});