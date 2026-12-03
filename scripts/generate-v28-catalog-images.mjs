/**
 * Draft Chaos V2.8 catalog image overhaul generator.
 *
 * 1) Clears confirmed group/poster/duplicate-bad URLs (never leave wrong art).
 * 2) Fills anime/DBZ characters via AniList (individual portraits).
 * 3) Applies hard overrides for Cap America, Batgirl, Christian, etc.
 *
 *   node --env-file=.env scripts/generate-v28-catalog-images.mjs
 *   node --env-file=.env scripts/generate-v28-catalog-images.mjs --anilist-limit=200
 */
import { createClient } from '@supabase/supabase-js';
import { readFileSync, writeFileSync, existsSync } from 'node:fs';

const args = process.argv.slice(2);
const anilistLimit = Number(args.find((a) => a.startsWith('--anilist-limit='))?.split('=')[1] ?? 250);
const outPath = 'scripts/UPDATE_CATALOG_IMAGES_V2_8.sql';
const metaPath = 'docs/IMAGE_UPDATE_V2_8_META.json';
const auditPath = 'docs/IMAGE_AUDIT_V2_8.json';

const url = process.env.VITE_SUPABASE_URL;
const key = process.env.VITE_SUPABASE_ANON_KEY;
if (!url || !key) {
  console.error('Missing env');
  process.exit(1);
}
const sb = createClient(url, key, { auth: { persistSession: false } });
const esc = (s) => String(s ?? '').replace(/'/g, "''");
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const strip = (u) => {
  try {
    const p = new URL(u);
    p.search = '';
    return p.toString();
  } catch {
    return u;
  }
};

const HARD_OVERRIDES = {
  // name|slug → fill
  'Christian|wwe-wrestlers': {
    image_url:
      'https://upload.wikimedia.org/wikipedia/commons/2/2b/Christian_Cage_Photo_Op_Nightmare_Weekend_Chicago_2025.jpg',
    image_source_url: 'https://en.wikipedia.org/wiki/Christian_Cage',
    image_attribution: 'Wikipedia: Christian Cage',
    image_licence: 'Via Wikipedia / Wikimedia Commons (review)',
  },
  'Captain America|marvel-characters': {
    image_url:
      'https://upload.wikimedia.org/wikipedia/commons/a/a0/Captain_America_Cosplayer_at_the_2006_Comic-Con_International.jpg',
    image_source_url:
      'https://commons.wikimedia.org/wiki/File:Captain_America_Cosplayer_at_the_2006_Comic-Con_International.jpg',
    image_attribution: 'Wikimedia Commons: Captain America Cosplayer (CC BY 2.0)',
    image_licence: 'CC BY 2.0',
  },
  'Captain America|marvel-vs-dc-superheroes': {
    image_url:
      'https://upload.wikimedia.org/wikipedia/commons/a/a0/Captain_America_Cosplayer_at_the_2006_Comic-Con_International.jpg',
    image_source_url:
      'https://commons.wikimedia.org/wiki/File:Captain_America_Cosplayer_at_the_2006_Comic-Con_International.jpg',
    image_attribution: 'Wikimedia Commons: Captain America Cosplayer (CC BY 2.0)',
    image_licence: 'CC BY 2.0',
  },
  'Batgirl|dc-characters': {
    image_url: 'https://upload.wikimedia.org/wikipedia/en/6/6c/Barbara_Gordon.jpg',
    image_source_url: 'https://en.wikipedia.org/wiki/Barbara_Gordon',
    image_attribution: 'Wikipedia: Barbara Gordon',
    image_licence: 'Fair use comic art (review)',
  },
  'Batgirl|marvel-vs-dc-superheroes': {
    image_url: 'https://upload.wikimedia.org/wikipedia/en/6/6c/Barbara_Gordon.jpg',
    image_source_url: 'https://en.wikipedia.org/wiki/Barbara_Gordon',
    image_attribution: 'Wikipedia: Barbara Gordon',
    image_licence: 'Fair use comic art (review)',
  },
  'Anos Voldigoad|anime-characters': {
    image_url: 'https://s4.anilist.co/file/anilistcdn/character/large/b138595-Z6j0gP9s7avX.png',
    image_source_url: 'https://anilist.co/character/138595',
    image_attribution: 'AniList: Anos Voldigoad',
    image_licence: 'AniList CDN (review)',
  },
  'Levi Ackerman|anime-characters': {
    image_url: 'https://s4.anilist.co/file/anilistcdn/character/large/b45627-CR68RyZmddGG.png',
    image_source_url: 'https://anilist.co/character/45627',
    image_attribution: 'AniList: Levi',
    image_licence: 'AniList CDN (review)',
  },
  'Jiren|anime-characters': {
    image_url: 'https://s4.anilist.co/file/anilistcdn/character/large/b126257-nGjgbsnxZkUB.png',
    image_source_url: 'https://anilist.co/character/126257',
    image_attribution: 'AniList: Jiren',
    image_licence: 'AniList CDN (review)',
  },
  'Jiren|dragon-ball-z-characters': {
    image_url: 'https://s4.anilist.co/file/anilistcdn/character/large/b126257-nGjgbsnxZkUB.png',
    image_source_url: 'https://anilist.co/character/126257',
    image_attribution: 'AniList: Jiren',
    image_licence: 'AniList CDN (review)',
  },
  'Rimuru Tempest|anime-characters': {
    image_url: 'https://s4.anilist.co/file/anilistcdn/character/large/b123962-eL9yGV0NLMF7.png',
    image_source_url: 'https://anilist.co/character/123962',
    image_attribution: 'AniList: Rimuru Tempest',
    image_licence: 'AniList CDN (review)',
  },
};

const ANILIST_ALIASES = {
  'Levi Ackerman': 'Levi',
  'Anos Voldigoad': 'Anos Voldigoad',
  Jiren: 'Jiren',
  'Rimuru Tempest': 'Rimuru Tempest',
};

const ANIME_SLUGS = new Set(['anime-characters', 'waifus', 'dragon-ball-z-characters']);

const BAD_URL_SNIPPETS = [
  'Tekken_Characters.jpg',
  'Dragon_Ball_Cast',
  'Civil_War_poster',
  'Batgirls1variant',
  'official_anime_cover',
  'That_Time_I_Got_Reincarnated_as_a_Slime_official',
];

async function anilistCharacter(search) {
  const query = `
    query ($s: String) {
      Character(search: $s) {
        id
        name { full }
        image { large medium }
      }
    }`;
  const res = await fetch('https://graphql.anilist.co', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', Accept: 'application/json' },
    body: JSON.stringify({ query, variables: { s: search } }),
  });
  if (res.status === 404) return null;
  if (!res.ok) return null;
  const j = await res.json();
  const c = j.data?.Character;
  if (!c?.image?.large && !c?.image?.medium) return null;
  return {
    image_url: c.image.large || c.image.medium,
    image_source_url: `https://anilist.co/character/${c.id}`,
    image_attribution: `AniList: ${c.name?.full || search}`,
    image_licence: 'AniList CDN (review)',
    match_name: c.name?.full,
  };
}

