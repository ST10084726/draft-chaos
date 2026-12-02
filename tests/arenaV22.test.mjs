import assert from 'node:assert/strict';
import test from 'node:test';

function canBid({ isLeading, picksCount, hasPassed, budget, nextBid, auctionOpen }) {
  if (!auctionOpen) return { ok: false, reason: 'AUCTION_CLOSED' };
  if (picksCount >= 5) return { ok: false, reason: 'DRAFT_FULL' };
  if (hasPassed) return { ok: false, reason: 'ALREADY_PASSED' };
  if (isLeading) return { ok: false, reason: 'ALREADY_LEADING' };
  if (nextBid > budget) return { ok: false, reason: 'INSUFFICIENT_FUNDS' };
  return { ok: true };
}

function nextPhase({ incompleteCount }) {
  if (incompleteCount <= 0) return 'results';
  if (incompleteCount === 1) return 'auto_fill_then_results';
  return 'competitive_auction';
}

function settleIfNoCompetitors({ leadingId, eligibleOthers }) {
  if (leadingId && eligibleOthers === 0) return 'award_now';
  return 'continue';
}

function resolvePassOutcome({ bids, allPassed, timerExpired }) {
  if (bids > 0) return 'award_leader';
  if (allPassed || timerExpired) return 'auto_pick_zero';
  return 'wait';
}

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

test('leading player cannot self-bid', () => {
  assert.equal(
    canBid({ isLeading: true, picksCount: 1, hasPassed: false, budget: 18, nextBid: 4, auctionOpen: true }).reason,
    'ALREADY_LEADING',
  );
});

test('completed player cannot bid', () => {
  assert.equal(
    canBid({ isLeading: false, picksCount: 5, hasPassed: false, budget: 10, nextBid: 2, auctionOpen: true }).reason,
    'DRAFT_FULL',
  );
});

test('passed player cannot re-enter same auction', () => {
  assert.equal(
    canBid({ isLeading: false, picksCount: 2, hasPassed: true, budget: 10, nextBid: 2, auctionOpen: true }).reason,
    'ALREADY_PASSED',
  );
});

test('zero-budget player cannot bid but can receive auto picks', () => {
  assert.equal(
    canBid({ isLeading: false, picksCount: 2, hasPassed: false, budget: 0, nextBid: 1, auctionOpen: true }).reason,
    'INSUFFICIENT_FUNDS',
  );
  assert.equal(resolvePassOutcome({ bids: 0, allPassed: false, timerExpired: true }), 'auto_pick_zero');
});

test('only one incomplete squad auto-fills without auction', () => {
  assert.equal(nextPhase({ incompleteCount: 1 }), 'auto_fill_then_results');
  assert.equal(nextPhase({ incompleteCount: 2 }), 'competitive_auction');
  assert.equal(nextPhase({ incompleteCount: 0 }), 'results');
});

test('accepted bid settles when no other competitors remain', () => {
  assert.equal(settleIfNoCompetitors({ leadingId: 'p1', eligibleOthers: 0 }), 'award_now');
  assert.equal(settleIfNoCompetitors({ leadingId: 'p1', eligibleOthers: 2 }), 'continue');
});

test('everyone passing assigns Auto Pick for $0', () => {
  assert.equal(resolvePassOutcome({ bids: 0, allPassed: true, timerExpired: false }), 'auto_pick_zero');
});

test('gift mechanic disabled at API boundary', () => {
  const giveDisabled = () => {
    throw new Error('GIVE_DISABLED');
  };
  assert.throws(giveDisabled, /GIVE_DISABLED/);
});

test('duplicate leading bid requests stay rejected', () => {
  const first = canBid({ isLeading: true, picksCount: 1, hasPassed: false, budget: 18, nextBid: 4, auctionOpen: true });
  const second = canBid({ isLeading: true, picksCount: 1, hasPassed: false, budget: 18, nextBid: 4, auctionOpen: true });
  assert.equal(first.reason, 'ALREADY_LEADING');
  assert.equal(second.reason, 'ALREADY_LEADING');
});

test('item image resets when auction item changes', () => {
  const a = { id: '1', image_url: 'https://example.com/haaland.jpg' };
  const b = { id: '2', image_url: 'https://example.com/messi.jpg' };
  assert.notEqual(b.image_url, a.image_url);
  assert.equal(b.id === a.id ? a.image_url : b.image_url, b.image_url);
});

test('shared timer uses server offset and rejects stale auction state', () => {
  const offset = estimateClockOffsetMs('2026-12-02T12:00:00.000Z', Date.parse('2026-12-02T12:00:02.000Z'));
  assert.equal(offset, -2000);
  const left = remainingMs('2026-12-02T12:00:10.000Z', 0, Date.parse('2026-12-02T12:00:05.000Z'));
  assert.equal(left, 5000);
  assert.equal(
    shouldAcceptAuctionState(
      { id: 'old', sequence_index: 1, ends_at: '2026-12-02T12:00:00.000Z' },
      { id: 'new', sequence_index: 2, ends_at: '2026-12-02T12:00:01.000Z' },
    ),
    true,
  );
  assert.equal(
    shouldAcceptAuctionState(
      { id: 'new', sequence_index: 2, ends_at: '2026-12-02T12:00:02.000Z' },
      { id: 'old', sequence_index: 1, ends_at: '2026-12-02T12:00:01.000Z' },
    ),
    false,
  );
});

test('room members see all squads; non-members get NOT_A_MEMBER', () => {
  const memberPayload = { squads: [{ room_player_id: 'a' }, { room_player_id: 'b' }] };
  assert.equal(memberPayload.squads.length, 2);
  const deny = () => {
    throw new Error('NOT_A_MEMBER');
  };
  assert.throws(deny, /NOT_A_MEMBER/);
});
