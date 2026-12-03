/**
 * Probe production images for V3.0 priority characters.
 */
import { createClient } from '@supabase/supabase-js';

const names = [
  'Ken Kaneki',
  'Ainz Ooal Gown',
  'Kaguya Otsutsuki',
  'Princess Leia',
  'Leia Organa',
  'General Grievous',
  'BB-8',
  'BB8',
  'Lee Chaolan',
  'Jun Kazama',
  'Anos Voldigoad',
  'Rimuru Tempest',
  'Captain America',
];

const sb = createClient(process.env.VITE_SUPABASE_URL, process.env.VITE_SUPABASE_ANON_KEY, {
  auth: { persistSession: false },
});
await sb.auth.signInAnonymously();

const { data: cats } = await sb.from('categories').select('id,slug,name').eq('is_active', true);
const byId = new Map((cats ?? []).map((c) => [c.id, c]));

const out = [];
for (const cat of cats ?? []) {
  const { data: items } = await sb
    .from('category_items')
    .select('id,name,image_url,image_attribution,image_source_url,image_verified,is_active')
    .eq('category_id', cat.id)
    .eq('is_active', true)
    .in('name', names);
  for (const item of items ?? []) {
    out.push({
      slug: cat.slug,
      category: cat.name,
      id: item.id,
      name: item.name,
      image_url: item.image_url,
      attr: item.image_attribution,
      source: item.image_source_url,
      verified: item.image_verified,
    });
  }
}

console.log(JSON.stringify({ count: out.length, items: out }, null, 2));

// Also count missing / Tekken dup fingerprint still present
const { data: tekken } = await sb
  .from('categories')
  .select('id')
  .eq('slug', 'tekken-characters')
  .maybeSingle();
if (tekken) {
  const { data: bad } = await sb
    .from('category_items')
    .select('id,name,image_url')
    .eq('category_id', tekken.id)
    .eq('is_active', true)
    .ilike('image_url', '%Tekken_Characters%');
  console.log('tekken_group_still_present', bad?.length ?? 0, (bad ?? []).map((b) => b.name));
}
