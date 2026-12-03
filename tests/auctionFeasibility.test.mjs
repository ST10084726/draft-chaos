import assert from 'node:assert/strict';
import test from 'node:test';

function nextBidAmount(startingPrice, currentBid) {
  if (currentBid == null) return startingPrice;
  return currentBid + 1;
}

function isValidStartPrice(price) {
  return Number.isInteger(price) && price >= 1 && price <= 5;
}

function canAffordAuctionBid({ bid, budget, picksCount, remainingCatalog, ownedIds, keepReserve = false }) {
  if (picksCount >= 5) return { ok: false, reason: 'DRAFT_FULL' };
  if (!Number.isInteger(bid) || bid < 1) return { ok: false, reason: 'INVALID_BID' };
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

test('start price must be integer $1–$5', () => {
  assert.equal(isValidStartPrice(1), true);
  assert.equal(isValidStartPrice(5), true);
  assert.equal(isValidStartPrice(0), false);
  assert.equal(isValidStartPrice(6), false);
  assert.equal(isValidStartPrice(3.5), false);
});

test('first bid equals start; then +$1', () => {
  assert.equal(nextBidAmount(3, null), 3);
  assert.equal(nextBidAmount(3, 3), 4);
  assert.equal(nextBidAmount(1, 7), 8);
});

test('pass blocked while leading', () => {
  assert.equal(canPassAuction({ isHighestBidder: true, picksCount: 1, alreadyPassed: false }).reason, 'CANNOT_PASS_WHILE_LEADING');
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
  assert.equal(
    resolveAuctionClose({
      nowMs: 50,
      endsAtMs: 90,
      currentBid: 2,
      highestBidderId: 'p1',
      allEligiblePassed: false,
    }),
    'wait',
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

  const reserved = canAffordAuctionBid({
    bid: 10,
    budget: 12,
    picksCount: 1,
    remainingCatalog: catalog,
    ownedIds: owned,
    keepReserve: true,
  });
  assert.equal(reserved.ok, false);
  assert.equal(reserved.reason, 'FEASIBILITY_BLOCK');
});

test('late bid extends when under 3s', () => {
  assert.equal(shouldExtendDeadline(2500), true);
  assert.equal(shouldExtendDeadline(3000), false);
  assert.equal(shouldExtendDeadline(5000), false);
});

test('endgame autofill picks cheapest unique remaining', () => {
  const owned = new Set(['a']);
  const picks = pickAutofillItems(catalog, owned, 3, 10);
  assert.deepEqual(
    picks.map((p) => p.id),
    ['b', 'c', 'd'],
  );
  assert.equal(picks.reduce((s, p) => s + p.price, 0), 9);
});

test('unique ownership respected in autofill', () => {
  const owned = new Set(['a', 'b', 'c', 'd', 'e']);
  const picks = pickAutofillItems(catalog, owned, 2, 20);
  assert.equal(picks.length, 1);
  assert.equal(picks[0].id, 'f');
});
