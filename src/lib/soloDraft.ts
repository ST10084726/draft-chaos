import type { CategoryDef } from '@/data/categories';
import { CATEGORY_LIBRARY, PLAYABLE_CATEGORY_LIBRARY, isCategoryPlayable } from '@/data/categories';
import { assignBalancedPrices, priceTagFor } from '@/lib/pricing';
import {
  autoFillPicks,
  canBuyCard,
  canSkipCard,
  type DraftCard,
} from '@/lib/draftFeasibility';
import { checkBudgetIntegrity, logBudgetAnomaly, STARTING_BUDGET } from '@/lib/affordability';
import { GROUP_SKIPS_TOTAL, soloGroupSkipResult } from '@/lib/groupSkips';

export const SOLO_BUDGET = STARTING_BUDGET;
export const SOLO_PICKS = 5;
export const SOLO_GROUP_SKIPS = GROUP_SKIPS_TOTAL;

export interface SoloPick {
  slot_index: number;
  item_name: string;
  price_paid: number;
  is_auto_filled: boolean;
  meme_tag?: string | null;
  description?: string;
  image_url?: string | null;
  key: string;
}

export interface SoloDraftState {
  categorySlug: string;
  deck: DraftCard[];
  index: number;
  budget: number;
  picks: SoloPick[];
  /** Shared skips for discarding unwanted cards without a bid (V3.11). */
  groupSkipsRemaining: number;
  draftTitle: string | null;
  completed: boolean;
  timedOut: boolean;
  startedAt: number;
}

function hashSeed(seed: string): number {
  let h = 2166136261;
  for (let i = 0; i < seed.length; i++) {
    h ^= seed.charCodeAt(i);
    h = Math.imul(h, 16777619);
  }
  return h >>> 0;
}

