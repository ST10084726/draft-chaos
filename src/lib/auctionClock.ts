/** Server-authoritative auction countdown + ordered state sync helpers. */

export function estimateClockOffsetMs(serverTimeIso: string, receivedAtMs = Date.now()): number {
  const serverMs = new Date(serverTimeIso).getTime();
  if (Number.isNaN(serverMs)) return 0;
  return serverMs - receivedAtMs;
}

export function remainingMs(endsAtIso: string, clockOffsetMs: number, nowMs = Date.now()): number {
  const ends = new Date(endsAtIso).getTime();
  if (Number.isNaN(ends)) return 0;
  return ends - (nowMs + clockOffsetMs);
}

export function remainingSeconds(endsAtIso: string, clockOffsetMs: number, nowMs = Date.now()): number {
  return Math.max(0, Math.ceil(remainingMs(endsAtIso, clockOffsetMs, nowMs) / 1000));
}

export type AuctionSyncSlice = {
  sequence_index?: number;
  ends_at?: string;
  id?: string;
  status?: string;
  current_bid?: number | null;
  highest_bidder_id?: string | null;
  passed_ids?: string[] | null;
};

function statusRank(status: string | null | undefined): number {
  if (!status || status === 'open') return 0;
  return 1;
}

/**
 * Reject stale payloads when a newer auction sequence / bid / close already arrived.
 * Equal economics still accept so pass/squad refreshes apply.
 */
export function shouldAcceptAuctionState(
  prev: AuctionSyncSlice | null | undefined,
  next: AuctionSyncSlice | null | undefined,
  prevVersion?: number | null,
  nextVersion?: number | null,
): boolean {
  if (!next) return false;
  if (!prev) return true;

  if (
    typeof prevVersion === 'number' &&
    typeof nextVersion === 'number' &&
    !Number.isNaN(prevVersion) &&
    !Number.isNaN(nextVersion)
  ) {
    if (nextVersion < prevVersion) return false;
    if (nextVersion > prevVersion) return true;
  }

  const prevSeq = prev.sequence_index ?? -1;
  const nextSeq = next.sequence_index ?? -1;
  if (nextSeq < prevSeq) return false;
  if (nextSeq > prevSeq) return true;

  if (prev.id && next.id && prev.id !== next.id) return true;

  const prevStatus = statusRank(prev.status);
  const nextStatus = statusRank(next.status);
  if (nextStatus !== prevStatus) return nextStatus >= prevStatus;

  const prevBid = prev.current_bid ?? -1;
  const nextBid = next.current_bid ?? -1;
  if (nextBid !== prevBid) return nextBid >= prevBid;

  const prevLeader = prev.highest_bidder_id ?? '';
  const nextLeader = next.highest_bidder_id ?? '';
  if (nextLeader !== prevLeader && nextBid >= prevBid) return true;

  const prevEnds = prev.ends_at ? new Date(prev.ends_at).getTime() : 0;
  const nextEnds = next.ends_at ? new Date(next.ends_at).getTime() : 0;
  if (nextEnds < prevEnds) return false;

  const prevPasses = prev.passed_ids?.length ?? 0;
  const nextPasses = next.passed_ids?.length ?? 0;
  if (nextPasses < prevPasses && nextBid === prevBid && nextEnds === prevEnds) return false;

  return true;
}
