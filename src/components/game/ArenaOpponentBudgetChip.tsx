import { labelForPlayer } from '@/lib/auctionStatus';
import type { AuctionPlayerStrip, AuctionView } from '@/lib/gameTypes';

interface Props {
  player: AuctionPlayerStrip;
  auction: AuctionView | null | undefined;
  onPress?: () => void;
}

/** Compact opponent budget + status for mobile auction strip. */
export function ArenaOpponentBudgetChip({ player, auction, onPress }: Props) {
  const status = labelForPlayer(player, auction);
  const Tag = onPress ? 'button' : 'div';
  return (
    <Tag
      type={onPress ? 'button' : undefined}
      className="w-full min-w-[7.25rem] shrink-0 rounded-lg border border-[#303238]/90 bg-[#17191E] px-2.5 py-2 text-left"
      onClick={onPress}
    >
      <p className="truncate text-[11px] font-semibold text-[#F5F5F5]">
        {player.avatar ? `${player.avatar} ` : ''}
        {player.display_name}
      </p>
      <p className="mt-0.5 text-[10px] tabular-nums text-[#B9F52C]">
        ${player.budget_remaining} · {player.picks_count}/5
      </p>
      <p className="mt-0.5 truncate text-[9px] uppercase text-[#A1A1AA]">{status}</p>
    </Tag>
  );
}