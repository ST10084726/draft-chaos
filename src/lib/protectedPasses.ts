/** Pure helpers for Arena V2.7 protected-pass no-bid resolution. */

export const PROTECTED_PASSES_START = 2;

export type ProtectedPassPlayer = {
  id: string;
  protectedPasses: number;
  incomplete: boolean;
};

export type NoBidSkipOutcome = {
  type: 'skip';
  consumeFrom: string[];
};

export type NoBidForceOutcome = {
  type: 'force';
  targetId: string;
};

export type NoBidOutcome = NoBidSkipOutcome | NoBidForceOutcome;

export function canSkipWithProtection(passes: number): boolean {
  return Number.isFinite(passes) && passes > 0;
}

/**
 * Mirrors resolve_no_bid_auction:
 * - Scenario A: all incomplete have protection → skip + consume 1 from each
 * - Scenario B: otherwise force one unprotected incomplete via openerIndex rotation
 */
export function resolveNoBidOutcome({
  players,
  openerIndex,
}: {
  players: ProtectedPassPlayer[];
  openerIndex: number;
}): NoBidOutcome {
  const incomplete = players.filter((p) => p.incomplete);
  if (incomplete.length === 0) {
    return { type: 'skip', consumeFrom: [] };
  }

  const unprotected = incomplete.filter((p) => (p.protectedPasses ?? 0) <= 0);
  if (unprotected.length === 0) {
    return {
      type: 'skip',
      consumeFrom: incomplete.map((p) => p.id),
    };
  }

  const idx =
    ((openerIndex % unprotected.length) + unprotected.length) % unprotected.length;
  return {
    type: 'force',
    targetId: unprotected[idx]!.id,
  };
}

export type SoloSkipCard = {
  id?: string;
  name?: string;
  price?: number;
};

/**
 * Solo mirror of protected skip: discard when passes remain, else force-take.
 * `card` is accepted for call-site symmetry; outcome depends only on passes.
 */
export function soloSkipResult(
  passes: number,
  card?: SoloSkipCard | null,
): { action: 'discard' | 'force'; nextPasses: number } {
  void card;
  const safe = Math.max(0, Math.min(PROTECTED_PASSES_START, Math.floor(passes || 0)));
  if (canSkipWithProtection(safe)) {
    return { action: 'discard', nextPasses: safe - 1 };
  }
  return { action: 'force', nextPasses: safe };
}
