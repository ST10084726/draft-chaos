import assert from 'node:assert/strict';
import test from 'node:test';

/** Bid-to-zero: only bankroll caps the bid (no reserve). */
function canBidToZero({ bid, budget, picksCount }) {
  if (picksCount >= 5) return { ok: false, reason: 'DRAFT_FULL' };
  if (bid > budget) return { ok: false, reason: 'INSUFFICIENT_FUNDS' };
  return { ok: true };
}

function resolveNoBidClose({ allPassed, timerExpired, highestBidderId, currentBid }) {
  if (highestBidderId && currentBid != null) return 'award';
  if (allPassed || timerExpired) return 'force_allocate';
  return 'wait';
}

function rotateOpener(index, incompleteCount) {
  if (incompleteCount <= 0) return 0;
  return index % incompleteCount;
}

function canGive({ isOpener, currentBid, givesRemaining, targets }) {
  if (!isOpener) return { ok: false, reason: 'NOT_OPENER' };
  if (currentBid != null) return { ok: false, reason: 'GIVE_AFTER_BID' };
  if (givesRemaining <= 0) return { ok: false, reason: 'NO_GIVES_LEFT' };
  if (!targets.length) return { ok: false, reason: 'NO_GIVE_TARGET' };
  return { ok: true };
}

test('bid-to-zero allows spending entire budget', () => {
  assert.equal(canBidToZero({ bid: 20, budget: 20, picksCount: 0 }).ok, true);
  assert.equal(canBidToZero({ bid: 4, budget: 3, picksCount: 0 }).reason, 'INSUFFICIENT_FUNDS');
  assert.equal(canBidToZero({ bid: 1, budget: 0, picksCount: 2 }).reason, 'INSUFFICIENT_FUNDS');
});

test('everyone passing or timeout with no bids forces allocation', () => {
  assert.equal(
    resolveNoBidClose({ allPassed: true, timerExpired: false, highestBidderId: null, currentBid: null }),
    'force_allocate',
  );
  assert.equal(
    resolveNoBidClose({ allPassed: false, timerExpired: true, highestBidderId: null, currentBid: null }),
    'force_allocate',
  );
  assert.equal(
    resolveNoBidClose({ allPassed: true, timerExpired: false, highestBidderId: 'p1', currentBid: 3 }),
    'award',
  );
});

test('opener rotation alternates fairly', () => {
  assert.equal(rotateOpener(0, 2), 0);
  assert.equal(rotateOpener(1, 2), 1);
  assert.equal(rotateOpener(2, 2), 0);
  assert.equal(rotateOpener(3, 3), 0);
  assert.equal(rotateOpener(4, 3), 1);
});

test('give limited and only before first bid by opener', () => {
  assert.equal(canGive({ isOpener: true, currentBid: null, givesRemaining: 2, targets: ['p2'] }).ok, true);
  assert.equal(canGive({ isOpener: false, currentBid: null, givesRemaining: 2, targets: ['p2'] }).reason, 'NOT_OPENER');
  assert.equal(canGive({ isOpener: true, currentBid: 1, givesRemaining: 2, targets: ['p2'] }).reason, 'GIVE_AFTER_BID');
  assert.equal(canGive({ isOpener: true, currentBid: null, givesRemaining: 0, targets: ['p2'] }).reason, 'NO_GIVES_LEFT');
});

test('zero-budget players stay in game for forced fills', () => {
  // Cannot bid, but still eligible for force_allocate when no bids
  assert.equal(canBidToZero({ bid: 1, budget: 0, picksCount: 3 }).ok, false);
  assert.equal(
    resolveNoBidClose({ allPassed: true, timerExpired: false, highestBidderId: null, currentBid: null }),
    'force_allocate',
  );
});
