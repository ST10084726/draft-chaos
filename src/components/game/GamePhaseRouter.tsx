import { useCallback, useEffect, useState } from 'react';
import type { Room, RoomPlayer } from '@/lib/gameTypes';
import { useRoundState } from '@/hooks/useRoundState';
import { usePostDraftState } from '@/hooks/usePostDraftState';
import { HostCategoryStart } from '@/components/game/HostCategoryStart';
import { WheelOfBrainrot } from '@/components/game/WheelOfBrainrot';
import { AuctionBoard } from '@/components/game/AuctionBoard';
import { DraftReveal } from '@/components/game/DraftReveal';
import { DraftVoting } from '@/components/game/DraftVoting';
import { RoundResults } from '@/components/game/RoundResults';
import { FinalResults } from '@/components/game/FinalResults';
import { finalizeWheelReveal, spinWheel } from '@/lib/roundApi';
import { beginAuctionWheel, lockCategoryForAuction } from '@/lib/auctionApi';
import {
  beginDraftVoting,
  castDraftVote,
  finalizeDraftVotes,
  playAgain,
  returnToLobby,
  startNextRound,
  tryAdvanceRevealToVoting,
} from '@/lib/resultsApi';
import { mapRoomError } from '@/lib/gameTypes';
import { Loader2 } from 'lucide-react';
import { useRoomPresence } from '@/hooks/useRoomPresence';

interface Props {
  room: Room;
  players: RoomPlayer[];
  me: RoomPlayer;
  isHost: boolean;
  onRoomRefresh: () => Promise<void>;
}

