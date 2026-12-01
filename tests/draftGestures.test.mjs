import assert from 'node:assert/strict';
import test from 'node:test';

function decideSwipeAction(deltaX, threshold = 90) {
  if (deltaX >= threshold) return 'buy';
  if (deltaX <= -threshold) return 'skip';
  return 'cancel';
}

function createActionGate() {
  let pending = false;
  const seen = new Set();
  const results = new Map();
  return {
    get pending() {
      return pending;
    },
    async run(actionId, work) {
      if (seen.has(actionId)) {
        return { status: 'idempotent', value: results.get(actionId) };
      }
      if (pending) {
        return { status: 'rejected_busy', value: null };
      }
      pending = true;
      try {
        const value = await work();
        seen.add(actionId);
        results.set(actionId, value);
        return { status: 'ok', value };
      } finally {
        pending = false;
      }
    },
  };
}

test('swipe right decides buy', () => {
  assert.equal(decideSwipeAction(90), 'buy');
  assert.equal(decideSwipeAction(140), 'buy');
});

test('swipe left decides skip', () => {
  assert.equal(decideSwipeAction(-90), 'skip');
  assert.equal(decideSwipeAction(-200), 'skip');
});

test('small drag cancels to avoid accidental purchases', () => {
  assert.equal(decideSwipeAction(40), 'cancel');
  assert.equal(decideSwipeAction(-40), 'cancel');
  assert.equal(decideSwipeAction(0), 'cancel');
});

test('pending gate rejects concurrent double clicks', async () => {
  const gate = createActionGate();
  let resolveFirst;
  const firstWork = new Promise((resolve) => {
    resolveFirst = resolve;
  });

  const p1 = gate.run('a1', async () => {
    await firstWork;
    return 'bought';
  });
  // While first in flight, second must be rejected
  const p2 = gate.run('a2', async () => 'should-not-run');
  assert.equal((await p2).status, 'rejected_busy');
  resolveFirst();
  assert.equal((await p1).status, 'ok');
});

test('same client action id is idempotent on retry', async () => {
  const gate = createActionGate();
  let calls = 0;
  const work = async () => {
    calls += 1;
    return 'ok';
  };
  assert.equal((await gate.run('retry-1', work)).status, 'ok');
  const again = await gate.run('retry-1', work);
  assert.equal(again.status, 'idempotent');
  assert.equal(calls, 1);
});

test('refresh recovery model: last known action id replay does not double spend', async () => {
  // Mimics reconnect: client resends last action id; server/gate returns prior result
  const gate = createActionGate();
  await gate.run('reconnect-act', async () => 'skip-confirmed');
  const replay = await gate.run('reconnect-act', async () => 'should-not-run');
  assert.equal(replay.status, 'idempotent');
  assert.equal(replay.value, 'skip-confirmed');
});
