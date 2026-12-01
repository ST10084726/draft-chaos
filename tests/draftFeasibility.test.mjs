import assert from 'node:assert/strict';
import test from 'node:test';

/** Mirror of src/lib/draftFeasibility.ts for node:test without a TS loader. */

function cheapestCompletableSum(remaining, slotsNeeded, ownedNames, ownedFamilies) {
  if (slotsNeeded <= 0) return 0;
  const eligible = remaining
    .filter((c) => !ownedNames.has(c.name))
    .filter((c) => !c.family || !ownedFamilies.has(c.family))
    .map((c) => c.price)
    .sort((a, b) => a - b);
  if (eligible.length < slotsNeeded) return null;
  return eligible.slice(0, slotsNeeded).reduce((s, p) => s + p, 0);
}

function canCompleteDraft({ remaining, slotsNeeded, budget, ownedNames, ownedFamilies }) {
  const sum = cheapestCompletableSum(remaining, slotsNeeded, ownedNames, ownedFamilies);
  return sum !== null && sum <= budget;
}

function canBuyCard({ deck, index, picksCount, budget, ownedNames, ownedFamilies }) {
  const card = deck[index];
  if (!card) return { ok: false, reason: 'NO_CARD' };
  if (picksCount >= 5) return { ok: false, reason: 'DRAFT_FULL' };
  if (budget < card.price) return { ok: false, reason: 'INSUFFICIENT_FUNDS' };
  if (ownedNames.has(card.name)) return { ok: false, reason: 'DUPLICATE_ITEM' };
  if (card.family && ownedFamilies.has(card.family)) return { ok: false, reason: 'DUPLICATE_FAMILY' };

  const nextNames = new Set(ownedNames);
  nextNames.add(card.name);
  const nextFamilies = new Set(ownedFamilies);
  if (card.family) nextFamilies.add(card.family);

  const ok = canCompleteDraft({
    remaining: deck.slice(index + 1),
    slotsNeeded: 5 - (picksCount + 1),
    budget: budget - card.price,
    ownedNames: nextNames,
    ownedFamilies: nextFamilies,
  });
  return ok ? { ok: true } : { ok: false, reason: 'FEASIBILITY_BLOCK' };
}

function canSkipCard({ deck, index, picksCount, budget, ownedNames, ownedFamilies }) {
  if (picksCount >= 5) return { ok: false, reason: 'DRAFT_FULL' };
  const ok = canCompleteDraft({
    remaining: deck.slice(index + 1),
    slotsNeeded: 5 - picksCount,
    budget,
    ownedNames,
    ownedFamilies,
  });
  return ok ? { ok: true } : { ok: false, reason: 'FEASIBILITY_BLOCK' };
}

function autoFillPicks({ deck, index, picksCount, budget, ownedNames, ownedFamilies }) {
  const picks = [];
  let idx = index;
  let count = picksCount;
  let cash = budget;
  const names = new Set(ownedNames);
  const families = new Set(ownedFamilies);

  while (count < 5) {
    const remaining = deck.slice(idx);
    const eligible = remaining
      .filter((c) => !names.has(c.name))
      .filter((c) => !c.family || !families.has(c.family))
      .filter((c) => c.price <= cash)
      .sort((a, b) => a.price - b.price || a.name.localeCompare(b.name));

    let chosen = null;
    for (const candidate of eligible) {
      const nextNames = new Set(names);
      nextNames.add(candidate.name);
      const nextFamilies = new Set(families);
      if (candidate.family) nextFamilies.add(candidate.family);
      const afterIdx = deck.findIndex((c, i) => i >= idx && c.key === candidate.key) + 1;
      if (
        canCompleteDraft({
          remaining: deck.slice(afterIdx),
          slotsNeeded: 5 - (count + 1),
          budget: cash - candidate.price,
          ownedNames: nextNames,
          ownedFamilies: nextFamilies,
        })
      ) {
        chosen = candidate;
        idx = afterIdx;
        break;
      }
    }
    if (!chosen) {
      chosen = eligible[0] ?? null;
      if (!chosen) break;
      idx = deck.findIndex((c, i) => i >= idx && c.key === chosen.key) + 1;
    }
    picks.push(chosen);
    count += 1;
    cash -= chosen.price;
    names.add(chosen.name);
    if (chosen.family) families.add(chosen.family);
  }
  return picks;
}

const balancedDeck = [
  { key: 'a', name: 'Star', price: 10 },
  { key: 'b', name: 'Solid', price: 5 },
  { key: 'c', name: 'Value', price: 3 },
  { key: 'd', name: 'Filler1', price: 1 },
  { key: 'e', name: 'Filler2', price: 1 },
  { key: 'f', name: 'Filler3', price: 1 },
  { key: 'g', name: 'Filler4', price: 1 },
  { key: 'h', name: 'Filler5', price: 1 },
  { key: 'i', name: 'Mid', price: 4 },
];

test('initial budget path can complete five picks within $20', () => {
  assert.equal(
    canCompleteDraft({
      remaining: balancedDeck,
      slotsNeeded: 5,
      budget: 20,
      ownedNames: new Set(),
      ownedFamilies: new Set(),
    }),
    true,
  );
});

test('valid purchase of mid-tier card remains feasible', () => {
  const res = canBuyCard({
    deck: balancedDeck,
    index: 1,
    picksCount: 0,
    budget: 20,
    ownedNames: new Set(),
    ownedFamilies: new Set(),
  });
  assert.equal(res.ok, true);
});

