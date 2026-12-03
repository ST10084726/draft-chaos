/**
 * V2.7 context-aware catalog image resolver.
 *
 * - Category hints BEFORE bare-name Wikipedia matches (fixes Christian→Christians, etc.)
 * - Explicit title overrides for known bad/missing identities
 * - Can rewrite incorrect existing URLs (--fix-incorrect)
 * - Emits UPDATE SQL + audit JSON + HTML contact sheet
 *
 *   node --env-file=.env scripts/generate-v27-catalog-images.mjs --limit=80
 *   node --env-file=.env scripts/generate-v27-catalog-images.mjs --fix-incorrect --limit=200
 *   node --env-file=.env scripts/generate-v27-catalog-images.mjs --priority-only
 */
import { createClient } from '@supabase/supabase-js';
import { mkdirSync, writeFileSync } from 'node:fs';
import { dirname } from 'node:path';

const args = process.argv.slice(2);
const limit = Number(args.find((a) => a.startsWith('--limit='))?.split('=')[1] ?? 400);
const categoryArg = args.find((a) => a.startsWith('--category='))?.split('=')[1];
const fixIncorrect = args.includes('--fix-incorrect');
const priorityOnly = args.includes('--priority-only');
const outPath =
  args.find((a) => a.startsWith('--out='))?.split('=')[1] ??
  'scripts/UPDATE_CATALOG_IMAGES_V2_7.sql';
const metaPath =
  args.find((a) => a.startsWith('--meta='))?.split('=')[1] ??
  'docs/IMAGE_AUDIT_V2_7.json';
const galleryPath =
  args.find((a) => a.startsWith('--gallery='))?.split('=')[1] ??
  'docs/IMAGE_GALLERY_V2_7.html';

/** Explicit Wikipedia titles — never trust bare-name first hits for these. */
const TITLE_OVERRIDES = {
  'wwe-wrestlers::Christian': 'Christian_Cage',
  'wwe-wrestlers::The Undertaker': 'The_Undertaker',
  'world-of-westeros::Khal Drogo': 'Khal_Drogo',
  'world-of-westeros::Baela Targaryen': 'Baela_Targaryen',
  'star-wars-characters::Rey': 'Rey_(Star_Wars)',
  'star-wars-characters::Finn': 'Finn_(Star_Wars)',
  'marvel-characters::Beast': 'Beast_(Marvel_Comics)',
  'marvel-characters::Rogue': 'Rogue_(Marvel_Comics)',
  'marvel-characters::Cyclops': 'Cyclops_(Marvel_Comics)',
  'marvel-characters::Vision': 'Vision_(Marvel_Comics)',
  'dc-characters::Robin': 'Robin_(character)',
  'dc-characters::Steppenwolf': 'Steppenwolf_(character)',
  'marvel-vs-dc-superheroes::Beast': 'Beast_(Marvel_Comics)',
  'marvel-vs-dc-superheroes::Rogue': 'Rogue_(Marvel_Comics)',
  'marvel-vs-dc-superheroes::Cyclops': 'Cyclops_(Marvel_Comics)',
  'marvel-vs-dc-superheroes::Vision': 'Vision_(Marvel_Comics)',
  'marvel-vs-dc-superheroes::Robin': 'Robin_(character)',
};

