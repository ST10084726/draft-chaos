import { mkdirSync, readFileSync, writeFileSync } from 'fs';
import { fileURLToPath } from 'url';
import { dirname, join } from 'path';
import { transformSync } from 'esbuild';

const __dirname = dirname(fileURLToPath(import.meta.url));
const root = join(__dirname, '..');

function loadTsModule(relativePath) {
  const abs = join(root, relativePath);
  const source = readFileSync(abs, 'utf8');
  const { code } = transformSync(source, {
    loader: 'ts',
    format: 'esm',
    sourcefile: abs,
  });
  const dataUrl = `data:text/javascript;base64,${Buffer.from(code).toString('base64')}`;
  return import(dataUrl);
}

function esc(s) {
  return String(s).replace(/'/g, "''");
}

function blurb(name, categoryName) {
  return `${name} — a draft-board staple from the ${categoryName} pool.`;
}

const [{ CATEGORY_LIBRARY, DEFAULT_MEMES, ITEM_FAMILIES, DEACTIVATED_CATEGORY_SLUG_SET }, pricing] =
  await Promise.all([loadTsModule('src/data/categories.ts'), loadTsModule('src/lib/pricing.ts')]);

const { assignBalancedPrices, priceTagFor, cheapestFiveSum } = pricing;

let sql = `/*
# Seed category catalog with all playable categories and items

1. Plain-English summary
   Populates the categories and category_items tables with the full Draft Chaos
   library (including Italian Brainrot). Prices are balanced $1–$10 so every
   category supports a valid five-item draft within a $20 budget.

2. Idempotency
   Categories are matched on slug; items on (category_id, name). Re-running this
   seed updates category metadata and inserts only missing items.
   No existing rows are deleted.

3. Images
   image_url / image_attribution are left NULL for now. The app uses deterministic
   SVG emoji/gradient fallbacks when artwork is missing or fails to load.

4. Security
   No policy changes. Table RLS and grants unchanged from schema migration.

5. Apply manually
   Do not auto-apply against remote environments. Review this file, then run it
   in the Supabase SQL editor or via an authenticated CLI migration workflow.
*/

`;

const itemRows = [];
const validation = [];

CATEGORY_LIBRARY.forEach((cat, index) => {
  const uniqueItems = Array.from(new Set(cat.items));
  const prices = assignBalancedPrices(uniqueItems);
  const minFive = cheapestFiveSum(prices);
  validation.push({
    slug: cat.slug,
    items: uniqueItems.length,
    minFive,
    ones: [...prices.values()].filter((p) => p === 1).length,
  });

  sql += `-- ${cat.name}\n`;
  const isActive = DEACTIVATED_CATEGORY_SLUG_SET.has(cat.slug) ? 'false' : 'true';
  sql += `INSERT INTO categories (slug, name, description, objective, emoji, group_name, accent, memes, sort_order, is_active)
VALUES ('${esc(cat.slug)}', '${esc(cat.name)}', '${esc(cat.description)}', '${esc(cat.objective)}', '${esc(cat.emoji)}', '${esc(cat.group)}', '${esc(cat.accent)}', '${esc(JSON.stringify(cat.memes ?? DEFAULT_MEMES))}'::jsonb, ${index}, ${isActive})
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  objective = EXCLUDED.objective,
  emoji = EXCLUDED.emoji,
  group_name = EXCLUDED.group_name,
  accent = EXCLUDED.accent,
  memes = EXCLUDED.memes,
  sort_order = EXCLUDED.sort_order,
  is_active = EXCLUDED.is_active;\n\n`;

  for (const name of uniqueItems) {
    const price = prices.get(name) ?? 1;
    const family = ITEM_FAMILIES[name] ? `'${esc(ITEM_FAMILIES[name])}'` : 'NULL';
    itemRows.push(
      `('${esc(cat.slug)}', '${esc(name)}', ${price}, '${esc(blurb(name, cat.name))}', '${esc(priceTagFor(price))}', ${family})`,
    );
  }
});

sql += `INSERT INTO category_items (category_id, name, price, description, meme_tag, family)
SELECT c.id, v.name, v.price, v.description, v.meme_tag, v.family
FROM (VALUES
  ${itemRows.join(',\n  ')}
) AS v(slug, name, price, description, meme_tag, family)
JOIN categories c ON c.slug = v.slug
ON CONFLICT (category_id, name) DO UPDATE SET
  price = EXCLUDED.price,
  description = EXCLUDED.description,
  meme_tag = EXCLUDED.meme_tag,
  family = EXCLUDED.family;
`;

const seedPath = join(__dirname, 'seed.sql');
writeFileSync(seedPath, sql);

// Split for SQL editors with size limits (categories first, then items halves).
const categoryBlockEnd = sql.indexOf('INSERT INTO category_items');
const categorySql = sql.slice(0, categoryBlockEnd);
const itemsSql = sql.slice(categoryBlockEnd);
const mid = Math.ceil(itemRows.length / 2);

const part1Items = itemRows.slice(0, mid);
const part2Items = itemRows.slice(mid);

const wrapItems = (rows, label) => `/*
# Seed category items (${label})

Idempotent continuation: upserts category_items rows.
Matches on (category_id, name).
*/

INSERT INTO category_items (category_id, name, price, description, meme_tag, family)
SELECT c.id, v.name, v.price, v.description, v.meme_tag, v.family
FROM (VALUES
  ${rows.join(',\n  ')}
) AS v(slug, name, price, description, meme_tag, family)
JOIN categories c ON c.slug = v.slug
ON CONFLICT (category_id, name) DO UPDATE SET
  price = EXCLUDED.price,
  description = EXCLUDED.description,
  meme_tag = EXCLUDED.meme_tag,
  family = EXCLUDED.family;
`;

writeFileSync(join(__dirname, 'seed_part1.sql'), `${categorySql}\n${wrapItems(part1Items, 'part 1 of 2')}`);
writeFileSync(join(__dirname, 'seed_part2.sql'), wrapItems(part2Items, 'part 2 of 2'));

// Per-category item files for SQL editors that choke on large VALUES lists.
const perCatDir = join(__dirname, 'seed_items');
mkdirSync(perCatDir, { recursive: true });
let offset = 0;
CATEGORY_LIBRARY.forEach((cat, index) => {
  const uniqueItems = Array.from(new Set(cat.items));
  const rows = itemRows.slice(offset, offset + uniqueItems.length);
  offset += uniqueItems.length;
  const file = join(perCatDir, `${String(index).padStart(2, '0')}-${cat.slug}.sql`);
  writeFileSync(file, wrapItems(rows, cat.slug));
});

const failures = validation.filter((v) => v.minFive > 20 || v.items < 5);
console.log('categories:', CATEGORY_LIBRARY.length);
console.log('items:', itemRows.length);
console.log(
  validation
    .map((v) => `${v.slug}: items=${v.items} min5=$${v.minFive} $1s=${v.ones}`)
    .join('\n'),
);
if (failures.length) {
  console.error('VALIDATION FAILED:', failures);
  process.exit(1);
}
console.log('Seed files written: scripts/seed.sql, scripts/seed_part1.sql, scripts/seed_part2.sql');
console.log(`Per-category item seeds: scripts/seed_items/*.sql (${CATEGORY_LIBRARY.length} files)`);
