/** Server-authoritative auction countdown helpers. */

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

/** Reject stale payloads when a newer auction sequence already arrived. */
export function shouldAcceptAuctionState(
  prev: { sequence_index?: number; ends_at?: string; id?: string } | null | undefined,
  next: { sequence_index?: number; ends_at?: string; id?: string } | null | undefined,
): boolean {
  if (!next) return false;
  if (!prev) return true;
  const prevSeq = prev.sequence_index ?? -1;
  const nextSeq = next.sequence_index ?? -1;
  if (nextSeq < prevSeq) return false;
  if (nextSeq > prevSeq) return true;
  if (prev.id && next.id && prev.id !== next.id) return nextSeq >= prevSeq;
  // Same lot: accept newer or equal deadline (extensions)
  const prevEnds = prev.ends_at ? new Date(prev.ends_at).getTime() : 0;
  const nextEnds = next.ends_at ? new Date(next.ends_at).getTime() : 0;
  return nextEnds >= prevEnds;
}
