import { useEffect, useId, useMemo, useState } from 'react';
import { fallbackImageDataUri } from '@/lib/images';
import {
  isImageUrlFailed,
  markImageUrlFailed,
  markImageUrlLoaded,
} from '@/lib/imageLoadCache';
import { recordImageLoadFailure, resolveGameImageUrl } from '@/lib/imageService';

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
  size?: ItemImageSize;
  className?: string;
  imgClassName?: string;
  priority?: boolean;
  rounded?: 'xl' | '2xl' | 'lg' | 'md' | 'none';
  /** Show name initials under/over image when loading or failed */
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

const LOAD_TIMEOUT_MS = 14_000;

function itemInitials(name: string): string {
  const parts = name.trim().split(/\s+/).filter(Boolean);
  if (parts.length >= 2) return `${parts[0][0]}${parts[1][0]}`.toUpperCase();
  return (name.trim().slice(0, 2) || '?').toUpperCase();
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
  size = 'md',
  className = '',
  imgClassName = '',
  priority = false,
  rounded = 'xl',
  showInitials = true,
}: ItemImageProps) {
  const reactId = useId();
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
    if (isImageUrlFailed(url)) return null;
    return url;
  }, [name, imageUrl, categorySlug, itemId, emoji, imageVerified, imageReviewStatus]);

  const [src, setSrc] = useState<string>(resolvedRemote ?? fallback);
  const [failed, setFailed] = useState(!resolvedRemote);
  const [loaded, setLoaded] = useState(() => Boolean(resolvedRemote && src.startsWith('data:')));

  const identity = `${itemId ?? ''}|${name}|${imageUrl ?? ''}|${categorySlug ?? ''}|${imageReviewStatus ?? ''}`;

  useEffect(() => {
    setFailed(!resolvedRemote);
    setLoaded(false);
    setSrc(resolvedRemote ?? fallback);
    if (!resolvedRemote) return undefined;
    const timer = window.setTimeout(() => {
      setFailed(true);
      setLoaded(true);
      setSrc(fallback);
      markImageUrlFailed(resolvedRemote);
    }, LOAD_TIMEOUT_MS);
    return () => window.clearTimeout(timer);
  }, [identity, resolvedRemote, fallback]);

  const showSkeleton = Boolean(resolvedRemote) && !failed && !loaded;
  const displaySrc = failed || !resolvedRemote ? fallback : src;

  return (
    <div
      className={`relative shrink-0 overflow-hidden ${SIZE_CLASS[size]} ${className}`}
      title={name}
      aria-label={name}
    >
      {showSkeleton && (
        <div className={`absolute inset-0 animate-pulse bg-[#22242A] ${ROUND[rounded]}`} aria-hidden />
      )}
      {showInitials && (showSkeleton || failed || !resolvedRemote) && (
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
        key={`${reactId}-${identity}-${displaySrc.slice(0, 32)}`}
        src={displaySrc}
        alt=""
        role="presentation"
        loading={priority ? 'eager' : 'lazy'}
        decoding="async"
        referrerPolicy="no-referrer"
        className={`relative z-[2] h-full w-full border border-[#303238] bg-[#17191E] object-cover object-top ${ROUND[rounded]} ${
          showSkeleton ? 'opacity-0' : 'opacity-100'
        } transition-opacity duration-200 ${imgClassName}`}
        onLoad={() => {
          if (resolvedRemote && !failed) markImageUrlLoaded(resolvedRemote);
          setLoaded(true);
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
          setSrc(fallback);
        }}
      />
      {attribution ? <span className="sr-only">Image credit: {attribution}</span> : null}
    </div>
  );
}