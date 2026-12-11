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
  renderDraftRecapDetailed,
  shareOrDownloadBlob,
  type RecapFormat,
} from '@/lib/draftRecap';
import { createGameRecapShare } from '@/lib/recapApi';
import {
  competitionRanksByScore,
  formatPlacementLabel,
  sessionWinnerHeadline,
} from '@/lib/sessionRanking';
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
  const rankedLeaderboard = useMemo(() => competitionRanksByScore(state.leaderboard), [state.leaderboard]);
  const winnerHeadline = useMemo(() => sessionWinnerHeadline(rankedLeaderboard), [rankedLeaderboard]);
  const champions = rankedLeaderboard.filter((r) => r.rank === 1);
  const primary = champions[0];
  const myAchievements = useMemo(() => computeAchievements(state), [state]);
  const allAchievements = useMemo(() => computePlayerAchievements(state), [state]);
  const [meme] = useState(() =>
    forceMeme(
      champions.some((c) => c.room_player_id === state.me_room_player_id) ? 'session_win' : 'round_loss',
    ),
  );

  const recapPayload = useMemo(() => {
    const headline = sessionWinnerHeadline(rankedLeaderboard);
    let winner_heading: string | null = null;
    if (headline.kind === 'complete_draw') winner_heading = 'DRAW';
    else if (headline.kind === 'joint') {
      const n = champions.length;
      winner_heading = n === 2 ? 'TWO-WAY TIE' : n === 3 ? 'THREE-WAY TIE' : 'JOINT WINNERS';
    } else if (champions.length === 1) winner_heading = 'WINNER';

    return buildRecapPayloadFromPostDraft({
      lineups: state.lineups,
      scores: state.scores,
      result_payload: state.result_payload,
      round: state.round ?? undefined,
      category_name: state.category?.name ?? state.round?.selected_category_slug ?? 'Draft',
      winner_heading,
      placements: rankedLeaderboard.map((r) => ({
        room_player_id: r.room_player_id,
        rank: r.rank,
        placement_label:
          r.rank === 1 && headline.kind === 'joint'
            ? 'JOINT WINNER'
            : r.rank === 1
              ? 'WINNER'
              : formatPlacementLabel(r.rank),
      })),
    });
  }, [state, rankedLeaderboard, champions.length]);

  useEffect(() => {
    playSfx('win');
  }, []);

  const runExport = async (mode: 'all' | 'mine' | 'share' | 'link' | 'preview') => {
    if (sharing) return;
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
      setShareNote('Preparing recap…');
      setShareNote('Loading squad images…');
      const { blob, failedImages } = await renderDraftRecapDetailed(recapPayload, format, {
        onlyPlayerId: mode === 'mine' ? state.me_room_player_id : null,
      });
      setShareNote('Generating image…');
      const filename =
        mode === 'mine' ? `draft-chaos-my-squad-${format}.png` : `chaos-recap-${format}.png`;
      if (mode === 'preview') {
        if (previewUrl) URL.revokeObjectURL(previewUrl);
        setPreviewUrl(URL.createObjectURL(blob));
        setShareNote(
          failedImages.length
            ? `Preview ready — ${failedImages.length} image(s) used fallback art.`
            : 'Preview ready.',
        );
        return;
      }
      setShareNote('Downloading image…');
      if (mode === 'share') {
        const result = await shareOrDownloadBlob(
          blob,
          filename,
          'Draft Chaos — The Chaos Recap',
          `${recapPayload.category_name} · ${recapPayload.result_caption ?? ''}`.trim(),
        );
        setShareNote(
          result === 'shared'
            ? failedImages.length
              ? `Shared ( ${failedImages.length} image(s) used fallback).`
              : 'Shared Chaos Recap.'
            : failedImages.length
              ? `Downloaded — ${failedImages.length} image(s) used fallback.`
              : 'Downloaded Chaos Recap PNG.',
        );
      } else {
        await downloadBlob(blob, filename);
        setShareNote(
          failedImages.length
            ? `Saved PNG — ${failedImages.length} image(s) could not load fully.`
            : mode === 'mine'
              ? 'Saved your squad PNG.'
              : 'Saved The Chaos Recap PNG.',
        );
      }
    } catch (err) {
      const code = err instanceof Error ? err.message : 'UNKNOWN';
      if (import.meta.env.DEV) {
        console.error('[recap-export]', err);
      }
      if (code === 'NO_SQUADS') {
        setShareNote('Nothing to export yet — finish the round and try again.');
      } else if (code === 'BLOB_FAILED' || code === 'CANVAS_UNSUPPORTED') {
        setShareNote('Could not encode recap image — try another format or browser.');
      } else if (code === 'ROUND_MISSING') {
        setShareNote('Results link unavailable for this round.');
      } else {
        setShareNote('Could not export recap — retry in a moment.');
      }
    } finally {
      setSharing(false);
    }
  };

  const podium = rankedLeaderboard.slice(0, 3);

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

      {champions.length > 0 && (
        <article className="glass-strong rounded-3xl p-5 text-center">
          <p className="text-xs font-display uppercase text-grape-300">
            {winnerHeadline.kind === 'complete_draw'
              ? "It's a draw"
              : winnerHeadline.kind === 'joint'
                ? 'Joint winners'
                : 'Overall winner'}
          </p>
          <div className="mt-4 flex flex-wrap justify-center gap-4">
            {champions.map((champ) => {
              const lineup = state.lineups.find((l) => l.room_player_id === champ.room_player_id);
              return (
                <div key={champ.room_player_id} className="min-w-[10rem] max-w-[14rem]">
                  <p className="text-4xl">{champ.avatar}</p>
                  <p className="mt-2 font-display text-xl uppercase">{champ.display_name}</p>
                  <p className="mt-1 font-display text-lg text-lime-300">{champ.score} pts</p>
                  <p className="mt-1 text-xs text-white/50">
                    {champ.rounds_won} rounds won · {champ.votes_received} votes
                  </p>
                  {lineup && (
                    <ul className="mt-3 flex justify-center gap-1.5 overflow-x-auto">
                      {lineup.picks.map((pick) => (
                        <li key={pick.slot_index} className="w-14 shrink-0">
                          <ItemImage
                            itemId={pick.category_item_id}
                            name={pick.item_name}
                            imageUrl={pick.image_url}
                            imageVerified={pick.image_verified}
                            imageReviewStatus={pick.image_review_status}
                            categorySlug={state.round?.selected_category_slug}
                            size="sm"
                            className="mx-auto"
                          />
                        </li>
                      ))}
                    </ul>
                  )}
                </div>
              );
            })}
          </div>
          {primary && (allAchievements.get(primary.room_player_id) ?? []).length > 0 && (
            <div className="mt-3 flex flex-wrap justify-center gap-1.5">
              {(allAchievements.get(primary.room_player_id) ?? []).slice(0, 4).map((b) => (
                <span key={b.id} className="chip text-[10px]">
                  {b.emoji} {b.title}
                </span>
              ))}
            </div>
          )}
        </article>
      )}

      <SessionLeaderboard rows={rankedLeaderboard} highlightId={state.me_room_player_id} title="Final leaderboard" />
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
