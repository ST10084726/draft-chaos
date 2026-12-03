import assert from 'node:assert/strict';
import test from 'node:test';

/** Mirrors src/lib/protectedPasses.ts for node:test without a TS loader. */

const PROTECTED_PASSES_START = 2;

function canSkipWithProtection(passes) {
  return Number.isFinite(passes) && passes > 0;
}

function resolveNoBidOutcome({ players, openerIndex }) {
  const incomplete = players.filter((p) => p.incomplete);
  if (incomplete.length === 0) {
    return { type: 'skip', consumeFrom: [] };
  }

  const unprotected = incomplete.filter((p) => (p.protectedPasses ?? 0) <= 0);
  if (unprotected.length === 0) {
    return {
      type: 'skip',
      consumeFrom: incomplete.map((p) => p.id),
    };
  }

  const idx =
    ((openerIndex % unprotected.length) + unprotected.length) % unprotected.length;
  return {
    type: 'force',
    targetId: unprotected[idx].id,
  };
}

function soloSkipResult(passes, _card) {
  const safe = Math.max(0, Math.min(PROTECTED_PASSES_START, Math.floor(passes || 0)));
  if (canSkipWithProtection(safe)) {
    return { action: 'discard', nextPasses: safe - 1 };
  }
  return { action: 'force', nextPasses: safe };
}

test('PROTECTED_PASSES_START is 2', () => {
  assert.equal(PROTECTED_PASSES_START, 2);
});

test('canSkipWithProtection requires remaining passes', () => {
  assert.equal(canSkipWithProtection(2), true);
  assert.equal(canSkipWithProtection(1), true);
  assert.equal(canSkipWithProtection(0), false);
  assert.equal(canSkipWithProtection(-1), false);
});

test('Scenario A: all incomplete protected → skip and consume from each', () => {
  const out = resolveNoBidOutcome({
    openerIndex: 3,
    players: [
      { id: 'a', protectedPasses: 2, incomplete: true },
      { id: 'b', protectedPasses: 1, incomplete: true },
      { id: 'c', protectedPasses: 2, incomplete: true },
      { id: 'd', protectedPasses: 0, incomplete: false },
    ],
  });
  assert.equal(out.type, 'skip');
  assert.deepEqual(out.consumeFrom, ['a', 'b', 'c']);
});

test('Scenario B: force one unprotected via opener rotation', () => {
  const players = [
    { id: 'a', protectedPasses: 2, incomplete: true },
    { id: 'b', protectedPasses: 0, incomplete: true },
    { id: 'c', protectedPasses: 1, incomplete: true },
    { id: 'd', protectedPasses: 0, incomplete: true },
  ];
  // unprotected order: b, d
  assert.equal(resolveNoBidOutcome({ players, openerIndex: 0 }).type, 'force');
  assert.equal(resolveNoBidOutcome({ players, openerIndex: 0 }).targetId, 'b');
  assert.equal(resolveNoBidOutcome({ players, openerIndex: 1 }).targetId, 'd');
  assert.equal(resolveNoBidOutcome({ players, openerIndex: 2 }).targetId, 'b');
});

test('Scenario B ignores completed players even with zero passes', () => {
  const out = resolveNoBidOutcome({
    openerIndex: 0,
    players: [
      { id: 'done', protectedPasses: 0, incomplete: false },
      { id: 'prot', protectedPasses: 2, incomplete: true },
      { id: 'open', protectedPasses: 0, incomplete: true },
    ],
  });
  assert.equal(out.type, 'force');
  assert.equal(out.targetId, 'open');
});

test('soloSkipResult discards while protected, then forces', () => {
  assert.deepEqual(soloSkipResult(2, { name: 'Card A' }), {
    action: 'discard',
    nextPasses: 1,
  });
  assert.deepEqual(soloSkipResult(1, { name: 'Card B' }), {
    action: 'discard',
    nextPasses: 0,
  });
  assert.deepEqual(soloSkipResult(0, { name: 'Card C' }), {
    action: 'force',
    nextPasses: 0,
  });
});

test('passing does not consume protection in solo helper until resolve', () => {
  // Recording a pass is separate from resolve — canSkip still true at 2
  assert.equal(canSkipWithProtection(2), true);
  const afterResolve = soloSkipResult(2, { name: 'Lot' });
  assert.equal(afterResolve.action, 'discard');
  assert.equal(afterResolve.nextPasses, 1);
});
