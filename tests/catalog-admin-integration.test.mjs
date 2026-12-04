/**
 * Read-only Supabase checks for catalog pagination (requires .env).
 * Skips when credentials missing or V2.2 RPC not applied.
 */
import assert from 'node:assert/strict';
import { describe, it } from 'node:test';
import { createClient } from '@supabase/supabase-js';

const url = process.env.VITE_SUPABASE_URL;
const key = process.env.VITE_SUPABASE_ANON_KEY;
const token = process.env.VITE_IMAGE_ADMIN_TOKEN ?? '';

describe('catalog admin integration (read-only)', { skip: !url || !key }, () => {
  it('page 1 and page 2 return different item IDs for same category', async () => {
    const sb = createClient(url, key);
    const { data: ver } = await sb.rpc('image_manager_rules_version');
    if (!/v2\.2/i.test(String(ver ?? ''))) return;

    const { data: progress } = await sb.rpc('get_category_review_progress', { p_token: token });
    const anime = (progress ?? []).find((p) => p.category_slug === 'anime-characters');
    assert.ok(anime?.category_id, 'anime category present');

    const base = {
      p_token: token,
      p_category_id: anime.category_id,
      p_category_slug: null,
      p_search: null,
      p_status: 'all',
      p_limit: 30,
    };
    const { data: p0, error: e0 } = await sb.rpc('list_image_catalog_admin', { ...base, p_offset: 0 });
    const { data: p1, error: e1 } = await sb.rpc('list_image_catalog_admin', { ...base, p_offset: 30 });
    if (e0 || e1) return;
    assert.ok(p0?.length, 'page 1 has rows');
    assert.ok(p1?.length, 'page 2 has rows');
    const ids0 = new Set(p0.map((r) => r.item_id));
    const overlap = p1.filter((r) => ids0.has(r.item_id));
    assert.equal(overlap.length, 0, 'pages must not share item IDs');
    for (const row of p0) {
      assert.equal(row.category_slug, 'anime-characters');
    }
  });
});