const CATEGORY_HINTS = {
  'premier-league-players': ['footballer', 'association football'],
  'greatest-footballers': ['footballer', 'association football'],
  'barclays-legends': ['footballer', 'Premier League'],
  'psl-legends': ['footballer', 'South Africa'],
  'male-celebrities': ['actor', 'celebrity'],
  'female-celebrities': ['actress', 'celebrity'],
  'wwe-wrestlers': ['professional wrestler', 'WWE'],
  'singers-artists': ['singer', 'musician'],
  'anime-characters': ['anime character'],
  waifus: ['anime character'],
  'dragon-ball-z-characters': ['Dragon Ball'],
  'tekken-characters': ['Tekken'],
  'gta-women': ['Grand Theft Auto'],
  'marvel-villains': ['Marvel Comics character'],
  'marvel-characters': ['Marvel Comics character'],
  'dc-characters': ['DC Comics character'],
  'marvel-vs-dc-superheroes': ['superhero'],
  'world-of-westeros': ['Game of Thrones', 'House of the Dragon', 'A Song of Ice and Fire'],
  'star-wars-characters': ['Star Wars'],
  'disney-characters': ['Disney character'],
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

const REJECT_ATTRIBUTION = [
  /christians$/i,
  /khaldoon/i,
  /finland/i,
  /rey mysterio/i,
  /beastie boys/i,
  /rogue wave/i,
  /cyclopes/i,
  /visionquest/i,
  /robin williams/i,
  /steppenwolf \(band\)/i,
];

const url = process.env.VITE_SUPABASE_URL;
const key = process.env.VITE_SUPABASE_ANON_KEY;
if (!url || !key) {
  console.error('Missing env');
  process.exit(1);
}
const sb = createClient(url, key, { auth: { persistSession: false } });
const UA = {
  'User-Agent': 'DraftChaosImageSQL/2.7 (category-aware catalog enrichment)',
  Accept: 'application/json',
};

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const esc = (s) => String(s ?? '').replace(/'/g, "''");
const cleanQuery = (name) =>
  String(name)
    .replace(/\([^)]*\)/g, ' ')
    .replace(/\s+/g, ' ')
    .trim();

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

function looksWrongAttribution(name, attribution, slug) {
  const attr = String(attribution ?? '');
  if (!attr) return false;
  if (REJECT_ATTRIBUTION.some((re) => re.test(attr))) return true;
  const base = cleanQuery(name).toLowerCase();
  const tokens = base.split(/\s+/).filter((t) => t.length > 2);
  const attrLower = attr.toLowerCase();
  if (tokens.length >= 2 && !tokens.some((t) => attrLower.includes(t))) return true;
  // Single-token names with attribution that doesn't include the name or category hint
  if (tokens.length === 1 && !attrLower.includes(tokens[0])) {
    const hints = CATEGORY_HINTS[slug] ?? [];
    if (!hints.some((h) => attrLower.includes(h.toLowerCase().split(' ')[0]))) return true;
  }
  return false;
}

async function fetchJson(urlStr, retries = 2) {
  for (let i = 0; i <= retries; i++) {
    try {
      const res = await fetch(urlStr, { headers: UA });
      if (res.status === 429 || res.status >= 500) {
        await sleep(700 * (i + 1));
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

function titleLooksRelevant(pageTitle, name, slug) {
  const title = String(pageTitle || '').toLowerCase();
  const base = cleanQuery(name).toLowerCase();
  const tokens = base.split(/\s+/).filter((t) => t.length > 1);
  const tokenHits = tokens.filter((t) => title.includes(t)).length;
  if (tokenHits >= Math.min(2, tokens.length)) return true;
  if (tokens.length === 1 && title.includes(tokens[0])) {
    const hints = CATEGORY_HINTS[slug] ?? [];
    // Prefer disambiguated titles that mention franchise/hint
    if (hints.some((h) => title.includes(h.toLowerCase().split(' ')[0]))) return true;
    // Accept if title equals name or name (disambiguation)
    if (title === base || title.startsWith(`${base} (`)) return true;
  }
  return tokenHits >= 1 && hintsHit(title, slug);
}

function hintsHit(title, slug) {
  const hints = CATEGORY_HINTS[slug] ?? [];
  return hints.some((h) => title.includes(h.toLowerCase().split(' ')[0]));
}

async function wikipediaThumbByTitle(title, name, slug) {
  const json = await fetchJson(
    `https://en.wikipedia.org/api/rest_v1/page/summary/${encodeURIComponent(title)}`,
  );
  if (!json || json.type === 'disambiguation') return null;
  if (!titleLooksRelevant(json.title, name, slug) && !TITLE_OVERRIDES[`${slug}::${name}`]) {
    return null;
  }
  const thumb = json.originalimage?.source || json.thumbnail?.source;
  if (!thumb || !isWikimedia(thumb)) return null;
  return {
    image_url: stripTracking(thumb),
    image_source_url:
      json.content_urls?.desktop?.page || `https://en.wikipedia.org/wiki/${encodeURIComponent(json.title)}`,
    image_author: null,
    image_licence: 'Via Wikipedia / Wikimedia Commons (review)',
    image_attribution: `Wikipedia: ${json.title}`,
    match_title: json.title,
  };
}

async function wikipediaOpenSearch(query, name, slug) {
  const api = new URL('https://en.wikipedia.org/w/api.php');
  api.searchParams.set('action', 'opensearch');
  api.searchParams.set('search', query);
  api.searchParams.set('limit', '8');
  api.searchParams.set('namespace', '0');
  api.searchParams.set('format', 'json');
  api.searchParams.set('origin', '*');
  const json = await fetchJson(api.toString());
  const titles = json?.[1] ?? [];
  for (const title of titles) {
    const hit = await wikipediaThumbByTitle(title.replace(/\s+/g, '_'), name, slug);
    if (hit) return hit;
  }
  return null;
}

async function resolveImage(name, slug) {
  const base = cleanQuery(name);
  const key = `${slug}::${name}`;
  const override = TITLE_OVERRIDES[key];
  if (override) {
    const hit = await wikipediaThumbByTitle(override, name, slug);
    if (hit) return hit;
  }

  const hints = CATEGORY_HINTS[slug] ?? [];
  // Category-aware queries FIRST
  for (const hint of hints) {
    const hit = await wikipediaOpenSearch(`${base} ${hint}`, name, slug);
    if (hit) return hit;
    await sleep(80);
  }

  // Bare name last (with relevance filter)
  const bareTitle = await wikipediaThumbByTitle(base.replace(/\s+/g, '_'), name, slug);
  if (bareTitle) return bareTitle;
  const bareOpen = await wikipediaOpenSearch(base, name, slug);
  if (bareOpen) return bareOpen;
  return null;
}

await sb.auth.signInAnonymously();
const { data: cats } = await sb.from('categories').select('id,slug,name').eq('is_active', true);
let ordered = cats ?? [];
if (categoryArg) ordered = ordered.filter((c) => c.slug === categoryArg);

const prioritySlugs = new Set([
  'wwe-wrestlers',
  'world-of-westeros',
  'star-wars-characters',
  'marvel-characters',
  'dc-characters',
  'marvel-vs-dc-superheroes',
  'premier-league-players',
]);
if (priorityOnly) ordered = ordered.filter((c) => prioritySlugs.has(c.slug));

const lines = [
  '/*',
  ' # UPDATE_CATALOG_IMAGES_V2_7.sql',
  ' # Context-aware identity fixes + missing fills.',
  ' # Safe to re-run. Does not delete items. image_verified stays false.',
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

const audit = [];
let attempted = 0;
let corrected = 0;
let filled = 0;
let misses = 0;

outer: for (const cat of ordered) {
  const { data: items } = await sb
    .from('category_items')
    .select('id,name,image_url,image_attribution,image_verified,image_source_url')
    .eq('category_id', cat.id)
    .eq('is_active', true)
    .order('name');

  for (const item of items ?? []) {
    const hasUrl = Boolean(item.image_url && String(item.image_url).trim());
    const wrong = hasUrl && looksWrongAttribution(item.name, item.image_attribution, cat.slug);
    const needsWork = !hasUrl || (fixIncorrect && wrong) || Boolean(TITLE_OVERRIDES[`${cat.slug}::${item.name}`] && wrong);

    const row = {
      category: cat.name,
      slug: cat.slug,
      item_id: item.id,
      item_name: item.name,
      existing_url: item.image_url,
      attribution: item.image_attribution,
      status: hasUrl ? (wrong ? 'incorrect_image' : 'unverified_existing') : 'missing_image',
    };

    if (!needsWork) {
      audit.push({ ...row, review_status: hasUrl ? 'keep_existing' : 'missing_image' });
      continue;
    }
    if (attempted >= limit) break outer;
    attempted += 1;

    let hit = null;
    try {
      hit = await resolveImage(item.name, cat.slug);
    } catch {
      hit = null;
    }
    await sleep(140);

    if (!hit) {
      misses += 1;
      audit.push({
        ...row,
        proposed_url: null,
        review_status: 'manual_review_required',
        identity_match: 'miss',
      });
      continue;
    }

    if (hasUrl && wrong) corrected += 1;
    else filled += 1;

    audit.push({
      ...row,
      proposed_url: hit.image_url,
      proposed_attribution: hit.image_attribution,
      source: hit.image_source_url,
      licence: hit.image_licence,
      identity_match: hit.match_title,
      review_status: 'proposed_replacement',
    });

    lines.push(
      `UPDATE category_items SET`,
      `  image_url = '${esc(hit.image_url)}',`,
      `  image_source_url = '${esc(hit.image_source_url)}',`,
      `  image_author = ${hit.image_author ? `'${esc(hit.image_author)}'` : 'NULL'},`,
      `  image_licence = '${esc(hit.image_licence)}',`,
      `  image_attribution = '${esc(hit.image_attribution)}',`,
      `  image_verified = false`,
      `WHERE id = '${item.id}'::uuid;`,
      '',
    );
    if (attempted % 10 === 0) {
      writeFileSync(outPath, lines.join('\n') + `\n-- progress attempted=${attempted}\n`, 'utf8');
      console.error(JSON.stringify({ attempted, corrected, filled, misses }));
    }
  }
}

lines.push(`-- attempted=${attempted} corrected=${corrected} filled=${filled} misses=${misses}`);
writeFileSync(outPath, lines.join('\n'), 'utf8');

const summary = {
  generated_at: new Date().toISOString(),
  attempted,
  corrected,
  filled,
  misses,
  audit_rows: audit.length,
  classifications: audit.reduce((acc, r) => {
    const k = r.review_status || r.status;
    acc[k] = (acc[k] || 0) + 1;
    return acc;
  }, {}),
  reported_examples: audit.filter((r) =>
    ['Baela Targaryen', 'Christian', 'Khal Drogo', 'Rey', 'Finn'].includes(r.item_name),
  ),
};
mkdirSync(dirname(metaPath), { recursive: true });
writeFileSync(metaPath, JSON.stringify({ summary, items: audit }, null, 2), 'utf8');

const galleryItems = audit.filter((r) => r.proposed_url || r.existing_url).slice(0, 400);
const html = `<!doctype html><html><head><meta charset="utf-8"/><title>Draft Chaos Image Gallery V2.7</title>
<style>
body{font-family:system-ui,sans-serif;background:#0c0d10;color:#f5f5f5;margin:0;padding:24px}
h1{color:#b9f52c} .grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(180px,1fr));gap:12px}
.card{background:#17191e;border:1px solid #303238;border-radius:12px;padding:10px}
img{width:100%;aspect-ratio:1;object-fit:cover;border-radius:8px;background:#222}
.meta{font-size:12px;color:#a1a1aa;margin-top:6px} .name{font-weight:700;font-size:13px}
.bad{color:#fb7185}.ok{color:#b9f52c}
</style></head><body>
<h1>Draft Chaos Image Review V2.7</h1>
<p>Attempted ${attempted} · corrected ${corrected} · filled ${filled} · misses ${misses}. Visual verification still required.</p>
<div class="grid">
${galleryItems
  .map((r) => {
    const src = r.proposed_url || r.existing_url;
    const cls = r.review_status === 'proposed_replacement' ? 'ok' : r.status === 'incorrect_image' ? 'bad' : '';
    return `<div class="card"><img loading="lazy" src="${src}" alt="${r.item_name}"/><div class="name">${r.item_name}</div><div class="meta">${r.slug}<br/><span class="${cls}">${r.review_status || r.status}</span></div></div>`;
  })
  .join('\n')}
</div></body></html>`;
writeFileSync(galleryPath, html, 'utf8');

console.log(JSON.stringify({ outPath, metaPath, galleryPath, summary }, null, 2));
