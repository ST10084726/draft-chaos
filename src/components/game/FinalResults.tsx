import { useEffect, useMemo, useState } from 'react';
import type { PostDraftState } from '@/lib/gameTypes';
import { ItemImage } from '@/components/ItemImage';
import { ConfettiBurst } from '@/components/game/ConfettiBurst';
import { SessionLeaderboard } from '@/components/game/SessionLeaderboard';
import { AchievementBadges } from '@/components/game/AchievementBadges';
import { MemeToast } from '@/components/game/MemeToast';
import { computeAchievements, computePlayerAchievements } from '@/lib/achievements';
import { forceMeme } from '@/lib/memeReactions';
import {
  buildRecapPayloadFromPostDraft,
  downloadBlob,
  renderDraftRecap,
  shareOrDownloadBlob,
  type RecapFormat,
} from '@/lib/draftRecap';
import { createGameRecapShare } from '@/lib/recapApi';
import { formatAcquisitionPrice } from '@/lib/acquisitionPrice';
import { playSfx } from '@/lib/sfx';
import { Loader2, Share2, RotateCcw, Home, Trophy, Download, Link2, User } from 'lucide-react';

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
  const [format, setFormat] = useState<RecapFormat>('portrait');
  const [previewUrl, setPreviewUrl] = useState<string | null>(null);
  const top = state.leaderboard[0];
  const winnerLineup = state.lineups.find((l) => l.room_player_id === top?.room_player_id);
  const myAchievements = useMemo(() => computeAchievements(state), [state]);
  const allAchievements = useMemo(() => computePlayerAchievements(state), [state]);
  const [meme] = useState(() =>
    forceMeme(top?.room_player_id === state.me_room_player_id ? 'session_win' : 'round_loss'),
  );

  const recapPayload = useMemo(
    () =>
      buildRecapPayloadFromPostDraft({
        lineups: state.lineups,
        scores: state.scores,
        result_payload: state.result_payload,
        round: state.round ?? undefined,
        category_name: state.category?.name ?? state.round?.selected_category_slug ?? 'Draft',
      }),
    [state],
  );

  useEffect(() => {
    playSfx('win');
  }, []);

  const runExport = async (mode: 'all' | 'mine' | 'share' | 'link' | 'preview') => {
    setSharing(true);
    setShareNote(null);
    playSfx('click');
    try {
      if (mode === 'link') {
        if (!state.round?.id) throw new Error('ROUND_MISSING');
        const created = await createGameRecapShare(state.round.id, recapPayload);
        const url = `${window.location.origin}${created.path}`;
        await navigator.clipboard.writeText(url);
        setShareNote('Results link copied.');
        return;
      }
      const blob = await renderDraftRecap(recapPayload, format, {
        onlyPlayerId: mode === 'mine' ? state.me_room_player_id : null,
      });
      const filename =
        mode === 'mine' ? `draft-chaos-my-squad-${format}.png` : `chaos-recap-${format}.png`;
      if (mode === 'preview') {
        if (previewUrl) URL.revokeObjectURL(previewUrl);
        setPreviewUrl(URL.createObjectURL(blob));
        setShareNote('Preview ready.');
        return;
      }
      if (mode === 'share') {
        const result = await shareOrDownloadBlob(
          blob,
          filename,
          'Draft Chaos — The Chaos Recap',
          `${recapPayload.category_name} · ${recapPayload.result_caption ?? ''}`.trim(),
        );
        setShareNote(result === 'shared' ? 'Shared Chaos Recap.' : 'Downloaded Chaos Recap PNG.');
      } else {
        await downloadBlob(blob, filename);
        setShareNote(mode === 'mine' ? 'Saved your squad PNG.' : 'Saved The Chaos Recap PNG.');
      }
    } catch {
      setShareNote('Could not export — wait for images and try again.');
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
        <p className="mt-2 text-sm text-white/60">
          Everyone&apos;s squads are locked. Vote decided the winner — not leftover cash.
        </p>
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
                    <ItemImage
                      name={pick.item_name}
                      imageUrl={pick.image_url}
                      categorySlug={state.round?.selected_category_slug}
                      size="sm"
                      className="mx-auto"
                    />
                    <p className="mt-1 line-clamp-2 text-[9px] text-white/60">{pick.item_name}</p>
                    <p className="text-[9px] text-lime-300">
                      {formatAcquisitionPrice(pick.price_paid, pick.is_auto_filled ? 'free_autofill' : 'purchased')}
                    </p>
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
        <div className="flex flex-wrap items-center justify-between gap-2">
          <h3 className="font-display text-xs uppercase text-[#B9F52C]">The Chaos Recap</h3>
          <select
            className="rounded-lg border border-white/10 bg-black/40 px-2 py-1 text-xs"
            value={format}
            onChange={(e) => setFormat(e.target.value as RecapFormat)}
          >
            <option value="portrait">Portrait 1080×1350</option>
            <option value="landscape">Landscape 1920×1080</option>
            <option value="story">Story 1080×1920</option>
          </select>
        </div>
        <div className="mt-3 grid gap-2 sm:grid-cols-2">
          <button type="button" className="btn-secondary touch-target" disabled={sharing} onClick={() => void runExport('preview')}>
            {sharing ? <Loader2 className="h-4 w-4 animate-spin" /> : <User className="h-4 w-4" />}
            Preview Recap
          </button>
          <button type="button" className="btn-primary touch-target" disabled={sharing} onClick={() => void runExport('all')}>
            {sharing ? <Loader2 className="h-4 w-4 animate-spin" /> : <Download className="h-4 w-4" />}
            Save Image
          </button>
          <button type="button" className="btn-secondary touch-target" disabled={sharing} onClick={() => void runExport('share')}>
            <Share2 className="h-4 w-4" />
            Share Image
          </button>
          <button type="button" className="btn-secondary touch-target" disabled={sharing} onClick={() => void runExport('link')}>
            <Link2 className="h-4 w-4" />
            Copy Results Link
          </button>
        </div>
        {previewUrl && (
          <img
            src={previewUrl}
            alt="Chaos Recap preview"
            className="mt-3 max-h-80 w-full rounded-xl border border-white/10 object-contain"
          />
        )}
        {shareNote && <p className="mt-2 text-center text-xs text-white/50">{shareNote}</p>}
      </section>

      <div className="grid gap-2 sm:grid-cols-2">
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
    </div>
  );
}
