import { useEffect, useMemo, useRef, useState } from 'react';
import { Loader2 } from 'lucide-react';
import type { Room, RoomPlayer } from '@/lib/gameTypes';
import { getStartHandshake, mapRoomError } from '@/lib/gameTypes';
import {
  ackGamePrepare,
  advanceGamePrepare,
  cancelGamePrepare,
} from '@/lib/roomsApi';
import { PLAYABLE_CATEGORY_LIBRARY } from '@/data/categories';

interface Props {
  room: Room;
  players: RoomPlayer[];
  me: RoomPlayer;
  isHost: boolean;
  onRoomRefresh: () => Promise<void>;
}

function remainingSeconds(iso: string | null | undefined): number | null {
  if (!iso) return null;
  const ms = new Date(iso).getTime() - Date.now();
  if (Number.isNaN(ms)) return null;
  return Math.max(0, Math.ceil(ms / 1000));
}

export function GameStartHandshake({ room, players, me, isHost, onRoomRefresh }: Props) {
  const handshake = getStartHandshake(room);
  const attemptId = room.start_attempt_id ?? handshake?.attempt_id ?? null;
  const phase = handshake?.phase ?? 'loading';
  const [localError, setLocalError] = useState<string | null>(null);
  const [countdownLeft, setCountdownLeft] = useState<number | null>(
    remainingSeconds(handshake?.countdown_ends_at),
  );
  const ackSentFor = useRef<string | null>(null);
  const advancing = useRef(false);

  const rosterIds = useMemo(
    () => new Set((handshake?.roster_user_ids ?? []).map(String)),
    [handshake?.roster_user_ids],
  );

  const rosterPlayers = useMemo(
    () => players.filter((p) => rosterIds.size === 0 || rosterIds.has(p.user_id)),
    [players, rosterIds],
  );

  const preparedCount = rosterPlayers.filter(
    (p) => p.is_connected && p.prepared_attempt_id && attemptId && p.prepared_attempt_id === attemptId,
  ).length;

  // Warm lightweight game data, then ack this attempt.
  useEffect(() => {
    if (!attemptId || room.status !== 'preparing') return;
    if (ackSentFor.current === attemptId) return;

    let cancelled = false;
    const run = async () => {
      try {
        // Touch category library so clients have playable catalog in memory.
        void PLAYABLE_CATEGORY_LIBRARY.length;
        // Yield a paint so "Preparing Battle" is visible before ack.
        await new Promise((r) => window.setTimeout(r, 120));
        if (cancelled) return;
        const result = await ackGamePrepare(room.id, attemptId);
        if (cancelled) return;
        if (!result.stale) {
          ackSentFor.current = attemptId;
        }
        await onRoomRefresh();
      } catch (err) {
        if (!cancelled) {
          setLocalError(err instanceof Error ? err.message : 'UNKNOWN');
        }
      }
    };
    void run();
    return () => {
      cancelled = true;
    };
  }, [attemptId, room.id, room.status, onRoomRefresh]);

  // Poll advance until countdown commit or cancel.
  useEffect(() => {
    if (room.status !== 'preparing') return;
    let cancelled = false;

    const tick = async () => {
      if (cancelled || advancing.current) return;
      advancing.current = true;
      try {
        const result = await advanceGamePrepare(room.id);
        if (cancelled) return;
        if (result.cancelled && result.fail_reason) {
          setLocalError(result.fail_reason);
        }
        await onRoomRefresh();
      } catch (err) {
        if (!cancelled) {
          setLocalError(err instanceof Error ? err.message : 'UNKNOWN');
        }
      } finally {
        advancing.current = false;
      }
    };

    void tick();
    const timer = window.setInterval(() => void tick(), 900);
    return () => {
      cancelled = true;
      window.clearInterval(timer);
    };
  }, [room.id, room.status, onRoomRefresh]);

  useEffect(() => {
    if (phase !== 'countdown') {
      setCountdownLeft(remainingSeconds(handshake?.countdown_ends_at));
      return;
    }
    const update = () => setCountdownLeft(remainingSeconds(handshake?.countdown_ends_at));
    update();
    const timer = window.setInterval(update, 200);
    return () => window.clearInterval(timer);
  }, [phase, handshake?.countdown_ends_at]);

  const onCancel = async () => {
    try {
      await cancelGamePrepare(room.id, 'HOST_CANCELLED');
      await onRoomRefresh();
    } catch (err) {
      setLocalError(err instanceof Error ? err.message : 'UNKNOWN');
    }
  };

  const friendly = localError ? mapRoomError(localError) : null;
  const prepareLeft = remainingSeconds(handshake?.prepare_expires_at);

  return (
    <div className="mx-auto flex min-h-[50vh] max-w-lg flex-col items-center justify-center px-4 py-10 text-center animate-slide-up">
      {phase === 'countdown' ? (
        <>
          <p className="font-display text-sm uppercase tracking-[0.2em] text-lime-300/80">Battle locked</p>
          <p className="mt-4 font-display text-7xl tabular-nums text-white">{countdownLeft ?? 3}</p>
          <p className="mt-3 text-white/55">Starting together…</p>
        </>
      ) : (
        <>
          <Loader2 className="h-10 w-10 animate-spin text-lime-300" />
          <p className="mt-5 font-display text-2xl uppercase text-white">Preparing Battle</p>
          <p className="mt-2 text-sm text-white/55">
            Loading auction data · {preparedCount}/{rosterPlayers.length || '…'} ready
          </p>
          {prepareLeft != null && (
            <p className="mt-1 text-xs text-white/35">Timeout in {prepareLeft}s</p>
          )}
        </>
      )}

      <ul className="mt-8 w-full space-y-2 text-left">
        {rosterPlayers.map((p) => {
          const prepared =
            Boolean(attemptId) && p.prepared_attempt_id === attemptId && p.is_connected;
          return (
            <li
              key={p.id}
              className="flex items-center justify-between rounded-xl border border-white/10 bg-white/5 px-3 py-2"
            >
              <span className="flex items-center gap-2 text-sm text-white/85">
                <span className="text-lg" aria-hidden>
                  {p.avatar}
                </span>
                {p.display_name}
                {p.user_id === me.user_id ? (
                  <span className="text-xs text-white/35">(you)</span>
                ) : null}
              </span>
              <span
                className={`text-xs uppercase tracking-wide ${
                  !p.is_connected
                    ? 'text-danger-400'
                    : prepared
                      ? 'text-lime-300'
                      : 'text-warning-400'
                }`}
              >
                {!p.is_connected ? 'Disconnected' : prepared ? 'Loaded' : 'Loading…'}
              </span>
            </li>
          );
        })}
      </ul>

      {friendly && (
        <div className="mt-6 rounded-xl border border-danger-400/30 bg-danger-400/10 px-4 py-3 text-sm">
          <p className="font-medium text-danger-300">{friendly.title}</p>
          <p className="mt-1 text-white/55">{friendly.hint}</p>
        </div>
      )}

      {isHost && phase !== 'countdown' && (
        <button type="button" className="btn-secondary mt-8" onClick={() => void onCancel()}>
          Cancel start
        </button>
      )}
    </div>
  );
}
