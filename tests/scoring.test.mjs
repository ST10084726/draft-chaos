import test from 'node:test';
import assert from 'node:assert/strict';

// Mirror src/lib/scoring.ts for node:test without a TypeScript loader.
function pointsForPlacement(place) {
  if (place === 1) return 100;
  if (place === 2) return 60;
  if (place === 3) return 30;
  return 10;
}

function computePlacements(entries) {
  const sorted = [...entries].sort((a, b) => {
    if (b.votes !== a.votes) return b.votes - a.votes;
    const spendA = a.moneySpent ?? 0;
    const spendB = b.moneySpent ?? 0;
    if (spendA !== spendB) return spendA - spendB;
    return a.id.localeCompare(b.id);
  });
  let place = 1;
  return sorted.map((entry, index) => {
    if (index > 0 && entry.votes < sorted[index - 1].votes) place = index + 1;
    return {
      ...entry,
      placement: place,
      points: pointsForPlacement(place),
      isWinner: place === 1,
    };
  });
}

test('two-player equal votes is a draw with shared first place', () => {
  const result = computePlacements([
    { id: 'a', votes: 1, moneySpent: 15 },
    { id: 'b', votes: 1, moneySpent: 12 },
  ]);
  assert.equal(result[0].placement, 1);
  assert.equal(result[1].placement, 1);
  assert.equal(result[0].points, 100);
  assert.equal(result[1].points, 100);
  assert.ok(result.every((r) => r.isWinner));
});

test('competition ranking skips places after ties', () => {
  const result = computePlacements([
    { id: 'a', votes: 3 },
    { id: 'b', votes: 2 },
    { id: 'c', votes: 2 },
    { id: 'd', votes: 0 },
  ]);
  assert.equal(result.find((r) => r.id === 'a').placement, 1);
  assert.equal(result.find((r) => r.id === 'b').placement, 2);
  assert.equal(result.find((r) => r.id === 'c').placement, 2);
  assert.equal(result.find((r) => r.id === 'd').placement, 4);
  assert.equal(result.find((r) => r.id === 'd').points, 10);
  assert.equal(result.find((r) => r.id === 'b').points, 60);
});

test('pointsForPlacement defaults', () => {
  assert.equal(pointsForPlacement(1), 100);
  assert.equal(pointsForPlacement(2), 60);
  assert.equal(pointsForPlacement(3), 30);
  assert.equal(pointsForPlacement(7), 10);
});
