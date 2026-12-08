import { labelForPlayer } from '@/lib/auctionStatus';
import type { AuctionPlayerStrip, AuctionView } from '@/lib/gameTypes';

interface Props {
  player: AuctionPlayerStrip;
  auction: AuctionView | null | undefined;
  onPress?: () => void;
}

/** Single-line opponent: Syuren · Ready · 0/5 · $20 */
export function ArenaOpponentBudgetChip({ player, auction, onPress }: Props) {
  const status = labelForPlayer(player, auction);
  const Tag = onPress ? 'button' : 'div';
  const title = `${player.display_name} · ${status} · ${player.picks_count}/5 · $${player.budget_remaining}`;
  return (
    <Tag
      type={onPress ? 'button' : undefined}
      title={title}
      className="flex w-full min-w-[9.5rem] shrink-0 items-center gap-1.5 rounded-md border border-[#303238]/80 bg-[#17191E]/90 px-2 py-1 text-left"
      onClick={onPress}
    >
      <span className="min-w-0 max-w-[40%] truncate text-[11px] font-semibold text-[#F5F5F5]">
        {player.avatar ? `${player.avatar} ` : ''}
        {player.display_name}
      </span>
      <span className="truncate text-[9px] uppercase text-[#A1A1AA]">{status}</span>
      <span className="shrink-0 text-[9px] tabular-nums text-[#A1A1AA]">{player.picks_count}/5</span>
      <span className="ml-auto shrink-0 font-display text-sm tabular-nums leading-none text-[#B9F52C]">
        ${player.budget_remaining}
      </span>
    </Tag>
  );
}