/** Pure auction bid feasibility helpers (mirrored by SQL RPCs). */

import { isAffordable, parseMoneyAmount } from '@/lib/affordability';

export interface AuctionCatalogItem {
  id: string;
  name: string;
  price: number;
}

/** Minimum legal bid: $1 when no bid yet, else current + $1. */
export function nextBidAmount(startingPrice: number, currentBid: number | null): number {
  if (currentBid == null) return Math.max(1, startingPrice || 1);
  return currentBid + 1;
}

export function isValidAuctionStartPrice(price: number): boolean {
  return Number.isInteger(price) && price >= 1 && price <= 5;
}

export function clampBidAmount(options: {
  amount: number;
  minNext: number;
  budget: number;
}): number {
  const { minNext, budget } = options;
  const floor = Math.max(minNext, 0);
  const capped = Math.min(Math.floor(options.amount), budget);
  return Math.max(floor, capped);
}

/**
 * Default Arena rule (V2.1+): bid-to-zero — no remaining-slot reserve.
 * Optional keepReserve mirrors rooms.settings.keep_reserve.
 */
export function canAffordAuctionBid(options: {
  bid: number;
  budget: number;
  picksCount: number;
  remainingCatalog: AuctionCatalogItem[];
  ownedIds: Set<string>;
  keepReserve?: boolean;
}): { ok: true } | { ok: false; reason: string } {
  const { bid, budget, picksCount, remainingCatalog, ownedIds, keepReserve = false } = options;
  if (picksCount >= 5) return { ok: false, reason: 'DRAFT_FULL' };

  const bidParsed = parseMoneyAmount(bid);
  if (!bidParsed.ok || bidParsed.value < 0) return { ok: false, reason: 'INVALID_BID' };

  const afford = isAffordable(budget, bid);
  if (!afford.ok) return { ok: false, reason: afford.reason ?? 'INSUFFICIENT_FUNDS' };

  if (!keepReserve) return { ok: true };

  const slotsAfter = 5 - (picksCount + 1);
  if (slotsAfter <= 0) return { ok: true };

  const cheap = remainingCatalog
    .filter((c) => !ownedIds.has(c.id))
    .map((c) => c.price)
    .sort((a, b) => a - b);

  if (cheap.length < slotsAfter) return { ok: false, reason: 'FEASIBILITY_BLOCK' };
  const need = cheap.slice(0, slotsAfter).reduce((s, p) => s + p, 0);
  if (need > budget - bid) return { ok: false, reason: 'FEASIBILITY_BLOCK' };
  return { ok: true };
}

export function canPassAuction(options: {
  isHighestBidder: boolean;
  picksCount: number;
  alreadyPassed: boolean;
}): { ok: true } | { ok: false; reason: string } {
  if (options.picksCount >= 5) return { ok: false, reason: 'DRAFT_FULL' };
  if (options.isHighestBidder) return { ok: false, reason: 'CANNOT_PASS_WHILE_LEADING' };
  if (options.alreadyPassed) return { ok: false, reason: 'ALREADY_PASSED' };
  return { ok: true };
}

export function shouldExtendDeadline(msLeft: number, thresholdMs = 3000): boolean {
  return msLeft >= 0 && msLeft < thresholdMs;
}

export function resolveAuctionClose(options: {
  nowMs: number;
  endsAtMs: number;
  currentBid: number | null;
  highestBidderId: string | null;
  allEligiblePassed: boolean;
}): 'wait' | 'award' | 'skip' {
  const expired = options.nowMs >= options.endsAtMs;
  if (!expired && !options.allEligiblePassed) return 'wait';
  if (options.highestBidderId && options.currentBid != null) return 'award';
  return 'skip';
}

export function pickAutofillItems(
  catalog: AuctionCatalogItem[],
  ownedIds: Set<string>,
  slotsNeeded: number,
  budget: number,
): AuctionCatalogItem[] {
  const picks: AuctionCatalogItem[] = [];
  const owned = new Set(ownedIds);
  let cash = budget;
  let need = slotsNeeded;
  while (need > 0) {
    const affordable = catalog
      .filter((c) => !owned.has(c.id) && c.price <= cash)
      .sort((a, b) => a.price - b.price || a.name.localeCompare(b.name))[0];
    if (affordable) {
      picks.push(affordable);
      owned.add(affordable.id);
      cash -= affordable.price;
      need -= 1;
      continue;
    }
    // Free allocation when cash is exhausted.
    const free = catalog
      .filter((c) => !owned.has(c.id))
      .sort((a, b) => a.price - b.price || a.name.localeCompare(b.name))[0];
    if (!free) break;
    picks.push({ ...free, price: 0 });
    owned.add(free.id);
    need -= 1;
  }
  return picks;
}
