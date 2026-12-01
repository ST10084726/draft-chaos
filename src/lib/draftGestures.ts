/** Pure helpers for swipe + pending locks (unit-tested). */

export const SWIPE_BUY_THRESHOLD = 90;
export const SWIPE_SKIP_THRESHOLD = -90;

export type SwipeDecision = 'buy' | 'skip' | 'cancel';

export function decideSwipeAction(deltaX: number, threshold = SWIPE_BUY_THRESHOLD): SwipeDecision {
  if (deltaX >= threshold) return 'buy';
  if (deltaX <= -threshold) return 'skip';
  return 'cancel';
}

/**
 * Simulates client-side pending + idempotent action-id reuse.
 * Backend mirrors this with last_action_id; here we prove double-submit safety.
 */
export function createActionGate() {
  let pending = false;
  const seen = new Set<string>();
  const results = new Map<string, string>();

  return {
    get pending() {
      return pending;
    },
    async run(actionId: string, work: () => Promise<string>) {
      if (seen.has(actionId)) {
        return { status: 'idempotent' as const, value: results.get(actionId)! };
      }
      if (pending) {
        return { status: 'rejected_busy' as const, value: null };
      }
      pending = true;
      try {
        const value = await work();
        seen.add(actionId);
        results.set(actionId, value);
        return { status: 'ok' as const, value };
      } finally {
        pending = false;
      }
    },
  };
}