export function GamePhaseRouter({ room, players, me, isHost, onRoomRefresh }: Props) {
  const inGameplay =
    room.status === 'auctioning' ||
    room.status === 'reveal' ||
    room.status === 'voting' ||
    room.status === 'wheel' ||
    room.status === 'category_select' ||
    room.status === 'category_vote' ||
    room.status === 'category_reveal' ||
    room.status === 'drafting';
  useRoomPresence(room.id, inGameplay);

  const { round, loading, refresh } = useRoundState(room.id, room.status);
  const {
    state: postDraft,
    loading: postLoading,
    refresh: refreshPostDraft,
  } = usePostDraftState(room.id, room.status);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const sync = useCallback(async () => {
    await refresh();
    await refreshPostDraft();
    await onRoomRefresh();
  }, [refresh, refreshPostDraft, onRoomRefresh]);

  // Auto-spin once when host enters wheel (no extra Continue click)
  useEffect(() => {
    if (!round || round.status !== 'wheel' || round.spin_started_at || !isHost || busy) return;
    const roundId = round.id;
    const timer = window.setTimeout(() => {
      void spinWheel(roundId)
        .then(() => sync())
        .catch(() => undefined);
    }, 400);
    return () => window.clearTimeout(timer);
    // eslint-disable-next-line react-hooks/exhaustive-deps -- primitive deps
  }, [round?.id, round?.status, round?.spin_started_at, isHost, busy, sync]);

  // Ensure wheel reveal advances even if the animation callback misses.
  useEffect(() => {
    if (!round || round.status !== 'wheel' || !round.spin_started_at || !isHost) return;
    const roundId = round.id;
    const duration = round.spin_duration_ms ?? 4000;
    const due = new Date(round.spin_started_at).getTime() + duration + 600;
    const delay = Math.max(0, due - Date.now());
    let cancelled = false;
    let tries = 0;
    let timer = window.setTimeout(function attempt() {
      if (cancelled) return;
      tries += 1;
      void finalizeWheelReveal(roundId)
        .then(() => sync())
        .catch(() => {
          if (!cancelled && tries < 8) {
            timer = window.setTimeout(attempt, 1000);
          }
        });
    }, delay);
    return () => {
      cancelled = true;
      window.clearTimeout(timer);
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps -- primitive deps avoid poll resets
  }, [
    round?.id,
    round?.status,
    round?.spin_started_at,
    round?.spin_duration_ms,
    isHost,
    sync,
  ]);

  // Reveal parade → voting
  useEffect(() => {
    if (!round || round.status !== 'reveal' || !round.phase_ends_at) return;
    const roundId = round.id;
    const ms = new Date(round.phase_ends_at).getTime() - Date.now();
    const id = window.setTimeout(() => {
      void tryAdvanceRevealToVoting(roundId)
        .then(() => sync())
        .catch(() => undefined);
    }, Math.max(0, ms) + 80);
    return () => clearTimeout(id);
    // eslint-disable-next-line react-hooks/exhaustive-deps -- intentional primitive deps
  }, [round?.id, round?.status, round?.phase_ends_at, sync]);

  // Voting deadline → finalize
  useEffect(() => {
    if (!round || round.status !== 'voting' || !round.phase_ends_at) return;
    const roundId = round.id;
    const ms = new Date(round.phase_ends_at).getTime() - Date.now();
    const id = window.setTimeout(() => {
      void finalizeDraftVotes(roundId)
        .then(() => sync())
        .catch(() => undefined);
    }, Math.max(0, ms) + 80);
    return () => clearTimeout(id);
    // eslint-disable-next-line react-hooks/exhaustive-deps -- intentional primitive deps
  }, [round?.id, round?.status, round?.phase_ends_at, sync]);

  const run = async (fn: () => Promise<unknown>) => {
    setBusy(true);
    setError(null);
    try {
      await fn();
      await sync();
    } catch (err) {
      setError(err instanceof Error ? err.message : 'UNKNOWN');
    } finally {
      setBusy(false);
    }
  };

  if (loading && !round && room.status !== 'finished') {
    return (
      <div className="py-16 text-center">
        <Loader2 className="mx-auto h-8 w-8 animate-spin text-lime-300" />
        <p className="mt-3 text-white/50">Loading round state…</p>
      </div>
    );
  }

  if (!round && room.status !== 'finished') {
    return (
      <div className="glass rounded-3xl p-6 text-center">
        <p className="font-display uppercase text-warning-400">Round not ready</p>
        <p className="mt-2 text-sm text-white/60">
          Apply the live auction SQL (`scripts/SETUP_LIVE_AUCTION.sql`) then start a new game.
        </p>
      </div>
    );
  }

  const friendly = error ? mapRoomError(error) : null;
  const postDraftReady = postDraft && !postLoading;

  const inLiveAuction = round?.status === 'auctioning' || room.status === 'auctioning';

  return (
    <div className={inLiveAuction ? 'max-lg:flex max-lg:min-h-0 max-lg:flex-1 max-lg:flex-col' : 'space-y-4'}>
      {friendly && (
        <div className="rounded-2xl border border-danger-500/40 bg-danger-500/10 p-4">
          <p className="font-display text-xs uppercase text-danger-400">{friendly.title}</p>
          <p className="mt-1 text-sm text-white/60">{friendly.hint}</p>
        </div>
      )}

      {(round?.status === 'category_select' || room.status === 'category_select') && round && (
        <HostCategoryStart
          room={room}
          round={round}
          isHost={isHost}
          busy={busy}
          onPick={(slug) => run(() => lockCategoryForAuction(round.id, slug))}
          onWheel={() => run(() => beginAuctionWheel(round.id))}
        />
      )}

      {round?.status === 'wheel' && (
        <WheelOfBrainrot
          round={round}
          isHost={isHost}
          busy={busy}
          onSpin={() => run(() => spinWheel(round.id))}
          onFinalize={() => run(() => finalizeWheelReveal(round.id))}
        />
      )}

      {(round?.status === 'auctioning' || room.status === 'auctioning') && round && (
        <AuctionBoard
          room={room}
          round={round}
          players={players}
          me={me}
          onRoomRefresh={onRoomRefresh}
        />
      )}

      {/* Brief category_reveal should already transition via lock RPC; show loader if stuck */}
      {round?.status === 'category_reveal' && room.status !== 'auctioning' && (
        <div className="py-12 text-center">
          <Loader2 className="mx-auto h-7 w-7 animate-spin text-lime-300" />
          <p className="mt-3 text-sm text-white/50">Opening the auction floor…</p>
        </div>
      )}

      {(round?.status === 'reveal' || room.status === 'reveal') &&
        round?.status !== 'auctioning' &&
        (postDraftReady ? (
          <DraftReveal
            state={postDraft}
            isHost={isHost}
            busy={busy}
            onBeginVoting={() => run(() => beginDraftVoting(round!.id))}
          />
        ) : (
          <PhaseLoader label="Loading lineup reveal…" />
        ))}

      {(round?.status === 'voting' || room.status === 'voting') &&
        round?.status !== 'reveal' &&
        (postDraftReady ? (
          <DraftVoting
            state={postDraft}
            isHost={isHost}
            busy={busy}
            onVote={(targetId) => run(() => castDraftVote(round!.id, targetId))}
            onFinalize={() => run(() => finalizeDraftVotes(round!.id))}
          />
        ) : (
          <PhaseLoader label="Loading voting…" />
        ))}

      {(room.status === 'round_results' ||
        (round?.status === 'complete' && room.status !== 'finished')) &&
        (postDraftReady ? (
          <RoundResults
            state={postDraft}
            isHost={isHost}
            busy={busy}
            onNextRound={() => run(() => startNextRound(room.id))}
          />
        ) : (
          <PhaseLoader label="Loading results…" />
        ))}

      {room.status === 'finished' &&
        (postDraftReady ? (
          <FinalResults
            state={postDraft}
            isHost={isHost}
            busy={busy}
            onPlayAgain={() => run(() => playAgain(room.id))}
            onReturnLobby={() => run(() => returnToLobby(room.id))}
          />
        ) : (
          <PhaseLoader label="Loading final results…" />
        ))}
    </div>
  );
}

function PhaseLoader({ label }: { label: string }) {
  return (
    <div className="py-12 text-center">
      <Loader2 className="mx-auto h-7 w-7 animate-spin text-lime-300" />
      <p className="mt-3 text-sm text-white/50">{label}</p>
    </div>
  );
}
