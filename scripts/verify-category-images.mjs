/**
 * HEAD-check a sample of image_url values.
 * Usage: npm run images:verify
 */
import { createClient } from '@supabase/supabase-js';

const url = process.env.VITE_SUPABASE_URL;
const key = process.env.VITE_SUPABASE_ANON_KEY;
if (!url || !key) {
  console.error('Missing env');
  process.exit(1);
}
const sb = createClient(url, key, { auth: { persistSession: false } });
const { data } = await sb
  .from('category_items')
  .select('id,name,image_url')
  .eq('is_active', true)
  .not('image_url', 'is', null)
  .limit(40);

const report = { checked: 0, ok: 0, broken: [], skipped_empty: 0 };
for (const row of data ?? []) {
  if (!row.image_url) {
    report.skipped_empty += 1;
    continue;
  }
  report.checked += 1;
  try {
    const res = await fetch(row.image_url, { method: 'HEAD', redirect: 'follow' });
    const type = res.headers.get('content-type') || '';
    if (!res.ok || !type.startsWith('image/')) {
      report.broken.push({ id: row.id, name: row.name, status: res.status, type });
    } else report.ok += 1;
  } catch (err) {
    report.broken.push({ id: row.id, name: row.name, error: String(err) });
  }
}
console.log(JSON.stringify(report, null, 2));
process.exit(report.broken.length ? 2 : 0);
