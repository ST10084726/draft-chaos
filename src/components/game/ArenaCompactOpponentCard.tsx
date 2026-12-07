import { ItemImage } from '@/components/ItemImage';
import { PassShields } from '@/components/game/PassShields';
import { auctionStatusTone, labelForPlayer, statusForPlayer } from '@/lib/auctionStatus';
import { formatAcquisitionPrice } from '@/lib/acquisitionPrice';
import { PROTECTED_PASSES_START } from '@/lib/protectedPasses';
import type { AuctionPlayerStrip, AuctionView } from '@/lib/gameTypes';
import type { SquadView } from '@/components/game/ArenaSquadPanel';

const SLOTS = 5;

interface Props {
  player: AuctionPlayerStrip;
  squad: SquadView | undefined;
  categorySlug: string | null;
  auction: AuctionView | null | undefined;
  onOpenDetail: () => void;
}

export function ArenaCompactOpponentCard({
  player,
  squad,
  categorySlug,
  auction,
  onOpenDetail,
}: Props) {
  const statusKey = statusForPlayer(player);
  const statusLabel = labelForPlayer(player, auction);
  const statusClass = auctionStatusTone(statusKey);
  const picks = squad?.picks ?? [];
  const slots = Array.from({ length: SLOTS }, (_, i) => picks.find((p) => p.slot_index === i) ?? null);

  return (
    <button
      type="button"
      className="w-full rounded-xl border border-[#303238] bg-[#17191E] p-2 text-left transition hover:border-[#B9F52C]/35 focus-visible:outline focus-visible:outline-2 focus-visible:outline-[#B9F52C]"
      data-testid="arena-opponent-card"
      data-player-id={player.room_player_id}
      onClick={onOpenDetail}
    >
      <div className="flex items-start justify-between gap-2">
        <div className="min-w-0">
          <p className="truncate text-sm font-semibold text-[#F5F5F5]">
            {player.avatar ? `${player.avatar} ` : ''}
            {player.display_name}
          </p>
          <p className="mt-0.5 text-[10px] tabular-nums text-[#A1A1AA]">
            ${player.budget_remaining} · {player.picks_count}/{SLOTS} picks
          </p>
        </div>
        <span
          className={`max-w-[48%] shrink-0 truncate rounded-md border px-1.5 py-0.5 text-[8px] font-semibold uppercase tracking-wide ${statusClass}`}
          title={statusLabel}
        >
          {statusLabel}
        </span>
      </div>
      <PassShields
        remaining={player.protected_passes ?? squad?.protected_passes ?? PROTECTED_PASSES_START}
        compact
      />
      <div className="mt-2 grid grid-cols-5 gap-0.5">
        {slots.map((pick, i) => (
          <div
            key={i}
            className={`relative aspect-square overflow-hidden rounded-md border ${
              pick ? 'border-[#303238] bg-[#22242A]/80' : 'border-dashed border-[#303238]/70 bg-transparent'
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
                  className="!h-full !w-full"
                />
                <span className="absolute bottom-0 left-0 right-0 truncate bg-[#0C0D10]/90 px-0.5 text-center text-[7px] font-semibold tabular-nums text-[#B9F52C]">
                  {formatAcquisitionPrice(pick.price_paid, pick.allocation_kind)}
                </span>
              </>
            ) : null}
          </div>
        ))}
      </div>
    </button>
  );
}