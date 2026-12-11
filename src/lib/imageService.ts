import { resolveCatalogImage } from '@/data/imageRegistry';
import { fallbackImageDataUri, hashName } from '@/lib/images';

export interface GameImageInput {
  name: string;
  imageUrl?: string | null;
  categorySlug?: string | null;
  itemId?: string | null;
  emoji?: string;
  imageVerified?: boolean | null;
  imageReviewStatus?: string | null;
}

const loadFailures: { at: string; url: string; name: string; itemId?: string | null }[] = [];
const MAX_FAILURES = 80;

/** Canonical URL for gameplay, recap export, and share assets (registry overrides unsafe/missing DB URLs). */
export function resolveGameImageUrl(input: GameImageInput): string | null {
  const approved =
    input.imageReviewStatus === 'approved' || input.imageVerified === true;
  const url = resolveCatalogImage({
    categorySlug: input.categorySlug,
    name: input.name,
    imageUrl: input.imageUrl,
    preferRegistry: true,
    imageVerified: input.imageVerified,
    imageReviewStatus: input.imageReviewStatus,
    imageApproved: approved,
  });
  return url?.trim() ? url.trim() : null;
}

/**
 * Admin catalog/review preview: show the stored URL even when still pending.
 * Gameplay continues to hide pending external URLs via resolveGameImageUrl.
 */
export function resolveAdminPreviewImageUrl(input: {
  imageUrl?: string | null;
  stagedUrl?: string | null;
}): string | null {
  const staged = input.stagedUrl?.trim() || null;
  if (staged) return staged;
  const raw = input.imageUrl?.trim() || null;
  return raw || null;
}

/**
 * Fandom/Wikia CDNs reject requests with no Referer (HTTP 403).
 * Keep no-referrer for other hosts; send origin for Fandom.
 */
export function imageReferrerPolicy(
  url: string | null | undefined,
): 'no-referrer' | 'strict-origin-when-cross-origin' {
  if (!url) return 'no-referrer';
  try {
    const host = new URL(url).hostname.toLowerCase();
    if (host.includes('wikia.nocookie.net') || host.includes('fandom.com')) {
      return 'strict-origin-when-cross-origin';
    }
  } catch {
    /* ignore */
  }
  return 'no-referrer';
}

/** Display URL including deterministic SVG placeholder when nothing is approved. */
export function resolveGameImageDisplay(input: GameImageInput): string {
  const direct = resolveGameImageUrl(input);
  if (direct) return direct;
  return fallbackImageDataUri(input.name, input.emoji ?? '◆');
}

export function recordImageLoadFailure(input: GameImageInput, failedUrl: string): void {
  loadFailures.push({
    at: new Date().toISOString(),
    url: failedUrl,
    name: input.name,
    itemId: input.itemId,
  });
  if (loadFailures.length > MAX_FAILURES) {
    loadFailures.shift();
  }
  if (import.meta.env.DEV) {
    console.debug('[image-load-failure]', input.name, failedUrl.slice(0, 120));
  }
}

export function getRecentImageLoadFailures(): readonly typeof loadFailures[number][] {
  return loadFailures;
}

export function stableImageCacheKey(input: GameImageInput): string {
  const url = resolveGameImageUrl(input) ?? '';
  return `${input.itemId ?? ''}|${input.name}|${url}|${input.categorySlug ?? ''}|${hashName(url)}`;
}