import { ItemImage } from '@/components/ItemImage';
import { rarityForPrice } from '@/lib/rarity';
import { priceTagFor } from '@/lib/pricing';
import type { DraftCardView } from '@/lib/gameTypes';

interface Props {
  card: DraftCardView;
  categoryEmoji?: string;
  categoryName?: string;
  categorySlug?: string | null;
  buyHint?: boolean;
  skipHint?: boolean;
  flash?: 'buy' | 'skip' | null;
  entering?: boolean;
}

export function DraftCard({
  card,
  categoryEmoji,
  categoryName,
  categorySlug,
  buyHint,
  skipHint,
  flash,
  entering,
}: Props) {
  const rarity = rarityForPrice(card.price);

  return (
    <div
      className={`relative overflow-hidden rounded-[1.75rem] border-2 bg-gradient-to-b ${rarity.className} ${rarity.borderClass} ${rarity.glowClass} ${
        buyHint ? '!border-lime-400' : ''
      } ${skipHint ? '!border-danger-400/80' : ''} ${entering ? 'animate-card-enter' : ''} ${
        flash === 'buy' ? 'animate-card-buy' : ''
      } ${flash === 'skip' ? 'animate-card-skip' : ''}`}
    >
      <div className="absolute inset-0 bg-charcoal-900/55" />
      <div className="relative z-10 p-4 sm:p-5">
        {(buyHint || skipHint) && (
          <div
            className={`pointer-events-none absolute inset-x-0 top-3 z-20 text-center font-display text-2xl uppercase tracking-wide ${
              buyHint ? 'text-lime-300' : 'text-danger-400'
            }`}
          >
            {buyHint ? 'BUY' : 'SKIP'}
          </div>
        )}

        <div className="flex items-start justify-between gap-2">
          <span className={`chip border ${rarity.badgeClass}`}>{rarity.label}</span>
          {(categoryName || categoryEmoji) && (
            <span className="chip max-w-[55%] truncate">
              {categoryEmoji ? `${categoryEmoji} ` : ''}
              {categoryName ?? 'Category'}
            </span>
          )}
        </div>

        <div className="mt-4 flex justify-center">
          <div className="rounded-3xl border border-white/10 bg-charcoal-950/40 p-2">
            <ItemImage
              name={card.name}
              imageUrl={card.image_url}
              emoji={categoryEmoji}
              categorySlug={categorySlug}
              size="xl"
            />
          </div>
        </div>

        <div className="mt-4 text-center">
          <p className="text-[11px] font-semibold uppercase tracking-wide text-white/45">
            {card.meme_tag ?? priceTagFor(card.price)}
          </p>
          <h3 className="mt-2 font-display text-2xl uppercase leading-none sm:text-3xl">{card.name}</h3>
          <p className="mt-3 inline-flex items-center gap-1 rounded-2xl border border-lime-400/30 bg-lime-400/10 px-3 py-1 font-display text-3xl text-lime-300 sm:text-4xl">
            ${card.price}
          </p>
          <p className="mt-3 text-sm leading-relaxed text-white/65">
            {card.description || 'No description. Trust the vibes.'}
          </p>
        </div>
      </div>
    </div>
  );
}
