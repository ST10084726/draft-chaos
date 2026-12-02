/**
 * Image coverage audit for category_items (anon key).
 * Usage: npm run images:audit
 */
import { createClient } from '@supabase/supabase-js';
import { writeFileSync } from 'node:fs';

const url = process.env.VITE_SUPABASE_URL;
const key = process.env.VITE_SUPABASE_ANON_KEY;
if (!url || !key) {
  console.error('Missing VITE_SUPABASE_URL / VITE_SUPABASE_ANON_KEY');
  process.exit(1);
}

const sb = createClient(url, key, { auth: { persistSession: false } });

const { data: cats, error: catErr } = await sb
  .from('categories')
  .select('id,slug,name')
  .eq('is_active', true)
  .order('sort_order');
if (catErr) {
  console.error(catErr.message);
  process.exit(1);
}

const report = {
  generated_at: new Date().toISOString(),
  total_active_items: 0,
  with_image_url: 0,
  without_image_url: 0,
  verified: 0,
  per_category: [],
  notes: [
    'Presence of image_url does not prove licence or correctness.',
    'image_verified is set only by explicit enrichment / manual review.',
    'Do not scrape DraftFor20 or other proprietary image databases.',
  ],
};

for (const c of cats ?? []) {
  let { data: items, error } = await sb
    .from('category_items')
    .select('id,name,image_url,image_verified')
    .eq('category_id', c.id)
    .eq('is_active', true);
  if (error && /image_verified/i.test(error.message)) {
    ({ data: items, error } = await sb
      .from('category_items')
      .select('id,name,image_url')
      .eq('category_id', c.id)
      .eq('is_active', true));
  }
  if (error) {
    report.per_category.push({ slug: c.slug, error: error.message });
    continue;
  }
  const list = items ?? [];
  const withUrl = list.filter((i) => i.image_url && String(i.image_url).trim()).length;
  const verified = list.filter((i) => i.image_verified).length;
  report.total_active_items += list.length;
  report.with_image_url += withUrl;
  report.without_image_url += list.length - withUrl;
  report.verified += verified;
  report.per_category.push({
    slug: c.slug,
    name: c.name,
    items: list.length,
    with_image_url: withUrl,
    without_image_url: list.length - withUrl,
    verified,
    coverage_pct: list.length ? Math.round((withUrl / list.length) * 100) : 0,
  });
}

report.coverage_pct = report.total_active_items
  ? Math.round((report.with_image_url / report.total_active_items) * 100)
  : 0;

writeFileSync('docs/IMAGE_AUDIT.json', JSON.stringify(report, null, 2));
console.log(JSON.stringify(report, null, 2));
process.exit(0);
