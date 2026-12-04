import { useEffect, useId, useState } from 'react';
import { fallbackImageDataUri, resolveItemImage } from '@/lib/images';
import { recordImageLoadFailure, resolveGameImageUrl } from '@/lib/imageService';

export type ItemImageSize = 'xs' | 'sm' | 'md' | 'lg' | 'xl' | 'hero' | 'portrait';

interface ItemImageProps {
  /** Stable item id when available — forces remount on item change */
  itemId?: string | null;
  name: string;
  imageUrl?: string | null;
  emoji?: string;
  attribution?: string | null;
  /** Category slug enables canonical registry overrides for missing/unsafe URLs */
  categorySlug?: string | null;
  size?: ItemImageSize;
  className?: string;
  imgClassName?: string;
  priority?: boolean;
  rounded?: 'xl' | '2xl' | 'lg' | 'md' | 'none';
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

export function ItemImage({
  itemId,
  name,
  imageUrl,
  emoji = '◆',
  attribution,
  categorySlug,
  size = 'md',
  className = '',
  imgClassName = '',
  priority = false,
  rounded = 'xl',
}: ItemImageProps) {
  const reactId = useId();
  const fallback = fallbackImageDataUri(name, emoji);
  const resolved = resolveItemImage({ name, imageUrl, emoji, categorySlug, preferRegistry: true });
  const [src, setSrc] = useState(resolved);
  const [failed, setFailed] = useState(false);
  const [loaded, setLoaded] = useState(false);
  const identity = `${itemId ?? ''}|${name}|${imageUrl ?? ''}|${categorySlug ?? ''}`;

  useEffect(() => {
    setFailed(false);
    setLoaded(false);
    setSrc(resolveItemImage({ name, imageUrl, emoji, categorySlug, preferRegistry: true }));
  }, [identity, name, imageUrl, emoji, categorySlug]);

  const showSkeleton = Boolean(imageUrl || categorySlug) && !failed && !loaded && !src.startsWith('data:');

  return (
    <div className={`relative shrink-0 overflow-hidden ${SIZE_CLASS[size]} ${className}`}>
      {showSkeleton && (
        <div
          className={`absolute inset-0 animate-pulse bg-[#22242A] ${ROUND[rounded]}`}
          aria-hidden
        />
      )}
      <img
        key={`${reactId}-${identity}`}
        src={failed ? fallback : src}
        alt={name}
        title={name}
        loading={priority ? 'eager' : 'lazy'}
        decoding="async"
        className={`h-full w-full border border-[#303238] bg-[#17191E] object-cover object-top ${ROUND[rounded]} ${
          showSkeleton ? 'opacity-0' : 'opacity-100'
        } transition-opacity duration-200 ${imgClassName}`}
        onLoad={() => setLoaded(true)}
        onError={() => {
          if (!failed) {
            recordImageLoadFailure(
              { name, imageUrl, categorySlug, itemId },
              resolveGameImageUrl({ name, imageUrl, categorySlug, itemId }) ?? src,
            );
            setFailed(true);
            setLoaded(true);
            setSrc(fallback);
          }
        }}
      />
      {attribution ? <span className="sr-only">Image credit: {attribution}</span> : null}
    </div>
  );
}
