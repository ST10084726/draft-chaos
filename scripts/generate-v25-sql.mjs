/**
 * Generate scripts/SETUP_NEW_CATEGORIES_V2_5.sql from v25-category-data.mjs
 */
import { writeFileSync } from 'node:fs';
import { CATEGORIES } from './v25-category-data.mjs';

function esc(s) {
  return String(s ?? '').replace(/'/g, "''");
}

function balancedPrices(count) {
  const out = [];
  for (let i = 0; i < count; i++) {
    const r = i / count;
    if (r < 0.35) out.push(1);
    else if (r < 0.55) out.push(2);
    else if (r < 0.7) out.push(3);
    else if (r < 0.82) out.push(4);
    else if (r < 0.9) out.push(5);
    else if (r < 0.95) out.push(7);
    else out.push(9);
  }
  for (let i = out.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1));
    [out[i], out[j]] = [out[j], out[i]];
  }
  return out;
}

function memeTag(price) {
  if (price >= 9) return 'main-character';
  if (price >= 7) return 'certified';
  if (price >= 5) return 'wildcard';
  if (price >= 3) return 'chaotic';
  if (price === 2) return 'snipe';
  return 'thief';
}

const lines = [
  '/*',
  ' # SETUP_NEW_CATEGORIES_V2_5.sql',
  ' # Adds Marvel, DC, Marvel vs DC, Westeros, Star Wars categories + items.',
  ' # Idempotent upserts. Does not touch existing categories (incl. marvel-villains).',
  ' # Execution: 1) this file  2) UPDATE_NEW_CATEGORY_IMAGES_V2_5.sql',
  ` # Generated: ${new Date().toISOString()}`,
  ' */',
  '',
];

const summary = [];

for (const cat of CATEGORIES) {
  const memes = JSON.stringify(cat.memes);
  lines.push(
    `-- Category: ${cat.slug}`,
    `INSERT INTO categories (slug, name, description, objective, emoji, group_name, accent, memes, sort_order, is_active)`,
    `VALUES (`,
    `  '${esc(cat.slug)}',`,
    `  '${esc(cat.name)}',`,
    `  '${esc(cat.description)}',`,
    `  '${esc(cat.objective)}',`,
    `  '${esc(cat.emoji)}',`,
    `  '${esc(cat.group)}',`,
    `  '${esc(cat.accent)}',`,
    `  '${esc(memes)}'::jsonb,`,
    `  ${cat.sort_order},`,
    `  true`,
    `)`,
    `ON CONFLICT (slug) DO UPDATE SET`,
    `  name = EXCLUDED.name,`,
    `  description = EXCLUDED.description,`,
    `  objective = EXCLUDED.objective,`,
    `  emoji = EXCLUDED.emoji,`,
    `  group_name = EXCLUDED.group_name,`,
    `  accent = EXCLUDED.accent,`,
    `  memes = EXCLUDED.memes,`,
    `  sort_order = EXCLUDED.sort_order,`,
    `  is_active = true;`,
    '',
  );

  const prices = balancedPrices(cat.items.length);
  const values = cat.items.map((item, i) => {
    const price = prices[i];
    const desc = `${item.name} — a draft-board staple from the ${cat.name} pool.`;
    const metaBits = [
      item.role ? `role=${item.role}` : null,
      item.universe ? `universe=${item.universe}` : null,
      item.series ? `series=${item.series}` : null,
      item.era ? `era=${item.era}` : null,
    ].filter(Boolean);
    const fullDesc = metaBits.length ? `${desc} [${metaBits.join(', ')}]` : desc;
    return `  ('${esc(cat.slug)}', '${esc(item.name)}', ${price}, '${esc(fullDesc)}', '${memeTag(price)}', '${esc(item.family)}')`;
  });

  lines.push(
    `INSERT INTO category_items (category_id, name, price, description, meme_tag, family)`,
    `SELECT c.id, v.name, v.price, v.description, v.meme_tag, v.family`,
    `FROM (VALUES`,
    values.join(',\n'),
    `) AS v(slug, name, price, description, meme_tag, family)`,
    `JOIN categories c ON c.slug = v.slug`,
    `ON CONFLICT (category_id, name) DO UPDATE SET`,
    `  price = EXCLUDED.price,`,
    `  description = EXCLUDED.description,`,
    `  meme_tag = EXCLUDED.meme_tag,`,
    `  family = EXCLUDED.family,`,
    `  is_active = true;`,
    '',
  );

  const families = new Set(cat.items.map((i) => i.family));
  summary.push({
    slug: cat.slug,
    items: cat.items.length,
    families: families.size,
    cheapest5: [...prices].sort((a, b) => a - b).slice(0, 5).reduce((s, p) => s + p, 0),
  });
}

// Family-aware skip for live auction decks (Star Wars Anakin/Vader style)
lines.push(
  `-- Skip auction lots whose family is already owned in the round`,
  `CREATE OR REPLACE FUNCTION public.auction_owned_families(p_round_id uuid)`,
  `RETURNS text[]`,
  `LANGUAGE sql`,
  `STABLE`,
  `SECURITY DEFINER`,
  `SET search_path = public`,
  `AS $$`,
  `  SELECT coalesce(array_agg(DISTINCT item_family) FILTER (WHERE item_family IS NOT NULL AND btrim(item_family) <> ''), ARRAY[]::text[])`,
  `  FROM draft_picks WHERE round_id = p_round_id;`,
  `$$;`,
  '',
  `GRANT EXECUTE ON FUNCTION public.auction_owned_families(uuid) TO authenticated;`,
  '',
);

lines.push(`-- Summary: ${JSON.stringify(summary)}`);
writeFileSync('scripts/SETUP_NEW_CATEGORIES_V2_5.sql', lines.join('\n'));
writeFileSync(
  'docs/CATEGORIES_V2_5_META.json',
  JSON.stringify({ generated_at: new Date().toISOString(), categories: summary, catalog: CATEGORIES.map((c) => ({ slug: c.slug, count: c.items.length, aliases: c.aliases })) }, null, 2),
);
console.log(JSON.stringify({ out: 'scripts/SETUP_NEW_CATEGORIES_V2_5.sql', summary }, null, 2));
