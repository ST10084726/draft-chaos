import assert from 'node:assert/strict';
import test from 'node:test';

/** Mirror of src/lib/draftFeasibility.ts for node:test without a TS loader (V2.6). */

function parseMoneyAmount(raw) {
  if (typeof raw === 'number') {
    if (!Number.isFinite(raw) || !Number.isInteger(raw) || raw < 0) return { ok: false };
    return { ok: true, value: raw };
  }
  return { ok: false };
}

function isAffordable(balance, price) {
  const bal = parseMoneyAmount(balance);
  const cost = parseMoneyAmount(price);
  if (!bal.ok || !cost.ok) return { ok: false, reason: 'INVALID_AMOUNT' };
  if (cost.value > bal.value) return { ok: false, reason: 'INSUFFICIENT_FUNDS' };
  return { ok: true, remaining: bal.value - cost.value };
}

function canBuyCard({ deck, index, picksCount, budget, ownedNames, ownedFamilies }) {
  const card = deck[index];
  if (!card) return { ok: false, reason: 'NO_CARD' };
  if (picksCount >= 5) return { ok: false, reason: 'DRAFT_FULL' };
  if (!parseMoneyAmount(card.price).ok) return { ok: false, reason: 'INVALID_AMOUNT' };
  const afford = isAffordable(budget, card.price);
  if (!afford.ok) return { ok: false, reason: afford.reason };
  if (ownedNames.has(card.name)) return { ok: false, reason: 'DUPLICATE_ITEM' };
  if (card.family && ownedFamilies.has(card.family)) return { ok: false, reason: 'DUPLICATE_FAMILY' };
  return { ok: true };
}

function canSkipCard({ deck, index, picksCount, ownedNames, ownedFamilies }) {
  if (picksCount >= 5) return { ok: false, reason: 'DRAFT_FULL' };
  const slotsNeeded = 5 - picksCount;
  const remaining = deck.slice(index + 1);
  const eligibleCount = remaining.filter(
    (c) => !ownedNames.has(c.name) && (!c.family || !ownedFamilies.has(c.family)),
  ).length;
  if (eligibleCount < slotsNeeded) return { ok: false, reason: 'FEASIBILITY_BLOCK' };
  return { ok: true };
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
      .sort((a, b) => a.price - b.price || a.name.localeCompare(b.name));
    const paid = eligible.find((c) => c.price <= cash) ?? null;
    const source = paid ?? eligible[0] ?? null;
    if (!source) break;
    const paidPrice = paid ? source.price : 0;
    const chosen = paid ? source : { ...source, price: 0 };
    const afterIdx = deck.findIndex((c, i) => i >= idx && c.key === source.key) + 1;
    idx = afterIdx > 0 ? afterIdx : idx + 1;
    picks.push(chosen);
    count += 1;
    cash = Math.max(0, cash - paidPrice);
    names.add(source.name);
    if (source.family) families.add(source.family);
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

test('valid purchase of mid-tier card remains affordable', () => {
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
    ownedNames: new Set(),
    ownedFamilies: new Set(),
  });
  assert.equal(skip.ok, false);
  assert.equal(skip.reason, 'FEASIBILITY_BLOCK');
});

test('V2.6: $12 can buy $10 with no remaining-slot money reserve', () => {
  const deck = [
    { key: '1', name: 'Car', price: 10 },
    { key: '2', name: 'AlsoPremium', price: 9 },
    { key: '3', name: 'Mid1', price: 4 },
    { key: '4', name: 'Mid2', price: 4 },
    { key: '5', name: 'Mid3', price: 4 },
    { key: '6', name: 'Mid4', price: 4 },
    { key: '7', name: 'Mid5', price: 4 },
  ];
  const res = canBuyCard({
    deck,
    index: 0,
    picksCount: 0,
    budget: 12,
    ownedNames: new Set(),
    ownedFamilies: new Set(),
  });
  assert.equal(res.ok, true);
});

test('V2.6: spend entire balance on a purchase is allowed', () => {
  const res = canBuyCard({
    deck: balancedDeck,
    index: 0,
    picksCount: 0,
    budget: 10,
    ownedNames: new Set(),
    ownedFamilies: new Set(),
  });
  assert.equal(res.ok, true);
});

test('timer auto-fill never exceeds budget or five items; free fills when broke', () => {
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

  const broke = autoFillPicks({
    deck: balancedDeck,
    index: 0,
    picksCount: 2,
    budget: 0,
    ownedNames: new Set(['Star', 'Solid']),
    ownedFamilies: new Set(),
  });
  assert.equal(broke.length, 3);
  assert.ok(broke.every((p) => p.price === 0));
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
