import { ItemImage } from '@/components/ItemImage';
import { formatAcquisitionPrice } from '@/lib/acquisitionPrice';
import type { SquadView } from '@/components/game/ArenaSquadPanel';

const SLOT_COUNT = 5;

interface Props {
  squad: SquadView;
  categorySlug: string | null;
  highlightPickId?: string | null;
}

/** Single-row personal squad for mobile auction (~40–48px slots). */
export function ArenaPersonalSquadStrip({ squad, categorySlug, highlightPickId }: Props) {
  const slots = Array.from({ length: SLOT_COUNT }, (_, i) => squad.picks.find((p) => p.slot_index === i) ?? null);

  return (
    <div className="shrink-0" data-testid="arena-mobile-squad-block">
      <div className="mb-1 flex items-center justify-between gap-2">
        <p className="text-[9px] font-semibold uppercase tracking-[0.14em] text-[#A1A1AA]">Your squad</p>
        <p className="text-[9px] tabular-nums text-[#A1A1AA]">
          {squad.picks_count}/{SLOT_COUNT} filled
        </p>
      </div>
      <div
        className="grid grid-cols-5 gap-1"
        data-testid="arena-mobile-my-slots"
        style={{ gridTemplateColumns: 'repeat(5, minmax(0, 1fr))' }}
      >
        {slots.map((pick, i) => (
          <div
            key={i}
            className={`relative h-[clamp(2.5rem,11vw,3rem)] overflow-hidden rounded-md border ${
              pick
                ? highlightPickId === pick.category_item_id
                  ? 'border-[#B9F52C] ring-1 ring-[#B9F52C]/45'
                  : 'border-[#303238]/90 bg-[#17191E]'
                : 'border-dashed border-[#303238]/50 bg-[#17191E]/30'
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
                <span className="absolute inset-x-0 bottom-0 truncate bg-[#0C0D10]/88 px-0.5 text-center text-[7px] font-bold tabular-nums leading-tight text-[#B9F52C]">
                  {formatAcquisitionPrice(pick.price_paid, pick.allocation_kind)}
                </span>
              </>
            ) : (
              <span className="flex h-full items-center justify-center text-[9px] font-medium text-[#A1A1AA]/40">
                ·
              </span>
            )}
          </div>
        ))}
      </div>
    </div>
  );
}