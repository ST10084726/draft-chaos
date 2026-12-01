import { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import type { RealtimeChannel } from '@supabase/supabase-js';
import { getSupabase } from '@/lib/supabase';
import { useAuth } from '@/lib/auth';
import type { Room, RoomPlayer } from '@/lib/gameTypes';
import {
  getRoomLobby,
  heartbeat,
  markDisconnected,
  transferHostIfNeeded,
} from '@/lib/roomsApi';

const HEARTBEAT_MS = 12_000;
const HOST_CHECK_MS = 20_000;
/** Fallback when Realtime publication is missing or events are delayed. */
const LOBBY_POLL_MS = 3_000;

export function useRoomLobby(code: string | undefined) {
  const { user, ensureAnonymousSession } = useAuth();
  const [room, setRoom] = useState<Room | null>(null);
  const [players, setPlayers] = useState<RoomPlayer[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const channelRef = useRef<RealtimeChannel | null>(null);
  const roomIdRef = useRef<string | null>(null);

  const refresh = useCallback(async () => {
    if (!code) return;
    const lobby = await getRoomLobby(code);
    setRoom(lobby.room);
    setPlayers(lobby.players);
    roomIdRef.current = lobby.room.id;
    setError(null);
  }, [code]);

  useEffect(() => {
    let cancelled = false;
    let heartbeatTimer: number | undefined;
    let hostTimer: number | undefined;
    let pollTimer: number | undefined;

    const onUnload = () => {
      if (!roomIdRef.current) return;
      void markDisconnected(roomIdRef.current);
    };

    async function boot() {
      if (!code) {
        setLoading(false);
        setError('ROOM_NOT_FOUND');
        return;
      }
      setLoading(true);
      try {
        await ensureAnonymousSession();
        if (cancelled) return;
        await refresh();
        if (cancelled) return;

        const supabase = getSupabase();
        const roomId = roomIdRef.current;
        if (!roomId) throw new Error('ROOM_NOT_FOUND');

        if (channelRef.current) {
          await supabase.removeChannel(channelRef.current);
          channelRef.current = null;
        }

        const channel = supabase
          .channel(`room-lobby:${roomId}`)
          .on(
            'postgres_changes',
            { event: '*', schema: 'public', table: 'rooms', filter: `id=eq.${roomId}` },
            () => {
              void refresh();
            },
          )
          .on(
            'postgres_changes',
            { event: '*', schema: 'public', table: 'room_players', filter: `room_id=eq.${roomId}` },
            () => {
              void refresh();
            },
          )
          .subscribe();

        channelRef.current = channel;

        const pulse = async () => {
          if (!roomIdRef.current) return;
          try {
            await heartbeat(roomIdRef.current);
          } catch {
            // transient; next tick retries
          }
        };

        await pulse();
        heartbeatTimer = window.setInterval(() => void pulse(), HEARTBEAT_MS);
        hostTimer = window.setInterval(() => {
          if (!roomIdRef.current) return;
          void transferHostIfNeeded(roomIdRef.current).then((result) => {
            if (result.transferred) void refresh();
          });
        }, HOST_CHECK_MS);
        pollTimer = window.setInterval(() => {
          void refresh().catch(() => undefined);
        }, LOBBY_POLL_MS);

        window.addEventListener('pagehide', onUnload);
        setLoading(false);
      } catch (err) {
        if (!cancelled) {
          setError(err instanceof Error ? err.message : 'UNKNOWN');
          setLoading(false);
        }
      }
    }

    void boot();

    return () => {
      cancelled = true;
      if (heartbeatTimer) window.clearInterval(heartbeatTimer);
      if (hostTimer) window.clearInterval(hostTimer);
      if (pollTimer) window.clearInterval(pollTimer);
      window.removeEventListener('pagehide', onUnload);
      if (channelRef.current) {
        void getSupabase().removeChannel(channelRef.current);
        channelRef.current = null;
      }
      if (roomIdRef.current) {
        void markDisconnected(roomIdRef.current);
      }
    };
  }, [code, ensureAnonymousSession, refresh]);

  const me = useMemo(
    () => players.find((p) => p.user_id === user?.id) ?? null,
    [players, user?.id],
  );

  const activePlayers = useMemo(
    () => players.filter((p) => !p.is_removed && !p.intentionally_left),
    [players],
  );

  return {
    room,
    players: activePlayers,
    me,
    loading,
    error,
    refresh,
    setRoom,
    setPlayers,
  };
}
