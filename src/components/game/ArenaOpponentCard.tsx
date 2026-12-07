import type { ReactNode } from 'react';
import { ChevronDown, ChevronUp } from 'lucide-react';
import { auctionStatusLabel, auctionStatusTone } from '@/lib/auctionStatus';
import type { AuctionPlayerStrip } from '@/lib/gameTypes';

interface Props {
  player: AuctionPlayerStrip;
  expanded: boolean;
  onToggle: () => void;
  squadSummary?: ReactNode;
}

export function ArenaOpponentCard({ player, expanded, onToggle, squadSummary }: Props) {
  const status = player.auction_status;
  return (
    <article
      className="rounded-xl border border-[#303238] bg-[#17191E] p-2.5"
      data-testid="arena-opponent-card"
      data-player-id={player.room_player_id}
    >
      <div className="flex items-start justify-between gap-2">
        <div className="min-w-0 flex-1">
          <p className="truncate text-sm font-semibold text-[#F5F5F5]">
            {player.avatar ? `${player.avatar} ` : ''}
            {player.display_name}
          </p>
          <p className="mt-0.5 text-[10px] tabular-nums text-[#A1A1AA]">
            ${player.budget_remaining} · {player.picks_count}/5
          </p>
        </div>
        <span
          className={`shrink-0 rounded-md border px-1.5 py-0.5 text-[9px] font-semibold uppercase tracking-wide ${auctionStatusTone(status)}`}
        >
          {auctionStatusLabel(status)}
        </span>
      </div>
      {squadSummary && (
        <div className="mt-2">
          <button
            type="button"
            className="flex w-full items-center justify-between rounded-lg border border-[#303238]/80 bg-[#22242A]/40 px-2 py-1 text-[10px] uppercase tracking-wide text-[#A1A1AA] hover:text-[#F5F5F5]"
            onClick={onToggle}
            aria-expanded={expanded}
          >
            Squad
            {expanded ? <ChevronUp className="h-3.5 w-3.5" /> : <ChevronDown className="h-3.5 w-3.5" />}
          </button>
          {expanded ? <div className="mt-2">{squadSummary}</div> : null}
        </div>
      )}
    </article>
  );
}