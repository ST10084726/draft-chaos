import assert from 'node:assert/strict';
import { describe, it } from 'node:test';
import {
  competitionRanksByScore,
  formatPlacementLabel,
  sessionWinnerHeadline,
} from '../src/lib/sessionRanking.ts';

describe('session competition ranking', () => {
  it('applies standard competition ranks for ties', () => {
    const scores = [300, 300, 200, 200, 150, 100, 100, 50];
    const rows = scores.map((score, i) => ({ room_player_id: `p${i}`, score }));
    const ranked = competitionRanksByScore(rows);
    const ranks = ranked.map((r) => r.rank);
    assert.deepEqual(ranks, [1, 1, 3, 3, 5, 6, 6, 8]);
  });

  it('formats placement labels', () => {
    assert.equal(formatPlacementLabel(1), '1st');
    assert.equal(formatPlacementLabel(3), '3rd');
    assert.equal(formatPlacementLabel(8), '8th');
  });

  it('detects joint and complete draws', () => {
    const joint = competitionRanksByScore([
      { score: 10 },
      { score: 10 },
      { score: 5 },
    ]);
    assert.equal(sessionWinnerHeadline(joint).kind, 'joint');
    const all = competitionRanksByScore([{ score: 4 }, { score: 4 }]);
    assert.equal(sessionWinnerHeadline(all).kind, 'complete_draw');
  });
});