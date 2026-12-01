import { useCallback, useEffect, useState } from 'react';
import type { Room, RoomPlayer } from '@/lib/gameTypes';
import { useRoundState } from '@/hooks/useRoundState';
import { usePostDraftState } from '@/hooks/usePostDraftState';
import { NominationPhase } from '@/components/game/NominationPhase';
import { WheelOfBrainrot } from '@/components/game/WheelOfBrainrot';
import { CategoryVotePhase } from '@/components/game/CategoryVotePhase';
import { CategoryReveal } from '@/components/game/CategoryReveal';
import { DraftBoard } from '@/components/game/DraftBoard';
import { DraftReveal } from '@/components/game/DraftReveal';
import { DraftVoting } from '@/components/game/DraftVoting';
import { RoundResults } from '@/components/game/RoundResults';
import { FinalResults } from '@/components/game/FinalResults';
import {
  beginDrafting,
  castCategoryVote,
  closeNominations,
  finalizeCategoryVotes,
  finalizeWheelReveal,
  nominateCategory,
  spinWheel,
} from '@/lib/roundApi';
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

interface Props {
  room: Room;
  players: RoomPlayer[];
  me: RoomPlayer;
  isHost: boolean;
  onRoomRefresh: () => Promise<void>;
}

export function GamePhaseRouter({ room, players, me, isHost, onRoomRefresh }: Props) {
  const { round, nominations, votes, loading, refresh } = useRoundState(room.id, room.status);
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

  // Auto-close nominations when timer expires
  useEffect(() => {
    if (!round || round.status !== 'nominating' || !round.nomination_ends_at) return;
    const ms = new Date(round.nomination_ends_at).getTime() - Date.now();
    if (ms > 0) {
      const id = window.setTimeout(() => {
        if (!isHost) return;
        void closeNominations(round.id).then(() => sync()).catch(() => undefined);
      }, ms + 50);
      return () => clearTimeout(id);
    }
    if (isHost) {
      void closeNominations(round.id).then(() => sync()).catch(() => undefined);
    }
  }, [round, isHost, sync]);

  // Auto-finalize category votes when timer expires
  useEffect(() => {
    if (!round || round.status !== 'category_vote' || !round.phase_ends_at) return;
    if (room.category_selection_mode === 'host_pick') return;
    const ms = new Date(round.phase_ends_at).getTime() - Date.now();
    const id = window.setTimeout(() => {
      if (!isHost) return;
      void finalizeCategoryVotes(round.id).then(() => sync()).catch(() => undefined);
    }, Math.max(0, ms) + 50);
    return () => clearTimeout(id);
  }, [round, isHost, room.category_selection_mode, sync]);

  // Ensure wheel reveal advances even if the animation callback misses.
  useEffect(() => {
    if (!round || round.status !== 'wheel' || !round.spin_started_at || !isHost) return;
    const roundId = round.id;
    const duration = round.spin_duration_ms ?? 6000;
    const due = new Date(round.spin_started_at).getTime() + duration + 800;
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

  // Reveal parade → voting (primitive deps so poll refresh does not reset the timer)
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
          Apply the Milestone 3 SQL migration (`20261127133000_category_selection_and_wheel.sql`) then start a new game.
        </p>
      </div>
    );
  }

  const friendly = error ? mapRoomError(error) : null;
  const postDraftReady = postDraft && !postLoading;

  return (
    <div className="space-y-4">
      {friendly && (
        <div className="rounded-2xl border border-danger-500/40 bg-danger-500/10 p-4">
          <p className="font-display text-xs uppercase text-danger-400">{friendly.title}</p>
          <p className="mt-1 text-sm text-white/60">{friendly.hint}</p>
        </div>
      )}

      {round?.status === 'nominating' && (
        <NominationPhase
          room={room}
          players={players}
          me={me}
          nominations={nominations}
          endsAt={round.nomination_ends_at}
          isHost={isHost}
          busy={busy}
          onNominate={(slug) => run(() => nominateCategory(round.id, slug))}
          onClose={() => run(() => closeNominations(round.id))}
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

      {round?.status === 'category_vote' && (
        <CategoryVotePhase
          room={room}
          round={round}
          players={players}
          me={me}
          votes={votes}
          isHost={isHost}
          busy={busy}
          onVote={(slug) => run(() => castCategoryVote(round.id, slug))}
          onFinalize={() => run(() => finalizeCategoryVotes(round.id))}
        />
      )}

      {round?.status === 'category_reveal' && (
        <CategoryReveal
          room={room}
          round={round}
          isHost={isHost}
          busy={busy}
          onBeginDraft={() => run(() => beginDrafting(round.id))}
        />
      )}

      {round?.status === 'drafting' && (
        <DraftBoard
          room={room}
          round={round}
          players={players}
          me={me}
          onRoomRefresh={onRoomRefresh}
        />
      )}

      {(round?.status === 'reveal' || room.status === 'reveal') && round?.status !== 'drafting' && (
        postDraftReady ? (
          <DraftReveal
            state={postDraft}
            isHost={isHost}
            busy={busy}
            onBeginVoting={() => run(() => beginDraftVoting(round!.id))}
          />
        ) : (
          <PhaseLoader label="Loading draft reveal…" />
        )
      )}

      {(round?.status === 'voting' || room.status === 'voting') && round?.status !== 'reveal' && (
        postDraftReady ? (
          <DraftVoting
            state={postDraft}
            isHost={isHost}
            busy={busy}
            onVote={(targetId) => run(() => castDraftVote(round!.id, targetId))}
            onFinalize={() => run(() => finalizeDraftVotes(round!.id))}
          />
        ) : (
          <PhaseLoader label="Loading voting…" />
        )
      )}

      {(room.status === 'round_results' || (round?.status === 'complete' && room.status !== 'finished')) && (
        postDraftReady ? (
          <RoundResults
            state={postDraft}
            isHost={isHost}
            busy={busy}
            onNextRound={() => run(() => startNextRound(room.id))}
          />
        ) : (
          <PhaseLoader label="Loading results…" />
        )
      )}

      {room.status === 'finished' && (
        postDraftReady ? (
          <FinalResults
            state={postDraft}
            isHost={isHost}
            busy={busy}
            onPlayAgain={() => run(() => playAgain(room.id))}
            onReturnLobby={() => run(() => returnToLobby(room.id))}
          />
        ) : (
          <PhaseLoader label="Loading final results…" />
        )
      )}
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
