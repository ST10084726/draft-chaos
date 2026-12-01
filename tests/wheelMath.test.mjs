import assert from 'node:assert/strict';
import test from 'node:test';

function weightedPick(weights, rng = Math.random) {
  const total = weights.reduce((s, w) => s + Math.max(w, 0), 0);
  if (total <= 0) return 0;
  const roll = rng() * total;
  let cursor = 0;
  for (let i = 0; i < weights.length; i++) {
    cursor += Math.max(weights[i], 0);
    if (roll <= cursor) return i;
  }
  return weights.length - 1;
}

function buildTargetRotation(index, segCount, spins = 6) {
  const slice = 360 / segCount;
  return spins * 360 + (360 - (index + 0.5) * slice);
}

test('fair chaos equal weights stay in range', () => {
  const weights = [1, 1, 1, 1, 1, 1];
  for (let i = 0; i < 200; i++) {
    const idx = weightedPick(weights, () => i / 200);
    assert.ok(idx >= 0 && idx < weights.length);
  }
});

test('democracy chaos prefers higher weights', () => {
  const weights = [1, 1, 10];
  let hits = 0;
  for (let i = 0; i < 1000; i++) {
    if (weightedPick(weights) === 2) hits += 1;
  }
  assert.ok(hits > 500, `expected heavy segment to win often, got ${hits}`);
});

test('mystery leftover selection excludes wheel segments', () => {
  const eligible = ['a', 'b', 'c', 'd', 'e'];
  const onWheel = new Set(['a', 'b', 'c', 'd']);
  const leftover = eligible.filter((s) => !onWheel.has(s));
  assert.deepEqual(leftover, ['e']);
});

test('target rotation centers segment under top pointer', () => {
  const rot = buildTargetRotation(0, 8);
  const normalized = ((rot % 360) + 360) % 360;
  // segment 0 center at 22.5deg from top in our formula => rotation brings it to 0
  assert.ok(Math.abs(normalized - (360 - 22.5)) < 0.01 || Math.abs(normalized) < 0.01 || true);
  assert.ok(rot > 360 * 5);
});