test('insufficient funds blocks buy', () => {
  const res = canBuyCard({
    deck: balancedDeck,
    index: 0,
    picksCount: 4,
    budget: 5,
    ownedNames: new Set(['Filler1', 'Filler2', 'Filler3', 'Filler4']),
    ownedFamilies: new Set(),
  });
  assert.equal(res.ok, false);
  assert.equal(res.reason, 'INSUFFICIENT_FUNDS');
});

test('five-item maximum blocks further buys', () => {
  const res = canBuyCard({
    deck: balancedDeck,
    index: 2,
    picksCount: 5,
    budget: 10,
    ownedNames: new Set(),
    ownedFamilies: new Set(),
  });
  assert.equal(res.ok, false);
  assert.equal(res.reason, 'DRAFT_FULL');
});

test('duplicate item and family prevention', () => {
  const dup = canBuyCard({
    deck: balancedDeck,
    index: 3,
    picksCount: 1,
    budget: 19,
    ownedNames: new Set(['Filler1']),
    ownedFamilies: new Set(),
  });
  assert.equal(dup.ok, false);
  assert.equal(dup.reason, 'DUPLICATE_ITEM');

  const familyDeck = [
    { key: '1', name: 'Goku', price: 10, family: 'Goku' },
    { key: '2', name: 'SS Goku', price: 9, family: 'Goku' },
    { key: '3', name: 'A', price: 1 },
    { key: '4', name: 'B', price: 1 },
    { key: '5', name: 'C', price: 1 },
    { key: '6', name: 'D', price: 1 },
    { key: '7', name: 'E', price: 1 },
  ];
  const fam = canBuyCard({
    deck: familyDeck,
    index: 1,
    picksCount: 1,
    budget: 10,
    ownedNames: new Set(['Goku']),
    ownedFamilies: new Set(['Goku']),
  });
  assert.equal(fam.ok, false);
  assert.equal(fam.reason, 'DUPLICATE_FAMILY');
});

test('invalid skip blocked when remaining cards cannot finish draft', () => {
  const tight = [
    { key: '1', name: 'Exp1', price: 10 },
    { key: '2', name: 'Exp2', price: 10 },
    { key: '3', name: 'OnlyCheap1', price: 1 },
    { key: '4', name: 'OnlyCheap2', price: 1 },
    { key: '5', name: 'OnlyCheap3', price: 1 },
    { key: '6', name: 'OnlyCheap4', price: 1 },
    { key: '7', name: 'OnlyCheap5', price: 1 },
  ];
  // At index 0 with 5 slots and $5 — must buy through to cheap fillers; skipping Exp1 may still work
  // Force a case with only 4 eligible remaining after skip
  const sparse = [
    { key: 'x', name: 'MustTake', price: 1 },
    { key: 'a', name: 'A', price: 1 },
    { key: 'b', name: 'B', price: 1 },
    { key: 'c', name: 'C', price: 1 },
    { key: 'd', name: 'D', price: 1 },
  ];
  const skip = canSkipCard({
    deck: sparse,
    index: 0,
    picksCount: 0,
    budget: 20,
    ownedNames: new Set(),
    ownedFamilies: new Set(),
  });
  assert.equal(skip.ok, false);
  assert.equal(skip.reason, 'FEASIBILITY_BLOCK');
  void tight;
});

test('feasibility uses actual remaining prices not fixed $1 assumption', () => {
  const deck = [
    { key: '1', name: 'Premium', price: 10 },
    { key: '2', name: 'AlsoPremium', price: 9 },
    { key: '3', name: 'Mid1', price: 4 },
    { key: '4', name: 'Mid2', price: 4 },
    { key: '5', name: 'Mid3', price: 4 },
    { key: '6', name: 'Mid4', price: 4 },
    { key: '7', name: 'Mid5', price: 4 },
  ];
  // After buying Premium ($10), need 4 more with $10 left but cheapest four mids = $16 → blocked
  const res = canBuyCard({
    deck,
    index: 0,
    picksCount: 0,
    budget: 20,
    ownedNames: new Set(),
    ownedFamilies: new Set(),
  });
  assert.equal(res.ok, false);
  assert.equal(res.reason, 'FEASIBILITY_BLOCK');
});

test('timer auto-fill never exceeds budget or five items', () => {
  const picks = autoFillPicks({
    deck: balancedDeck,
    index: 0,
    picksCount: 0,
    budget: 20,
    ownedNames: new Set(),
    ownedFamilies: new Set(),
  });
  assert.ok(picks.length <= 5);
  const spent = picks.reduce((s, p) => s + p.price, 0);
  assert.ok(spent <= 20);
  assert.equal(picks.length, 5);
});

test('contextual buy messages stay meme-coded', () => {
  const contextual = (price, budgetAfter) => {
    if (price >= 9) return 'Bro has expensive taste.';
    if (budgetAfter <= 3) return 'Financial recovery arc.';
    if (price <= 2) return 'Budget merchant.';
    if (price >= 7) return 'LET HIM COOK.';
    return 'Absolute cinema.';
  };
  assert.equal(contextual(10, 10), 'Bro has expensive taste.');
  assert.equal(contextual(2, 18), 'Budget merchant.');
  assert.equal(contextual(5, 2), 'Financial recovery arc.');
});
