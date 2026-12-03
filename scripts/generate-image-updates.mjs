/**
 * Generate scripts/UPDATE_MISSING_CATEGORY_IMAGES_V2_3.sql
 * Sources: Wikipedia REST + open search + Wikimedia Commons (licence-filtered).
 *
 *   npm run images:generate-sql -- --limit=1200
 *   npm run images:generate-sql -- --category=premier-league-players --limit=40
 *   npm run images:generate-sql -- --out=scripts/UPDATE_MISSING_CATEGORY_IMAGES_V2_3.sql
 */
import { createClient } from '@supabase/supabase-js';
import { writeFileSync } from 'node:fs';

const args = process.argv.slice(2);
const categoryArg = args.find((a) => a.startsWith('--category='))?.split('=')[1];
const limit = Number(args.find((a) => a.startsWith('--limit='))?.split('=')[1] ?? 1200);
const outPath =
  args.find((a) => a.startsWith('--out='))?.split('=')[1] ??
  'scripts/UPDATE_MISSING_CATEGORY_IMAGES_V2_3.sql';
const metaPath =
  args.find((a) => a.startsWith('--meta='))?.split('=')[1] ?? 'docs/IMAGE_UPDATE_V2_3_META.json';

const priority = [
  'premier-league-players',
  'greatest-footballers',
  'barclays-legends',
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
  'psl-legends',
];

const CATEGORY_HINTS = {
  'premier-league-players': ['footballer', 'association football'],
  'greatest-footballers': ['footballer', 'association football'],
  'barclays-legends': ['footballer', 'Premier League'],
  'psl-legends': ['footballer', 'South Africa'],
  'male-celebrities': ['actor', 'celebrity'],
  'female-celebrities': ['actress', 'celebrity'],
  'wwe-wrestlers': ['wrestler', 'WWE'],
  'singers-artists': ['singer', 'musician'],
  'anime-characters': ['anime character'],
  waifus: ['anime character'],
  'dragon-ball-z-characters': ['Dragon Ball'],
  'tekken-characters': ['Tekken'],
  'gta-women': ['Grand Theft Auto'],
  'marvel-villains': ['Marvel Comics'],
  'disney-characters': ['Disney'],
  'cartoon-characters': ['cartoon character'],
  'fictional-villains': ['fictional character'],
  'video-game-characters': ['video game character'],
  'disney-shows': ['television series'],
  'childhood-crushes': ['celebrity'],
  'dream-garage': ['automobile'],
  'fast-food': ['food'],
  snacks: ['snack food'],
  'south-african-food': ['South African food'],
  'internet-memes': ['internet meme'],
  'tiktok-brainrot': ['meme'],
  'italian-brainrot': ['meme'],
  superpowers: ['superpower'],
  'south-african-slang': ['South Africa'],
};

const url = process.env.VITE_SUPABASE_URL;
const key = process.env.VITE_SUPABASE_ANON_KEY;
if (!url || !key) {
  console.error('Missing env');
  process.exit(1);
}
const sb = createClient(url, key, { auth: { persistSession: false } });
const UA = {
  'User-Agent': 'DraftChaosImageSQL/2.3 (catalog enrichment; local tool)',
  Accept: 'application/json',
};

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

function isWikimedia(u) {
  return /upload\.wikimedia\.org|thumb\.wikimedia\.org/i.test(u || '');
}

function isAcceptableLicence(licence, usage) {
  const blob = `${licence ?? ''} ${usage ?? ''}`;
  if (!blob.trim()) return true;
  return /CC0|Public domain|CC BY|CC-BY|CC BY-SA|GFDL|Attribution/i.test(blob);
}

async function fetchJson(urlStr, retries = 2) {
  for (let i = 0; i <= retries; i++) {
    try {
      const res = await fetch(urlStr, { headers: UA });
      if (res.status === 429 || res.status >= 500) {
        await sleep(600 * (i + 1));
        continue;
      }
      if (!res.ok) return null;
      return await res.json();
    } catch {
      await sleep(400 * (i + 1));
    }
  }
  return null;
}

async function wikipediaThumbByTitle(title) {
  const json = await fetchJson(
    `https://en.wikipedia.org/api/rest_v1/page/summary/${encodeURIComponent(title)}`,
  );
  if (!json || json.type === 'disambiguation') return null;
  const thumb = json.originalimage?.source || json.thumbnail?.source;
  if (!thumb || !isWikimedia(thumb)) return null;
  return {
    image_url: stripTracking(thumb),
    image_source_url:
      json.content_urls?.desktop?.page || `https://en.wikipedia.org/wiki/${encodeURIComponent(json.title)}`,
    image_author: null,
    image_licence: 'Via Wikipedia / Wikimedia Commons (review)',
    image_attribution: `Wikipedia: ${json.title}`,
  };
}

