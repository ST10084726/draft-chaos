import { ArenaOpponentBudgetChip } from '@/components/game/ArenaOpponentBudgetChip';
import type { AuctionPlayerStrip, AuctionView } from '@/lib/gameTypes';

interface Props {
  opponents: AuctionPlayerStrip[];
  auction: AuctionView;
  onOpenPlayer: (roomPlayerId: string) => void;
}

/** 2–4: wrapped row; 5–8: horizontal scroll. */
export function ArenaMobileOpponentStrip({ opponents, auction, onOpenPlayer }: Props) {
  const scrollable = opponents.length >= 5;

  return (
    <div
      className={
        scrollable
          ? 'flex gap-2 overflow-x-auto pb-0.5 [-ms-overflow-style:none] [scrollbar-width:none] [&::-webkit-scrollbar]:hidden'
          : 'flex flex-wrap gap-2'
      }
      data-testid="arena-mobile-opponent-strip"
    >
      {opponents.map((p) => (
        <div
          key={p.room_player_id}
          className={scrollable ? 'shrink-0' : 'min-w-[calc(50%-0.25rem)] flex-1 sm:min-w-[calc(33.333%-0.35rem)]'}
        >
          <ArenaOpponentBudgetChip
            player={p}
            auction={auction}
            onPress={() => onOpenPlayer(p.room_player_id)}
          />
        </div>
      ))}
    </div>
  );
}