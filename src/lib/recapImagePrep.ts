import {
  recordImageLoadFailure,
  resolveGameImageDisplay,
  resolveGameImageUrl,
  stableImageCacheKey,
  type GameImageInput,
} from '@/lib/imageService';

export type RecapPickImageRef = GameImageInput;

const DEFAULT_RETRIES = 1;
const LOAD_TIMEOUT_MS = 10_000;
const PER_IMAGE_BUDGET_MS = 14_000;

/** URLs we can fetch/decode for canvas without tainting (same-origin or CORS-friendly storage). */
export function isExportCorsFriendlyUrl(url: string): boolean {
  const u = url.trim();
  if (!u || u.startsWith('data:') || u.startsWith('blob:')) return true;
  if (/\/storage\/v1\/object\/(?:public|sign)\//i.test(u)) return true;
  try {
    const host = new URL(u).hostname.toLowerCase();
    if (host.endsWith('.supabase.co')) return true;
  } catch {
    return false;
  }
  return false;
}

function waitForImageDecode(img: HTMLImageElement): Promise<void> {
  if (typeof img.decode === 'function') {
    return Promise.race([
      img.decode().then(() => undefined),
      new Promise<void>((resolve) => window.setTimeout(resolve, 2500)),
    ]).catch(() => undefined);
  }
  return Promise.resolve();
}

function loadFromSrc(src: string, useCors: boolean, timeoutMs: number): Promise<HTMLImageElement | null> {
  return new Promise((resolve) => {
    const img = new Image();
    if (!src.startsWith('data:') && !src.startsWith('blob:') && useCors) {
      img.crossOrigin = 'anonymous';
    }
    const timer = window.setTimeout(() => resolve(null), timeoutMs);
    img.onload = () => {
      window.clearTimeout(timer);
      if (img.naturalWidth <= 0 || img.naturalHeight <= 0) {
        resolve(null);
        return;
      }
      void waitForImageDecode(img).then(() => resolve(img));
    };
    img.onerror = () => {
      window.clearTimeout(timer);
      resolve(null);
    };
    img.src = src;
  });
}

function canvasProbeSafe(img: HTMLImageElement): boolean {
  try {
    const probe = document.createElement('canvas');
    probe.width = 4;
    probe.height = 4;
    const ctx = probe.getContext('2d');
    if (!ctx) return false;
    ctx.drawImage(img, 0, 0, 4, 4);
    probe.toDataURL('image/png');
    return true;
  } catch {
    return false;
  }
}

async function fetchAsDataUrl(url: string): Promise<string | null> {
  try {
    const res = await fetch(url, { mode: 'cors', credentials: 'omit', cache: 'force-cache' });
    if (!res.ok) return null;
    const blob = await res.blob();
    if (!blob.type.startsWith('image/')) return null;
    return await new Promise((resolve) => {
      const reader = new FileReader();
      reader.onload = () => resolve(typeof reader.result === 'string' ? reader.result : null);
      reader.onerror = () => resolve(null);
      reader.readAsDataURL(blob);
    });
  } catch {
    return null;
  }
}

async function loadRasterForCanvas(
  input: RecapPickImageRef,
  url: string,
  retries: number,
): Promise<HTMLImageElement | null> {
  if (isExportCorsFriendlyUrl(url)) {
    const fetched = await fetchAsDataUrl(url);
    if (fetched) {
      const dataImg = await loadFromSrc(fetched, false, LOAD_TIMEOUT_MS);
      if (dataImg && canvasProbeSafe(dataImg)) return dataImg;
    }
    for (let attempt = 0; attempt <= retries; attempt++) {
      const img = await loadFromSrc(url, true, LOAD_TIMEOUT_MS);
      if (img && canvasProbeSafe(img)) return img;
      if (attempt < retries) await new Promise((r) => window.setTimeout(r, 300 * (attempt + 1)));
    }
    recordImageLoadFailure(input, url);
    return null;
  }

  // External CDNs without CORS (e.g. AniList) cannot be drawn on canvas — use styled fallback art.
  return null;
}

async function loadForCanvas(input: RecapPickImageRef, retries = DEFAULT_RETRIES): Promise<HTMLImageElement | null> {
  const deadline = Date.now() + PER_IMAGE_BUDGET_MS;
  const budget = () => Math.max(800, deadline - Date.now());

  const primary = resolveGameImageUrl(input);
  const candidates = [...new Set([primary, input.imageUrl?.trim() || null].filter(Boolean))] as string[];

  for (const url of candidates) {
    if (budget() <= 0) break;
    const img = await loadRasterForCanvas(input, url, retries);
    if (img) return img;
  }

  const fallbackDisplay = resolveGameImageDisplay(input);
  const fallbackImg = await loadFromSrc(fallbackDisplay, false, budget());
  if (fallbackImg && canvasProbeSafe(fallbackImg)) return fallbackImg;
  return null;
}

export interface RecapImagePrepResult {
  images: Map<string, HTMLImageElement | null>;
  failed: string[];
}

/** Preload squad pick images for canvas export; never rejects the batch. */
export async function preloadRecapImages(
  picks: RecapPickImageRef[],
  opts?: { retries?: number; concurrency?: number },
): Promise<RecapImagePrepResult> {
  const retries = opts?.retries ?? DEFAULT_RETRIES;
  const concurrency = Math.max(1, opts?.concurrency ?? 6);
  const unique = new Map<string, RecapPickImageRef>();
  for (const pick of picks) {
    unique.set(stableImageCacheKey(pick), pick);
  }

  const images = new Map<string, HTMLImageElement | null>();
  const failed: string[] = [];
  const keys = [...unique.keys()];

  let index = 0;
  async function worker() {
    while (index < keys.length) {
      const key = keys[index++]!;
      const input = unique.get(key)!;
      try {
        const img = await loadForCanvas(input, retries);
        images.set(key, img);
        if (!img) failed.push(input.name);
      } catch {
        images.set(key, null);
        failed.push(input.name);
      }
    }
  }

  const workers = Array.from({ length: Math.min(concurrency, Math.max(1, keys.length)) }, () => worker());
  await Promise.allSettled(workers);
  return { images, failed };
}

export function recapImageKey(pick: RecapPickImageRef, categorySlug?: string | null): string {
  return stableImageCacheKey({
    itemId: pick.itemId,
    name: pick.name,
    imageUrl: pick.imageUrl,
    categorySlug: pick.categorySlug ?? categorySlug,
    imageVerified: pick.imageVerified,
    imageReviewStatus: pick.imageReviewStatus,
  });
}