import { readFileSync } from 'fs';
import { fileURLToPath } from 'url';
import { dirname, join } from 'path';
import { transformSync } from 'esbuild';

const __dirname = dirname(fileURLToPath(import.meta.url));
const root = join(__dirname, '..');

function loadTsModule(relativePath) {
  const abs = join(root, relativePath);
  const source = readFileSync(abs, 'utf8');
  const { code } = transformSync(source, { loader: 'ts', format: 'esm', sourcefile: abs });
  return import(`data:text/javascript;base64,${Buffer.from(code).toString('base64')}`);
}

const REQUIRED_CATEGORY_NAMES = [
  'Female Celebrities',
  'Male Celebrities',
  'Waifus',
  'GTA Women',
  'Tekken Characters',
  'Dragon Ball Z Characters',
  'WWE Wrestlers',
  'Famous Singers & Artists',
  'Marvel Villains',
  'Disney Characters',
  'Disney Shows',
  'Childhood Crushes',
  'Fictional Villains',
  'Cartoon Characters',
  'Italian Brainrot',
];

const REQUIRED_GROUPS = [
  'Football',
  'Memes & Brainrot',
  'South African',
  'Food',
  'Gaming',
];

const [{ CATEGORY_LIBRARY, ITEM_FAMILIES }, pricing] = await Promise.all([
  loadTsModule('src/data/categories.ts'),
  loadTsModule('src/lib/pricing.ts'),
]);
const { assignBalancedPrices, cheapestFiveSum, priceHistogram } = pricing;

const errors = [];
const warnings = [];
const names = new Set(CATEGORY_LIBRARY.map((c) => c.name));
const slugs = new Set();

for (const required of REQUIRED_CATEGORY_NAMES) {
  if (!names.has(required)) errors.push(`Missing required category: ${required}`);
}
for (const group of REQUIRED_GROUPS) {
  if (!CATEGORY_LIBRARY.some((c) => c.group === group)) {
    errors.push(`Missing required group coverage: ${group}`);
  }
}

let totalItems = 0;
const globalHist = Object.fromEntries([...Array(10)].map((_, i) => [i + 1, 0]));

for (const cat of CATEGORY_LIBRARY) {
  if (slugs.has(cat.slug)) errors.push(`Duplicate slug: ${cat.slug}`);
  slugs.add(cat.slug);

  const seen = new Set();
  const dupes = [];
  for (const item of cat.items) {
    if (seen.has(item)) dupes.push(item);
    seen.add(item);
  }
  if (dupes.length) errors.push(`${cat.slug} has duplicate items: ${dupes.join(', ')}`);

  const unique = [...seen];
  totalItems += unique.length;
  if (unique.length < 25) warnings.push(`${cat.slug} has only ${unique.length} items (<25)`);

  const prices = assignBalancedPrices(unique);
  const minFive = cheapestFiveSum(prices);
  const hist = priceHistogram(prices);
  for (let p = 1; p <= 10; p++) globalHist[p] += hist[p];

  if (minFive > 20) errors.push(`${cat.slug} cheapest-5 = $${minFive} (> $20)`);
  else if (minFive > 10) warnings.push(`${cat.slug} cheapest-5 = $${minFive} (tight but playable)`);

  if ((hist[1] ?? 0) < 1) errors.push(`${cat.slug} has no $1 filler items`);

  for (const [itemName, family] of Object.entries(ITEM_FAMILIES)) {
    if (unique.includes(itemName) && !unique.some((n) => n !== itemName && ITEM_FAMILIES[n] === family) && !['Heihachi Mishima', 'Blossom (PPG)', 'Bubbles (PPG)', 'Buttercup (PPG)'].includes(itemName)) {
      // families with a single member in-category are fine; only warn when a transform exists without base
    }
  }
}

// Family sanity: if a transform exists in DBZ, base should also be mapped.
const dbz = CATEGORY_LIBRARY.find((c) => c.slug === 'dragon-ball-z-characters');
if (dbz) {
  for (const name of ['Goku', 'Gohan', 'Vegeta', 'Cell', 'Majin Buu', 'Frieza']) {
    if (!ITEM_FAMILIES[name]) errors.push(`ITEM_FAMILIES missing base form: ${name}`);
  }
}

console.log(`Categories: ${CATEGORY_LIBRARY.length}`);
console.log(`Unique items: ${totalItems}`);
console.log('Price histogram:', globalHist);
console.log('Warnings:', warnings.length ? warnings : 'none');
console.log('Errors:', errors.length ? errors : 'none');

if (errors.length) {
  process.exit(1);
}
