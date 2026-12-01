/** Pure auction bid feasibility helpers (mirrored by SQL RPCs). */

export interface AuctionCatalogItem {
  id: string;
  name: string;
  price: number;
}

export function nextBidAmount(startingPrice: number, currentBid: number | null): number {
  if (currentBid == null) return startingPrice;
  return currentBid + 1;
}

export function isValidStartPrice(price: number): boolean {
  return Number.isInteger(price) && price >= 1 && price <= 5;
}

export function canAffordAuctionBid(options: {
  bid: number;
  budget: number;
  picksCount: number;
  remainingCatalog: AuctionCatalogItem[];
  ownedIds: Set<string>;
}): { ok: true } | { ok: false; reason: string } {
  const { bid, budget, picksCount, remainingCatalog, ownedIds } = options;
  if (picksCount >= 5) return { ok: false, reason: 'DRAFT_FULL' };
  if (!Number.isInteger(bid) || bid < 1) return { ok: false, reason: 'INVALID_BID' };
  if (bid > budget) return { ok: false, reason: 'INSUFFICIENT_FUNDS' };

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
    const next = catalog
      .filter((c) => !owned.has(c.id) && c.price <= cash)
      .sort((a, b) => a.price - b.price || a.name.localeCompare(b.name))[0];
    if (!next) break;
    picks.push(next);
    owned.add(next.id);
    cash -= next.price;
    need -= 1;
  }
  return picks;
}
