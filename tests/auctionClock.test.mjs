import assert from 'node:assert/strict';
import test from 'node:test';

function estimateClockOffsetMs(serverTimeIso, receivedAtMs) {
  const serverMs = new Date(serverTimeIso).getTime();
  if (Number.isNaN(serverMs)) return 0;
  return serverMs - receivedAtMs;
}

function remainingMs(endsAtIso, clockOffsetMs, nowMs) {
  const ends = new Date(endsAtIso).getTime();
  if (Number.isNaN(ends)) return 0;
  return ends - (nowMs + clockOffsetMs);
}

function remainingSeconds(endsAtIso, clockOffsetMs, nowMs) {
  return Math.max(0, Math.ceil(remainingMs(endsAtIso, clockOffsetMs, nowMs) / 1000));
}

function shouldAcceptAuctionState(prev, next) {
  if (!next) return false;
  if (!prev) return true;
  const prevSeq = prev.sequence_index ?? -1;
  const nextSeq = next.sequence_index ?? -1;
  if (nextSeq < prevSeq) return false;
  if (nextSeq > prevSeq) return true;
  const prevEnds = prev.ends_at ? new Date(prev.ends_at).getTime() : 0;
  const nextEnds = next.ends_at ? new Date(next.ends_at).getTime() : 0;
  return nextEnds >= prevEnds;
}

test('clock offset aligns skewed browsers to same remaining seconds', () => {
  const ends = '2026-12-02T12:00:15.000Z';
  const serverNow = Date.parse('2026-12-02T12:00:00.000Z');
  // Browser A is 2s fast, Browser B is 3s slow
  const offsetA = estimateClockOffsetMs(new Date(serverNow).toISOString(), serverNow + 2000);
  const offsetB = estimateClockOffsetMs(new Date(serverNow).toISOString(), serverNow - 3000);
  const a = remainingSeconds(ends, offsetA, serverNow + 2000);
  const b = remainingSeconds(ends, offsetB, serverNow - 3000);
  assert.equal(a, 15);
  assert.equal(b, 15);
});

test('rejects stale lower sequence updates', () => {
  assert.equal(
    shouldAcceptAuctionState({ sequence_index: 3, ends_at: '2026-01-01T00:00:10Z' }, { sequence_index: 2, ends_at: '2026-01-01T00:00:20Z' }),
    false,
  );
});

test('accepts deadline extensions on same lot', () => {
  assert.equal(
    shouldAcceptAuctionState(
      { sequence_index: 3, ends_at: '2026-01-01T00:00:10Z', id: 'a' },
      { sequence_index: 3, ends_at: '2026-01-01T00:00:13Z', id: 'a' },
    ),
    true,
  );
});

test('late local clock still expires when server deadline passed', () => {
  const ends = '2026-12-02T12:00:10.000Z';
  const serverNow = Date.parse('2026-12-02T12:00:11.000Z');
  const offset = estimateClockOffsetMs(new Date(serverNow).toISOString(), serverNow - 5000);
  assert.ok(remainingMs(ends, offset, serverNow - 5000) <= 0);
});