function sqlUpdate(id, hit, note) {
  return [
    `-- ${note}`,
    `UPDATE category_items SET`,
    `  image_url = ${hit.image_url ? `'${esc(strip(hit.image_url))}'` : 'NULL'},`,
    `  image_source_url = ${hit.image_source_url ? `'${esc(hit.image_source_url)}'` : 'NULL'},`,
    `  image_author = NULL,`,
    `  image_licence = ${hit.image_licence ? `'${esc(hit.image_licence)}'` : 'NULL'},`,
    `  image_attribution = '${esc(hit.image_attribution || note)}',`,
    `  image_verified = false`,
    `WHERE id = '${id}'::uuid;`,
    '',
  ].join('\n');
}

await sb.auth.signInAnonymously();

const { data: cats } = await sb.from('categories').select('id,slug,name').eq('is_active', true);
const updates = new Map(); // id -> { hit, note }
const stats = { cleared: 0, anilist: 0, overrides: 0, skipped: 0 };

let audit = null;
if (existsSync(auditPath)) {
  audit = JSON.parse(readFileSync(auditPath, 'utf8'));
}
const flaggedList = audit?.flagged ?? audit?.flagged_items ?? [];

// 1) Clear duplicate groups + known bad URLs from audit
const clearIds = new Set();
for (const g of audit?.duplicate_groups ?? []) {
  for (const id of g.item_ids ?? []) clearIds.add(id);
}
for (const item of flaggedList) {
  const u = String(item.url || item.image_url || '');
  if (BAD_URL_SNIPPETS.some((s) => u.includes(s))) clearIds.add(item.id);
  if ((item.flags || []).includes('poster') || (item.flags || []).includes('characters_of')) {
    clearIds.add(item.id);
  }
}

for (const id of clearIds) {
  updates.set(id, {
    hit: {
      image_url: null,
      image_source_url: null,
      image_attribution: 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
      image_licence: null,
    },
    note: 'clear bad/group/duplicate',
  });
  stats.cleared += 1;
}

