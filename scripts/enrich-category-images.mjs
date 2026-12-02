/**
 * Wikimedia Commons image enrichment (dry-run by default).
 *
 * Usage:
 *   npm run images:enrich -- --dry-run
 *   npm run images:enrich -- --category=premier-league-players --limit=20
 *   npm run images:enrich -- --apply   # requires SUPABASE_SERVICE_ROLE_KEY
 *
 * Never puts service role in VITE_* vars. Does not scrape DraftFor20.
 * Matches are candidates only — image_verified stays false unless --verify-pass.
 */
import { createClient } from '@supabase/supabase-js';
import { writeFileSync, existsSync, readFileSync } from 'node:fs';

const args = new Set(process.argv.slice(2));
const dryRun = !args.has('--apply');
const categoryArg = [...args].find((a) => a.startsWith('--category='))?.split('=')[1];
const limit = Number([...args].find((a) => a.startsWith('--limit='))?.split('=')[1] ?? 40);
const resumePath = 'docs/IMAGE_ENRICH_PROGRESS.json';

const url = process.env.VITE_SUPABASE_URL;
const anon = process.env.VITE_SUPABASE_ANON_KEY;
const service = process.env.SUPABASE_SERVICE_ROLE_KEY;

if (!url || !anon) {
  console.error('Missing VITE_SUPABASE_URL / VITE_SUPABASE_ANON_KEY');
  process.exit(1);
}
if (!dryRun && !service) {
  console.error('--apply requires SUPABASE_SERVICE_ROLE_KEY in the environment (never VITE_*)');
  process.exit(1);
}

const readSb = createClient(url, anon, { auth: { persistSession: false } });
const writeSb = dryRun ? null : createClient(url, service, { auth: { persistSession: false } });

async function commonsSearch(query) {
  const endpoint = new URL('https://commons.wikimedia.org/w/api.php');
  endpoint.searchParams.set('action', 'query');
  endpoint.searchParams.set('format', 'json');
  endpoint.searchParams.set('generator', 'search');
  endpoint.searchParams.set('gsrsearch', `filetype:bitmap ${query}`);
  endpoint.searchParams.set('gsrlimit', '5');
  endpoint.searchParams.set('prop', 'imageinfo');
  endpoint.searchParams.set('iiprop', 'url|extmetadata|mime');
  endpoint.searchParams.set('origin', '*');

  const res = await fetch(endpoint, {
    headers: { 'User-Agent': 'DraftChaosImageEnrich/1.0 (local catalog tool)' },
  });
  if (!res.ok) throw new Error(`Commons HTTP ${res.status}`);
  const json = await res.json();
  const pages = Object.values(json?.query?.pages ?? {});
  for (const page of pages) {
    const info = page.imageinfo?.[0];
    if (!info?.url || !String(info.mime || '').startsWith('image/')) continue;
    const meta = info.extmetadata ?? {};
    const licence = meta.LicenseShortName?.value || meta.License?.value || null;
    const artist = meta.Artist?.value?.replace(/<[^>]+>/g, '') || null;
    // Prefer clearly free licences
    const free =
      /CC0|Public domain|CC BY|CC-BY|GFDL/i.test(String(licence ?? '')) ||
      /public domain/i.test(String(meta.UsageTerms?.value ?? ''));
    if (!free && licence) continue;
    return {
      image_url: info.url,
      image_source_url: page.canonicalurl || info.descriptionurl || info.url,
      image_author: artist,
      image_licence: licence,
      image_attribution: [artist, licence].filter(Boolean).join(' · ') || 'Wikimedia Commons',
    };
  }
  return null;
}

function sleep(ms) {
  return new Promise((r) => setTimeout(r, ms));
}

const progress = existsSync(resumePath) ? JSON.parse(readFileSync(resumePath, 'utf8')) : { done: {} };

const { data: cats } = await readSb.from('categories').select('id,slug').eq('is_active', true);
const selected = (cats ?? []).filter((c) => !categoryArg || c.slug === categoryArg);

const results = {
  dry_run: dryRun,
  attempted: 0,
  matched: 0,
  updated: 0,
  skipped_has_image: 0,
  ambiguous_or_miss: 0,
  errors: [],
  samples: [],
};

for (const cat of selected) {
  const { data: items } = await readSb
    .from('category_items')
    .select('id,name,image_url,image_verified')
    .eq('category_id', cat.id)
    .eq('is_active', true)
    .order('name');

  for (const item of items ?? []) {
    if (results.attempted >= limit) break;
    if (progress.done[item.id]) continue;
    if (item.image_url && String(item.image_url).trim() && item.image_verified) {
      results.skipped_has_image += 1;
      continue;
    }
    if (item.image_url && String(item.image_url).trim() && !args.has('--overwrite')) {
      results.skipped_has_image += 1;
      continue;
    }

    results.attempted += 1;
    try {
      const hit = await commonsSearch(`${item.name} ${cat.slug.replace(/-/g, ' ')}`);
      await sleep(350);
      if (!hit) {
        results.ambiguous_or_miss += 1;
        progress.done[item.id] = 'miss';
        continue;
      }
      results.matched += 1;
      results.samples.push({ id: item.id, name: item.name, slug: cat.slug, ...hit });
      if (!dryRun && writeSb) {
        const { error } = await writeSb
          .from('category_items')
          .update({
            image_url: hit.image_url,
            image_source_url: hit.image_source_url,
            image_author: hit.image_author,
            image_licence: hit.image_licence,
            image_attribution: hit.image_attribution,
            image_verified: false,
          })
          .eq('id', item.id);
        if (error) results.errors.push({ id: item.id, error: error.message });
        else results.updated += 1;
      }
      progress.done[item.id] = 'matched';
    } catch (err) {
      results.errors.push({ id: item.id, error: err instanceof Error ? err.message : String(err) });
    }
  }
  if (results.attempted >= limit) break;
}

writeFileSync(resumePath, JSON.stringify(progress, null, 2));
writeFileSync('docs/IMAGE_ENRICH_REPORT.json', JSON.stringify(results, null, 2));
console.log(JSON.stringify(results, null, 2));
console.log(dryRun ? '\nDry-run only. Re-run with --apply and SUPABASE_SERVICE_ROLE_KEY to write.' : '\nApplied updates.');
