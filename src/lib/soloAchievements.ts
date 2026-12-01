import type { Achievement } from '@/lib/achievements';
import type { SoloDraftState } from '@/lib/soloDraft';
import { SOLO_BUDGET } from '@/lib/soloDraft';

export function soloDraftAchievements(state: SoloDraftState): Achievement[] {
  if (!state.completed) return [];
  const spent = SOLO_BUDGET - state.budget;
  const earned: Achievement[] = [];

  if (spent <= 10) {
    earned.push({
      id: 'budget_merchant',
      title: 'Budget Merchant',
      description: 'Finished spending $10 or less',
      emoji: '🪙',
    });
  }
  if (spent === 20) {
    earned.push({
      id: 'perfect_budget',
      title: 'Perfect Budget',
      description: 'Spent exactly $20',
      emoji: '💯',
    });
  }
  if (state.budget > 0 && spent < 20) {
    earned.push({
      id: 'left_money',
      title: 'Fiscal Sus',
      description: 'Completed with money left',
      emoji: '🏦',
    });
  }
  const elapsed = Date.now() - state.startedAt;
  if (!state.timedOut && elapsed < 25_000) {
    earned.push({
      id: 'speed_demon',
      title: 'Speed Demon',
      description: 'Locked five picks in under 25 seconds',
      emoji: '⚡',
    });
  }
  if (state.timedOut) {
    earned.push({
      id: 'timeout_merchant',
      title: 'Timeout Merchant',
      description: 'Clock ran out — autofill did the cooking',
      emoji: '⏰',
    });
  }
  const autos = state.picks.filter((p) => p.is_auto_filled).length;
  if (autos === 0) {
    earned.push({
      id: 'manual_lock',
      title: 'Hands-On Chaos',
      description: 'All five picks chosen manually',
      emoji: '🖐️',
    });
  }
  const legendaries = state.picks.filter((p) => p.price_paid >= 9).length;
  if (legendaries >= 2) {
    earned.push({
      id: 'expensive_taste',
      title: 'Expensive Taste',
      description: 'Drafted two or more $9–$10 picks',
      emoji: '💎',
    });
  }

  return earned;
}

export function soloFeedbackLine(state: SoloDraftState): string {
  const spent = SOLO_BUDGET - state.budget;
  if (state.timedOut) return 'THE CLOCK COOKED FOR YOU.';
  if (spent === 20) return 'PERFECT BUDGET. ABSOLUTE CINEMA.';
  if (spent <= 8) return 'BUDGET MERCHANT ENERGY.';
  if (state.picks.some((p) => p.price_paid >= 9)) return 'BRO THINKS HE\'S HIM.';
  return 'GENERATIONAL PRACTICE SESSION.';
}
