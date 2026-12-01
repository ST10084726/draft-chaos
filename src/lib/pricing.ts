/**
 * Assigns $1–$10 prices so every category can always complete a 5-pick draft
 * within a $20 budget (cheapest five items sum to <= $10).
 *
 * Strategy:
 * 1. Seed premium overrides for recognisable stars.
 * 2. Spread remaining names across a balanced tier curve.
 * 3. Force at least eight $1–$2 fillers when the pool is large enough.
 * 4. Rebalance until min5 <= $10.
 */

function hashName(name: string): number {
  let h = 2166136261;
  for (let i = 0; i < name.length; i++) {
    h ^= name.charCodeAt(i);
    h = Math.imul(h, 16777619);
  }
  return h >>> 0;
}

const PREMIUM_OVERRIDES: Record<string, number> = {
  'Erling Haaland': 10,
  'Mohamed Salah': 9,
  'Kevin De Bruyne': 9,
  'Lionel Messi': 10,
  'Cristiano Ronaldo': 10,
  'Pelé': 10,
  'Diego Maradona': 9,
  'Zendaya': 9,
  'Margot Robbie': 8,
  'Henry Cavill': 8,
  'Ryan Reynolds': 8,
  'Thanos': 10,
  'Doctor Doom': 9,
  'Loki': 8,
  'Mickey Mouse': 8,
  'Elsa': 8,
  'Darth Vader': 10,
  'Joker': 9,
  'Voldemort': 8,
  'Goku': 10,
  'Vegeta': 9,
  'Saitama': 9,
  'Naruto Uzumaki': 8,
  'Luffy': 9,
  'Kratos': 9,
  'Master Chief': 8,
  'Mario': 8,
  'Jin Kazama': 9,
  'Kazuya Mishima': 9,
  'John Cena': 9,
  'Roman Reigns': 9,
  'The Rock': 10,
  'Michael Jackson': 10,
  'Drake': 8,
  'Beyoncé': 9,
  'Taylor Swift': 9,
  'Skibidi Toilet': 7,
  'Doge': 6,
  'Tralalero Tralala': 9,
  'Bombardiro Crocodilo': 8,
  'Doctor Khumalo': 8,
  'Lucas Radebe': 8,
  'Benni McCarthy': 8,
};

const TIER_TARGETS = {
  // relative share of the pool
  premium: 0.12, // $9–$10
  star: 0.18, // $7–$8
  solid: 0.28, // $4–$6
  value: 0.22, // $2–$3
  filler: 0.2, // $1
} as const;

export function priceTagFor(price: number): string {
  if (price >= 9) return ['generational', 'certified', 'main-character', 'elite'][price % 4];
  if (price >= 6) return ['fan-favourite', 'cult-classic', 'underrated', 'sleeper'][price % 4];
  if (price >= 3) return ['solid-value', 'wildcard', 'dark-horse', 'chaotic'][price % 4];
  return ['budget-ballin', 'thief', 'snipe', 'bargain'][price % 4];
}

export function assignBalancedPrices(itemNames: string[]): Map<string, number> {
  const unique = Array.from(new Set(itemNames));
  const prices = new Map<string, number>();
  if (unique.length === 0) return prices;

  const scored = unique
    .map((name) => {
      const override = PREMIUM_OVERRIDES[name];
      const h = hashName(name);
      const recognisability = override ?? 3 + (h % 5) + Math.max(0, 3 - name.split(/\s+/).length);
      return { name, override, recognisability, h };
    })
    .sort((a, b) => b.recognisability - a.recognisability || a.name.localeCompare(b.name));

  const n = scored.length;
  const fillerCount = Math.max(8, Math.floor(n * TIER_TARGETS.filler));
  const valueCount = Math.max(6, Math.floor(n * TIER_TARGETS.value));
  const premiumCount = Math.max(2, Math.floor(n * TIER_TARGETS.premium));
  const starCount = Math.max(3, Math.floor(n * TIER_TARGETS.star));

  scored.forEach((item, index) => {
    if (item.override) {
      prices.set(item.name, clampPrice(item.override));
      return;
    }

    let price: number;
    if (index < premiumCount) {
      price = 9 + (item.h % 2); // 9-10
    } else if (index < premiumCount + starCount) {
      price = 7 + (item.h % 2); // 7-8
    } else if (index >= n - fillerCount) {
      price = 1;
    } else if (index >= n - fillerCount - valueCount) {
      price = 2 + (item.h % 2); // 2-3
    } else {
      price = 4 + (item.h % 3); // 4-6
    }
    prices.set(item.name, clampPrice(price));
  });

  // Guarantee fillers exist even on tiny pools.
  const ordered = [...scored].reverse(); // least recognisable first
  let ones = [...prices.values()].filter((p) => p === 1).length;
  for (const item of ordered) {
    if (ones >= Math.min(8, Math.max(3, Math.floor(n * 0.15)))) break;
    if ((prices.get(item.name) ?? 10) > 2) {
      prices.set(item.name, 1);
      ones += 1;
    }
  }

  // Ensure cheapest five always fit in $20 with room (target <= $10).
  rebalanceMinFive(prices, 10);

  return prices;
}

function rebalanceMinFive(prices: Map<string, number>, maxMinFive: number) {
  for (let guard = 0; guard < 40; guard++) {
    const sorted = [...prices.entries()].sort((a, b) => a[1] - b[1] || a[0].localeCompare(b[0]));
    const minFive = sorted.slice(0, 5).reduce((sum, [, p]) => sum + p, 0);
    if (minFive <= maxMinFive) return;

    // Drop the most expensive of the current cheapest-five to $1.
    const target = sorted[Math.min(4, sorted.length - 1)];
    if (!target) return;
    prices.set(target[0], 1);
  }
}

function clampPrice(price: number): number {
  return Math.min(10, Math.max(1, Math.round(price)));
}

export function cheapestFiveSum(prices: Map<string, number>): number {
  return [...prices.values()]
    .sort((a, b) => a - b)
    .slice(0, 5)
    .reduce((sum, p) => sum + p, 0);
}

export function priceHistogram(prices: Map<string, number>): Record<number, number> {
  const hist: Record<number, number> = {};
  for (let i = 1; i <= 10; i++) hist[i] = 0;
  for (const p of prices.values()) hist[p] = (hist[p] ?? 0) + 1;
  return hist;
}
