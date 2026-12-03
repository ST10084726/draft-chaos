/**
 * Offline Wikimedia enrichment for V2.5 categories (no DB required).
 * Writes scripts/UPDATE_NEW_CATEGORY_IMAGES_V2_5.sql
 */
import { writeFileSync } from 'node:fs';
import { CATEGORIES } from './v25-category-data.mjs';

const UA = {
  'User-Agent': 'DraftChaosImageSQL/2.5 (catalog enrichment; local tool)',
  Accept: 'application/json',
};

const HINTS = {
  'marvel-characters': ['Marvel Comics', 'Marvel character'],
  'dc-characters': ['DC Comics', 'DC character'],
  'marvel-vs-dc-superheroes': ['superhero', 'comics'],
  'world-of-westeros': ['Game of Thrones', 'House of the Dragon', 'A Song of Ice and Fire'],
  'star-wars-characters': ['Star Wars', 'Star Wars character'],
};

function esc(s) {
  return String(s ?? '').replace(/'/g, "''");
}
function stripTracking(u) {
  try {
    const p = new URL(u);
    p.search = '';
    return p.toString();
  } catch {
    return u;
  }
}
function isWikimedia(u) {
  return /upload\.wikimedia\.org|thumb\.wikimedia\.org/i.test(u || '');
}
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

async function fetchJson(url, retries = 2) {
  for (let i = 0; i <= retries; i++) {
    try {
      const res = await fetch(url, { headers: UA });
      if (res.status === 429 || res.status >= 500) {
        await sleep(500 * (i + 1));
        continue;
      }
      if (!res.ok) return null;
      return await res.json();
    } catch {
      await sleep(300 * (i + 1));
    }
  }
  return null;
}

async function wikiThumb(title) {
  const json = await fetchJson(
    `https://en.wikipedia.org/api/rest_v1/page/summary/${encodeURIComponent(title.replace(/\s+/g, '_'))}`,
  );
  if (!json || json.type === 'disambiguation') return null;
  const thumb = json.originalimage?.source || json.thumbnail?.source;
  if (!thumb || !isWikimedia(thumb)) return null;
  return {
    image_url: stripTracking(thumb),
    image_source_url:
      json.content_urls?.desktop?.page || `https://en.wikipedia.org/wiki/${encodeURIComponent(json.title)}`,
    image_licence: 'Via Wikipedia / Wikimedia Commons (review)',
    image_attribution: `Wikipedia: ${json.title}`,
  };
}

async function wikiOpen(query) {
  const api = new URL('https://en.wikipedia.org/w/api.php');
  api.searchParams.set('action', 'opensearch');
  api.searchParams.set('search', query);
  api.searchParams.set('limit', '5');
  api.searchParams.set('namespace', '0');
  api.searchParams.set('format', 'json');
  api.searchParams.set('origin', '*');
  const json = await fetchJson(api.toString());
  for (const title of json?.[1] ?? []) {
    const hit = await wikiThumb(title);
    if (hit) return hit;
  }
  return null;
}

async function resolve(name, slug, meta = {}) {
  const base = String(name).replace(/\([^)]*\)/g, ' ').replace(/\s+/g, ' ').trim();
  const hints = [...(HINTS[slug] ?? [])];
  if (meta.series === 'got') hints.unshift('Game of Thrones');
  if (meta.series === 'hotd') hints.unshift('House of the Dragon');
  if (meta.series === 'akotsk') hints.unshift('A Knight of the Seven Kingdoms');
  if (meta.universe === 'marvel') hints.unshift('Marvel Comics');
  if (meta.universe === 'dc') hints.unshift('DC Comics');
  if (meta.era) hints.unshift('Star Wars');

  const queries = [base, ...hints.map((h) => `${base} ${h}`)];
  for (const q of queries) {
    const direct = await wikiThumb(q);
    if (direct) return direct;
    const open = await wikiOpen(q);
    if (open) return open;
  }
  return null;
}

const lines = [
  '/*',
  ' # UPDATE_NEW_CATEGORY_IMAGES_V2_5.sql',
  ' # Prepared Wikimedia/Wikipedia image candidates for V2.5 categories.',
  ' # Safe re-run: only fills blank image_url. image_verified stays false.',
  ' # Apply AFTER SETUP_NEW_CATEGORIES_V2_5.sql',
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

const byCat = {};
const misses = [];
let matched = 0;
let attempted = 0;

for (const cat of CATEGORIES) {
  byCat[cat.slug] = { attempted: 0, matched: 0, items: cat.items.length };
  for (const item of cat.items) {
    attempted += 1;
    byCat[cat.slug].attempted += 1;
    let hit = null;
    try {
      hit = await resolve(item.name, cat.slug, item);
    } catch {
      hit = null;
    }
    await sleep(140);
    if (!hit) {
      misses.push({ slug: cat.slug, name: item.name });
      if (attempted % 20 === 0) {
        console.error(JSON.stringify({ progress: attempted, matched, misses: misses.length }));
      }
      continue;
    }
    matched += 1;
    byCat[cat.slug].matched += 1;
    lines.push(
      `-- ${cat.slug} / ${item.name}`,
      `UPDATE category_items ci`,
      `SET`,
      `  image_url = '${esc(hit.image_url)}',`,
      `  image_source_url = '${esc(hit.image_source_url)}',`,
      `  image_licence = '${esc(hit.image_licence)}',`,
      `  image_attribution = '${esc(hit.image_attribution)}',`,
      `  image_verified = false`,
      `FROM categories c`,
      `WHERE ci.category_id = c.id`,
      `  AND c.slug = '${esc(cat.slug)}'`,
      `  AND ci.name = '${esc(item.name)}'`,
      `  AND (ci.image_url IS NULL OR btrim(ci.image_url) = '');`,
      '',
    );
    if (matched % 15 === 0) {
      writeFileSync('scripts/UPDATE_NEW_CATEGORY_IMAGES_V2_5.sql', [...lines, `-- partial ${matched}/${attempted}`].join('\n'));
      console.error(JSON.stringify({ progress: attempted, matched, misses: misses.length }));
    }
  }
}

lines.push(`-- Prepared: ${matched}/${attempted}. Still unmatched: ${misses.length}`);
writeFileSync('scripts/UPDATE_NEW_CATEGORY_IMAGES_V2_5.sql', lines.join('\n'));
writeFileSync(
  'docs/IMAGE_UPDATE_V2_5_META.json',
  JSON.stringify(
    {
      generated_at: new Date().toISOString(),
      attempted,
      matched,
      miss_count: misses.length,
      coverage_prepared_pct: attempted ? Math.round((matched / attempted) * 1000) / 10 : 0,
      by_category: byCat,
      misses,
      note: 'Prepared only. Apply SETUP then UPDATE. image_verified remains false pending licence review.',
    },
    null,
    2,
  ),
);
console.log(JSON.stringify({ attempted, matched, miss_count: misses.length, by_category: byCat }, null, 2));
