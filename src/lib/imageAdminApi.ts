import { isCatalogCategoryActive } from '@/data/categories';
import { getSupabase } from '@/lib/supabase';

function catalogRowsForActiveCategories<T extends { category_slug: string }>(rows: T[]): T[] {
  return rows.filter((r) => isCatalogCategoryActive(r.category_slug));
}

const TOKEN_KEY = 'draft-chaos-image-admin-token';

export function getStoredImageAdminToken(): string | null {
  try {
    return sessionStorage.getItem(TOKEN_KEY);
  } catch {
    return null;
  }
}

export function setStoredImageAdminToken(token: string): void {
  sessionStorage.setItem(TOKEN_KEY, token);
}

export function clearStoredImageAdminToken(): void {
  sessionStorage.removeItem(TOKEN_KEY);
}

/** Empty string is valid when Supabase `require_admin_token` is false. */
export function resolveImageAdminCredential(): string {
  const stored = getStoredImageAdminToken();
  if (stored?.trim()) return stored.trim();
  const envToken = import.meta.env.VITE_IMAGE_ADMIN_TOKEN;
  if (typeof envToken === 'string' && envToken.trim()) return envToken.trim();
  return '';
}

export type ImageAdminAuthMode = {
  require_token: boolean;
  enforcement_enabled: boolean;
  token_configured: boolean;
};

export async function fetchImageAdminAuthMode(): Promise<ImageAdminAuthMode> {
  const { data, error } = await getSupabase().rpc('image_admin_auth_mode');
  if (error) throw error;
  const row = (data ?? {}) as Partial<ImageAdminAuthMode>;
  return {
    require_token: Boolean(row.require_token),
    enforcement_enabled: Boolean(row.enforcement_enabled),
    token_configured: Boolean(row.token_configured),
  };
}

export type ImageCatalogSummary = {
  categories: number;
  items_total: number;
  items_active: number;
  approved: number;
  missing: number;
  pending: number;
  rejected: number;
  enforcement_enabled: boolean;
};

export type ImageCatalogRow = {
  item_id: string;
  item_name: string;
  category_id?: string;
  category_slug: string;
  category_name: string;
  price?: number;
  description?: string | null;
  source_franchise?: string | null;
  meme_tag?: string | null;
  image_url: string | null;
  image_source_url?: string | null;
  image_attribution?: string | null;
  image_review_status: string;
  image_verified: boolean;
  approved_asset_id: string | null;
  canonical_entity_key: string | null;
  is_active: boolean;
};

export type CatalogItemWritePayload = {
  categoryId: string;
  name: string;
  price: number;
  description: string;
  sourceFranchise: string;
  memeTag: string;
  family?: string | null;
  isActive: boolean;
  imageUrl: string;
  imageSourceUrl: string;
  imageAttribution: string;
  approveImage: boolean;
};

export type CatalogAdminListOptions = {
  categoryId?: string | null;
  categorySlug?: string | null;
  search?: string;
  status?: string;
  limit?: number;
  offset?: number;
};

export async function fetchImageCatalogSummary(token: string): Promise<ImageCatalogSummary> {
  const { data, error } = await getSupabase().rpc('get_image_catalog_summary', { p_token: token });
  if (error) throw error;
  return data as ImageCatalogSummary;
}

export async function fetchImageCatalogPage(
  token: string,
  options: CatalogAdminListOptions,
): Promise<ImageCatalogRow[]> {
  const { data, error } = await getSupabase().rpc('list_image_catalog_admin', {
    p_token: token,
    p_category_slug: options.categoryId ? null : options.categorySlug ?? null,
    p_category_id: options.categoryId ?? null,
    p_search: options.search?.trim() || null,
    p_status: options.status ?? 'all',
    p_limit: options.limit ?? 30,
    p_offset: options.offset ?? 0,
  });
  if (error) throw error;
  return catalogRowsForActiveCategories((data ?? []) as ImageCatalogRow[]);
}

export async function countImageCatalogAdmin(token: string, options: CatalogAdminListOptions): Promise<number> {
  const { data, error } = await getSupabase().rpc('count_image_catalog_admin', {
    p_token: token,
    p_category_slug: options.categoryId ? null : options.categorySlug ?? null,
    p_category_id: options.categoryId ?? null,
    p_search: options.search?.trim() || null,
    p_status: options.status ?? 'all',
  });
  if (error) throw error;
  return Number(data ?? 0);
}

export type CategoryReviewProgress = {
  category_id: string;
  category_slug: string;
  category_name: string;
  total_active: number;
  approved: number;
  pending: number;
  missing: number;
  rejected: number;
};

export async function fetchCategoryReviewProgress(token: string): Promise<CategoryReviewProgress[]> {
  const { data, error } = await getSupabase().rpc('get_category_review_progress', { p_token: token });
  if (error) throw error;
  return catalogRowsForActiveCategories((data ?? []) as CategoryReviewProgress[]);
}

const QUEUE_PAGE = 500;

export type ReviewQueueOptions = {
  categoryId?: string | null;
  categorySlug?: string | null;
  search?: string;
  status?: string;
};

export async function countImageReviewQueue(token: string, options?: ReviewQueueOptions): Promise<number> {
  const { data, error } = await getSupabase().rpc('count_image_review_queue', {
    p_token: token,
    p_category_slug: options?.categoryId ? null : options?.categorySlug ?? null,
    p_category_id: options?.categoryId ?? null,
    p_search: options?.search?.trim() || null,
    p_status: options?.status ?? 'pending',
  });
  if (error) throw error;
  return Number(data ?? 0);
}

