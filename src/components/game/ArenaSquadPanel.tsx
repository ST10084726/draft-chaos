import { X } from 'lucide-react';
import { ItemImage } from '@/components/ItemImage';
import { BudgetMeter } from '@/components/game/BudgetMeter';
import { formatAcquisitionPrice } from '@/lib/acquisitionPrice';
import type { AuctionStatePayload } from '@/lib/gameTypes';

export type SquadView = NonNullable<AuctionStatePayload['squads']>[number];

const STARTING_BUDGET = 20;
const SQUAD_SIZE = 5;

function priceLabel(price: number, kind?: string | null) {
  return formatAcquisitionPrice(price, kind);
}

function squadChrome(squad: SquadView) {
  if (squad.squad_locked) {
    return 'border-[#FBBF24]/50 bg-gradient-to-b from-[#FBBF24]/08 to-[#17191E] shadow-[0_0_24px_rgba(251,191,36,0.12)]';
  }
  if (squad.is_self) {
    return 'border-[#B9F52C]/55 bg-[#17191E] shadow-[0_0_20px_rgba(185,245,44,0.08)]';
  }
  return 'border-[#303238] bg-[#17191E]';
}

function PickSlotsHorizontal({
  squad,
  highlightPickId,
  categorySlug,
}: {
  squad: SquadView;
  highlightPickId?: string | null;
  categorySlug?: string | null;
}) {
  const slots = Array.from({ length: SQUAD_SIZE }, (_, i) => squad.picks.find((p) => p.slot_index === i) ?? null);
  return (
    <div className="mt-2 grid grid-cols-5 gap-1">
      {slots.map((pick, i) => {
        const isNew = Boolean(pick && highlightPickId && pick.category_item_id === highlightPickId);
        return (
          <div
            key={i}
            title={pick?.item_name ?? `Slot ${i + 1}`}
            className={`relative aspect-square overflow-hidden rounded-lg border transition-colors duration-300 motion-reduce:transition-none ${
              pick
                ? isNew
                  ? 'border-[#B9F52C]/60 animate-pulse-glow motion-reduce:animate-none'
                  : 'border-[#303238] bg-[#22242A]/70'
                : 'border-dashed border-[#303238]/80 bg-transparent'
            }`}
          >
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
                  rounded="md"
                  className="!h-full !w-full"
                />
                <span
                  className={`absolute bottom-0 left-0 right-0 truncate bg-[#0C0D10]/85 px-0.5 text-center text-[8px] font-semibold tabular-nums ${
                    priceLabel(pick.price_paid, pick.allocation_kind) === 'FREE'
                      ? 'text-[#A1A1AA]'
                      : 'text-[#B9F52C]'
                  }`}
                >
                  {priceLabel(pick.price_paid, pick.allocation_kind)}
                </span>
              </>
            ) : (
              <span className="flex h-full items-center justify-center text-[10px] text-[#A1A1AA]/50">{i + 1}</span>
            )}
          </div>
        );
      })}
    </div>
  );
}

function PickSlotsVertical({
  squad,
  highlightPickId,
  categorySlug,
  dense,
}: {
  squad: SquadView;
  highlightPickId?: string | null;
  categorySlug?: string | null;
  dense?: boolean;
}) {
  const slots = Array.from({ length: SQUAD_SIZE }, (_, i) => squad.picks.find((p) => p.slot_index === i) ?? null);
  return (
    <div className={`mt-3 ${dense ? 'space-y-1.5' : 'space-y-2'}`}>
      {slots.map((pick, i) => {
        const isNew = Boolean(pick && highlightPickId && pick.category_item_id === highlightPickId);
        return (
          <div
            key={i}
            className={`flex items-center gap-2.5 rounded-xl border px-2 py-1.5 transition-colors duration-300 motion-reduce:transition-none ${
              pick
                ? isNew
                  ? 'border-[#B9F52C]/50 bg-[#B9F52C]/10 animate-card-enter motion-reduce:animate-none'
                  : 'border-[#303238] bg-[#22242A]/60'
                : 'border-dashed border-[#303238] bg-transparent'
            }`}
          >
            {pick ? (
              <>
                <ItemImage
                  itemId={pick.category_item_id}
                  name={pick.item_name}
                  imageUrl={pick.image_url}
                  imageVerified={pick.image_verified}
                  imageReviewStatus={pick.image_review_status}
                  categorySlug={categorySlug}
                  size={dense ? 'sm' : 'md'}
                  rounded="lg"
                />
                <div className="min-w-0 flex-1">
                  <p className="truncate text-sm font-semibold text-[#F5F5F5]" title={pick.item_name}>
                    {pick.item_name}
                  </p>
                  <p
                    className={`text-xs font-semibold tabular-nums ${
                      priceLabel(pick.price_paid, pick.allocation_kind) === 'FREE'
                        ? 'text-[#A1A1AA]'
                        : 'text-[#B9F52C]'
                    }`}
                  >
                    {priceLabel(pick.price_paid, pick.allocation_kind)}
                  </p>
                </div>
              </>
            ) : (
              <>
                <div className="flex h-11 w-11 shrink-0 items-center justify-center rounded-lg border border-dashed border-[#303238] text-xs text-[#A1A1AA]/60">
                  {i + 1}
                </div>
                <p className="text-xs text-[#A1A1AA]/70">Empty slot</p>
              </>
            )}
          </div>
        );
      })}
    </div>
  );
}

