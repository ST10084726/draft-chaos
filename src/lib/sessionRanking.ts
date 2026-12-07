/** Competition ranking for session totals (ties share rank; next rank skips). */

export interface RankedRow<T> {
  row: T;
  rank: number;
}

export function competitionRanksByScore<T extends { score: number }>(rows: T[]): Array<T & { rank: number }> {
  const sorted = [...rows].sort((a, b) => b.score - a.score);
  let rank = 1;
  return sorted.map((row, index) => {
    if (index > 0 && row.score < sorted[index - 1]!.score) {
      rank = index + 1;
    }
    return { ...row, rank };
  });
}

export function formatPlacementLabel(place: number): string {
  if (place === 1) return '1st';
  if (place === 2) return '2nd';
  if (place === 3) return '3rd';
  return `${place}th`;
}

export function sessionWinnerHeadline(rows: Array<{ rank: number; score: number }>): {
  kind: 'single' | 'joint' | 'complete_draw';
  title: string;
} {
  if (rows.length === 0) return { kind: 'single', title: 'Session complete' };
  const topScore = rows[0]!.score;
  const leaders = rows.filter((r) => r.rank === 1);
  const allSame = rows.every((r) => r.score === topScore);
  if (allSame && rows.length > 1) {
    return { kind: 'complete_draw', title: 'Complete draw' };
  }
  if (leaders.length > 1) {
    return { kind: 'joint', title: 'Joint winners' };
  }
  return { kind: 'single', title: 'Overall winner' };
}