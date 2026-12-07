import type { LeaderboardRow } from '@/lib/gameTypes';
import { competitionRanksByScore, formatPlacementLabel } from '@/lib/sessionRanking';

interface Props {
  rows: LeaderboardRow[];
  highlightId?: string;
  title?: string;
}

export function SessionLeaderboard({ rows, highlightId, title = 'Session leaderboard' }: Props) {
  const ranked = competitionRanksByScore(rows);
  return (
    <section className="glass rounded-3xl p-4">
      <h3 className="font-display text-xs uppercase text-white/50">{title}</h3>
      <ol className="mt-3 space-y-2">
        {ranked.map((row) => (
          <li
            key={row.room_player_id}
            className={`flex items-center gap-3 rounded-2xl border px-3 py-2.5 ${
              row.room_player_id === highlightId
                ? 'border-lime-400/40 bg-lime-400/10'
                : row.rank === 1
                  ? 'border-lime-400/25 bg-lime-400/5'
                  : 'border-white/10 bg-white/[0.03]'
            }`}
          >
            <span className="w-8 font-display text-sm text-white/40">{formatPlacementLabel(row.rank)}</span>
            <span className="flex h-9 w-9 items-center justify-center rounded-xl border border-white/10 bg-charcoal-850 text-xl">
              {row.avatar}
            </span>
            <div className="min-w-0 flex-1">
              <p className="truncate font-semibold">{row.display_name}</p>
              <p className="text-[11px] text-white/45">
                {row.rounds_won} wins · {row.votes_received} votes
              </p>
            </div>
            <span className="font-display text-lime-300">{row.score}</span>
          </li>
        ))}
      </ol>
    </section>
  );
}
