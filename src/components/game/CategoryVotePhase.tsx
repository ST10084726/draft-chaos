import { useMemo } from 'react';
import type { CategoryVote, GameRound, Room, RoomPlayer, VoteOption } from '@/lib/gameTypes';
import { CountdownBar } from '@/components/game/CountdownBar';

interface Props {
  room: Room;
  round: GameRound;
  players: RoomPlayer[];
  me: RoomPlayer;
  votes: CategoryVote[];
  isHost: boolean;
  busy: boolean;
  onVote: (slug: string) => Promise<void>;
  onFinalize: () => Promise<void>;
}

export function CategoryVotePhase({
  room,
  round,
  players,
  me,
  votes,
  isHost,
  busy,
  onVote,
  onFinalize,
}: Props) {
  const options: VoteOption[] = Array.isArray(round.vote_options) ? round.vote_options : [];
  const myVote = votes.find((v) => v.room_player_id === me.id)?.category_slug;
  const hostPick = room.category_selection_mode === 'host_pick';

  const counts = useMemo(() => {
    const map = new Map<string, number>();
    for (const v of votes) map.set(v.category_slug, (map.get(v.category_slug) ?? 0) + 1);
    return map;
  }, [votes]);

  return (
    <div className="space-y-5 animate-slide-up">
      <div className="flex flex-col gap-3 sm:flex-row sm:items-end sm:justify-between">
        <div>
          <h2 className="font-display text-3xl uppercase">
            {hostPick ? (
              <>Host <span className="text-grape-300">picks</span></>
            ) : (
              <>Category <span className="text-grape-300">vote</span></>
            )}
          </h2>
          <p className="mt-2 text-sm text-white/55">
            {hostPick ? 'Only the host locks the category.' : 'Five options. Most votes win. Ties get scrambled server-side.'}
          </p>
        </div>
        {!hostPick && <CountdownBar endsAt={round.phase_ends_at} label="Voting ends in" />}
      </div>

      <div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-3">
        {options.map((opt) => {
          const selected = myVote === opt.slug;
          const count = counts.get(opt.slug) ?? 0;
          const disabled = busy || (hostPick && !isHost);
          return (
            <button
              key={opt.slug}
              type="button"
              disabled={disabled}
              onClick={() => void onVote(opt.slug)}
              className={`rounded-3xl border p-5 text-left transition-all hover:-translate-y-0.5 ${
                selected ? 'border-grape-400 bg-grape-500/20' : 'glass'
              }`}
            >
              <div className="flex items-center justify-between">
                <span className="text-3xl">{opt.emoji}</span>
                {!hostPick && <span className="font-display text-lime-300">{count}</span>}
              </div>
              <h3 className="mt-3 font-display text-lg uppercase">{opt.name}</h3>
              <p className="mt-1 text-xs text-white/50">{opt.objective}</p>
              {!hostPick && (
                <div className="mt-3 flex -space-x-2">
                  {players
                    .filter((p) => votes.some((v) => v.room_player_id === p.id && v.category_slug === opt.slug))
                    .map((p) => (
                      <span key={p.id} className="flex h-7 w-7 items-center justify-center rounded-full border border-charcoal-950 bg-charcoal-850 text-sm">
                        {p.avatar}
                      </span>
                    ))}
                </div>
              )}
            </button>
          );
        })}
      </div>

      {isHost && (
        <button type="button" className="btn-primary" disabled={busy} onClick={() => void onFinalize()}>
          Lock category
        </button>
      )}
    </div>
  );
}
