/** Authoritative acquisition-price helpers for Draft Chaos V2.9. */

export type AllocationKind =
  | 'purchased'
  | 'forced'
  | 'gifted'
  | 'free_pass'
  | 'free_timeout'
  | 'free_autofill'
  | string
  | null
  | undefined;

const FREE_KINDS = new Set([
  'forced',
  'gifted',
  'free_pass',
  'free_timeout',
  'free_autofill',
]);

/** True when the pick must never charge the player. */
export function isFreeAllocation(kind: AllocationKind, pricePaid?: number | null): boolean {
  if (typeof pricePaid === 'number' && pricePaid === 0) return true;
  if (!kind) return false;
  return FREE_KINDS.has(kind) || kind.startsWith('free_');
}

/** Squad / recap label — FREE for zero-cost allocations, else $N. */
export function formatAcquisitionPrice(
  pricePaid: number | null | undefined,
  kind?: AllocationKind,
): string {
  const price = Number(pricePaid ?? 0);
  if (isFreeAllocation(kind, price) || price === 0) return 'FREE';
  return `$${price}`;
}

/** Actual money spent toward budget (free allocations contribute 0). */
export function actualAcquisitionPrice(
  pricePaid: number | null | undefined,
  kind?: AllocationKind,
): number {
  const price = Number(pricePaid ?? 0);
  if (isFreeAllocation(kind, price)) return 0;
  return Math.max(0, price);
}

export function sumActualSpending(
  picks: Array<{ price_paid?: number | null; allocation_kind?: AllocationKind; is_auto_filled?: boolean }>,
): number {
  return picks.reduce((sum, p) => {
    const kind =
      p.allocation_kind ??
      (p.is_auto_filled ? 'free_autofill' : 'purchased');
    return sum + actualAcquisitionPrice(p.price_paid, kind);
  }, 0);
}

/** Invariant: remaining = starting − sum(actual acquisition prices). */
export function checkBudgetInvariant(options: {
  startingBudget: number;
  remainingBudget: number;
  picks: Array<{ price_paid?: number | null; allocation_kind?: AllocationKind; is_auto_filled?: boolean }>;
}): { ok: boolean; expectedRemaining: number; spent: number } {
  const spent = sumActualSpending(options.picks);
  const expectedRemaining = options.startingBudget - spent;
  return {
    ok: expectedRemaining === options.remainingBudget,
    expectedRemaining,
    spent,
  };
}