// 2) Hard overrides by name+slug
for (const cat of cats ?? []) {
  const { data: items } = await sb
    .from('category_items')
    .select('id,name,image_url')
    .eq('category_id', cat.id)
    .eq('is_active', true);
  for (const item of items ?? []) {
    const key = `${item.name}|${cat.slug}`;
    if (HARD_OVERRIDES[key]) {
      updates.set(item.id, { hit: HARD_OVERRIDES[key], note: `override ${key}` });
      stats.overrides += 1;
    }
  }
}

// Flagged anime item ids from audit (suspicious/missing) — prioritize for AniList refill
const flaggedAnimeIds = new Set(
  flaggedList.filter((f) => ANIME_SLUGS.has(f.slug || f.category_slug)).map((f) => f.id),
);

// 3) AniList fills for anime-like categories (missing, cleared, or audit-flagged)
// Prefer anime-characters / waifus before DBZ so priority names aren't starved by rate limits.
const animeCats = (cats ?? [])
  .filter((c) => ANIME_SLUGS.has(c.slug))
  .sort((a, b) => {
    const rank = (s) => (s === 'anime-characters' ? 0 : s === 'waifus' ? 1 : 2);
    return rank(a.slug) - rank(b.slug) || a.slug.localeCompare(b.slug);
  });

let anilistAttempts = 0;
for (const cat of animeCats) {
  if (anilistAttempts >= anilistLimit) break;
  const { data: items } = await sb
    .from('category_items')
    .select('id,name,image_url')
    .eq('category_id', cat.id)
    .eq('is_active', true)
    .order('name');

  const queueed = [...(items ?? [])].sort((a, b) => {
    const miss = (it) => (!it.image_url || updates.get(it.id)?.hit?.image_url === null ? 0 : 1);
    return miss(a) - miss(b) || a.name.localeCompare(b.name);
  });

  for (const item of queueed) {
    if (anilistAttempts >= anilistLimit) break;
    const pending = updates.get(item.id);
    // Don't overwrite hard overrides
    if (pending && String(pending.note).startsWith('override')) continue;

    const currentlyMissing =
      !item.image_url ||
      BAD_URL_SNIPPETS.some((s) => String(item.image_url).includes(s)) ||
      pending?.hit?.image_url === null;
    const flagged = flaggedAnimeIds.has(item.id);
    if (!currentlyMissing && !flagged) continue;

    anilistAttempts += 1;
    const search = ANILIST_ALIASES[item.name] || item.name;
    let hit = null;
    try {
      hit = await anilistCharacter(search);
    } catch {
      hit = null;
    }
    await sleep(320);
    if (!hit) {
      stats.skipped += 1;
      continue;
    }
    // Basic name token check
    const tokens = item.name.toLowerCase().split(/\s+/).filter((t) => t.length > 2);
    const matched = String(hit.match_name || '').toLowerCase();
    if (tokens.length && !tokens.some((t) => matched.includes(t)) && search === item.name) {
      stats.skipped += 1;
      continue;
    }
    updates.set(item.id, { hit, note: `anilist ${cat.slug} ${item.name}` });
    stats.anilist += 1;
    if (anilistAttempts % 25 === 0) {
      console.error(JSON.stringify({ anilistAttempts, ...stats, pendingUpdates: updates.size }));
      flushSql(updates, false);
    }
  }
}

function flushSql(map, final) {
  const lines = [
    '/*',
    ' # UPDATE_CATALOG_IMAGES_V2_8.sql',
    ' # Image catalog overhaul: clear group/poster duplicates; AniList individual fills; hard overrides.',
    ' # Safe to re-run. Preserves item IDs/prices/categories. image_verified stays false.',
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
  for (const [id, { hit, note }] of map.entries()) {
    lines.push(sqlUpdate(id, hit, note));
  }
  if (final) lines.push(`-- stats ${JSON.stringify(stats)}`);
  writeFileSync(outPath, lines.join('\n'), 'utf8');
}

flushSql(updates, true);
writeFileSync(
  metaPath,
  JSON.stringify(
    {
      generated_at: new Date().toISOString(),
      stats,
      update_count: updates.size,
      outPath,
      notes: [
        'AniList fills are provisional — licence review required for redistribution.',
        'Tekken/Westeros/Star Wars may remain missing when no authorised individual image exists.',
        'Declan Rice already had a correct Wikimedia portrait — left unchanged unless flagged.',
      ],
    },
    null,
    2,
  ),
  'utf8',
);

console.log(JSON.stringify({ outPath, metaPath, stats, update_count: updates.size }, null, 2));
