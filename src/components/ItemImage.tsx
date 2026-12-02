import { useEffect, useState } from 'react';
import { fallbackImageDataUri, resolveItemImage } from '@/lib/images';

interface ItemImageProps {
  name: string;
  imageUrl?: string | null;
  emoji?: string;
  attribution?: string | null;
  size?: 'sm' | 'md' | 'lg' | 'xl' | 'hero';
  className?: string;
  priority?: boolean;
}

const SIZE_CLASS = {
  sm: 'h-9 w-9 text-base',
  md: 'h-14 w-14 text-2xl',
  lg: 'h-24 w-24 text-5xl',
  xl: 'h-28 w-28 text-5xl sm:h-32 sm:w-32 sm:text-6xl',
  hero: 'h-40 w-40 text-6xl sm:h-52 sm:w-52 sm:text-7xl',
} as const;

export function ItemImage({
  name,
  imageUrl,
  emoji = '🎲',
  attribution,
  size = 'md',
  className = '',
  priority = false,
}: ItemImageProps) {
  const fallback = fallbackImageDataUri(name, emoji);
  const resolved = resolveItemImage({ name, imageUrl, emoji });
  const [src, setSrc] = useState(resolved);
  const [failed, setFailed] = useState(false);

  // Reset whenever the active item or URL changes (prevents stale previous pick art)
  useEffect(() => {
    setFailed(false);
    setSrc(resolveItemImage({ name, imageUrl, emoji }));
  }, [name, imageUrl, emoji]);

  return (
    <div className={`relative shrink-0 ${className}`}>
      <img
        key={`${name}|${imageUrl ?? ''}`}
        src={failed ? fallback : src}
        alt={name}
        loading={priority ? 'eager' : 'lazy'}
        decoding="async"
        className={`${SIZE_CLASS[size]} rounded-xl object-cover border border-white/10 bg-charcoal-850`}
        onError={() => {
          if (!failed) {
            setFailed(true);
            setSrc(fallback);
          }
        }}
      />
      {attribution ? <span className="sr-only">Image credit: {attribution}</span> : null}
    </div>
  );
}