async function wikipediaOpenSearch(query) {
  const api = new URL('https://en.wikipedia.org/w/api.php');
  api.searchParams.set('action', 'opensearch');
  api.searchParams.set('search', query);
  api.searchParams.set('limit', '5');
  api.searchParams.set('namespace', '0');
  api.searchParams.set('format', 'json');
  api.searchParams.set('origin', '*');
  const json = await fetchJson(api.toString());
  const titles = json?.[1] ?? [];
  for (const title of titles) {
    const hit = await wikipediaThumbByTitle(title.replace(/\s+/g, '_'));
    if (hit) return hit;
  }
  return null;
}

async function commonsSearch(query) {
  const searchUrl = new URL('https://commons.wikimedia.org/w/api.php');
  searchUrl.searchParams.set('action', 'query');
  searchUrl.searchParams.set('format', 'json');
  searchUrl.searchParams.set('list', 'search');
  searchUrl.searchParams.set('srsearch', query);
  searchUrl.searchParams.set('srnamespace', '6');
  searchUrl.searchParams.set('srlimit', '8');
  searchUrl.searchParams.set('origin', '*');

  const searchJson = await fetchJson(searchUrl.toString());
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

  const infoJson = await fetchJson(infoUrl.toString());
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
        image_source_url:
          info.descriptionurl || `https://commons.wikimedia.org/wiki/${encodeURIComponent(page.title)}`,
        image_author: artist || null,
        image_licence: licence || 'Wikimedia Commons (review)',
        image_attribution: [artist, licence || 'Wikimedia Commons'].filter(Boolean).join(' · '),
      };
    })
    .filter(Boolean)
    .sort((a, b) => b.score - a.score);

  return scored[0] ?? null;
}

async function resolveImage(name, slug) {
  const base = cleanQuery(name);
  const hints = CATEGORY_HINTS[slug] ?? [];

  // Fast path: exact Wikipedia title
  const titleHit = await wikipediaThumbByTitle(base.replace(/\s+/g, '_'));
  if (titleHit) return titleHit;

  // OpenSearch on bare name, then name + primary hint
  const openHit = await wikipediaOpenSearch(base);
  if (openHit) return openHit;
  if (hints[0]) {
    const hintedOpen = await wikipediaOpenSearch(`${base} ${hints[0]}`);
    if (hintedOpen) return hintedOpen;
  }

  // Commons last — bare name, then one hinted query
  const commonsHit = await commonsSearch(base);
  if (commonsHit) return commonsHit;
  if (hints[0]) {
    const hintedCommons = await commonsSearch(`${base} ${hints[0]}`);
    if (hintedCommons) return hintedCommons;
  }
  return null;
}

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const esc = (s) => String(s ?? '').replace(/'/g, "''");

const { count: beforeWithUrl } = await sb
  .from('category_items')
  .select('*', { count: 'exact', head: true })
  .not('image_url', 'is', null)
  .neq('image_url', '');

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
  ' # UPDATE_MISSING_CATEGORY_IMAGES_V2_3.sql',
  ' # Fills category_items that still lack image_url after V2.2.',
  ' # Safe to re-run: only updates rows where image_url IS NULL or blank.',
  ' # Preserves existing URLs. image_verified stays false until manual review.',
  ` # Generated: ${new Date().toISOString()}`,
  ' */',
  '',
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
      hit = await resolveImage(item.name, cat.slug);
    } catch {
      hit = null;
    }
    await sleep(120);
    if (!hit) {
      misses.push({ slug: cat.slug, name: item.name });
      if (attempted % 25 === 0) {
        console.error(JSON.stringify({ progress: attempted, matched, miss_count: misses.length }));
      }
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
    // Incremental flush so partial progress is usable if interrupted
    if (matched % 20 === 0) {
      writeFileSync(
        outPath,
        [
          ...lines,
          `-- Partial progress: ${matched}/${attempted} matched so far…`,
          '',
        ].join('\n'),
      );
      console.error(JSON.stringify({ progress: attempted, matched, miss_count: misses.length }));
    }
  }
}

lines.push(`-- Prepared matches this run: ${matched}/${attempted}. Still unmatched: ${misses.length}`);
lines.push('-- Status: PREPARED only. Live coverage rises after you apply this script in Supabase.');
writeFileSync(outPath, lines.join('\n'));
writeFileSync(
  metaPath,
  JSON.stringify(
    {
      generated_at: new Date().toISOString(),
      attempted,
      matched,
      miss_count: misses.length,
      coverage_prepared_pct: attempted ? Math.round((matched / attempted) * 1000) / 10 : 0,
      db_with_url_before: beforeWithUrl ?? 0,
      projected_live_with_url: (beforeWithUrl ?? 0) + matched,
      note: 'Prepared SQL only. Apply UPDATE_MISSING_CATEGORY_IMAGES_V2_3.sql to raise live coverage.',
      by_category: byCategory,
      misses,
    },
    null,
    2,
  ),
);
console.log(
  JSON.stringify(
    {
      attempted,
      matched,
      miss_count: misses.length,
      db_with_url_before: beforeWithUrl ?? 0,
      projected_live_with_url: (beforeWithUrl ?? 0) + matched,
      out: outPath,
      meta: metaPath,
    },
    null,
    2,
  ),
);
