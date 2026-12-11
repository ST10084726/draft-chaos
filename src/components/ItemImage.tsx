import { useCallback, useEffect, useId, useMemo, useRef, useState } from 'react';
import { fallbackImageDataUri } from '@/lib/images';
import {
  clearImageUrlFailure,
  markImageUrlFailed,
  markImageUrlLoaded,
} from '@/lib/imageLoadCache';
import { imageReferrerPolicy, recordImageLoadFailure, resolveGameImageUrl } from '@/lib/imageService';

export type ItemImageSize = 'xs' | 'sm' | 'md' | 'lg' | 'xl' | 'hero' | 'portrait';

interface ItemImageProps {
  itemId?: string | null;
  name: string;
  imageUrl?: string | null;
  emoji?: string;
  attribution?: string | null;
  categorySlug?: string | null;
  imageVerified?: boolean | null;
  imageReviewStatus?: string | null;
  imageVersion?: number | null;
  size?: ItemImageSize;
  className?: string;
  imgClassName?: string;
  priority?: boolean;
  rounded?: 'xl' | '2xl' | 'lg' | 'md' | 'none';
  /** Show initials only when the remote image is unavailable (not while loading). */
  showInitials?: boolean;
}

const SIZE_CLASS: Record<ItemImageSize, string> = {
  xs: 'h-8 w-8 text-sm',
  sm: 'h-11 w-11 text-base',
  md: 'h-14 w-14 text-2xl',
  lg: 'h-24 w-24 text-5xl',
  xl: 'h-28 w-28 text-5xl sm:h-32 sm:w-32 sm:text-6xl',
  hero: 'h-44 w-44 text-6xl sm:h-56 sm:w-56 sm:text-7xl',
  portrait: 'aspect-[3/4] w-full max-w-[14rem] text-6xl sm:max-w-[16rem]',
};

const ROUND: Record<NonNullable<ItemImageProps['rounded']>, string> = {
  none: 'rounded-none',
  md: 'rounded-md',
  lg: 'rounded-lg',
  xl: 'rounded-xl',
  '2xl': 'rounded-2xl',
};

const LOAD_TIMEOUT_MS = 22_000;

function itemInitials(name: string): string {
  const parts = name.trim().split(/\s+/).filter(Boolean);
  if (parts.length >= 2) return `${parts[0][0]}${parts[1][0]}`.toUpperCase();
  return (name.trim().slice(0, 2) || '?').toUpperCase();
}

function withCacheBust(url: string, version: number | null | undefined): string {
  if (version == null || version <= 0) return url;
  const sep = url.includes('?') ? '&' : '?';
  return `${url}${sep}iv=${version}`;
}

export function ItemImage({
  itemId,
  name,
  imageUrl,
  emoji = '◆',
  attribution,
  categorySlug,
  imageVerified,
  imageReviewStatus,
  imageVersion,
  size = 'md',
  className = '',
  imgClassName = '',
  priority = false,
  rounded = 'xl',
  showInitials = true,
}: ItemImageProps) {
  const reactId = useId();
  const imgRef = useRef<HTMLImageElement | null>(null);
  const fallback = useMemo(() => fallbackImageDataUri(name, emoji), [name, emoji]);
  const initials = useMemo(() => itemInitials(name), [name]);

  const resolvedRemote = useMemo(() => {
    const url = resolveGameImageUrl({
      name,
      imageUrl,
      categorySlug,
      itemId,
      emoji,
      imageVerified,
      imageReviewStatus,
    });
    if (!url) return null;
    return withCacheBust(url, imageVersion);
  }, [name, imageUrl, categorySlug, itemId, emoji, imageVerified, imageReviewStatus, imageVersion]);

  const [failed, setFailed] = useState(false);
  const [loaded, setLoaded] = useState(false);

  const identity = `${itemId ?? ''}|${name}|${imageUrl ?? ''}|${categorySlug ?? ''}|${imageReviewStatus ?? ''}|${imageVersion ?? ''}`;

  const syncLoadedFromDom = useCallback(() => {
    const img = imgRef.current;
    if (img?.complete && img.naturalWidth > 0) {
      if (resolvedRemote) markImageUrlLoaded(resolvedRemote);
      setLoaded(true);
      setFailed(false);
      return true;
    }
    return false;
  }, [resolvedRemote]);

  useEffect(() => {
    setFailed(false);
    setLoaded(false);
    if (resolvedRemote) clearImageUrlFailure(resolvedRemote);
    if (!resolvedRemote) return undefined;
    const id = window.requestAnimationFrame(() => {
      syncLoadedFromDom();
    });
    const timer = window.setTimeout(() => {
      if (syncLoadedFromDom()) return;
      setFailed(true);
      markImageUrlFailed(resolvedRemote);
    }, LOAD_TIMEOUT_MS);
    return () => {
      window.cancelAnimationFrame(id);
      window.clearTimeout(timer);
    };
  }, [identity, resolvedRemote, syncLoadedFromDom]);

  const showSkeleton = Boolean(resolvedRemote) && !failed && !loaded;
  const showInitialsOverlay = showInitials && (failed || !resolvedRemote);
  const displaySrc = failed || !resolvedRemote ? fallback : resolvedRemote;

  return (
    <div
      className={`relative shrink-0 overflow-hidden ${SIZE_CLASS[size]} ${className}`}
      title={name}
      aria-label={name}
    >
      {showSkeleton && (
        <div className={`absolute inset-0 animate-pulse bg-[#22242A] ${ROUND[rounded]}`} aria-hidden />
      )}
      {showInitialsOverlay && (
        <div
          className={`pointer-events-none absolute inset-0 z-[1] flex items-center justify-center bg-[#17191E]/80 ${ROUND[rounded]}`}
          aria-hidden
        >
          <span className="max-w-[90%] truncate px-0.5 text-center text-[0.65rem] font-bold uppercase tracking-wide text-[#E4E4E7]">
            {initials}
          </span>
        </div>
      )}
      <img
        ref={imgRef}
        key={`${reactId}-${identity}`}
        src={displaySrc}
        alt=""
        role="presentation"
        loading={priority ? 'eager' : 'lazy'}
        decoding="async"
        referrerPolicy={imageReferrerPolicy(displaySrc)}
        className={`relative z-[2] h-full w-full border border-[#303238] bg-[#17191E] object-cover object-top ${ROUND[rounded]} ${
          showSkeleton ? 'opacity-0' : 'opacity-100'
        } transition-opacity duration-200 ${imgClassName}`}
        onLoad={() => {
          if (resolvedRemote && !failed) markImageUrlLoaded(resolvedRemote);
          setLoaded(true);
          setFailed(false);
        }}
        onError={() => {
          if (resolvedRemote) {
            recordImageLoadFailure(
              { name, imageUrl, categorySlug, itemId, imageVerified, imageReviewStatus },
              resolvedRemote,
            );
            markImageUrlFailed(resolvedRemote);
          }
          setFailed(true);
          setLoaded(true);
        }}
      />
      {attribution ? <span className="sr-only">Image credit: {attribution}</span> : null}
    </div>
  );
}