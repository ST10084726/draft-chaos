import type { DraftCard } from '@/lib/draftFeasibility';
import { getSupabase } from '@/lib/supabase';
import { resolveGameImageUrl } from '@/lib/imageService';

/** Minimum active items required to use DB deck instead of bundled fallback. */
export const MIN_PLAYABLE_DECK_SIZE = 5;

export type PlayableCatalogRow = {
  name: string;
  price: number;
  description: string | null;
  meme_tag: string | null;
  family: string | null;
  image_url: string | null;
  image_verified: boolean | null;
  image_review_status: string | null;
};

/**
 * Loads active category_items for solo / preview. Does not change multiplayer RPC decks mid-auction.
 */
export async function fetchCategoryPlayableDeck(categorySlug: string): Promise<DraftCard[] | null> {
  const sb = getSupabase();
  const { data: cat, error: catErr } = await sb
    .from('categories')
    .select('id,name,slug')
    .eq('slug', categorySlug)
    .eq('is_active', true)
    .maybeSingle();
  if (catErr || !cat) return null;

  const { data: items, error } = await sb
    .from('category_items')
    .select('name,price,description,meme_tag,family,image_url,image_verified,image_review_status')
    .eq('category_id', cat.id)
    .eq('is_active', true)
    .order('name', { ascending: true });
  if (error || !items || items.length < MIN_PLAYABLE_DECK_SIZE) return null;

  return (items as PlayableCatalogRow[]).map((row, i) => ({
    key: `${categorySlug}:db:${i}:${row.name}`,
    name: row.name,
    price: row.price,
    family: row.family,
    description: row.description?.trim() || `${row.name} from ${cat.name}.`,
    meme_tag: row.meme_tag,
    image_url: resolveGameImageUrl({
      name: row.name,
      imageUrl: row.image_url,
      categorySlug,
      imageVerified: Boolean(row.image_verified),
      imageReviewStatus: row.image_review_status ?? undefined,
    }),
  }));
}