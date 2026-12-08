import { ItemImage } from '@/components/ItemImage';
import { formatAcquisitionPrice, isFreeAllocation } from '@/lib/acquisitionPrice';
import type { SquadView } from '@/components/game/ArenaSquadPanel';

const SLOT_COUNT = 5;

interface Props {
  squad: SquadView;
  categorySlug: string | null;
  highlightPickId?: string | null;
}

/** Mobile personal squad — names always visible, budget + fill count. */
export function ArenaPersonalSquadStrip({ squad, categorySlug, highlightPickId }: Props) {
  const slots = Array.from({ length: SLOT_COUNT }, (_, i) => squad.picks.find((p) => p.slot_index === i) ?? null);

  return (
    <div className="shrink-0" data-testid="arena-mobile-squad-block">
      <div className="mb-1 flex items-baseline justify-between gap-2">
        <p className="text-[9px] font-semibold uppercase tracking-[0.14em] text-[#A1A1AA]">Your squad</p>
        <p className="text-[9px] tabular-nums text-[#A1A1AA]" data-testid="arena-squad-meta">
          <span className="text-[#B9F52C]">{squad.picks_count}/{SLOT_COUNT}</span>
          {' · '}
          <span className="text-[#F7FFE6]">${squad.budget_remaining}</span> left
        </p>
      </div>
      <div
        className="grid grid-cols-5 gap-1"
        data-testid="arena-mobile-my-slots"
        style={{ gridTemplateColumns: 'repeat(5, minmax(0, 1fr))' }}
      >
        {slots.map((pick, i) => {
          const highlighted = pick && highlightPickId === pick.category_item_id;
          const free = pick && isFreeAllocation(pick.allocation_kind, pick.price_paid);
          return (
            <div
              key={i}
              className={`flex min-w-0 flex-col overflow-hidden rounded-md border ${
                pick
                  ? highlighted
                    ? 'border-[#B9F52C] ring-1 ring-[#B9F52C]/50'
                    : 'border-[#303238]/90 bg-[#17191E]'
                  : 'border-dashed border-[#303238]/50 bg-[#17191E]/30'
              }`}
            >
              <div className="relative aspect-square w-full min-h-[2.35rem]">
                {pick ? (
                  <>
                    <ItemImage
                      itemId={pick.category_item_id}
                      name={pick.item_name}
                      imageUrl={pick.image_url}
                      imageVerified={pick.image_verified}
                      imageReviewStatus={pick.image_review_status}
                      categorySlug={categorySlug}
                      size="sm"
                      rounded="none"
                      priority
                      className="!h-full !w-full !max-h-none !max-w-none !rounded-none !border-0"
                    />
                    {free ? (
                      <span className="absolute left-0 top-0 z-[3] rounded-br bg-[#B9F52C] px-0.5 text-[6px] font-black uppercase leading-tight text-[#0C0D10]">
                        FREE
                      </span>
                    ) : null}
                  </>
                ) : (
                  <span className="flex h-full items-center justify-center text-[10px] font-medium text-[#A1A1AA]/35">
                    {i + 1}
                  </span>
                )}
              </div>
              {pick ? (
                <>
                  <p
                    className="line-clamp-2 min-h-[1.35rem] px-0.5 text-center text-[6px] font-semibold leading-[1.1] text-[#E4E4E7]"
                    title={pick.item_name}
                  >
                    {pick.item_name}
                  </p>
                  <p
                    className={`truncate px-0.5 pb-0.5 text-center text-[7px] font-bold tabular-nums ${
                      free ? 'text-[#B9F52C]' : 'text-[#A1A1AA]'
                    }`}
                  >
                    {formatAcquisitionPrice(pick.price_paid, pick.allocation_kind)}
                  </p>
                </>
              ) : null}
            </div>
          );
        })}
      </div>
    </div>
  );
}