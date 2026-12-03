/** Shared integer virtual-dollar affordability rules (Solo + Arena + Battle). */

export const STARTING_BUDGET = 20;
export const SQUAD_SLOTS = 5;

export type MoneyParseResult =
  | { ok: true; value: number }
  | { ok: false; reason: 'INVALID_AMOUNT' };

/** Accept only finite integer dollars (including 0). Reject negatives and malformed. */
export function parseMoneyAmount(raw: unknown): MoneyParseResult {
  if (typeof raw === 'number') {
    if (!Number.isFinite(raw) || !Number.isInteger(raw) || raw < 0) {
      return { ok: false, reason: 'INVALID_AMOUNT' };
    }
    return { ok: true, value: raw };
  }
  if (typeof raw === 'string' && raw.trim() !== '') {
    const n = Number(raw);
    if (!Number.isFinite(n) || !Number.isInteger(n) || n < 0) {
      return { ok: false, reason: 'INVALID_AMOUNT' };
    }
    return { ok: true, value: n };
  }
  return { ok: false, reason: 'INVALID_AMOUNT' };
}

/**
 * Fundamental rule: affordable when required amount <= available budget.
 * No remaining-slot money reservation.
 */
export function isAffordable(balance: unknown, price: unknown): {
  ok: boolean;
  reason?: 'INSUFFICIENT_FUNDS' | 'INVALID_AMOUNT';
  remaining?: number;
} {
  const bal = parseMoneyAmount(balance);
  const cost = parseMoneyAmount(price);
  if (!bal.ok || !cost.ok) return { ok: false, reason: 'INVALID_AMOUNT' };
  if (cost.value > bal.value) return { ok: false, reason: 'INSUFFICIENT_FUNDS' };
  return { ok: true, remaining: bal.value - cost.value };
}

export function canSpendEntireBalance(balance: number, price: number): boolean {
  return isAffordable(balance, price).ok && balance - price === 0;
}

export interface BudgetIntegrity {
  ok: boolean;
  startingBudget: number;
  remainingBudget: number;
  settledSpending: number;
  expectedRemaining: number;
  issues: string[];
}

/**
 * Invariant: startingBudget = remainingBudget + totalSettledSpending
 * Pending bids must not be included in settledSpending.
 */
export function checkBudgetIntegrity(options: {
  startingBudget?: number;
  remainingBudget: number;
  settledSpending: number;
}): BudgetIntegrity {
  const startingBudget = options.startingBudget ?? STARTING_BUDGET;
  const { remainingBudget, settledSpending } = options;
  const issues: string[] = [];

  if (!Number.isInteger(remainingBudget) || remainingBudget < 0) {
    issues.push('remaining_budget_invalid');
  }
  if (!Number.isInteger(settledSpending) || settledSpending < 0) {
    issues.push('settled_spending_invalid');
  }
  if (remainingBudget > startingBudget) {
    issues.push('remaining_exceeds_starting');
  }
  const expectedRemaining = startingBudget - settledSpending;
  if (remainingBudget !== expectedRemaining) {
    issues.push('balance_mismatch');
  }

  return {
    ok: issues.length === 0,
    startingBudget,
    remainingBudget,
    settledSpending,
    expectedRemaining,
    issues,
  };
}

/** Soft diagnostic log — never throws; never dumps DB internals. */
export function logBudgetAnomaly(context: string, integrity: BudgetIntegrity): void {
  if (integrity.ok) return;
  if (typeof console !== 'undefined' && console.warn) {
    console.warn(`[budget] ${context}: ${integrity.issues.join(',')}`, {
      remaining: integrity.remainingBudget,
      settled: integrity.settledSpending,
      expected: integrity.expectedRemaining,
    });
  }
}

export function categoryFamilyCapacityNeeded(playerCount: number, slots = SQUAD_SLOTS): number {
  return Math.max(0, playerCount) * slots;
}

export function hasCategoryFamilyCapacity(uniqueFamilies: number, playerCount: number): boolean {
  return uniqueFamilies >= categoryFamilyCapacityNeeded(playerCount);
}
