import { useEffect, useRef } from 'react';
import { heartbeat, markDisconnected, transferHostIfNeeded } from '@/lib/roomsApi';

/** Heartbeat + disconnect signalling for lobby and live gameplay (mobile-safe). */
const HEARTBEAT_MS = 10_000;
const HOST_CHECK_MS = 20_000;

export function useRoomPresence(roomId: string | undefined, enabled: boolean) {
  const roomIdRef = useRef(roomId);
  roomIdRef.current = roomId;

  useEffect(() => {
    if (!enabled || !roomId) return;

    const onUnload = () => {
      if (roomIdRef.current) void markDisconnected(roomIdRef.current);
    };
    const onVisible = () => {
      if (document.visibilityState === 'visible' && roomIdRef.current) {
        void heartbeat(roomIdRef.current);
      }
    };

    window.addEventListener('pagehide', onUnload);
    document.addEventListener('visibilitychange', onVisible);

    const pulse = async () => {
      if (!roomIdRef.current) return;
      try {
        await heartbeat(roomIdRef.current);
      } catch {
        /* offline — next tick retries */
      }
    };

    void pulse();
    const heartbeatTimer = window.setInterval(() => void pulse(), HEARTBEAT_MS);
    const hostTimer = window.setInterval(() => {
      if (roomIdRef.current) void transferHostIfNeeded(roomIdRef.current);
    }, HOST_CHECK_MS);

    return () => {
      window.removeEventListener('pagehide', onUnload);
      document.removeEventListener('visibilitychange', onVisible);
      window.clearInterval(heartbeatTimer);
      window.clearInterval(hostTimer);
      if (roomIdRef.current) void markDisconnected(roomIdRef.current);
    };
  }, [roomId, enabled]);
}