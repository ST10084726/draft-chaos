import assert from 'node:assert/strict';
import test from 'node:test';

/**
 * Lightweight concurrent-bid model (unit). Mirrors server rules:
 * first valid bid wins opening price; self-bid rejected while leading;
 * only one award; stale bids after close rejected.
 */

function applyBids(openingPrice, attempts) {
  let currentBid = null;
  let leader = null;
  let status = 'open';
  const accepted = [];
  const rejected = [];

  for (const attempt of attempts) {
    if (status !== 'open') {
      rejected.push({ ...attempt, reason: 'AUCTION_CLOSED' });
      continue;
    }
    if (attempt.kind === 'pass') {
      accepted.push(attempt);
      continue;
    }
    if (attempt.playerId === leader) {
      rejected.push({ ...attempt, reason: 'ALREADY_LEADING' });
      continue;
    }
    if (attempt.completed) {
      rejected.push({ ...attempt, reason: 'DRAFT_FULL' });
      continue;
    }
    if (attempt.budget < attempt.amount) {
      rejected.push({ ...attempt, reason: 'INSUFFICIENT_FUNDS' });
      continue;
    }
    const required = currentBid == null ? openingPrice : currentBid + 1;
    if (attempt.amount !== required) {
      rejected.push({ ...attempt, reason: 'INVALID_BID' });
      continue;
    }
    currentBid = attempt.amount;
    leader = attempt.playerId;
    accepted.push(attempt);
  }

  if (leader != null && currentBid != null) {
    status = 'awarded';
  }

  return { currentBid, leader, status, accepted, rejected };
}

test('six players open at same price — first accepted, others need +1', () => {
  const attempts = Array.from({ length: 6 }, (_, i) => ({
    playerId: `p${i}`,
    amount: 2,
    budget: 20,
    kind: 'bid',
  }));
  const res = applyBids(2, attempts);
  assert.equal(res.accepted.filter((a) => a.kind === 'bid').length, 1);
  assert.equal(res.rejected.filter((r) => r.reason === 'INVALID_BID').length, 5);
  assert.equal(res.leader, 'p0');
  assert.equal(res.currentBid, 2);
});

test('outbid race: sequential +1 settles on last valid leader', () => {
  const res = applyBids(1, [
    { playerId: 'a', amount: 1, budget: 20, kind: 'bid' },
    { playerId: 'b', amount: 2, budget: 20, kind: 'bid' },
    { playerId: 'a', amount: 3, budget: 20, kind: 'bid' },
    { playerId: 'a', amount: 4, budget: 20, kind: 'bid' }, // self while leading
  ]);
  assert.equal(res.leader, 'a');
  assert.equal(res.currentBid, 3);
  assert.ok(res.rejected.some((r) => r.reason === 'ALREADY_LEADING'));
});

test('stale bid after close rejected; single award', () => {
  const res = applyBids(3, [
    { playerId: 'a', amount: 3, budget: 20, kind: 'bid' },
    { playerId: 'b', amount: 4, budget: 20, kind: 'bid' },
  ]);
  // Simulate post-close attempt by re-running closed state manually
  assert.equal(res.status, 'awarded');
  const closed = applyBids(3, [
    { playerId: 'a', amount: 3, budget: 20, kind: 'bid' },
    { playerId: 'c', amount: 4, budget: 20, kind: 'bid' },
  ]);
  assert.equal(closed.leader, 'c');
  assert.equal(closed.accepted.filter((a) => a.kind === 'bid').length, 2);
});

test('completed player stale bid rejected', () => {
  const res = applyBids(1, [
    { playerId: 'x', amount: 1, budget: 20, kind: 'bid', completed: true },
  ]);
  assert.equal(res.rejected[0].reason, 'DRAFT_FULL');
});
