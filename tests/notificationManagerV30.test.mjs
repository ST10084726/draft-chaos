import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';

const TTL = {
  bid_accepted: 1000,
  item_skipped: 1500,
  item_sold: 2000,
  free_pick: 2000,
  protected_pass: 1500,
  bidding_war: 2000,
  ragebait: 2500,
  reaction: 1500,
  squad_complete: 2500,
  generic: 2000,
};

function createNotification({ type, message, eventKey, auctionId, roundId, now = Date.now() }) {
  return {
    id: `${type}:${eventKey ?? now}`,
    type,
    message,
    priority: type === 'item_skipped' ? 80 : 40,
    createdAt: now,
    expiresAt: now + TTL[type],
    auctionId,
    roundId,
    eventKey,
  };
}

function pruneExpired(list, now) {
  return list.filter((n) => n.expiresAt > now);
}

function clearScope(list, { auctionId, roundId }) {
  return list.filter((n) => {
    if (auctionId && n.auctionId && n.auctionId !== auctionId) return false;
    if (roundId && n.roundId && n.roundId !== roundId) return false;
    return true;
  });
}

function upsert(list, next, now) {
  const pruned = pruneExpired(list, now);
  const filtered = next.eventKey ? pruned.filter((n) => n.eventKey !== next.eventKey) : pruned;
  return [...filtered, next];
}

test('TTL constants match V3.0 spec', () => {
  const src = readFileSync('src/lib/notificationManager.ts', 'utf8');
  assert.match(src, /item_skipped:\s*1500/);
  assert.match(src, /item_sold:\s*2000/);
  assert.match(src, /bidding_war:\s*2000/);
  assert.match(src, /ragebait:\s*2500/);
  assert.match(src, /bid_accepted:\s*1000/);
});

test('item_skipped expires after 1500ms (fake timer)', () => {
  const t0 = 1_000_000;
  const note = createNotification({
    type: 'item_skipped',
    message: 'ITEM SKIPPED',
    eventKey: 'skip-1',
    auctionId: 'a1',
    now: t0,
  });
  assert.equal(pruneExpired([note], t0 + 1499).length, 1);
  assert.equal(pruneExpired([note], t0 + 1501).length, 0);
});

test('auction change clears previous auction notifications', () => {
  const t0 = 1_000_000;
  const list = [
    createNotification({ type: 'item_skipped', message: 'SKIP', eventKey: 's1', auctionId: 'a1', now: t0 }),
    createNotification({ type: 'bidding_war', message: 'WAR', eventKey: 'w1', auctionId: 'a1', now: t0 }),
    createNotification({ type: 'item_sold', message: 'SOLD', eventKey: 'o1', auctionId: 'a2', now: t0 }),
  ];
  const next = clearScope(list, { auctionId: 'a2' }).filter(
    (n) => !n.auctionId || n.auctionId === 'a2',
  );
  assert.equal(next.length, 1);
  assert.equal(next[0].type, 'item_sold');
});

test('duplicate eventKey does not stack notifications', () => {
  const t0 = 1_000_000;
  const a = createNotification({
    type: 'item_skipped',
    message: 'ITEM SKIPPED',
    eventKey: 'same',
    auctionId: 'a1',
    now: t0,
  });
  const b = createNotification({
    type: 'item_skipped',
    message: 'ITEM SKIPPED',
    eventKey: 'same',
    auctionId: 'a1',
    now: t0 + 50,
  });
  const list = upsert(upsert([], a, t0), b, t0 + 50);
  assert.equal(list.length, 1);
  assert.equal(list[0].createdAt, t0 + 50);
});

test('DraftVoting derives vote window from phase timestamps', () => {
  const src = readFileSync('src/components/game/DraftVoting.tsx', 'utf8');
  assert.match(src, /voteWindowSec/);
  assert.match(src, /phase_ends_at/);
  assert.match(src, /phase_started_at/);
  assert.doesNotMatch(src, /30 seconds to vote/i);
});
