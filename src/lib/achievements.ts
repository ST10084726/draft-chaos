import type { PostDraftState } from '@/lib/gameTypes';

export interface Achievement {
  id: string;
  title: string;
  description: string;
  emoji: string;
}

const DEFS: Record<string, Omit<Achievement, 'id'>> = {
  certified_chef: {
    title: 'Certified Chef',
    description: 'Win a round',
    emoji: '👨‍🍳',
  },
  budget_merchant: {
    title: 'Budget Merchant',
    description: 'Finish a draft spending $10 or less',
    emoji: '🪙',
  },
  perfect_budget: {
    title: 'Perfect Budget',
    description: 'Spend exactly $20',
    emoji: '💯',
  },
  speed_demon: {
    title: 'Speed Demon',
    description: 'Lock five picks in under 25 seconds',
    emoji: '⚡',
  },
  comeback_merchant: {
    title: 'Comeback Merchant',
    description: 'Win a round after ranking last earlier',
    emoji: '📈',
  },
  peoples_champion: {
    title: 'People\'s Champion',
    description: 'Receive the most votes in the session',
    emoji: '🗳️',
  },
  professional_fraud: {
    title: 'Professional Fraud',
    description: 'Finish last in a completed session',
    emoji: '🤡',
  },
  aura_overload: {
    title: 'Aura Overload',
    description: 'Win multiple rounds in one session',
    emoji: '✨',
  },
};

export function achievementMeta(id: string): Achievement | null {
  const def = DEFS[id];
  if (!def) return null;
  return { id, ...def };
}

/** Local-only speed flag — set when a draft completes quickly. */
const SPEED_KEY = 'dc_speed_demon_players';

export function markSpeedDemon(roomPlayerId: string) {
  try {
    const raw = sessionStorage.getItem(SPEED_KEY);
    const set = new Set<string>(raw ? (JSON.parse(raw) as string[]) : []);
    set.add(roomPlayerId);
    sessionStorage.setItem(SPEED_KEY, JSON.stringify([...set]));
  } catch {
    /* ignore */
  }
}

export function hadSpeedDemon(roomPlayerId: string): boolean {
  try {
    const raw = sessionStorage.getItem(SPEED_KEY);
    if (!raw) return false;
    return (JSON.parse(raw) as string[]).includes(roomPlayerId);
  } catch {
    return false;
  }
}

/** Cosmetic achievements derived from authoritative scores/lineups. Never awards points. */
export function computeAchievements(
  state: PostDraftState,
  viewerPlayerId?: string,
): Achievement[] {
  const earned = new Set<string>();
  const me = viewerPlayerId ?? state.me_room_player_id;
  const myScores = state.round_history.flatMap((h) =>
    h.scores.filter((s) => s.room_player_id === me),
  );
  const myLineup = state.lineups.find((l) => l.room_player_id === me);
  const myCurrent = state.scores.find((s) => s.room_player_id === me);

  if (myScores.some((s) => s.is_winner) || myCurrent?.is_winner) {
    earned.add('certified_chef');
  }

  const spent = myCurrent?.money_spent ?? myLineup?.money_spent;
  if (spent != null && spent <= 10 && (myLineup?.picks.length ?? 0) >= 5) {
    earned.add('budget_merchant');
  }
  if (spent === 20) earned.add('perfect_budget');

  if (hadSpeedDemon(me)) earned.add('speed_demon');

  const wins = myScores.filter((s) => s.is_winner).length + (myCurrent?.is_winner ? 1 : 0);
  if (wins >= 2) earned.add('aura_overload');

  // Comeback: was last in an earlier round, then won a later round
  const history = [...state.round_history].sort((a, b) => a.round_number - b.round_number);
  let wasLast = false;
  for (const entry of history) {
    const mine = entry.scores.find((s) => s.room_player_id === me);
    if (!mine) continue;
    const maxPlace = Math.max(...entry.scores.map((s) => s.placement));
    if (wasLast && mine.is_winner) earned.add('comeback_merchant');
    if (mine.placement === maxPlace && entry.scores.length > 1) wasLast = true;
  }
  if (wasLast && myCurrent?.is_winner) earned.add('comeback_merchant');

  const votesByPlayer = new Map<string, number>();
  for (const row of state.leaderboard) {
    votesByPlayer.set(row.room_player_id, row.votes_received);
  }
  const maxVotes = Math.max(0, ...votesByPlayer.values());
  if (maxVotes > 0 && (votesByPlayer.get(me) ?? 0) === maxVotes) {
    earned.add('peoples_champion');
  }

  if (state.room.status === 'finished' && state.leaderboard.length > 1) {
    const last = state.leaderboard[state.leaderboard.length - 1];
    if (last?.room_player_id === me) earned.add('professional_fraud');
  }

  return [...earned]
    .map((id) => achievementMeta(id))
    .filter((a): a is Achievement => Boolean(a));
}

export function computePlayerAchievements(state: PostDraftState): Map<string, Achievement[]> {
  const map = new Map<string, Achievement[]>();
  for (const row of state.leaderboard) {
    map.set(row.room_player_id, computeAchievements(state, row.room_player_id));
  }
  return map;
}
