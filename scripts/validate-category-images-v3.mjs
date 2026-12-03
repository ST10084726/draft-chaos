/**
 * Validate image URLs for availability + unsafe fingerprints (V3.0).
 *   node --env-file=.env scripts/validate-category-images-v3.mjs
 */
import { createClient } from '@supabase/supabase-js';
import { writeFileSync } from 'node:fs';

const UNSAFE = [
  'Tekken_Characters.jpg',
  'Dragon_Ball_Cast',
  'Civil_War_poster',
  'Batgirls1variant',
  'Kimberly_Kane',
  'Major_Konoha',
  'Cosplay_of_Ainz_Ooal_Gown',
];

const sb = createClient(process.env.VITE_SUPABASE_URL, process.env.VITE_SUPABASE_ANON_KEY, {
  auth: { persistSession: false },
});
await sb.auth.signInAnonymously();

const { data: cats } = await sb.from('categories').select('id,slug,name').eq('is_active', true);
const rows = [];
for (const cat of cats ?? []) {
  const { data: items } = await sb
    .from('category_items')
    .select('id,name,image_url')
    .eq('category_id', cat.id)
    .eq('is_active', true);
  for (const item of items ?? []) {
    const url = item.image_url;
    const flags = [];
    if (!url) flags.push('missing');
    else if (UNSAFE.some((s) => url.includes(s))) flags.push('unsafe');
    rows.push({
      category: cat.name,
      slug: cat.slug,
      id: item.id,
      name: item.name,
      image_url: url,
      flags,
    });
  }
}

const byUrl = new Map();
for (const r of rows) {
  if (!r.image_url) continue;
  const list = byUrl.get(r.image_url) ?? [];
  list.push(r);
  byUrl.set(r.image_url, list);
}
const duplicates = [...byUrl.entries()]
  .filter(([, list]) => list.length > 1)
  .map(([url, list]) => ({ url, count: list.length, names: list.map((x) => x.name) }));

const summary = {
  generated_at: new Date().toISOString(),
  total: rows.length,
  missing: rows.filter((r) => r.flags.includes('missing')).length,
  unsafe: rows.filter((r) => r.flags.includes('unsafe')).length,
  duplicate_groups: duplicates.length,
  categories: cats?.length ?? 0,
};

const report = { summary, duplicates: duplicates.slice(0, 50), flagged: rows.filter((r) => r.flags.length) };
writeFileSync('docs/IMAGE_VALIDATE_V3_0.json', JSON.stringify(report, null, 2));
console.log(JSON.stringify(summary, null, 2));
