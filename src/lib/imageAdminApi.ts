import { getSupabase } from '@/lib/supabase';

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
  category_slug: string;
  category_name: string;
  image_url: string | null;
  image_review_status: string;
  image_verified: boolean;
  approved_asset_id: string | null;
  canonical_entity_key: string | null;
  is_active: boolean;
};

export async function fetchImageCatalogSummary(token: string): Promise<ImageCatalogSummary> {
  const { data, error } = await getSupabase().rpc('get_image_catalog_summary', { p_token: token });
  if (error) throw error;
  return data as ImageCatalogSummary;
}

export async function fetchImageCatalogPage(
  token: string,
  options: { categorySlug?: string; search?: string; limit?: number; offset?: number },
): Promise<ImageCatalogRow[]> {
  const { data, error } = await getSupabase().rpc('list_image_catalog_admin', {
    p_token: token,
    p_category_slug: options.categorySlug ?? null,
    p_search: options.search?.trim() || null,
    p_limit: options.limit ?? 48,
    p_offset: options.offset ?? 0,
  });
  if (error) throw error;
  return (data ?? []) as ImageCatalogRow[];
}

export type CategoryReviewProgress = {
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
  return (data ?? []) as CategoryReviewProgress[];
}

export async function fetchImageReviewQueue(
  token: string,
  options?: { categorySlug?: string; status?: string; limit?: number },
): Promise<ImageCatalogRow[]> {
  const { data, error } = await getSupabase().rpc('list_image_review_queue', {
    p_token: token,
    p_category_slug: options?.categorySlug ?? null,
    p_status: options?.status ?? 'pending',
    p_limit: options?.limit ?? 2000,
    p_offset: 0,
  });
  if (error) throw error;
  return (data ?? []) as ImageCatalogRow[];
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
): Promise<void> {
  const { error } = await getSupabase().rpc('admin_approve_item_image', {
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
}

export async function undoItemImage(token: string, itemId: string): Promise<void> {
  const { error } = await getSupabase().rpc('admin_undo_item_image', {
    p_token: token,
    p_item_id: itemId,
  });
  if (error) throw error;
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