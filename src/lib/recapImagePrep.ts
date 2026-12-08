import {
  recordImageLoadFailure,
  resolveGameImageDisplay,
  resolveGameImageUrl,
  stableImageCacheKey,
  type GameImageInput,
} from '@/lib/imageService';

export type RecapPickImageRef = GameImageInput;

const DEFAULT_RETRIES = 2;
const LOAD_TIMEOUT_MS = 12_000;

function waitForImageDecode(img: HTMLImageElement): Promise<void> {
  if (typeof img.decode === 'function') {
    return img.decode().catch(() => undefined);
  }
  return Promise.resolve();
}

function loadFromSrc(src: string, useCors: boolean): Promise<HTMLImageElement | null> {
  return new Promise((resolve) => {
    const img = new Image();
    if (!src.startsWith('data:') && useCors) img.crossOrigin = 'anonymous';
    const timer = window.setTimeout(() => resolve(null), LOAD_TIMEOUT_MS);
    img.onload = () => {
      window.clearTimeout(timer);
      void waitForImageDecode(img).then(() => resolve(img));
    };
    img.onerror = () => {
      window.clearTimeout(timer);
      resolve(null);
    };
    img.src = src;
  });
}

async function loadForCanvas(input: RecapPickImageRef, retries = DEFAULT_RETRIES): Promise<HTMLImageElement | null> {
  const primary = resolveGameImageUrl(input);
  const candidates = [primary, input.imageUrl?.trim() || null].filter(Boolean) as string[];

  for (const url of candidates) {
    for (let attempt = 0; attempt <= retries; attempt++) {
      const img = await loadFromSrc(url, true);
      if (img) return img;
      if (attempt < retries) await new Promise((r) => setTimeout(r, 350 * (attempt + 1)));
    }
    recordImageLoadFailure(input, url);
  }

  const fallbackDisplay = resolveGameImageDisplay(input);
  const fallbackImg = await loadFromSrc(fallbackDisplay, false);
  return fallbackImg;
}

export interface RecapImagePrepResult {
  /** stableImageCacheKey → decoded image (or null if unrecoverable). */
  images: Map<string, HTMLImageElement | null>;
  failed: string[];
}

/** Preload every squad pick image before canvas export (never race partial loads). */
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
      const img = await loadForCanvas(input, retries);
      images.set(key, img);
      if (!img) failed.push(input.name);
    }
  }

  await Promise.all(Array.from({ length: Math.min(concurrency, keys.length) }, () => worker()));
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