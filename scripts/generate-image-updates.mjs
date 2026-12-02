/**
 * Generate scripts/UPDATE_CATEGORY_IMAGES_V2_2.sql
 * Sources: Wikipedia REST summary thumbnails (Commons-backed) + Commons File search.
 *
 *   npm run images:generate-sql -- --limit=200
 *   npm run images:generate-sql -- --category=premier-league-players --limit=40
 */
import { createClient } from '@supabase/supabase-js';
import { writeFileSync } from 'node:fs';

const args = process.argv.slice(2);
const categoryArg = args.find((a) => a.startsWith('--category='))?.split('=')[1];
const limit = Number(args.find((a) => a.startsWith('--limit='))?.split('=')[1] ?? 120);
const priority = [
  'premier-league-players',
  'greatest-footballers',
  'male-celebrities',
  'female-celebrities',
  'wwe-wrestlers',
  'singers-artists',
  'anime-characters',
  'waifus',
  'dragon-ball-z-characters',
  'tekken-characters',
  'gta-women',
  'marvel-villains',
  'disney-characters',
  'cartoon-characters',
  'fictional-villains',
  'tiktok-brainrot',
  'italian-brainrot',
];

const url = process.env.VITE_SUPABASE_URL;
const key = process.env.VITE_SUPABASE_ANON_KEY;
if (!url || !key) {
  console.error('Missing env');
  process.exit(1);
}
const sb = createClient(url, key, { auth: { persistSession: false } });
const UA = { 'User-Agent': 'DraftChaosImageSQL/2.2 (catalog enrichment; local tool)', Accept: 'application/json' };

function cleanQuery(name) {
  return String(name)
    .replace(/\([^)]*\)/g, ' ')
    .replace(/\s+/g, ' ')
    .trim();
}

function stripTracking(u) {
  try {
    const parsed = new URL(u);
    parsed.search = '';
    return parsed.toString();
  } catch {
    return u;
  }
}

async function wikipediaThumb(rawName) {
  const query = cleanQuery(rawName);
  const title = query.replace(/\s+/g, '_');
  const res = await fetch(`https://en.wikipedia.org/api/rest_v1/page/summary/${encodeURIComponent(title)}`, {
    headers: UA,
  });
  if (!res.ok) return null;
  const json = await res.json();
  if (json.type === 'disambiguation') return null;
  const thumb = json.originalimage?.source || json.thumbnail?.source;
  if (!thumb) return null;
  // Prefer Commons-backed uploads
  if (!/upload\.wikimedia\.org|thumb\.wikimedia\.org/i.test(thumb)) return null;
  return {
    image_url: stripTracking(thumb),
    image_source_url: json.content_urls?.desktop?.page || `https://en.wikipedia.org/wiki/${encodeURIComponent(json.title)}`,
    image_author: null,
    image_licence: 'Via Wikipedia / Wikimedia Commons (review)',
    image_attribution: `Wikipedia: ${json.title}`,
  };
}

function isAcceptableLicence(licence, usage) {
  const blob = `${licence ?? ''} ${usage ?? ''}`;
  if (!blob.trim()) return true;
  return /CC0|Public domain|CC BY|CC-BY|CC BY-SA|GFDL|Attribution/i.test(blob);
}

async function commonsSearch(rawName) {
  const query = cleanQuery(rawName);
  const searchUrl = new URL('https://commons.wikimedia.org/w/api.php');
  searchUrl.searchParams.set('action', 'query');
  searchUrl.searchParams.set('format', 'json');
  searchUrl.searchParams.set('list', 'search');
  searchUrl.searchParams.set('srsearch', query);
  searchUrl.searchParams.set('srnamespace', '6');
  searchUrl.searchParams.set('srlimit', '6');
  searchUrl.searchParams.set('origin', '*');

  const searchRes = await fetch(searchUrl, { headers: UA });
  if (!searchRes.ok) return null;
  const searchJson = await searchRes.json();
  const hits = searchJson?.query?.search ?? [];
  if (!hits.length) return null;

  const titles = hits.map((h) => h.title).join('|');
  const infoUrl = new URL('https://commons.wikimedia.org/w/api.php');
  infoUrl.searchParams.set('action', 'query');
  infoUrl.searchParams.set('format', 'json');
  infoUrl.searchParams.set('titles', titles);
  infoUrl.searchParams.set('prop', 'imageinfo');
  infoUrl.searchParams.set('iiprop', 'url|extmetadata|mime|size');
  infoUrl.searchParams.set('iiurlwidth', '640');
  infoUrl.searchParams.set('origin', '*');

  const infoRes = await fetch(infoUrl, { headers: UA });
  if (!infoRes.ok) return null;
  const infoJson = await infoRes.json();
  const pages = Object.values(infoJson?.query?.pages ?? {});
  const qLower = query.toLowerCase();
  const tokens = qLower.split(/\s+/).filter((t) => t.length > 2);

  const scored = pages
    .map((page) => {
      const info = page.imageinfo?.[0];
      if (!info) return null;
      const mime = String(info.mime || '');
      if (!mime.startsWith('image/') || mime.includes('svg')) return null;
      const meta = info.extmetadata ?? {};
      const licence = meta.LicenseShortName?.value || meta.License?.value || '';
      const usage = meta.UsageTerms?.value || '';
      if (!isAcceptableLicence(licence, usage)) return null;
      const title = String(page.title || '').toLowerCase();
      const hitTokens = tokens.filter((t) => title.includes(t)).length;
      if (tokens.length >= 2 && hitTokens < 1) return null;
      if (tokens.length === 1 && hitTokens < 1) return null;
      const artist = (meta.Artist?.value || '').replace(/<[^>]+>/g, '').slice(0, 180);
      return {
        score: hitTokens * 10,
        image_url: stripTracking(info.thumburl || info.url),
        image_source_url: info.descriptionurl || `https://commons.wikimedia.org/wiki/${encodeURIComponent(page.title)}`,
        image_author: artist || null,
        image_licence: licence || 'Wikimedia Commons (review)',
        image_attribution: [artist, licence || 'Wikimedia Commons'].filter(Boolean).join(' · '),
      };
    })
    .filter(Boolean)
    .sort((a, b) => b.score - a.score);

  return scored[0] ?? null;
}

