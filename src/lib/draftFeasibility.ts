/** Pure draft feasibility helpers (mirrored by SQL RPCs). */

import { isAffordable, parseMoneyAmount } from '@/lib/affordability';

export interface DraftCard {
  key: string;
  name: string;
  price: number;
  family?: string | null;
  description?: string;
  meme_tag?: string | null;
  image_url?: string | null;
}

export function cheapestCompletableSum(
  remaining: DraftCard[],
  slotsNeeded: number,
  ownedNames: Set<string>,
  ownedFamilies: Set<string>,
): number | null {
  if (slotsNeeded <= 0) return 0;
  const eligible = remaining
    .filter((c) => !ownedNames.has(c.name))
    .filter((c) => !c.family || !ownedFamilies.has(c.family))
    .map((c) => c.price)
    .sort((a, b) => a - b);
  if (eligible.length < slotsNeeded) return null;
  return eligible.slice(0, slotsNeeded).reduce((s, p) => s + p, 0);
}

export function canCompleteDraft(options: {
  remaining: DraftCard[];
  slotsNeeded: number;
  budget: number;
  ownedNames: Set<string>;
  ownedFamilies: Set<string>;
}): boolean {
  const sum = cheapestCompletableSum(
    options.remaining,
    options.slotsNeeded,
    options.ownedNames,
    options.ownedFamilies,
  );
  // V2.6: free/auto picks fill unpaid slots — money reserve is not required.
  // Still need enough unique eligible cards remaining.
  return sum !== null;
}

export function canBuyCard(options: {
  deck: DraftCard[];
  index: number;
  picksCount: number;
  budget: number;
  ownedNames: Set<string>;
  ownedFamilies: Set<string>;
}): { ok: boolean; reason?: string } {
  const card = options.deck[options.index];
  if (!card) return { ok: false, reason: 'NO_CARD' };
  if (options.picksCount >= 5) return { ok: false, reason: 'DRAFT_FULL' };

  const priceCheck = parseMoneyAmount(card.price);
  if (!priceCheck.ok) return { ok: false, reason: 'INVALID_AMOUNT' };

  const afford = isAffordable(options.budget, card.price);
  if (!afford.ok) return { ok: false, reason: afford.reason };

  if (options.ownedNames.has(card.name)) return { ok: false, reason: 'DUPLICATE_ITEM' };
  if (card.family && options.ownedFamilies.has(card.family)) {
    return { ok: false, reason: 'DUPLICATE_FAMILY' };
  }

  // V2.6: no remaining-slot money reservation. Spend entire balance is allowed.
  return { ok: true };
}

export function canSkipCard(options: {
  deck: DraftCard[];
  index: number;
  picksCount: number;
  budget: number;
  ownedNames: Set<string>;
  ownedFamilies: Set<string>;
}): { ok: boolean; reason?: string } {
  if (options.picksCount >= 5) return { ok: false, reason: 'DRAFT_FULL' };
  const slotsNeeded = 5 - options.picksCount;
  const remaining = options.deck.slice(options.index + 1);
  const eligibleCount = remaining.filter(
    (c) => !options.ownedNames.has(c.name) && (!c.family || !options.ownedFamilies.has(c.family)),
  ).length;
  // Only block skip when there are not enough unique cards left (free picks allowed).
  if (eligibleCount < slotsNeeded) {
    return { ok: false, reason: 'FEASIBILITY_BLOCK' };
  }
  void options.budget;
  return { ok: true };
}

export function autoFillPicks(options: {
  deck: DraftCard[];
  index: number;
  picksCount: number;
  budget: number;
  ownedNames: Set<string>;
  ownedFamilies: Set<string>;
}): DraftCard[] {
  const picks: DraftCard[] = [];
  let index = options.index;
  let picksCount = options.picksCount;
  let budget = options.budget;
  const ownedNames = new Set(options.ownedNames);
  const ownedFamilies = new Set(options.ownedFamilies);

  while (picksCount < 5) {
    const remaining = options.deck.slice(index);
    const eligible = remaining
      .filter((c) => !ownedNames.has(c.name))
      .filter((c) => !c.family || !ownedFamilies.has(c.family))
      .sort((a, b) => a.price - b.price || a.name.localeCompare(b.name));

    // Prefer affordable paid picks; otherwise take a free ($0) allocation.
    const paid = eligible.find((c) => c.price <= budget) ?? null;
    const source = paid ?? eligible[0] ?? null;
    if (!source) break;

    const paidPrice = paid ? source.price : 0;
    const chosen: DraftCard = paid ? source : { ...source, price: 0 };
    const afterIdx = options.deck.findIndex((c, i) => i >= index && c.key === source.key) + 1;
    index = afterIdx > 0 ? afterIdx : index + 1;

    picks.push(chosen);
    picksCount += 1;
    budget = Math.max(0, budget - paidPrice);
    ownedNames.add(source.name);
    if (source.family) ownedFamilies.add(source.family);
  }

  return picks;
}

export function contextualBuyMessage(price: number, budgetAfter: number): string {
  if (price >= 9) return 'Bro has expensive taste.';
  if (budgetAfter <= 3) return 'Financial recovery arc.';
  if (price <= 2) return 'Budget merchant.';
  if (price >= 7) return 'LET HIM COOK.';
  return 'Absolute cinema.';
}
