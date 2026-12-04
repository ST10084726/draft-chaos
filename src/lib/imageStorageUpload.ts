import { getSupabase } from '@/lib/supabase';

export async function prepareCatalogImageUpload(
  token: string,
  itemId: string,
): Promise<{ bucket: string; objectPath: string }> {
  const { data, error } = await getSupabase().rpc('admin_prepare_storage_upload', {
    p_token: token,
    p_item_id: itemId,
    p_extension: 'webp',
  });
  if (error) throw error;
  const row = data as { bucket: string; object_path: string };
  return { bucket: row.bucket, objectPath: row.object_path };
}

export function publicStorageUrl(bucket: string, objectPath: string): string {
  const base = import.meta.env.VITE_SUPABASE_URL?.replace(/\/$/, '');
  if (!base) throw new Error('VITE_SUPABASE_URL missing');
  const encoded = objectPath.split('/').map(encodeURIComponent).join('/');
  return `${base}/storage/v1/object/public/${bucket}/${encoded}`;
}

export async function uploadCatalogWebp(itemId: string, token: string, webpBlob: Blob): Promise<string> {
  const { bucket, objectPath } = await prepareCatalogImageUpload(token, itemId);
  const { error } = await getSupabase().storage.from(bucket).upload(objectPath, webpBlob, {
    contentType: 'image/webp',
    upsert: false,
    cacheControl: '31536000',
  });
  if (error) throw error;
  return publicStorageUrl(bucket, objectPath);
}

export async function ingestUrlToStorage(
  itemId: string,
  token: string,
  sourceUrl: string,
  optimize: (blob: Blob) => Promise<Blob>,
): Promise<{ publicUrl: string; objectPath: string }> {
  const res = await fetch(sourceUrl, { mode: 'cors', credentials: 'omit' });
  if (!res.ok) throw new Error(`Could not fetch source image (HTTP ${res.status})`);
  const raw = await res.blob();
  const webp = await optimize(raw);
  const { bucket, objectPath } = await prepareCatalogImageUpload(token, itemId);
  const { error } = await getSupabase().storage.from(bucket).upload(objectPath, webp, {
    contentType: 'image/webp',
    upsert: false,
    cacheControl: '31536000',
  });
  if (error) throw error;
  return { publicUrl: publicStorageUrl(bucket, objectPath), objectPath };
}