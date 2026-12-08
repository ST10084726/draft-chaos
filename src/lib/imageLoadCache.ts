/** Client-side cache: skip retrying URLs that already failed this session. */

const failedUrls = new Set<string>();
const loadedUrls = new Set<string>();
const MAX_TRACKED = 400;

function trim(set: Set<string>) {
  if (set.size <= MAX_TRACKED) return;
  const drop = set.size - MAX_TRACKED;
  let i = 0;
  for (const k of set) {
    set.delete(k);
    if (++i >= drop) break;
  }
}

export function markImageUrlFailed(url: string): void {
  const key = url.split('?')[0];
  failedUrls.add(key);
  trim(failedUrls);
}

export function markImageUrlLoaded(url: string): void {
  const key = url.split('?')[0];
  loadedUrls.add(key);
  trim(loadedUrls);
}

export function isImageUrlFailed(url: string): boolean {
  return failedUrls.has(url.split('?')[0]);
}

export function isImageUrlCachedLoaded(url: string): boolean {
  return loadedUrls.has(url.split('?')[0]);
}

export function clearImageUrlFailure(url: string | null | undefined): void {
  if (!url) return;
  failedUrls.delete(url.split('?')[0]);
}