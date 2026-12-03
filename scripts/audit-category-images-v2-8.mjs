/**
 * Suspicious-image audit for ALL active category_items (anon key).
 * Usage: node --env-file=.env scripts/audit-category-images-v2-8.mjs
 */
import { createClient } from '@supabase/supabase-js';
import { mkdirSync, writeFileSync } from 'node:fs';
import { dirname } from 'node:path';

const OUT = 'docs/IMAGE_AUDIT_V2_8.json';

const url = process.env.VITE_SUPABASE_URL;
const key = process.env.VITE_SUPABASE_ANON_KEY;
if (!url || !key) {
  console.error('Missing VITE_SUPABASE_URL / VITE_SUPABASE_ANON_KEY');
  process.exit(1);
}

const sb = createClient(url, key, {
  auth: { persistSession: false, autoRefreshToken: false },
});

const { error: authErr } = await sb.auth.signInAnonymously();
if (authErr) {
  console.error('Anonymous sign-in failed:', authErr.message);
  process.exit(1);
}

/** Patterns that indicate fair-use covers, posters, collages, logos, etc. */
const SUSPICIOUS_PATTERNS = [
  { flag: 'poster', re: /poster/i },
  { flag: 'cover', re: /cover/i },
  { flag: 'characters_of', re: /characters[_\s]?of/i },
  { flag: 'cast', re: /\bcast\b/i },
  { flag: 'team', re: /\bteam\b/i },
  { flag: 'collage', re: /collage/i },
  { flag: 'logo', re: /logo/i },
  { flag: 'wiki_en_upload', re: /wiki(?:pedia)?\/en\//i },
  { flag: 'Tekken_Characters', re: /Tekken_Characters/i },
  { flag: 'Civil_War_poster', re: /Civil_War_poster/i },
  { flag: 'Batgirls', re: /Batgirls/i },
  { flag: 'official_anime_cover', re: /official_anime_cover/i },
  { flag: 'List_of', re: /List[_\s]of/i },
];

function haystack(row) {
  return [row.image_url, row.image_attribution, row.image_source_url]
    .filter((v) => v != null && String(v).trim() !== '')
    .join('\n');
}

function suspiciousFlags(row) {
  const text = haystack(row);
  if (!text) return [];
  const flags = [];
  for (const { flag, re } of SUSPICIOUS_PATTERNS) {
    if (re.test(text)) flags.push(flag);
  }
  return flags;
}

function isMissingUrl(row) {
  return row.image_url == null || String(row.image_url).trim() === '';
}

const { data: cats, error: catErr } = await sb
  .from('categories')
  .select('id,slug,name')
  .eq('is_active', true)
  .order('sort_order');
if (catErr) {
  console.error(catErr.message);
  process.exit(1);
}

const flagged = [];
let total = 0;
let missing = 0;
let suspicious = 0;
const duplicateGroups = [];

for (const c of cats ?? []) {
  // Per-category fetch avoids PostgREST's default 1000-row cap.
  const { data: items, error } = await sb
    .from('category_items')
    .select('id,name,image_url,image_attribution,image_source_url')
    .eq('category_id', c.id)
    .eq('is_active', true)
    .order('name');

  if (error) {
    console.error(`category ${c.slug}:`, error.message);
    continue;
  }

  const list = items ?? [];
  total += list.length;

  /** @type {Map<string, { id: string, name: string }[]>} */
  const byUrl = new Map();

  for (const item of list) {
    const flags = [];

    if (isMissingUrl(item)) {
      flags.push('missing');
      missing += 1;
    } else {
      const urlKey = String(item.image_url).trim();
      if (!byUrl.has(urlKey)) byUrl.set(urlKey, []);
      byUrl.get(urlKey).push({ id: item.id, name: item.name });
    }

    const sus = suspiciousFlags(item);
    if (sus.length) {
      flags.push(...sus);
      suspicious += 1;
    }

    if (flags.length) {
      flagged.push({
        id: item.id,
        name: item.name,
        slug: c.slug,
        category: c.name,
        url: item.image_url ?? null,
        attr: item.image_attribution ?? null,
        source: item.image_source_url ?? null,
        flags,
      });
    }
  }

  for (const [imageUrl, owners] of byUrl) {
    const distinctNames = [...new Set(owners.map((o) => o.name))];
    if (distinctNames.length < 2) continue;

    duplicateGroups.push({
      category_slug: c.slug,
      category: c.name,
      image_url: imageUrl,
      names: distinctNames,
      item_ids: owners.map((o) => o.id),
      count: owners.length,
    });

    for (const owner of owners) {
      const existing = flagged.find((f) => f.id === owner.id);
      if (existing) {
        if (!existing.flags.includes('duplicate_url')) {
          existing.flags.push('duplicate_url');
        }
      } else {
        const row = list.find((i) => i.id === owner.id);
        flagged.push({
          id: owner.id,
          name: owner.name,
          slug: c.slug,
          category: c.name,
          url: imageUrl,
          attr: row?.image_attribution ?? null,
          source: row?.image_source_url ?? null,
          flags: ['duplicate_url'],
        });
      }
    }
  }
}

// Worst first: more flags, then missing, then duplicates, then name.
function severity(flags) {
  let s = flags.length * 10;
  if (flags.includes('missing')) s += 50;
  if (flags.includes('duplicate_url')) s += 40;
  if (flags.includes('wiki_en_upload')) s += 15;
  if (flags.includes('poster') || flags.includes('cover') || flags.includes('logo')) s += 12;
  if (flags.includes('collage') || flags.includes('cast') || flags.includes('team')) s += 10;
  if (flags.includes('Civil_War_poster') || flags.includes('Tekken_Characters') || flags.includes('Batgirls')) {
    s += 20;
  }
  if (flags.includes('official_anime_cover') || flags.includes('List_of') || flags.includes('characters_of')) {
    s += 18;
  }
  return s;
}

flagged.sort((a, b) => severity(b.flags) - severity(a.flags) || a.name.localeCompare(b.name));

const summary = {
  generated_at: new Date().toISOString(),
  total,
  missing,
  suspicious,
  duplicate_groups: duplicateGroups.length,
  flagged_items: flagged.length,
  categories_scanned: (cats ?? []).length,
};

const report = {
  summary,
  duplicate_groups: duplicateGroups.sort((a, b) => b.count - a.count || a.category_slug.localeCompare(b.category_slug)),
  flagged,
};

mkdirSync(dirname(OUT), { recursive: true });
writeFileSync(OUT, JSON.stringify(report, null, 2));

console.log('--- IMAGE AUDIT V2.8 ---');
console.log(`total: ${summary.total}`);
console.log(`missing: ${summary.missing}`);
console.log(`suspicious: ${summary.suspicious}`);
console.log(`duplicate_groups: ${summary.duplicate_groups}`);
console.log(`flagged_items: ${summary.flagged_items}`);
console.log(`wrote: ${OUT}`);
console.log('');
console.log('--- TOP 20 WORST ---');
for (const row of flagged.slice(0, 20)) {
  console.log(
    `${row.name} [${row.slug}] flags=${row.flags.join(',')} url=${(row.url ?? '').slice(0, 90)}`,
  );
}

process.exit(0);
