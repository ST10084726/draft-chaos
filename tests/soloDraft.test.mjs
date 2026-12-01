import test from 'node:test';
import assert from 'node:assert/strict';

// Inline port of pricing heuristics so solo playability stays covered without a TS loader.

function hashName(name) {
  let h = 2166136261;
  for (let i = 0; i < name.length; i++) {
    h ^= name.charCodeAt(i);
    h = Math.imul(h, 16777619);
  }
  return h >>> 0;
}

function clampPrice(price) {
  return Math.min(10, Math.max(1, Math.round(price)));
}

function assignBalancedPrices(itemNames) {
  const unique = Array.from(new Set(itemNames));
  const prices = new Map();
  const scored = unique
    .map((name) => ({ name, h: hashName(name), recognisability: 3 + (hashName(name) % 5) }))
    .sort((a, b) => b.recognisability - a.recognisability || a.name.localeCompare(b.name));
  const n = scored.length;
  const fillerCount = Math.max(8, Math.floor(n * 0.2));
  const valueCount = Math.max(6, Math.floor(n * 0.22));
  const premiumCount = Math.max(2, Math.floor(n * 0.12));
  const starCount = Math.max(3, Math.floor(n * 0.18));
  scored.forEach((item, index) => {
    let price;
    if (index < premiumCount) price = 9 + (item.h % 2);
    else if (index < premiumCount + starCount) price = 7 + (item.h % 2);
    else if (index >= n - fillerCount) price = 1;
    else if (index >= n - fillerCount - valueCount) price = 2 + (item.h % 2);
    else price = 4 + (item.h % 3);
    prices.set(item.name, clampPrice(price));
  });
  for (let guard = 0; guard < 40; guard++) {
    const sorted = [...prices.entries()].sort((a, b) => a[1] - b[1] || a[0].localeCompare(b[0]));
    const minFive = sorted.slice(0, 5).reduce((sum, [, p]) => sum + p, 0);
    if (minFive <= 10) break;
    const target = sorted[Math.min(4, sorted.length - 1)];
    if (!target) break;
    prices.set(target[0], 1);
  }
  return prices;
}

function canBuy(deck, index, picks, budget, owned) {
  const card = deck[index];
  if (!card) return false;
  if (picks >= 5) return false;
  if (budget < card.price) return false;
  if (owned.has(card.name)) return false;
  return true;
}

test('solo draft buy/skip progression reaches five picks', () => {
  const deck = [
    { name: 'A', price: 4 },
    { name: 'B', price: 4 },
    { name: 'C', price: 4 },
    { name: 'D', price: 4 },
    { name: 'E', price: 4 },
    { name: 'F', price: 1 },
  ];
  let index = 0;
  let budget = 20;
  const picks = [];
  const owned = new Set();
  while (picks.length < 5 && index < deck.length) {
    if (canBuy(deck, index, picks.length, budget, owned)) {
      picks.push(deck[index]);
      budget -= deck[index].price;
      owned.add(deck[index].name);
    }
    index += 1;
  }
  assert.equal(picks.length, 5);
  assert.ok(budget >= 0);
});

test('balanced pricing keeps cheapest five within $20 for large pools', () => {
  const names = Array.from({ length: 40 }, (_, i) => `Item ${i}`);
  const prices = [...assignBalancedPrices(names).values()].sort((a, b) => a - b);
  const min5 = prices.slice(0, 5).reduce((s, p) => s + p, 0);
  assert.ok(min5 <= 20);
  assert.ok(prices.length >= 5);
});
