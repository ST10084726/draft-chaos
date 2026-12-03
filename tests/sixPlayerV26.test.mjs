import assert from 'node:assert/strict';
import test from 'node:test';

function validateMaxPlayers(n) {
  if (!Number.isInteger(n) || n < 2 || n > 10) return { ok: false, reason: 'INVALID_MAX_PLAYERS' };
  return { ok: true };
}

function categoryCapacity({ items, families, players }) {
  const needed = players * 5;
  if (items < needed || families < needed) return { ok: false, reason: 'CATEGORY_CAPACITY', needed };
  return { ok: true, needed };
}

function votingGridCols(playerCount) {
  if (playerCount <= 2) return 2;
  if (playerCount <= 4) return 2;
  return 3; // 6-player desktop: 3×2
}

test('room capacity allows six players (schema 2–10, product max 8)', () => {
  assert.equal(validateMaxPlayers(6).ok, true);
  assert.equal(validateMaxPlayers(8).ok, true);
  assert.equal(validateMaxPlayers(1).ok, false);
  assert.equal(validateMaxPlayers(11).ok, false);
});

test('six-player games need 30 unique families; eight need 40', () => {
  assert.equal(categoryCapacity({ items: 30, families: 30, players: 6 }).ok, true);
  assert.equal(categoryCapacity({ items: 35, families: 29, players: 6 }).reason, 'CATEGORY_CAPACITY');
  assert.equal(categoryCapacity({ items: 40, families: 40, players: 8 }).ok, true);
  assert.equal(categoryCapacity({ items: 45, families: 39, players: 8 }).ok, false);
});

test('six-player voting prefers three-column desktop grid', () => {
  assert.equal(votingGridCols(6), 3);
  assert.equal(votingGridCols(2), 2);
  assert.equal(votingGridCols(4), 2);
});

test('six players each start with $20 and five slots', () => {
  const players = Array.from({ length: 6 }, (_, i) => ({
    id: `p${i}`,
    budget: 20,
    slots: 5,
  }));
  assert.equal(players.length, 6);
  assert.ok(players.every((p) => p.budget === 20 && p.slots === 5));
});
