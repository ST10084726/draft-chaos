import { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import {
  clearScope,
  createNotification,
  primaryNotification,
  pruneExpired,
  upsertNotification,
  type GameNotification,
  type NotificationType,
} from '@/lib/notificationManager';

export function useGameNotifications(options: {
  roomId?: string | null;
  roundId?: string | null;
  auctionId?: string | null;
}) {
  const [list, setList] = useState<GameNotification[]>([]);
  const seenKeys = useRef(new Set<string>());

  // Prune on a short tick so expirations clear without remount
  useEffect(() => {
    const id = window.setInterval(() => {
      setList((prev) => pruneExpired(prev));
    }, 200);
    return () => clearInterval(id);
  }, []);

  // Clear auction-scoped toasts when the auction item changes
  useEffect(() => {
    setList((prev) => {
      const next = clearScope(prev, {
        auctionId: options.auctionId,
        roundId: options.roundId,
      });
      // When auction changes, drop previous auction-bound messages entirely
      return next.filter((n) => !n.auctionId || n.auctionId === options.auctionId);
    });
  }, [options.auctionId, options.roundId]);

  const push = useCallback(
    (type: NotificationType, message: string, eventKey?: string | null, ttlMs?: number) => {
      if (eventKey) {
        if (seenKeys.current.has(eventKey)) return;
        seenKeys.current.add(eventKey);
        if (seenKeys.current.size > 200) {
          seenKeys.current = new Set([...seenKeys.current].slice(-100));
        }
      }
      const note = createNotification({
        type,
        message,
        eventKey,
        ttlMs,
        roomId: options.roomId,
        roundId: options.roundId,
        auctionId: options.auctionId,
      });
      setList((prev) => upsertNotification(prev, note));
    },
    [options.roomId, options.roundId, options.auctionId],
  );

  const clearAll = useCallback(() => setList([]), []);

  const primary = useMemo(() => primaryNotification(list), [list]);

  return { primary, push, clearAll, list };
}