function mulberry32(seed: number) {
  return function rand() {
    let t = (seed += 0x6d2b79f5);
    t = Math.imul(t ^ (t >>> 15), t | 1);
    t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

export function shuffleDeck<T>(items: T[], seed: string): T[] {
  const arr = [...items];
  const rand = mulberry32(hashSeed(seed));
  for (let i = arr.length - 1; i > 0; i--) {
    const j = Math.floor(rand() * (i + 1));
    [arr[i], arr[j]] = [arr[j], arr[i]];
  }
  return arr;
}

export function pickDraftTitle(budgetRemaining: number, timedOut: boolean): string {
  if (timedOut) return 'Timeout Merchant';
  if (budgetRemaining >= 10) return 'Budget Merchant';
  if (budgetRemaining <= 0) return 'Financially Unstable';
  if (budgetRemaining <= 3) return 'Certified Chef';
  return 'Aura Farming FC';
}

export function buildSoloDeckFromPlayable(cards: DraftCard[], seed: string): DraftCard[] {
  return shuffleDeck(cards, seed);
}

export function buildSoloDeck(
  category: CategoryDef,
  seed = `${category.slug}-${Date.now()}`,
  imageMap?: Map<string, string | null>,
): DraftCard[] {
  const prices = assignBalancedPrices(category.items);
  const cards: DraftCard[] = category.items.map((name, i) => {
    const price = prices.get(name) ?? 1;
    return {
      key: `${category.slug}:${i}:${name}`,
      name,
      price,
      family: null,
      description: humorousBlurb(name, price, category),
      meme_tag: priceTagFor(price),
      image_url: imageMap?.get(name) ?? null,
    };
  });
  return shuffleDeck(cards, seed);
}

function humorousBlurb(name: string, price: number, category: CategoryDef): string {
  if (price >= 9) return `${name} costs main-character money. ${category.emoji}`;
  if (price >= 7) return `${name} walks in like they own the objective.`;
  if (price <= 2) return `${name} is a steal. Possibly a war crime.`;
  return `${name} — solid vibes for the ${category.name} grind.`;
}

export function categoryBySlug(slug: string): CategoryDef | undefined {
  return CATEGORY_LIBRARY.find((c) => c.slug === slug);
}

export function randomCategory(exclude?: string): CategoryDef {
  const base = PLAYABLE_CATEGORY_LIBRARY;
  const pool = exclude ? base.filter((c) => c.slug !== exclude) : base;
  return pool[Math.floor(Math.random() * pool.length)] ?? base[0]!;
}

export function startSoloDraft(
  categorySlug: string,
  imageMap?: Map<string, string | null>,
): SoloDraftState {
  const cat = categoryBySlug(categorySlug);
  if (!cat || !isCategoryPlayable(cat)) {
    throw new Error('CATEGORY_NOT_PLAYABLE');
  }
  return {
    categorySlug: cat.slug,
    deck: buildSoloDeck(cat, `${cat.slug}-${Date.now()}`, imageMap),
    index: 0,
    budget: SOLO_BUDGET,
    picks: [],
    groupSkipsRemaining: SOLO_GROUP_SKIPS,
    draftTitle: null,
    completed: false,
    timedOut: false,
    startedAt: Date.now(),
  };
}

function ownedSets(picks: SoloPick[]) {
  return {
    ownedNames: new Set(picks.map((p) => p.item_name)),
    ownedFamilies: new Set<string>(),
  };
}

export function soloCurrentCard(state: SoloDraftState): DraftCard | null {
  if (state.completed) return null;
  return state.deck[state.index] ?? null;
}

export function soloCanBuy(state: SoloDraftState) {
  const { ownedNames, ownedFamilies } = ownedSets(state.picks);
  return canBuyCard({
    deck: state.deck,
    index: state.index,
    picksCount: state.picks.length,
    budget: state.budget,
    ownedNames,
    ownedFamilies,
  });
}

export function soloCanSkip(state: SoloDraftState) {
  const { ownedNames, ownedFamilies } = ownedSets(state.picks);
  return canSkipCard({
    deck: state.deck,
    index: state.index,
    picksCount: state.picks.length,
    budget: state.budget,
    ownedNames,
    ownedFamilies,
  });
}

export function soloBuy(state: SoloDraftState): SoloDraftState {
  const card = soloCurrentCard(state);
  const check = soloCanBuy(state);
  if (!card || !check.ok || state.completed) return state;

  const pick: SoloPick = {
    slot_index: state.picks.length,
    item_name: card.name,
    price_paid: card.price,
    is_auto_filled: false,
    meme_tag: card.meme_tag,
    description: card.description,
    image_url: card.image_url,
    key: card.key,
  };
  const next: SoloDraftState = {
    ...state,
    picks: [...state.picks, pick],
    budget: state.budget - card.price,
    index: state.index + 1,
  };
  const settled = next.picks.reduce((s, p) => s + p.price_paid, 0);
  logBudgetAnomaly(
    'solo-buy',
    checkBudgetIntegrity({ remainingBudget: next.budget, settledSpending: settled }),
  );
  return maybeComplete(next);
}

export function soloSkip(state: SoloDraftState): SoloDraftState {
  const check = soloCanSkip(state);
  if (!check.ok || state.completed) return state;
  const card = soloCurrentCard(state);
  const skip = soloGroupSkipResult(state.groupSkipsRemaining ?? SOLO_GROUP_SKIPS);

  if (skip.action === 'discard') {
    const next: SoloDraftState = {
      ...state,
      groupSkipsRemaining: skip.nextSkips,
      index: state.index + 1,
    };
    if (next.index >= next.deck.length && next.picks.length < SOLO_PICKS) {
      return soloAutofill(next, false);
    }
    return maybeComplete(next);
  }

  // No protection: force the current card into the squad for $0.
  if (!card) return state;
  const pick: SoloPick = {
    slot_index: state.picks.length,
    item_name: card.name,
    price_paid: 0,
    is_auto_filled: true,
    meme_tag: card.meme_tag,
    description: card.description,
    image_url: card.image_url,
    key: card.key,
  };
  const forced: SoloDraftState = {
    ...state,
    picks: [...state.picks, pick],
    groupSkipsRemaining: skip.nextSkips,
    index: state.index + 1,
  };
  if (forced.index >= forced.deck.length && forced.picks.length < SOLO_PICKS) {
    return soloAutofill(forced, false);
  }
  return maybeComplete(forced);
}

export function soloAutofill(state: SoloDraftState, timedOut: boolean): SoloDraftState {
  if (state.completed) return state;
  const { ownedNames, ownedFamilies } = ownedSets(state.picks);
  const filled = autoFillPicks({
    deck: state.deck,
    index: state.index,
    picksCount: state.picks.length,
    budget: state.budget,
    ownedNames,
    ownedFamilies,
  });
  const picks = [...state.picks];
  for (const card of filled) {
    if (picks.length >= SOLO_PICKS) break;
    picks.push({
      slot_index: picks.length,
      item_name: card.name,
      // V2.9: automatic completion never charges catalog/auction price.
      price_paid: 0,
      is_auto_filled: true,
      meme_tag: card.meme_tag,
      description: card.description,
      image_url: card.image_url,
      key: card.key,
    });
  }
  return maybeComplete({
    ...state,
    picks,
    budget: state.budget,
    index: state.deck.length,
    timedOut: timedOut || state.timedOut,
  });
}

function maybeComplete(state: SoloDraftState): SoloDraftState {
  if (state.picks.length < SOLO_PICKS) return state;
  return {
    ...state,
    completed: true,
    draftTitle: pickDraftTitle(state.budget, state.timedOut),
  };
}

/** Every category must support five picks within $20 using balanced pricing. */
export function assertCategoriesPlayable(): { slug: string; min5: number; ok: boolean }[] {
  return PLAYABLE_CATEGORY_LIBRARY.map((cat) => {
    const prices = [...assignBalancedPrices(cat.items).values()].sort((a, b) => a - b);
    const min5 = prices.slice(0, 5).reduce((s, p) => s + p, 0);
    return { slug: cat.slug, min5, ok: prices.length >= 5 && min5 <= SOLO_BUDGET };
  });
}
