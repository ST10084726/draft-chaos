export type BudgetTone = 'ok' | 'warn' | 'danger';

export function budgetTone(remaining: number, starting = 20): BudgetTone {
  const pct = starting > 0 ? remaining / starting : 0;
  if (pct > 0.4) return 'ok';
  if (pct > 0.15) return 'warn';
  return 'danger';
}
