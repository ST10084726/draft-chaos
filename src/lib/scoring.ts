/** Pure scoring helpers mirrored by Milestone 5 SQL. */

export const PLACE_POINTS = { 1: 100, 2: 60, 3: 30, rest: 10 } as const;

export function pointsForPlacement(place: number): number {
  if (place === 1) return PLACE_POINTS[1];
  if (place === 2) return PLACE_POINTS[2];
  if (place === 3) return PLACE_POINTS[3];
  return PLACE_POINTS.rest;
}

export interface VoteTallyInput {
  id: string;
  votes: number;
  moneySpent?: number;
}

export interface PlacementResult extends VoteTallyInput {
  placement: number;
  points: number;
  isWinner: boolean;
}

/** Competition ranking: ties share place; next place skips. */
export function computePlacements(entries: VoteTallyInput[]): PlacementResult[] {
  const sorted = [...entries].sort((a, b) => {
    if (b.votes !== a.votes) return b.votes - a.votes;
    const spendA = a.moneySpent ?? 0;
    const spendB = b.moneySpent ?? 0;
    if (spendA !== spendB) return spendA - spendB;
    return a.id.localeCompare(b.id);
  });

  let place = 1;
  return sorted.map((entry, index) => {
    if (index > 0 && entry.votes < sorted[index - 1].votes) {
      place = index + 1;
    }
    return {
      ...entry,
      placement: place,
      points: pointsForPlacement(place),
      isWinner: place === 1,
    };
  });
}

export const WINNER_PHRASES = [
  'CERTIFIED CHEF',
  'LET HIM COOK',
  'ABSOLUTE CINEMA',
  'GENERATIONAL AURA',
] as const;

export const LOSER_PHRASES = ['BRO IS COOKED', 'PROFESSIONAL FRAUD', 'BUDGET MERCHANT'] as const;

export function winnerPhraseFor(opts: {
  isDraw: boolean;
  moneySpent: number;
  maxVotes: number;
  playerCount: number;
}): (typeof WINNER_PHRASES)[number] {
  if (opts.isDraw) return 'ABSOLUTE CINEMA';
  if (opts.maxVotes >= 2 && opts.playerCount > 2) return 'GENERATIONAL AURA';
  if (opts.moneySpent <= 12) return 'LET HIM COOK';
  return 'CERTIFIED CHEF';
}
