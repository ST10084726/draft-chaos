import { getSupabase } from '@/lib/supabase';
import { resolveCatalogImage } from '@/data/imageRegistry';

export type CatalogImageRow = {
  name: string;
  image_url: string | null;
  image_attribution?: string | null;
  image_licence?: string | null;
  image_verified?: boolean | null;
};

/**
 * Load active category_items image URLs for a category slug.
 * Applies canonical registry overrides for missing/unsafe URLs.
 */
export async function fetchCategoryImageMap(
  categorySlug: string,
): Promise<Map<string, string | null>> {
  const sb = getSupabase();
  const { data: cat, error: catErr } = await sb
    .from('categories')
    .select('id')
    .eq('slug', categorySlug)
    .eq('is_active', true)
    .maybeSingle();
  if (catErr || !cat) return new Map();

  const { data: items, error } = await sb
    .from('category_items')
    .select('name,image_url')
    .eq('category_id', cat.id)
    .eq('is_active', true);
  if (error || !items) return new Map();

  const map = new Map<string, string | null>();
  for (const row of items as CatalogImageRow[]) {
    map.set(
      row.name,
      resolveCatalogImage({
        categorySlug,
        name: row.name,
        imageUrl: row.image_url,
        preferRegistry: true,
      }),
    );
  }
  return map;
}