export async function fetchImageReviewQueue(
  token: string,
  options?: ReviewQueueOptions & { limit?: number; offset?: number },
): Promise<ImageCatalogRow[]> {
  const { data, error } = await getSupabase().rpc('list_image_review_queue', {
    p_token: token,
    p_category_slug: options?.categoryId ? null : options?.categorySlug ?? null,
    p_category_id: options?.categoryId ?? null,
    p_search: options?.search?.trim() || null,
    p_status: options?.status ?? 'pending',
    p_limit: options?.limit ?? QUEUE_PAGE,
    p_offset: options?.offset ?? 0,
  });
  if (error) throw error;
  return catalogRowsForActiveCategories((data ?? []) as ImageCatalogRow[]);
}

/** Loads full queue (all pages) — avoids silent 1k truncate. */
export async function fetchImageReviewQueueAll(token: string, options?: ReviewQueueOptions): Promise<ImageCatalogRow[]> {
  const all: ImageCatalogRow[] = [];
  let offset = 0;
  while (true) {
    const chunk = await fetchImageReviewQueue(token, {
      ...options,
      limit: QUEUE_PAGE,
      offset,
    });
    all.push(...chunk);
    if (chunk.length < QUEUE_PAGE) break;
    offset += QUEUE_PAGE;
  }
  return all;
}

export async function approveItemImage(
  token: string,
  itemId: string,
  imageUrl: string,
  meta?: {
    sourceUrl?: string;
    attribution?: string;
    licence?: string;
    storagePath?: string | null;
  },
): Promise<{ image_url: string }> {
  const { data, error } = await getSupabase().rpc('admin_approve_item_image', {
    p_token: token,
    p_item_id: itemId,
    p_image_url: imageUrl,
    p_source_url: meta?.sourceUrl ?? null,
    p_attribution: meta?.attribution ?? null,
    p_licence: meta?.licence ?? null,
    p_canonical_entity_key: null,
    p_storage_path: meta?.storagePath ?? null,
  });
  if (error) throw error;
  const row = (data ?? {}) as { image_url?: string };
  return { image_url: row.image_url ?? imageUrl };
}

export async function undoItemImage(token: string, itemId: string): Promise<{ restored_image_url: string | null }> {
  const { data, error } = await getSupabase().rpc('admin_undo_item_image', {
    p_token: token,
    p_item_id: itemId,
  });
  if (error) throw error;
  const row = (data ?? {}) as { restored_image_url?: string | null };
  return { restored_image_url: row.restored_image_url ?? null };
}

export type BulkApproveRow = {
  item_id: string;
  image_url: string;
  source_url?: string | null;
  attribution?: string | null;
  licence?: string | null;
  storage_path?: string | null;
};

export async function bulkApproveItemImages(token: string, items: BulkApproveRow[]): Promise<number> {
  const { data, error } = await getSupabase().rpc('admin_bulk_approve_item_images', {
    p_token: token,
    p_items: items,
  });
  if (error) throw error;
  return Number((data as { approved?: number })?.approved ?? items.length);
}

export async function rejectItemImage(token: string, itemId: string, reason: string): Promise<void> {
  const { error } = await getSupabase().rpc('admin_reject_item_image', {
    p_token: token,
    p_item_id: itemId,
    p_reason: reason,
  });
  if (error) throw error;
}

export async function setItemExcluded(token: string, itemId: string, exclude: boolean): Promise<void> {
  const { error } = await getSupabase().rpc('admin_set_item_excluded', {
    p_token: token,
    p_item_id: itemId,
    p_exclude: exclude,
  });
  if (error) throw error;
}

function writePayloadToRpc(p: CatalogItemWritePayload) {
  return {
    p_category_id: p.categoryId,
    p_name: p.name.trim(),
    p_price: p.price,
    p_description: p.description,
    p_source_franchise: p.sourceFranchise.trim() || null,
    p_meme_tag: p.memeTag || null,
    p_family: p.family ?? null,
    p_is_active: p.isActive,
    p_image_url: p.imageUrl.trim() || null,
    p_image_source_url: p.imageSourceUrl.trim() || null,
    p_image_attribution: p.imageAttribution.trim() || null,
    p_approve_image: p.approveImage,
  };
}

export async function createCatalogItem(
  token: string,
  payload: CatalogItemWritePayload,
): Promise<{ item_id: string; item_name: string }> {
  const { data, error } = await getSupabase().rpc('admin_create_catalog_item', {
    p_token: token,
    ...writePayloadToRpc(payload),
  });
  if (error) throw error;
  const row = (data ?? {}) as { item_id?: string; item_name?: string };
  if (!row.item_id) throw new Error('Create failed — no item returned.');
  return { item_id: row.item_id, item_name: row.item_name ?? payload.name };
}

export async function updateCatalogItem(
  token: string,
  itemId: string,
  payload: CatalogItemWritePayload,
): Promise<void> {
  const { data, error } = await getSupabase().rpc('admin_update_catalog_item', {
    p_token: token,
    p_item_id: itemId,
    ...writePayloadToRpc(payload),
  });
  if (error) throw error;
  if (!(data as { ok?: boolean })?.ok) throw new Error('Update failed.');
}