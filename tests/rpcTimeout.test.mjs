import assert from 'node:assert/strict';
import test from 'node:test';

function withTimeout(promise, ms, code = 'RPC_TIMEOUT') {
  let timer;
  const timeout = new Promise((_, reject) => {
    timer = setTimeout(() => reject(new Error(code)), ms);
  });
  return Promise.race([promise, timeout]).finally(() => {
    if (timer) clearTimeout(timer);
  });
}

test('withTimeout resolves when work finishes first', async () => {
  const ok = await withTimeout(Promise.resolve(42), 200, 'RPC_TIMEOUT');
  assert.equal(ok, 42);
});

test('withTimeout rejects with code when work hangs', async () => {
  await assert.rejects(
    () => withTimeout(new Promise(() => {}), 25, 'BID_TIMEOUT'),
    (err) => err instanceof Error && err.message === 'BID_TIMEOUT',
  );
});