export function ArenaSquadPanel({
  squad,
  role,
  layout = 'vertical',
  highlightPickId,
  categorySlug,
  connected,
  onExpand,
}: {
  squad: SquadView;
  role: 'you' | 'opponent' | 'player';
  layout?: 'vertical' | 'compact';
  highlightPickId?: string | null;
  categorySlug?: string | null;
  connected?: boolean;
  onExpand?: () => void;
}) {
  const roleLabel = role === 'you' ? 'Your Squad' : role === 'opponent' ? 'Opponent' : 'Squad';
  const compact = layout === 'compact';
  const showConnection = connected === false && !squad.is_self;

  return (
    <section
      data-testid={`arena-squad-${squad.room_player_id}`}
      className={`flex h-fit flex-col rounded-2xl border p-2.5 transition-shadow duration-300 motion-reduce:transition-none ${squadChrome(squad)} ${
        compact ? '' : 'p-3.5'
      } ${onExpand ? 'cursor-pointer hover:border-[#B9F52C]/35' : ''}`}
      onClick={onExpand}
      onKeyDown={
        onExpand
          ? (e) => {
              if (e.key === 'Enter' || e.key === ' ') {
                e.preventDefault();
                onExpand();
              }
            }
          : undefined
      }
      role={onExpand ? 'button' : undefined}
      tabIndex={onExpand ? 0 : undefined}
    >
      <div className={`flex items-start justify-between gap-2 ${compact ? 'mb-2' : 'mb-3'}`}>
        <div className="min-w-0">
          <p className="text-[10px] font-semibold uppercase tracking-[0.18em] text-[#A1A1AA]">{roleLabel}</p>
          <p className="truncate font-display text-sm uppercase tracking-wide text-[#F5F5F5]" title={squad.display_name}>
            {squad.avatar} {squad.display_name}
          </p>
          <p className="mt-0.5 text-[11px] text-[#A1A1AA]">
            {showConnection ? (
              <span className="text-[#FBBF24]">Reconnecting… · </span>
            ) : null}
            {squad.squad_locked ? 'Squad complete' : `${squad.picks_count}/${SQUAD_SIZE} picks`}
          </p>
        </div>
        {squad.squad_locked && (
          <span className="shrink-0 rounded-md border border-[#FBBF24]/45 bg-[#FBBF24]/12 px-2 py-1 text-[10px] font-semibold uppercase text-[#FBBF24]">
            Gold
          </span>
        )}
      </div>

      <BudgetMeter remaining={squad.budget_remaining} starting={STARTING_BUDGET} compact={compact} />

      {layout === 'compact' ? (
        <PickSlotsHorizontal squad={squad} highlightPickId={highlightPickId} categorySlug={categorySlug} />
      ) : (
        <PickSlotsVertical squad={squad} highlightPickId={highlightPickId} categorySlug={categorySlug} dense={compact} />
      )}
    </section>
  );
}

export function ArenaSquadDetailModal({
  squad,
  role,
  highlightPickId,
  categorySlug,
  connected,
  onClose,
}: {
  squad: SquadView;
  role: 'you' | 'opponent' | 'player';
  highlightPickId?: string | null;
  categorySlug?: string | null;
  connected?: boolean;
  onClose: () => void;
}) {
  return (
    <div
      className="fixed inset-0 z-50 flex items-end justify-center bg-[#0C0D10]/75 p-3 pb-[max(0.75rem,env(safe-area-inset-bottom))] sm:items-center"
      role="dialog"
      aria-modal="true"
      aria-label={`${squad.display_name} squad details`}
      onClick={(e) => {
        if (e.target === e.currentTarget) onClose();
      }}
    >
      <div className="relative max-h-[min(85dvh,40rem)] w-full max-w-md overflow-y-auto rounded-2xl border border-[#303238] bg-[#17191E] p-1 shadow-2xl">
        <button
          type="button"
          className="absolute right-3 top-3 z-10 flex h-11 w-11 items-center justify-center rounded-xl border border-[#303238] text-[#A1A1AA] hover:text-[#F5F5F5]"
          onClick={onClose}
          aria-label="Close squad details"
        >
          <X className="h-5 w-5" />
        </button>
        <div className="p-2">
          <ArenaSquadPanel
            squad={squad}
            role={role}
            layout="vertical"
            highlightPickId={highlightPickId}
            categorySlug={categorySlug}
            connected={connected}
          />
        </div>
      </div>
    </div>
  );
}