async function resolveImage(name) {
  const wiki = await wikipediaThumb(name);
  if (wiki) return wiki;
  return commonsSearch(name);
}

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const esc = (s) => String(s ?? '').replace(/'/g, "''");

const { data: cats } = await sb.from('categories').select('id,slug,name').eq('is_active', true);
let ordered = cats ?? [];
if (categoryArg) ordered = ordered.filter((c) => c.slug === categoryArg);
else {
  ordered = [...ordered].sort((a, b) => {
    const ai = priority.includes(a.slug) ? priority.indexOf(a.slug) : 999;
    const bi = priority.includes(b.slug) ? priority.indexOf(b.slug) : 999;
    return ai - bi || a.slug.localeCompare(b.slug);
  });
}

const lines = [
  '/*',
  ' # UPDATE_CATEGORY_IMAGES_V2_2.sql',
  ' # Prepared image URL candidates (Wikipedia Commons-backed + Commons search).',
  ' # Execution order: 1) SETUP_ARENA_V2_2.sql  2) this file',
  ' # image_verified remains false — review fictional/character matches carefully.',
  ` # Generated: ${new Date().toISOString()}`,
  ' */',
  '',
  '-- Ensure attribution columns exist (safe if already applied in V2.1)',
  'ALTER TABLE category_items',
  '  ADD COLUMN IF NOT EXISTS image_source_url text,',
  '  ADD COLUMN IF NOT EXISTS image_author text,',
  '  ADD COLUMN IF NOT EXISTS image_licence text,',
  '  ADD COLUMN IF NOT EXISTS image_verified boolean NOT NULL DEFAULT false;',
  '',
];

let matched = 0;
let attempted = 0;
const misses = [];
const byCategory = {};

outer: for (const cat of ordered) {
  byCategory[cat.slug] = { attempted: 0, matched: 0 };
  const { data: items } = await sb
    .from('category_items')
    .select('id,name,image_url')
    .eq('category_id', cat.id)
    .eq('is_active', true)
    .order('name');
  for (const item of items ?? []) {
    if (attempted >= limit) break outer;
    if (item.image_url && String(item.image_url).trim()) continue;
    attempted += 1;
    byCategory[cat.slug].attempted += 1;
    let hit = null;
    try {
      hit = await resolveImage(item.name);
    } catch {
      hit = null;
    }
    await sleep(280);
    if (!hit) {
      misses.push({ slug: cat.slug, name: item.name });
      continue;
    }
    matched += 1;
    byCategory[cat.slug].matched += 1;
    lines.push(
      `-- ${cat.slug} / ${item.name}`,
      `UPDATE category_items SET`,
      `  image_url = '${esc(hit.image_url)}',`,
      `  image_source_url = '${esc(hit.image_source_url)}',`,
      `  image_author = ${hit.image_author ? `'${esc(hit.image_author)}'` : 'NULL'},`,
      `  image_licence = '${esc(hit.image_licence)}',`,
      `  image_attribution = '${esc(hit.image_attribution)}',`,
      `  image_verified = false`,
      `WHERE id = '${item.id}' AND (image_url IS NULL OR btrim(image_url) = '');`,
      '',
    );
  }
}

lines.push(`-- Prepared matches: ${matched}/${attempted}. Still missing after this batch: ${misses.length}`);
lines.push('-- Status: PREPARED only. Production stays at prior coverage until you apply this script.');
writeFileSync('scripts/UPDATE_CATEGORY_IMAGES_V2_2.sql', lines.join('\n'));
writeFileSync(
  'docs/IMAGE_UPDATE_V2_2_META.json',
  JSON.stringify(
    {
      generated_at: new Date().toISOString(),
      attempted,
      matched,
      miss_count: misses.length,
      coverage_prepared_pct: attempted ? Math.round((matched / attempted) * 1000) / 10 : 0,
      db_with_url_before_apply: 0,
      note: 'Prepared SQL only. Live DB image_url coverage remains 0 until applied.',
      by_category: byCategory,
      misses: misses.slice(0, 200),
    },
    null,
    2,
  ),
);
console.log(JSON.stringify({ attempted, matched, miss_count: misses.length, out: 'scripts/UPDATE_CATEGORY_IMAGES_V2_2.sql' }, null, 2));
