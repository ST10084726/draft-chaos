/** Shared multiplayer Live Pick duration (seconds). Must match server default. */
export const AUCTION_DURATION_SECONDS = 30;

export function nextBidDeadlineIso(
  fromMs: number = Date.now(),
  durationSec: number = AUCTION_DURATION_SECONDS,
): string {
  return new Date(fromMs + durationSec * 1000).toISOString();
}

/** Pure helper: accepted bids always reset to a full window from server now. */
export function resetDeadlineAfterBid(serverNowIso: string, durationSec = AUCTION_DURATION_SECONDS): string {
  const t = new Date(serverNowIso).getTime();
  if (Number.isNaN(t)) throw new Error('INVALID_SERVER_TIME');
  return nextBidDeadlineIso(t, durationSec);
}
