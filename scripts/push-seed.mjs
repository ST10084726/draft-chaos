/**
 * Pushes category_items via upsert_category_items_batch RPC (see seed_push_rpc.sql).
 * Usage: npm run seed:push
 */
import { createClient } from '@supabase/supabase-js';
import { readFileSync } from 'fs';
import { dirname, join } from 'path';
import { fileURLToPath } from 'url';
import { transformSync } from 'esbuild';

const __dirname = dirname(fileURLToPath(import.meta.url));
const root = join(__dirname, '..');

function loadTsModule(relativePath) {
  const abs = join(root, relativePath);
  const source = readFileSync(abs, 'utf8');
  const { code } = transformSync(source, { loader: 'ts', format: 'esm', sourcefile: abs });
  const dataUrl = `data:text/javascript;base64,${Buffer.from(code).toString('base64')}`;
  return import(dataUrl);
}

const url = process.env.VITE_SUPABASE_URL;
const key = process.env.VITE_SUPABASE_ANON_KEY;
if (!url || !key) {
  console.error('Missing VITE_SUPABASE_URL / VITE_SUPABASE_ANON_KEY');
  process.exit(1);
}

const [{ CATEGORY_LIBRARY, ITEM_FAMILIES }, pricing] = await Promise.all([
  loadTsModule('src/data/categories.ts'),
  loadTsModule('src/lib/pricing.ts'),
]);
const { assignBalancedPrices, priceTagFor } = pricing;

const rows = [];
for (const cat of CATEGORY_LIBRARY) {
  const uniqueItems = Array.from(new Set(cat.items));
  const prices = assignBalancedPrices(uniqueItems);
  for (const name of uniqueItems) {
    rows.push({
      slug: cat.slug,
      name,
      price: prices.get(name) ?? 1,
      description: `${name} — a draft-board staple from the ${cat.name} pool.`,
      meme_tag: priceTagFor(prices.get(name) ?? 1),
      family: ITEM_FAMILIES[name] ?? null,
    });
  }
}

const sb = createClient(url, key, { auth: { persistSession: false, autoRefreshToken: false } });
const { error: authErr } = await sb.auth.signInAnonymously();
if (authErr) {
  console.error('Anonymous auth failed:', authErr.message);
  process.exit(1);
}

const batchSize = 40;
let upserted = 0;
for (let i = 0; i < rows.length; i += batchSize) {
  const batch = rows.slice(i, i + batchSize);
  const { data, error } = await sb.rpc('upsert_category_items_batch', { p_rows: batch });
  if (error) {
    console.error('Batch failed at', i, error.message);
    console.error('If function is missing, run scripts/seed_push_rpc.sql in the SQL Editor first.');
    process.exit(1);
  }
  upserted += Number(data ?? batch.length);
  process.stdout.write(`\rPushed ${Math.min(i + batchSize, rows.length)} / ${rows.length}`);
}
console.log(`\nDone. RPC reported ~${upserted} row operations for ${rows.length} items.`);

const { count } = await sb.from('category_items').select('*', { count: 'exact', head: true });
console.log('category_items count now:', count);
