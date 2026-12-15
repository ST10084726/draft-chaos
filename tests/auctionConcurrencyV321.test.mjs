import assert from 'node:assert/strict';
import { readFileSync, existsSync } from 'node:fs';
import test from 'node:test';

test('V3.21 SQL removes presence writes from bid + get_auction_state hot path', () => {
  const sql = readFileSync('scripts/SETUP_AUCTION_CONCURRENCY_V321.sql', 'utf8');
  assert.match(sql, /place_auction_bid/);
  assert.match(sql, /get_auction_state/);
  assert.match(sql, /Intentionally NO apply_room_presence_stale/);
  assert.match(sql, /auctions_open_ends_at_idx/);
  // Bid function body should not call presence stale
  const bidStart = sql.indexOf('CREATE OR REPLACE FUNCTION public.place_auction_bid');
  const bidEnd = sql.indexOf('CREATE OR REPLACE FUNCTION public.pass_auction', bidStart);
  const bidBody = sql.slice(bidStart, bidEnd);
  assert.doesNotMatch(bidBody, /apply_room_presence_stale/);
  assert.doesNotMatch(bidBody, /sync_auction_connection_pause/);
});

test('client reconcile clears timeout when bid already applied / leading', () => {
  const hook = readFileSync('src/hooks/useAuctionState.ts', 'utf8');
  assert.match(hook, /bidLooksApplied/);
  assert.match(hook, /lastActionRef/);
  assert.match(hook, /Prefer already-applied realtime state/);
  assert.match(hook, /finalizeBackoffUntilRef/);
  assert.doesNotMatch(
    hook.slice(hook.indexOf('useEffect(() => {'), hook.indexOf('reconcileAfterAction')),
    /clockOffsetMs, refresh, applyState/,
  );
});

test('AuctionBoard wraps full character names without line-clamp', () => {
  const board = readFileSync('src/components/game/AuctionBoard.tsx', 'utf8');
  assert.match(board, /arena-desktop-item-name/);
  assert.match(board, /break-words/);
  assert.doesNotMatch(
    board.slice(board.indexOf('arena-desktop-item-name'), board.indexOf('Starting bid')),
    /line-clamp-2/,
  );
  assert.match(board, /hideTimeoutWhileLeading/);
  assert.match(board, /Finalising auction/);
});

test('V3.21 script mirrored for manual apply', () => {
  assert.ok(existsSync('scripts/SETUP_AUCTION_CONCURRENCY_V321.sql'));
  assert.ok(existsSync('Database/Scripts/SETUP_AUCTION_CONCURRENCY_V321.sql'));
  assert.ok(existsSync('supabase/migrations/20261215120000_auction_concurrency_v321.sql'));
});
