import { ItemImage } from '@/components/ItemImage';
import { formatAcquisitionPrice } from '@/lib/acquisitionPrice';
import type { SquadView } from '@/components/game/ArenaSquadPanel';

const SLOT_COUNT = 5;

interface Props {
  squad: SquadView;
  categorySlug: string | null;
  highlightPickId?: string | null;
}

/** Single-row personal squad for mobile auction (48–60px slots). */
export function ArenaPersonalSquadStrip({ squad, categorySlug, highlightPickId }: Props) {
  const slots = Array.from({ length: SLOT_COUNT }, (_, i) => squad.picks.find((p) => p.slot_index === i) ?? null);

  return (
    <div
      className="grid grid-cols-5 gap-1.5"
      data-testid="arena-mobile-my-slots"
      style={{ gridTemplateColumns: 'repeat(5, minmax(0, 1fr))' }}
    >
      {slots.map((pick, i) => (
        <div
          key={i}
          className={`relative h-[clamp(3rem,14vw,3.75rem)] overflow-hidden rounded-lg border ${
            pick
              ? highlightPickId === pick.category_item_id
                ? 'border-[#B9F52C] ring-1 ring-[#B9F52C]/50'
                : 'border-[#303238]/90 bg-[#17191E]'
              : 'border-dashed border-[#303238]/60 bg-[#17191E]/40'
          }`}
        >
          {pick ? (
            <>
              <ItemImage
                itemId={pick.category_item_id}
                name={pick.item_name}
                imageUrl={pick.image_url}
                categorySlug={categorySlug}
                size="sm"
                rounded="md"
                className="!h-full !w-full !max-h-none !max-w-none"
              />
              <span className="absolute inset-x-0 bottom-0 truncate bg-[#0C0D10]/88 px-0.5 text-center text-[8px] font-bold tabular-nums leading-tight text-[#B9F52C]">
                {formatAcquisitionPrice(pick.price_paid, pick.allocation_kind)}
              </span>
            </>
          ) : (
            <span className="flex h-full items-center justify-center text-[10px] font-semibold text-[#A1A1AA]/45">
              {i + 1}
            </span>
          )}
        </div>
      ))}
    </div>
  );
}