/** Shared group item skips (V3.11) — mirrors resolve_no_bid_auction on the server. */

export const GROUP_SKIPS_TOTAL = 2;

export type GroupSkipPlayer = {
  id: string;
  incomplete: boolean;
};

export type NoBidSkipOutcome = { type: 'skip'; nextSkips: number };
export type NoBidForceOutcome = { type: 'force'; targetId: string };
export type NoBidOutcome = NoBidSkipOutcome | NoBidForceOutcome;

/** Everyone passed with no bid: consume one group skip or force-allocate. */
export function resolveNoBidWithGroupSkips({
  groupSkipsRemaining,
  players,
  openerIndex,
}: {
  groupSkipsRemaining: number;
  players: GroupSkipPlayer[];
  openerIndex: number;
}): NoBidOutcome {
  const incomplete = players.filter((p) => p.incomplete);
  if (incomplete.length === 0) {
    return { type: 'skip', nextSkips: Math.max(0, groupSkipsRemaining) };
  }

  const safe = Math.max(0, Math.min(GROUP_SKIPS_TOTAL, Math.floor(groupSkipsRemaining)));
  if (safe > 0) {
    return { type: 'skip', nextSkips: safe - 1 };
  }

  const idx =
    ((openerIndex % incomplete.length) + incomplete.length) % incomplete.length;
  return { type: 'force', targetId: incomplete[idx]!.id };
}

/** Solo mirror: unanimous skip without a bid. */
export function soloGroupSkipResult(
  groupSkipsRemaining: number,
): { action: 'discard' | 'force'; nextSkips: number } {
  const safe = Math.max(0, Math.min(GROUP_SKIPS_TOTAL, Math.floor(groupSkipsRemaining)));
  if (safe > 0) {
    return { action: 'discard', nextSkips: safe - 1 };
  }
  return { action: 'force', nextSkips: 0 };
}