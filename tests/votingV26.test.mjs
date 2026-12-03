import assert from 'node:assert/strict';
import test from 'node:test';

/** Pure voting rule helpers mirroring V2.6 SQL behaviour. */

function canCastVote({ status, phaseEndsAt, now, voterId, targetId, eligibleIds }) {
  if (status !== 'voting') return { ok: false, reason: 'VOTING_CLOSED' };
  if (phaseEndsAt != null && now > phaseEndsAt) return { ok: false, reason: 'VOTING_CLOSED' };
  if (!eligibleIds.includes(voterId)) return { ok: false, reason: 'NOT_A_MEMBER' };
  if (!eligibleIds.includes(targetId)) return { ok: false, reason: 'INVALID_VOTE_TARGET' };
  return { ok: true };
}

function upsertVote(votes, voterId, targetId) {
  const next = votes.filter((v) => v.voterId !== voterId);
  next.push({ voterId, targetId });
  return next;
}

function tallyVotes(eligibleIds, votes) {
  const counts = Object.fromEntries(eligibleIds.map((id) => [id, 0]));
  for (const v of votes) {
    if (counts[v.targetId] != null) counts[v.targetId] += 1;
  }
  return counts;
}

function finalizeVoting(eligibleIds, votes) {
  const counts = tallyVotes(eligibleIds, votes);
  const max = Math.max(0, ...Object.values(counts));
  const votesCast = votes.length;
  const abstentions = Math.max(0, eligibleIds.length - votesCast);

  if (max === 0) {
    return {
      headline: 'No votes submitted',
      isDraw: true,
      winnerIds: [],
      reaction: 'DEMOCRACY IS COOKED',
      votesCast,
      abstentions,
      placements: Object.fromEntries(eligibleIds.map((id) => [id, eligibleIds.length])),
    };
  }

  const winners = eligibleIds.filter((id) => counts[id] === max);
  const sorted = [...eligibleIds].sort((a, b) => counts[b] - counts[a] || a.localeCompare(b));
  const placements = {};
  let place = 1;
  let prev = null;
  sorted.forEach((id, idx) => {
    if (prev == null) place = 1;
    else if (counts[id] < prev) place = idx + 1;
    placements[id] = place;
    prev = counts[id];
  });

  return {
    headline: winners.length > 1 ? "IT'S A DRAW — SHARED AURA" : `${winners[0]} TAKES THE ROUND`,
    isDraw: winners.length > 1,
    winnerIds: winners,
    reaction: winners.length > 1 ? 'ABSOLUTE CINEMA' : 'LET HIM COOK',
    votesCast,
    abstentions,
    placements,
    counts,
  };
}

test('self-voting is allowed', () => {
  const res = canCastVote({
    status: 'voting',
    phaseEndsAt: Date.now() + 30_000,
    now: Date.now(),
    voterId: 'p1',
    targetId: 'p1',
    eligibleIds: ['p1', 'p2'],
  });
  assert.equal(res.ok, true);
});

test('changing a vote updates existing row (no duplicate)', () => {
  let votes = upsertVote([], 'p1', 'p2');
  votes = upsertVote(votes, 'p1', 'p1');
  assert.equal(votes.length, 1);
  assert.equal(votes[0].targetId, 'p1');
});

test('late votes after deadline are rejected', () => {
  const ends = 1_000;
  const res = canCastVote({
    status: 'voting',
    phaseEndsAt: ends,
    now: ends + 1,
    voterId: 'p1',
    targetId: 'p2',
    eligibleIds: ['p1', 'p2'],
  });
  assert.equal(res.reason, 'VOTING_CLOSED');
});

test('everyone voting for themselves is a draw', () => {
  const ids = ['a', 'b', 'c'];
  const votes = ids.map((id) => ({ voterId: id, targetId: id }));
  const result = finalizeVoting(ids, votes);
  assert.equal(result.isDraw, true);
  assert.deepEqual(result.winnerIds.sort(), ids);
});

test('tied results share winners without inventing a single champ', () => {
  const result = finalizeVoting(
    ['a', 'b', 'c'],
    [
      { voterId: 'a', targetId: 'a' },
      { voterId: 'b', targetId: 'b' },
      { voterId: 'c', targetId: 'a' },
    ],
  );
  // a has 2, b has 1 — not a tie
  assert.equal(result.isDraw, false);
  assert.deepEqual(result.winnerIds, ['a']);

  const tie = finalizeVoting(
    ['a', 'b'],
    [
      { voterId: 'a', targetId: 'b' },
      { voterId: 'b', targetId: 'a' },
    ],
  );
  assert.equal(tie.isDraw, true);
  assert.deepEqual(tie.winnerIds.sort(), ['a', 'b']);
});

test('no votes submitted', () => {
  const result = finalizeVoting(['a', 'b', 'c'], []);
  assert.equal(result.headline, 'No votes submitted');
  assert.equal(result.winnerIds.length, 0);
  assert.equal(result.abstentions, 3);
});

test('abstentions counted when some players skip voting', () => {
  const result = finalizeVoting(
    ['a', 'b', 'c', 'd'],
    [
      { voterId: 'a', targetId: 'b' },
      { voterId: 'b', targetId: 'b' },
    ],
  );
  assert.equal(result.votesCast, 2);
  assert.equal(result.abstentions, 2);
});
