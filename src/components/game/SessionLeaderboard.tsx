import type { LeaderboardRow } from '@/lib/gameTypes';

interface Props {
  rows: LeaderboardRow[];
  highlightId?: string;
  title?: string;
}

export function SessionLeaderboard({ rows, highlightId, title = 'Session leaderboard' }: Props) {
  return (
    <section className="glass rounded-3xl p-4">
      <h3 className="font-display text-xs uppercase text-white/50">{title}</h3>
      <ol className="mt-3 space-y-2">
        {rows.map((row, index) => (
          <li
            key={row.room_player_id}
            className={`flex items-center gap-3 rounded-2xl border px-3 py-2.5 ${
              row.room_player_id === highlightId
                ? 'border-lime-400/40 bg-lime-400/10'
                : 'border-white/10 bg-white/[0.03]'
            }`}
          >
            <span className="w-6 font-display text-sm text-white/40">{index + 1}</span>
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
