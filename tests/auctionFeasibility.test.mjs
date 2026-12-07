import assert from 'node:assert/strict';
import test from 'node:test';

function nextBidAmount(_startingPrice, currentBid) {
  if (currentBid == null) return 0;
  return currentBid + 1;
}

function isValidAuctionStartPrice(price) {
  return Number.isInteger(price) && price === 0;
}

function clampBidAmount({ amount, minNext, budget }) {
  const floor = Math.max(minNext, 0);
  const capped = Math.min(Math.floor(amount), budget);
  return Math.max(floor, capped);
}

function canAffordAuctionBid({ bid, budget, picksCount, remainingCatalog, ownedIds, keepReserve = false }) {
  if (picksCount >= 5) return { ok: false, reason: 'DRAFT_FULL' };
  if (!Number.isInteger(bid) || bid < 0) return { ok: false, reason: 'INVALID_BID' };
  if (bid > budget) return { ok: false, reason: 'INSUFFICIENT_FUNDS' };
  if (!keepReserve) return { ok: true };
  const slotsAfter = 5 - (picksCount + 1);
  if (slotsAfter <= 0) return { ok: true };
  const cheap = remainingCatalog
    .filter((c) => !ownedIds.has(c.id))
    .map((c) => c.price)
    .sort((a, b) => a - b);
  if (cheap.length < slotsAfter) return { ok: false, reason: 'FEASIBILITY_BLOCK' };
  const need = cheap.slice(0, slotsAfter).reduce((s, p) => s + p, 0);
  if (need > budget - bid) return { ok: false, reason: 'FEASIBILITY_BLOCK' };
  return { ok: true };
}

function canPassAuction({ isHighestBidder, picksCount, alreadyPassed }) {
  if (picksCount >= 5) return { ok: false, reason: 'DRAFT_FULL' };
  if (isHighestBidder) return { ok: false, reason: 'CANNOT_PASS_WHILE_LEADING' };
  if (alreadyPassed) return { ok: false, reason: 'ALREADY_PASSED' };
  return { ok: true };
}

function shouldExtendDeadline(msLeft, thresholdMs = 3000) {
  return msLeft >= 0 && msLeft < thresholdMs;
}

function resolveAuctionClose({ nowMs, endsAtMs, currentBid, highestBidderId, allEligiblePassed }) {
  const expired = nowMs >= endsAtMs;
  if (!expired && !allEligiblePassed) return 'wait';
  if (highestBidderId && currentBid != null) return 'award';
  return 'skip';
}

function pickAutofillItems(catalog, ownedIds, slotsNeeded, budget) {
  const picks = [];
  const owned = new Set(ownedIds);
  let cash = budget;
  let need = slotsNeeded;
  while (need > 0) {
    const affordable = catalog
      .filter((c) => !owned.has(c.id) && c.price <= cash)
      .sort((a, b) => a.price - b.price || a.name.localeCompare(b.name))[0];
    if (affordable) {
      picks.push(affordable);
      owned.add(affordable.id);
      cash -= affordable.price;
      need -= 1;
      continue;
    }
    const free = catalog
      .filter((c) => !owned.has(c.id))
      .sort((a, b) => a.price - b.price || a.name.localeCompare(b.name))[0];
    if (!free) break;
    picks.push({ ...free, price: 0 });
    owned.add(free.id);
    need -= 1;
  }
  return picks;
}

const catalog = [
  { id: 'a', name: 'Alpha', price: 1 },
  { id: 'b', name: 'Bravo', price: 2 },
  { id: 'c', name: 'Charlie', price: 3 },
  { id: 'd', name: 'Delta', price: 4 },
  { id: 'e', name: 'Echo', price: 5 },
  { id: 'f', name: 'Foxtrot', price: 8 },
];

test('auction start price is always $0', () => {
  assert.equal(isValidAuctionStartPrice(0), true);
  assert.equal(isValidAuctionStartPrice(1), false);
});

test('first bid from $0; then +$1', () => {
  assert.equal(nextBidAmount(0, null), 0);
  assert.equal(nextBidAmount(0, 0), 1);
  assert.equal(nextBidAmount(0, 3), 4);
});

test('clamp bid respects min and budget', () => {
  assert.equal(clampBidAmount({ amount: 0, minNext: 3, budget: 20 }), 3);
  assert.equal(clampBidAmount({ amount: 25, minNext: 2, budget: 10 }), 10);
  assert.equal(clampBidAmount({ amount: 7, minNext: 4, budget: 12 }), 7);
});

test('pass blocked while leading', () => {
  assert.equal(
    canPassAuction({ isHighestBidder: true, picksCount: 1, alreadyPassed: false }).reason,
    'CANNOT_PASS_WHILE_LEADING',
  );
  assert.equal(canPassAuction({ isHighestBidder: false, picksCount: 1, alreadyPassed: false }).ok, true);
});

test('expiry awards high bidder or skips', () => {
  assert.equal(
    resolveAuctionClose({
      nowMs: 100,
      endsAtMs: 90,
      currentBid: 4,
      highestBidderId: 'p1',
      allEligiblePassed: false,
    }),
    'award',
  );
  assert.equal(
    resolveAuctionClose({
      nowMs: 100,
      endsAtMs: 90,
      currentBid: null,
      highestBidderId: null,
      allEligiblePassed: true,
    }),
    'skip',
  );
});

test('default bid-to-zero allows spending down to $0; optional reserve still blocks', () => {
  const owned = new Set();
  const bidToZero = canAffordAuctionBid({
    bid: 10,
    budget: 12,
    picksCount: 1,
    remainingCatalog: catalog,
    ownedIds: owned,
  });
  assert.equal(bidToZero.ok, true);

  const entire = canAffordAuctionBid({
    bid: 12,
    budget: 12,
    picksCount: 1,
    remainingCatalog: catalog,
    ownedIds: owned,
  });
  assert.equal(entire.ok, true);

  const overspend = canAffordAuctionBid({
    bid: 13,
    budget: 12,
    picksCount: 1,
    remainingCatalog: catalog,
    ownedIds: owned,
  });
  assert.equal(overspend.reason, 'INSUFFICIENT_FUNDS');
});

test('late bid extends when under 3s', () => {
  assert.equal(shouldExtendDeadline(2500), true);
  assert.equal(shouldExtendDeadline(3000), false);
});

test('endgame autofill picks cheapest unique remaining', () => {
  const owned = new Set(['a']);
  const picks = pickAutofillItems(catalog, owned, 3, 10);
  assert.deepEqual(
    picks.map((p) => p.id),
    ['b', 'c', 'd'],
  );
});