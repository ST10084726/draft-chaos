/**
 * Full catalog image audit — active + inactive items.
 *   node --env-file=.env scripts/image-management/audit-full.mjs
 *   node --env-file=.env scripts/image-management/audit-full.mjs --probe-limit=200
 */
import { createClient } from '@supabase/supabase-js';
import { mkdirSync, writeFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import {
  approvalStatus,
  escapeCsv,
  fetchImageProbe,
  flagsForUrl,
  isUnsafeUrl,
  minUniqueItemsForPlayers,
  loadRegistryNames,
  sha256,
} from './shared.mjs';

const __dirname = dirname(fileURLToPath(import.meta.url));
const root = join(__dirname, '../..');
const reportsDir = join(root, 'reports');

const args = process.argv.slice(2);
const probeLimit = Number(args.find((a) => a.startsWith('--probe-limit='))?.split('=')[1] ?? 0);
const probeAll = args.includes('--probe-all');

const url = process.env.VITE_SUPABASE_URL;
const key = process.env.VITE_SUPABASE_ANON_KEY;
if (!url || !key) {
  console.error('Missing VITE_SUPABASE_URL / VITE_SUPABASE_ANON_KEY');
  process.exit(1);
}

mkdirSync(reportsDir, { recursive: true });

const sb = createClient(url, key, { auth: { persistSession: false } });
await sb.auth.signInAnonymously();

const { data: cats } = await sb.from('categories').select('id,slug,name,is_active').order('name');
const registryNames = loadRegistryNames();

const rows = [];
const urlToItems = new Map();
const hashToItems = new Map();

for (const cat of cats ?? []) {
  const selectCols =
    'id,name,category_id,price,image_url,image_source_url,image_licence,image_verified,is_active,canonical_entity_key,family,image_attribution';
  const { data: items, error: itemsErr } = await sb
    .from('category_items')
    .select(selectCols)
    .eq('category_id', cat.id)
    .order('name');
  if (itemsErr) {
    console.error(`category_items select failed for ${cat.slug}:`, itemsErr.message);
    process.exit(1);
  }

  for (const item of items ?? []) {
    const u = item.image_url?.trim() || null;
    const staticFlags = flagsForUrl(u);
    const status = approvalStatus(item);
    const inRegistry = registryNames.has(item.name);
    const row = {
      item_id: item.id,
      category_id: cat.id,
      category_slug: cat.slug,
      category_name: cat.name,
      category_active: cat.is_active,
      item_name: item.name,
      family: item.family,
      canonical_entity_key: item.canonical_entity_key,
      image_url: u,
      image_source_url: item.image_source_url,
      image_attribution: item.image_attribution,
      image_licence: item.image_licence,
      image_verified: item.image_verified,
      image_review_status: item.image_review_status ?? null,
      approved_asset_id: item.approved_asset_id ?? null,
      item_active: item.is_active,
      approval_status: status,
      static_flags: staticFlags,
      has_client_registry_fill: inRegistry,
      technical: null,
    };
    rows.push(row);
    if (u) {
      const list = urlToItems.get(u) ?? [];
      list.push(item.id);
      urlToItems.set(u, list);
    }
  }
}

// Duplicate URL groups
for (const row of rows) {
  if (row.image_url && (urlToItems.get(row.image_url)?.length ?? 0) > 1) {
    row.static_flags.push('duplicate_url');
  }
}

// Technical probes (unique URLs only, capped)
const uniqueUrls = [...new Set(rows.map((r) => r.image_url).filter(Boolean))];
let probeCount = 0;
const probeCache = new Map();
for (const u of uniqueUrls) {
  if (!probeAll && probeLimit > 0 && probeCount >= probeLimit) break;
  const probe = await fetchImageProbe(u);
  probeCache.set(u, probe);
  if (probe.sha256) {
    const list = hashToItems.get(probe.sha256) ?? [];
    list.push(u);
    hashToItems.set(probe.sha256, list);
  }
  probeCount++;
  if (probeCount % 25 === 0) process.stderr.write(`\rProbed ${probeCount}/${uniqueUrls.length} URLs`);
  await new Promise((r) => setTimeout(r, 80));
}
if (probeCount) process.stderr.write('\n');

for (const row of rows) {
  if (!row.image_url) continue;
  const probe = probeCache.get(row.image_url);
  if (!probe) continue;
  row.technical = {
    http_status: probe.httpStatus,
    content_type: probe.contentType,
    bytes: probe.bytes,
    width: probe.width,
    height: probe.height,
    format: probe.format,
    sha256: probe.sha256,
    flags: probe.flags,
    error: probe.error,
  };
  for (const f of probe.flags) {
    if (!row.static_flags.includes(f)) row.static_flags.push(f);
  }
}

// Per-category stats
const byCategory = new Map();
for (const row of rows) {
  const key = row.category_slug;
  if (!byCategory.has(key)) {
    byCategory.set(key, {
      category_name: row.category_name,
      category_slug: key,
      category_active: row.category_active,
      total: 0,
      active_items: 0,
      inactive_items: 0,
      approved: 0,
      missing: 0,
      incorrect: 0,
      pending: 0,
      rejected: 0,
      duplicate_url: 0,
      low_resolution: 0,
      unverified_licence: 0,
      playable_2p: false,
      playable_3p: false,
      playable_4p: false,
      playable_5p: false,
      playable_6p: false,
    });
  }
  const s = byCategory.get(key);
  s.total++;
  if (row.item_active) s.active_items++;
  else s.inactive_items++;
  if (row.approval_status === 'approved') s.approved++;
  if (row.approval_status === 'missing') s.missing++;
  if (row.approval_status === 'incorrect') s.incorrect++;
  if (row.approval_status === 'pending') s.pending++;
  if (row.approval_status === 'rejected') s.rejected++;
  if (row.static_flags.includes('duplicate_url')) s.duplicate_url++;
  if (row.static_flags.includes('low_resolution')) s.low_resolution++;
  if (!row.image_licence || /review/i.test(row.image_licence ?? '')) s.unverified_licence++;

  const eligible = (r) =>
    r.item_active &&
    r.approval_status === 'approved' &&
    r.image_url &&
    !isUnsafeUrl(r.image_url);

  const eligibleRows = rows.filter((r) => r.category_slug === key && eligible(r));
  const uniqueFamilies = new Set(eligibleRows.map((r) => r.family || r.item_name));
  for (const [n, ok] of [
    [2, 'playable_2p'],
    [3, 'playable_3p'],
    [4, 'playable_4p'],
    [5, 'playable_5p'],
    [6, 'playable_6p'],
  ]) {
    s[ok] = uniqueFamilies.size >= minUniqueItemsForPlayers(n);
  }
}

const activeRows = rows.filter((r) => r.item_active);
const summary = {
  generated_at: new Date().toISOString(),
  categories: cats?.length ?? 0,
  items_total: rows.length,
  items_active: activeRows.length,
  items_inactive: rows.length - activeRows.length,
  approved: activeRows.filter((r) => r.approval_status === 'approved').length,
  missing: activeRows.filter((r) => r.approval_status === 'missing').length,
  incorrect: activeRows.filter((r) => r.approval_status === 'incorrect').length,
  pending_review: activeRows.filter((r) => r.approval_status === 'pending').length,
  rejected: activeRows.filter((r) => r.approval_status === 'rejected').length,
  duplicate_url_groups: [...urlToItems.values()].filter((l) => l.length > 1).length,
  exact_hash_duplicate_groups: [...hashToItems.values()].filter((l) => l.length > 1).length,
  urls_probed: probeCache.size,
  registry_display_names: registryNames.size,
  note:
    'approval_status uses image_verified/review_status when present; pending ≠ approved. HTTP probe sample may be capped.',
};

const report = {
  summary,
  categories: [...byCategory.values()],
  items: rows,
  duplicate_urls: [...urlToItems.entries()]
    .filter(([, ids]) => ids.length > 1)
    .map(([url, ids]) => ({ url, count: ids.length, item_ids: ids })),
};

writeFileSync(join(reportsDir, 'image-audit.json'), JSON.stringify(report, null, 2));

// CSV
const csvHeader = [
  'item_id',
  'category_slug',
  'category_name',
  'item_name',
  'item_active',
  'approval_status',
  'image_url',
  'static_flags',
  'image_verified',
  'image_review_status',
  'canonical_entity_key',
  'width',
  'height',
  'sha256',
].join(',');
const csvLines = rows.map((r) =>
  [
    r.item_id,
    r.category_slug,
    r.category_name,
    r.item_name,
    r.item_active,
    r.approval_status,
    r.image_url,
    r.static_flags.join('|'),
    r.image_verified,
    r.image_review_status,
    r.canonical_entity_key,
    r.technical?.width ?? '',
    r.technical?.height ?? '',
    r.technical?.sha256 ?? '',
  ]
    .map(escapeCsv)
    .join(','),
);
writeFileSync(join(reportsDir, 'image-audit.csv'), [csvHeader, ...csvLines].join('\n'));

// Markdown summary
let md = `# Image quality summary\n\nGenerated: ${summary.generated_at}\n\n`;
md += `| Metric | Count |\n| --- | ---: |\n`;
for (const [k, v] of Object.entries(summary)) {
  if (k === 'generated_at' || k === 'note') continue;
  md += `| ${k} | ${v} |\n`;
}
md += `\n${summary.note}\n\n## Per category (active items)\n\n`;
md += `| Category | Active | Approved | Missing | Incorrect | Pending | 6p OK |\n| --- | ---: | ---: | ---: | ---: | ---: | --- |\n`;
for (const c of [...byCategory.values()].sort((a, b) => a.category_name.localeCompare(b.category_name))) {
  md += `| ${c.category_name} | ${c.active_items} | ${c.approved} | ${c.missing} | ${c.incorrect} | ${c.pending} | ${c.playable_6p ? 'yes' : 'no'} |\n`;
}
writeFileSync(join(reportsDir, 'image-quality-summary.md'), md);

// HTML catalog
const htmlRows = rows
  .filter((r) => r.item_active)
  .map(
    (r) => `<tr>
<td>${escapeHtml(r.category_name)}</td>
<td>${escapeHtml(r.item_name)}</td>
<td><span class="tag ${r.approval_status}">${r.approval_status}</span></td>
<td class="thumb">${r.image_url ? `<img src="${escapeHtml(r.image_url)}" alt="" loading="lazy" referrerpolicy="no-referrer" />` : '—'}</td>
<td><code>${escapeHtml(r.static_flags.join(', '))}</code></td>
</tr>`,
  )
  .join('\n');
const html = `<!DOCTYPE html><html><head><meta charset="utf-8"/><title>Draft Chaos image catalog</title>
<style>
body{font-family:system-ui,sans-serif;background:#0c0d10;color:#f5f5f5;padding:1rem}
table{border-collapse:collapse;width:100%} th,td{border:1px solid #303238;padding:.35rem .5rem;font-size:12px;vertical-align:top}
th{background:#17191e;position:sticky;top:0} .thumb img{max-height:80px;max-width:60px;object-fit:cover;border-radius:6px}
.tag{padding:2px 6px;border-radius:4px;font-size:10px;text-transform:uppercase}
.approved{background:#b9f52c33;color:#b9f52c}.missing{background:#fb718533}.incorrect{background:#f472b633}
.pending{background:#fbbf2433}
</style></head><body>
<h1>Draft Chaos — image catalog</h1>
<p>Generated ${summary.generated_at}. Active items only.</p>
<table><thead><tr><th>Category</th><th>Item</th><th>Status</th><th>Image</th><th>Flags</th></tr></thead>
<tbody>${htmlRows}</tbody></table></body></html>`;
writeFileSync(join(reportsDir, 'image-catalog.html'), html);

const contactDir = join(reportsDir, 'contact-sheets');
mkdirSync(contactDir, { recursive: true });
for (const cat of cats ?? []) {
  const catRows = rows.filter((r) => r.category_slug === cat.slug && r.item_active);
  const tiles = catRows
    .map((r) => {
      const img = r.image_url
        ? `<img src="${escapeHtml(r.image_url)}" alt="" loading="lazy" referrerpolicy="no-referrer"/>`
        : '<div class="empty">—</div>';
      return `<div class="tile">${img}<p>${escapeHtml(r.item_name)}</p><small>${r.approval_status}</small></div>`;
    })
    .join('');
  const sheet = `<!DOCTYPE html><html><head><meta charset="utf-8"/><title>${escapeHtml(cat.name)}</title>
<style>body{background:#0c0d10;color:#eee;font-family:system-ui,sans-serif;padding:12px}
h1{font-size:18px}.grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(100px,1fr));gap:8px}
.tile{background:#17191e;border-radius:8px;padding:4px;text-align:center;font-size:10px}
.tile img{width:100%;aspect-ratio:3/4;object-fit:cover;border-radius:6px}.empty{aspect-ratio:3/4;background:#303238;border-radius:6px;display:flex;align-items:center;justify-content:center}
</style></head><body><h1>${escapeHtml(cat.name)} (${catRows.length})</h1><div class="grid">${tiles}</div></body></html>`;
  writeFileSync(join(contactDir, `${cat.slug}.html`), sheet);
}

function escapeHtml(s) {
  return String(s ?? '')
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/"/g, '&quot;');
}

console.log(JSON.stringify(summary, null, 2));
console.log(`Wrote ${reportsDir}/image-audit.json, .csv, image-quality-summary.md, image-catalog.html`);