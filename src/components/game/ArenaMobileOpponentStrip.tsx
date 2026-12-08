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
      className={`shrink-0 ${
        scrollable
          ? 'flex max-h-[2.25rem] gap-1.5 overflow-x-auto [-ms-overflow-style:none] [scrollbar-width:none] [&::-webkit-scrollbar]:hidden'
          : 'grid grid-cols-1 gap-1'
      }`}
      data-testid="arena-mobile-opponent-strip"
    >
      {opponents.map((p) => (
        <div key={p.room_player_id} className={scrollable ? 'w-[min(88vw,16rem)] shrink-0' : 'w-full'}>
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