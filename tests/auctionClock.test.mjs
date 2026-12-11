import assert from 'node:assert/strict';
import test from 'node:test';
import { readFileSync } from 'node:fs';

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

function statusRank(status) {
  if (!status || status === 'open') return 0;
  return 1;
}

function shouldAcceptAuctionState(prev, next, prevVersion, nextVersion) {
  if (!next) return false;
  if (!prev) return true;
  if (
    typeof prevVersion === 'number' &&
    typeof nextVersion === 'number' &&
    !Number.isNaN(prevVersion) &&
    !Number.isNaN(nextVersion)
  ) {
    if (nextVersion < prevVersion) return false;
    if (nextVersion > prevVersion) return true;
  }
  const prevSeq = prev.sequence_index ?? -1;
  const nextSeq = next.sequence_index ?? -1;
  if (nextSeq < prevSeq) return false;
  if (nextSeq > prevSeq) return true;
  if (prev.id && next.id && prev.id !== next.id) return true;
  const prevStatus = statusRank(prev.status);
  const nextStatus = statusRank(next.status);
  if (nextStatus !== prevStatus) return nextStatus >= prevStatus;
  const prevBid = prev.current_bid ?? -1;
  const nextBid = next.current_bid ?? -1;
  if (nextBid !== prevBid) return nextBid >= prevBid;
  const prevEnds = prev.ends_at ? new Date(prev.ends_at).getTime() : 0;
  const nextEnds = next.ends_at ? new Date(next.ends_at).getTime() : 0;
  if (nextEnds < prevEnds) return false;
  return true;
}

test('clock offset aligns skewed browsers to same remaining seconds', () => {
  const ends = '2026-12-02T12:00:15.000Z';
  const serverNow = Date.parse('2026-12-02T12:00:00.000Z');
  const offsetA = estimateClockOffsetMs(new Date(serverNow).toISOString(), serverNow + 2000);
  const offsetB = estimateClockOffsetMs(new Date(serverNow).toISOString(), serverNow - 3000);
  const a = remainingSeconds(ends, offsetA, serverNow + 2000);
  const b = remainingSeconds(ends, offsetB, serverNow - 3000);
  assert.equal(a, 15);
  assert.equal(b, 15);
});

test('rejects stale lower sequence updates', () => {
  assert.equal(
    shouldAcceptAuctionState(
      { sequence_index: 3, ends_at: '2026-01-01T00:00:10Z' },
      { sequence_index: 2, ends_at: '2026-01-01T00:00:20Z' },
    ),
    false,
  );
});

test('accepts deadline extensions on same lot', () => {
  assert.equal(
    shouldAcceptAuctionState(
      { sequence_index: 3, ends_at: '2026-01-01T00:00:10Z', id: 'a', current_bid: 1 },
      { sequence_index: 3, ends_at: '2026-01-01T00:00:13Z', id: 'a', current_bid: 2 },
    ),
    true,
  );
});

test('accepts higher current_bid even when ends_at equals', () => {
  assert.equal(
    shouldAcceptAuctionState(
      { sequence_index: 4, ends_at: '2026-01-01T00:00:10Z', id: 'a', current_bid: 2, status: 'open' },
      { sequence_index: 4, ends_at: '2026-01-01T00:00:10Z', id: 'a', current_bid: 3, status: 'open' },
    ),
    true,
  );
});

test('state_version rejects older payloads', () => {
  assert.equal(
    shouldAcceptAuctionState(
      { sequence_index: 5, ends_at: '2026-01-01T00:00:20Z', id: 'b', current_bid: 4 },
      { sequence_index: 5, ends_at: '2026-01-01T00:00:30Z', id: 'b', current_bid: 1 },
      9000,
      8000,
    ),
    false,
  );
});

test('late local clock still expires when server deadline passed', () => {
  const ends = '2026-12-02T12:00:10.000Z';
  const serverNow = Date.parse('2026-12-02T12:00:11.000Z');
  const offset = estimateClockOffsetMs(new Date(serverNow).toISOString(), serverNow - 5000);
  assert.ok(remainingMs(ends, offset, serverNow - 5000) <= 0);
});

test('V3.16 sync SQL is idempotent on open_next', () => {
  const sql = readFileSync('scripts/SETUP_MP_SYNC_V316.sql', 'utf8');
  assert.match(sql, /auction_state_version/);
  assert.match(sql, /IF EXISTS \(SELECT 1 FROM auctions WHERE round_id = p_round_id AND status = 'open'\)/);
  assert.match(sql, /RAISE EXCEPTION 'OUTBID'/);
  assert.match(sql, /state_version/);
});
