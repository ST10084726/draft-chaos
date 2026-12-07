import { useEffect, useMemo, useState } from 'react';
import type { PostDraftState } from '@/lib/gameTypes';
import { ItemImage } from '@/components/ItemImage';
import { ConfettiBurst } from '@/components/game/ConfettiBurst';
import { SessionLeaderboard } from '@/components/game/SessionLeaderboard';
import { AchievementBadges } from '@/components/game/AchievementBadges';
import { MemeToast } from '@/components/game/MemeToast';
import { computeAchievements, computePlayerAchievements } from '@/lib/achievements';
import { forceMeme } from '@/lib/memeReactions';
import { playSfx } from '@/lib/sfx';
import { Loader2, Trophy } from 'lucide-react';

interface Props {
  state: PostDraftState;
  isHost: boolean;
  busy: boolean;
  onNextRound: () => void;
}

export function RoundResults({ state, isHost, busy, onNextRound }: Props) {
  const payload = state.result_payload ?? {};
  const winnerIds = new Set(payload.winner_ids ?? []);
  const winners = state.lineups.filter((l) => winnerIds.has(l.room_player_id));
  const primary = winners[0];
  const award = state.scores.find((s) => s.is_winner)?.meme_award ?? payload.reaction ?? 'CERTIFIED CHEF';
  const myAchievements = useMemo(() => computeAchievements(state), [state]);
  const allAchievements = useMemo(() => computePlayerAchievements(state), [state]);
  const [meme] = useState(() =>
    forceMeme(payload.is_draw ? 'round_tie' : winnerIds.has(state.me_room_player_id) ? 'round_win' : 'round_loss'),
  );

  useEffect(() => {
    playSfx('win');
  }, []);

  const podium = [...state.scores]
    .sort((a, b) => a.placement - b.placement || b.vote_count - a.vote_count)
    .slice(0, 3)
    .map((s) => {
      const lineup = state.lineups.find((l) => l.room_player_id === s.room_player_id);
      return { ...s, lineup };
    });

  const totalVotesSubmitted = state.scores.reduce((s, row) => s + row.vote_count, 0);
  const votesCast =
    typeof (payload as { votes_cast?: number }).votes_cast === 'number'
      ? (payload as { votes_cast: number }).votes_cast
      : Math.max(state.voting.votes_cast || 0, totalVotesSubmitted);
  const eligible = state.voting.eligible_voters || state.lineups.length;
  const abstainCount = Math.max(0, eligible - votesCast);
  const noVotes = totalVotesSubmitted === 0 || payload.headline === 'No votes submitted';

  return (
    <div className="relative mx-auto max-w-3xl space-y-5 overflow-hidden animate-slide-up">
      <ConfettiBurst />
      <MemeToast message={meme} />

      <div className="text-center">
        <div className="mx-auto mb-3 flex h-16 w-16 items-center justify-center rounded-full border border-lime-400/40 bg-lime-400/15 text-lime-300 animate-trophy-bounce">
          <Trophy className="h-8 w-8" />
        </div>
        <p className="font-display text-3xl uppercase text-lime-300 sm:text-4xl">
          {noVotes
            ? 'No Votes Submitted'
            : payload.is_draw || winners.length > 1
              ? winners.length > 1 && (payload.winner_count ?? winners.length) === winners.length
                ? "It's a draw"
                : 'Joint winners'
              : 'Round winner'}
        </p>
        <p className="mt-2 font-display text-xl uppercase text-grape-300">{noVotes ? 'DEMOCRACY IS COOKED' : award}</p>
        <p className="mt-2 text-sm text-white/60">{payload.headline}</p>
        <p className="mt-1 text-xs text-white/40">
          {votesCast} vote{votesCast === 1 ? '' : 's'} submitted
          {abstainCount > 0 ? ` · ${abstainCount} abstention${abstainCount === 1 ? '' : 's'}` : ''}
        </p>
      </div>

      {podium.length > 0 && (
        <div className="mx-auto grid max-w-lg grid-cols-3 items-end gap-2 pt-2">
          {[podium[1], podium[0], podium[2]].map((row, visualIndex) => {
            if (!row) return <div key={visualIndex} />;
            const heights = ['min-h-[7rem]', 'min-h-[9rem]', 'min-h-[6rem]'];
            const placeLabel = row.placement === 1 ? '1st' : row.placement === 2 ? '2nd' : '3rd';
            return (
              <div
                key={row.room_player_id}
                className={`podium-step ${heights[visualIndex]} ${
                  row.placement === 1 ? 'border-lime-400/40 bg-lime-400/10' : ''
                } animate-slide-up`}
                style={{ animationDelay: `${visualIndex * 80}ms` }}
              >
                <span className="text-3xl">{row.lineup?.avatar ?? '🎮'}</span>
                <p className="mt-1 truncate text-center text-xs font-semibold">{row.lineup?.display_name}</p>
                <p className="font-display text-lime-300">{placeLabel}</p>
                <p className="text-[10px] text-white/45">+{row.points_awarded} pts</p>
              </div>
            );
          })}
        </div>
      )}

      {winners.length > 0 && (
        <div className="space-y-3">
          {winners.map((winner) => {
            const score = state.scores.find((s) => s.room_player_id === winner.room_player_id);
            const badges = allAchievements.get(winner.room_player_id) ?? [];
            return (
              <article key={winner.room_player_id} className="glass-strong rounded-3xl p-5">
                <div className="flex items-center gap-3">
                  <span className="flex h-14 w-14 items-center justify-center rounded-2xl border border-lime-400/30 bg-charcoal-850 text-3xl">
                    {winner.avatar}
                  </span>
                  <div className="min-w-0">
                    <p className="font-display text-xl uppercase">{winner.display_name}</p>
                    <p className="text-sm text-white/55">{winner.draft_title}</p>
                    <p className="mt-1 text-xs text-lime-300">
                      +{score?.points_awarded ?? 100} pts · {score?.vote_count ?? 0} votes
                    </p>
                  </div>
                </div>
                {badges.length > 0 && (
                  <div className="mt-3 flex flex-wrap gap-1.5">
                    {badges.slice(0, 3).map((b) => (
                      <span key={b.id} className="chip text-[10px]">
                        {b.emoji} {b.title}
                      </span>
                    ))}
                  </div>
                )}
                <ul className="mt-4 grid grid-cols-5 gap-2">
                  {winner.picks.map((pick) => (
                    <li key={pick.slot_index} className="rounded-xl border border-white/10 bg-white/[0.03] p-2 text-center">
                      <ItemImage name={pick.item_name} imageUrl={pick.image_url} size="sm" className="mx-auto" />
                      <p className="mt-1 line-clamp-2 text-[10px]">{pick.item_name}</p>
                    </li>
                  ))}
                </ul>
              </article>
            );
          })}
        </div>
      )}

      <section className="glass rounded-3xl p-4">
        <h3 className="font-display text-xs uppercase text-white/50">Vote totals</h3>
        <ul className="mt-3 space-y-2">
          {(state.voting.totals.length
            ? state.voting.totals
            : state.scores.map((s) => {
                const lineup = state.lineups.find((l) => l.room_player_id === s.room_player_id);
                return {
                  room_player_id: s.room_player_id,
                  display_name: lineup?.display_name ?? 'Player',
                  avatar: lineup?.avatar ?? '🎮',
                  vote_count: s.vote_count,
                };
              })
          ).map((row) => {
            const pct =
              totalVotesSubmitted > 0
                ? Math.round((row.vote_count / totalVotesSubmitted) * 100)
                : 0;
            return (
              <li
                key={row.room_player_id}
                className="flex items-center justify-between rounded-2xl border border-white/10 px-3 py-2"
              >
                <span className="flex items-center gap-2 text-sm">
                  <span>{row.avatar}</span>
                  {row.display_name}
                </span>
                <span className="font-display text-lime-300">
                  {row.vote_count}
                  <span className="ml-2 text-[10px] font-sans text-white/40">{pct}%</span>
                </span>
              </li>
            );
          })}
        </ul>
      </section>

      <section className="space-y-3">
        <h3 className="font-display text-xs uppercase text-white/50">Every squad</h3>
        <div className="grid gap-3 sm:grid-cols-2">
          {state.lineups.map((lineup) => {
            const spent = lineup.money_spent ?? lineup.picks.reduce((s, p) => s + p.price_paid, 0);
            return (
              <article key={lineup.room_player_id} className="rounded-2xl border border-white/10 bg-white/[0.03] p-3">
                <div className="flex items-center justify-between gap-2">
                  <p className="truncate font-display text-sm uppercase">
                    {lineup.avatar} {lineup.display_name}
                  </p>
                  <p className="text-[10px] text-white/45">
                    ${spent} spent · ${lineup.budget_remaining ?? Math.max(0, 20 - spent)} left
                  </p>
                </div>
                <ul className="mt-2 grid grid-cols-5 gap-1">
                  {lineup.picks.map((pick) => (
                    <li key={pick.slot_index} className="text-center">
                      <ItemImage name={pick.item_name} imageUrl={pick.image_url} size="sm" className="mx-auto" />
                      <p className="mt-0.5 line-clamp-2 text-[9px] text-white/60">{pick.item_name}</p>
                    </li>
                  ))}
                </ul>
              </article>
            );
          })}
        </div>
      </section>

      <div className="flex flex-wrap gap-2">
        {state.scores
          .filter((s) => s.meme_award)
          .map((s) => {
            const lineup = state.lineups.find((l) => l.room_player_id === s.room_player_id);
            return (
              <span key={s.room_player_id} className="chip">
                {lineup?.avatar} {s.meme_award}
              </span>
            );
          })}
      </div>

      {myAchievements.length > 0 && state.room.settings?.gameplay !== 'auction' && (
        <AchievementBadges achievements={myAchievements} title="Your aura this round" />
      )}
      <SessionLeaderboard rows={state.leaderboard} highlightId={primary?.room_player_id} />

      <p className="text-center text-xs text-white/45">
        Round {state.room.current_round} of {state.room.total_rounds}
      </p>

      {isHost ? (
        <button
          type="button"
          className="btn-primary touch-target w-full"
          disabled={busy}
          onClick={() => {
            playSfx('click');
            onNextRound();
          }}
        >
          {busy ? <Loader2 className="h-4 w-4 animate-spin" /> : null}
          Next round
        </button>
      ) : (
        <p className="text-center text-sm text-white/50">Waiting for host to start the next round…</p>
      )}
    </div>
  );
}
