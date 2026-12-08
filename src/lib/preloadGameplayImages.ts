import { isImageUrlFailed, isImageUrlCachedLoaded } from '@/lib/imageLoadCache';
import { resolveGameImageUrl, type GameImageInput } from '@/lib/imageService';

/** Fire-and-forget preload for auction + squad artwork (deduped). */
export function preloadGameplayImages(inputs: GameImageInput[], limit = 6): void {
  const urls: string[] = [];
  for (const input of inputs) {
    if (urls.length >= limit) break;
    const url = resolveGameImageUrl(input);
    if (!url || url.startsWith('data:') || isImageUrlFailed(url) || isImageUrlCachedLoaded(url)) continue;
    if (urls.includes(url)) continue;
    urls.push(url);
  }
  for (const url of urls) {
    const img = new Image();
    img.referrerPolicy = 'no-referrer';
    img.src = url;
  }
}