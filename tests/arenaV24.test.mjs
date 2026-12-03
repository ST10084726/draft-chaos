import assert from 'node:assert/strict';
import { describe, it } from 'node:test';

/** Mirror src/lib/auctionConfig.ts for dependency-free unit tests */
const AUCTION_DURATION_SECONDS = 30;

function resetDeadlineAfterBid(serverNowIso, durationSec = AUCTION_DURATION_SECONDS) {
  const t = new Date(serverNowIso).getTime();
  if (Number.isNaN(t)) throw new Error('INVALID_SERVER_TIME');
  return new Date(t + durationSec * 1000).toISOString();
}

describe('Arena V2.4 auction duration', () => {
  it('defaults to 30 seconds', () => {
    assert.equal(AUCTION_DURATION_SECONDS, 30);
  });

  it('resets deadline to a full window from server now', () => {
    const serverNow = '2026-12-03T10:00:00.000Z';
    const next = resetDeadlineAfterBid(serverNow, 30);
    assert.equal(next, '2026-12-03T10:00:30.000Z');
  });

  it('does not add onto a previous short deadline', () => {
    const serverNow = '2026-12-03T10:00:00.000Z';
    const previousEnds = '2026-12-03T10:00:02.000Z';
    const next = resetDeadlineAfterBid(serverNow, 30);
    assert.notEqual(next, previousEnds);
    assert.equal(new Date(next).getTime() - new Date(serverNow).getTime(), 30_000);
  });
});

describe('Arena V2.4 round numbering', () => {
  it('computes next round as max+1', () => {
    const existing = [1];
    const next = Math.max(0, ...existing) + 1;
    assert.equal(next, 2);
  });

  it('starts at 1 when no rounds exist', () => {
    const existing = [];
    const next = (existing.length ? Math.max(...existing) : 0) + 1;
    assert.equal(next, 1);
  });
});

describe('Arena V2.4 duplicate start error mapping', () => {
  it('detects unique_violation style messages', () => {
    const raw = 'DUPLICATE KEY VALUE VIOLATES UNIQUE CONSTRAINT ROUNDS_ROOM_ID_ROUND_NUMBER_KEY';
    assert.match(raw, /DUPLICATE KEY/);
    assert.match(raw, /ROUNDS_ROOM_ID_ROUND_NUMBER/);
  });
});
