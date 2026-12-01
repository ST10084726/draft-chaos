/** Pure draft feasibility helpers (mirrored by SQL RPCs). */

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
  return sum !== null && sum <= options.budget;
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
  if (options.budget < card.price) return { ok: false, reason: 'INSUFFICIENT_FUNDS' };
  if (options.ownedNames.has(card.name)) return { ok: false, reason: 'DUPLICATE_ITEM' };
  if (card.family && options.ownedFamilies.has(card.family)) {
    return { ok: false, reason: 'DUPLICATE_FAMILY' };
  }

  const nextNames = new Set(options.ownedNames);
  nextNames.add(card.name);
  const nextFamilies = new Set(options.ownedFamilies);
  if (card.family) nextFamilies.add(card.family);

  const ok = canCompleteDraft({
    remaining: options.deck.slice(options.index + 1),
    slotsNeeded: 5 - (options.picksCount + 1),
    budget: options.budget - card.price,
    ownedNames: nextNames,
    ownedFamilies: nextFamilies,
  });
  return ok ? { ok: true } : { ok: false, reason: 'FEASIBILITY_BLOCK' };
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
  const ok = canCompleteDraft({
    remaining: options.deck.slice(options.index + 1),
    slotsNeeded: 5 - options.picksCount,
    budget: options.budget,
    ownedNames: options.ownedNames,
    ownedFamilies: options.ownedFamilies,
  });
  return ok ? { ok: true } : { ok: false, reason: 'FEASIBILITY_BLOCK' };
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
      .filter((c) => c.price <= budget)
      .sort((a, b) => a.price - b.price || a.name.localeCompare(b.name));

    let chosen: DraftCard | null = null;
    for (const candidate of eligible) {
      const nextNames = new Set(ownedNames);
      nextNames.add(candidate.name);
      const nextFamilies = new Set(ownedFamilies);
      if (candidate.family) nextFamilies.add(candidate.family);
      const afterIdx = options.deck.findIndex((c, i) => i >= index && c.key === candidate.key) + 1;
      if (
        canCompleteDraft({
          remaining: options.deck.slice(afterIdx),
          slotsNeeded: 5 - (picksCount + 1),
          budget: budget - candidate.price,
          ownedNames: nextNames,
          ownedFamilies: nextFamilies,
        })
      ) {
        chosen = candidate;
        index = afterIdx;
        break;
      }
    }

    if (!chosen) {
      chosen = eligible[0] ?? null;
      if (!chosen) break;
      index = options.deck.findIndex((c, i) => i >= index && c.key === chosen!.key) + 1;
    }

    picks.push(chosen);
    picksCount += 1;
    budget -= chosen.price;
    ownedNames.add(chosen.name);
    if (chosen.family) ownedFamilies.add(chosen.family);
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
