import { useEffect, useMemo, useState } from 'react';
import type { PostDraftState } from '@/lib/gameTypes';
import { ItemImage } from '@/components/ItemImage';
import { ConfettiBurst } from '@/components/game/ConfettiBurst';
import { SessionLeaderboard } from '@/components/game/SessionLeaderboard';
import { AchievementBadges } from '@/components/game/AchievementBadges';
import { MemeToast } from '@/components/game/MemeToast';
import { computeAchievements, computePlayerAchievements } from '@/lib/achievements';
import { forceMeme } from '@/lib/memeReactions';
import { shareResultsCard } from '@/lib/shareResults';
import { playSfx } from '@/lib/sfx';
import { Loader2, Share2, RotateCcw, Home, Trophy } from 'lucide-react';

interface Props {
  state: PostDraftState;
  isHost: boolean;
  busy: boolean;
  onPlayAgain: () => void;
  onReturnLobby: () => void;
}

export function FinalResults({ state, isHost, busy, onPlayAgain, onReturnLobby }: Props) {
  const [sharing, setSharing] = useState(false);
  const [shareNote, setShareNote] = useState<string | null>(null);
  const top = state.leaderboard[0];
  const winnerLineup = state.lineups.find((l) => l.room_player_id === top?.room_player_id);
  const myAchievements = useMemo(() => computeAchievements(state), [state]);
  const allAchievements = useMemo(() => computePlayerAchievements(state), [state]);
  const [meme] = useState(() =>
    forceMeme(top?.room_player_id === state.me_room_player_id ? 'session_win' : 'round_loss'),
  );

  useEffect(() => {
    playSfx('win');
  }, []);

  const onShare = async () => {
    setSharing(true);
    setShareNote(null);
    playSfx('click');
    try {
      const mode = await shareResultsCard(state);
      setShareNote(mode === 'shared' ? 'Shared.' : 'Downloaded results card.');
    } catch {
      setShareNote('Could not share — try again.');
    } finally {
      setSharing(false);
    }
  };

  const podium = state.leaderboard.slice(0, 3);

  return (
    <div className="relative mx-auto max-w-3xl space-y-5 overflow-hidden animate-slide-up">
      <ConfettiBurst />
      <MemeToast message={meme} />

      <div className="text-center">
        <div className="mx-auto mb-3 flex h-16 w-16 items-center justify-center rounded-full border border-lime-400/40 bg-lime-400/15 text-lime-300 animate-trophy-bounce">
          <Trophy className="h-8 w-8" />
        </div>
        <p className="font-display text-3xl uppercase text-lime-300 sm:text-5xl">Final Showdown</p>
        <p className="mt-2 text-sm text-white/60">Everyone&apos;s squads are locked. Vote decided the winner — not leftover cash.</p>
      </div>

      {podium.length > 0 && (
        <div className="mx-auto grid max-w-lg grid-cols-3 items-end gap-2">
          {[podium[1], podium[0], podium[2]].map((row, visualIndex) => {
            if (!row) return <div key={visualIndex} />;
            const heights = ['min-h-[7.5rem]', 'min-h-[10rem]', 'min-h-[6.5rem]'];
            return (
              <div
                key={row.room_player_id}
                className={`podium-step ${heights[visualIndex]} ${
                  visualIndex === 1 ? 'border-lime-400/40 bg-lime-400/10' : ''
                }`}
              >
                <span className="text-3xl">{row.avatar}</span>
                <p className="mt-1 truncate text-center text-xs font-semibold">{row.display_name}</p>
                <p className="font-display text-lime-300">{row.score}</p>
              </div>
            );
          })}
        </div>
      )}

      {top && (
        <article className="glass-strong rounded-3xl p-5 text-center">
          <p className="text-xs font-display uppercase text-grape-300">Overall winner</p>
          <p className="mt-2 text-4xl">{top.avatar}</p>
          <p className="mt-2 font-display text-2xl uppercase">{top.display_name}</p>
          <p className="mt-1 font-display text-xl text-lime-300">{top.score} pts</p>
          <p className="mt-1 text-xs text-white/50">
            {top.rounds_won} rounds won · {top.votes_received} votes received
          </p>
          {(allAchievements.get(top.room_player_id) ?? []).length > 0 && (
            <div className="mt-3 flex flex-wrap justify-center gap-1.5">
              {(allAchievements.get(top.room_player_id) ?? []).slice(0, 4).map((b) => (
                <span key={b.id} className="chip text-[10px]">
                  {b.emoji} {b.title}
                </span>
              ))}
            </div>
          )}
          {winnerLineup && (
            <div className="mt-4">
              <p className="text-xs text-white/45">Latest draft vibe</p>
              <p className="text-sm text-grape-300">{winnerLineup.draft_title}</p>
              <ul className="mt-3 flex justify-center gap-2 overflow-x-auto">
                {winnerLineup.picks.map((pick) => (
                  <li key={pick.slot_index} className="w-16 shrink-0">
                    <ItemImage name={pick.item_name} imageUrl={pick.image_url} size="sm" className="mx-auto" />
                    <p className="mt-1 line-clamp-2 text-[9px] text-white/60">{pick.item_name}</p>
                  </li>
                ))}
              </ul>
            </div>
          )}
        </article>
      )}

      <SessionLeaderboard rows={state.leaderboard} highlightId={top?.room_player_id} title="Final leaderboard" />
      <AchievementBadges achievements={myAchievements} title="Your session aura" />

      <section className="glass rounded-3xl p-4">
        <h3 className="font-display text-xs uppercase text-white/50">Round winners</h3>
        <ul className="mt-3 space-y-2">
          {state.round_history.map((entry) => {
            const winners = entry.scores.filter((s) => s.is_winner);
            return (
              <li key={entry.round_number} className="rounded-2xl border border-white/10 px-3 py-2 text-sm">
                <span className="text-white/45">R{entry.round_number}</span>{' '}
                <span className="text-white/70">{entry.category_slug ?? 'category'}</span>
                <span className="mt-1 block text-lime-300">
                  {winners.map((w) => `${w.avatar} ${w.display_name}`).join(' · ') || 'Draw / unresolved'}
                </span>
              </li>
            );
          })}
        </ul>
      </section>

      <div className="grid gap-2 sm:grid-cols-3">
        <button type="button" className="btn-secondary touch-target" disabled={sharing} onClick={() => void onShare()}>
          {sharing ? <Loader2 className="h-4 w-4 animate-spin" /> : <Share2 className="h-4 w-4" />}
          Share results
        </button>
        {isHost ? (
          <>
            <button
              type="button"
              className="btn-primary touch-target"
              disabled={busy}
              onClick={() => {
                playSfx('click');
                onPlayAgain();
              }}
            >
              {busy ? <Loader2 className="h-4 w-4 animate-spin" /> : <RotateCcw className="h-4 w-4" />}
              Run It Back
            </button>
            <button
              type="button"
              className="btn-secondary touch-target"
              disabled={busy}
              onClick={() => {
                playSfx('click');
                onReturnLobby();
              }}
            >
              <Home className="h-4 w-4" />
              Return to Lobby
            </button>
          </>
        ) : (
          <p className="sm:col-span-2 self-center text-center text-sm text-white/50">
            Waiting for host to reset or return to lobby…
          </p>
        )}
      </div>
      {shareNote && <p className="text-center text-xs text-white/50">{shareNote}</p>}
    </div>
  );
}
