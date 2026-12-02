import { useCallback, useEffect, useRef, useState } from 'react';
import { getSupabase } from '@/lib/supabase';
import type { AuctionStatePayload } from '@/lib/gameTypes';
import { estimateClockOffsetMs, remainingMs, shouldAcceptAuctionState } from '@/lib/auctionClock';
import {
  finalizeAuction,
  getAuctionState,
  giveAuction,
  placeAuctionBid,
  passAuction,
} from '@/lib/auctionApi';

export function useAuctionState(roundId: string | undefined, enabled: boolean) {
  const [state, setState] = useState<AuctionStatePayload | null>(null);
  const [clockOffsetMs, setClockOffsetMs] = useState(0);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [pending, setPending] = useState(false);
  const channelRef = useRef<ReturnType<ReturnType<typeof getSupabase>['channel']> | null>(null);
  const pendingRef = useRef(false);
  const finalizeLock = useRef(false);
  const stateRef = useRef<AuctionStatePayload | null>(null);

  const applyState = useCallback((next: AuctionStatePayload) => {
    const prevAuction = stateRef.current?.auction;
    const nextAuction = next.auction;
    if (nextAuction && !shouldAcceptAuctionState(prevAuction, nextAuction)) {
      return stateRef.current;
    }
    if (next.server_time) {
      setClockOffsetMs(estimateClockOffsetMs(next.server_time));
    }
    stateRef.current = next;
    setState(next);
    setError(null);
    return next;
  }, []);

  const refresh = useCallback(async () => {
    if (!roundId || !enabled) return null;
    try {
      const next = await getAuctionState(roundId);
      return applyState(next);
    } catch (err) {
      const code = err instanceof Error ? err.message : 'UNKNOWN';
      setError(code);
      throw err;
    }
  }, [roundId, enabled, applyState]);

  useEffect(() => {
    let cancelled = false;
    let pollTimer: number | undefined;
    async function boot() {
      if (!roundId || !enabled) {
        setState(null);
        stateRef.current = null;
        return;
      }
      setLoading(true);
      try {
        await refresh();
        if (cancelled) return;
        const supabase = getSupabase();
        if (channelRef.current) {
          await supabase.removeChannel(channelRef.current);
        }
        const channel = supabase
          .channel(`auction-state:${roundId}`)
          .on(
            'postgres_changes',
            { event: '*', schema: 'public', table: 'auctions', filter: `round_id=eq.${roundId}` },
            () => {
              if (!pendingRef.current) void refresh();
            },
          )
          .on(
            'postgres_changes',
            { event: '*', schema: 'public', table: 'auction_bids' },
            () => {
              if (!pendingRef.current) void refresh();
            },
          )
          .on(
            'postgres_changes',
            { event: '*', schema: 'public', table: 'auction_passes' },
            () => {
              if (!pendingRef.current) void refresh();
            },
          )
          .on(
            'postgres_changes',
            { event: '*', schema: 'public', table: 'draft_picks', filter: `round_id=eq.${roundId}` },
            () => {
              if (!pendingRef.current) void refresh();
            },
          )
          .on(
            'postgres_changes',
            { event: 'UPDATE', schema: 'public', table: 'rounds', filter: `id=eq.${roundId}` },
            () => {
              void refresh();
            },
          )
          .subscribe();
        channelRef.current = channel;
        // Reconcile clock + state periodically (does not reset deadline — only re-reads ends_at)
        pollTimer = window.setInterval(() => {
          if (!pendingRef.current) void refresh().catch(() => undefined);
        }, 2500);
      } catch {
        /* error already set */
      } finally {
        if (!cancelled) setLoading(false);
      }
    }
    void boot();
    return () => {
      cancelled = true;
      if (pollTimer) window.clearInterval(pollTimer);
      if (channelRef.current) {
        void getSupabase().removeChannel(channelRef.current);
        channelRef.current = null;
      }
    };
  }, [roundId, enabled, refresh]);

  const auctionId = state?.auction?.id;
  const auctionStatus = state?.auction?.status;
  const auctionEndsAt = state?.auction?.ends_at;

  useEffect(() => {
    if (!roundId || !enabled || !auctionId || auctionStatus !== 'open' || !auctionEndsAt) return;
    const ms = remainingMs(auctionEndsAt, clockOffsetMs);
    const run = () => {
      if (finalizeLock.current) return;
      finalizeLock.current = true;
      void finalizeAuction(auctionId)
        .then((next) => applyState(next))
        .catch(() => {
          void refresh().catch(() => undefined);
        })
        .finally(() => {
          finalizeLock.current = false;
        });
    };
    if (ms <= 0) {
      run();
      return;
    }
    const id = window.setTimeout(run, ms + 80);
    return () => window.clearTimeout(id);
  }, [roundId, enabled, auctionId, auctionStatus, auctionEndsAt, clockOffsetMs, refresh, applyState]);

  const bid = useCallback(async () => {
    const auction = stateRef.current?.auction;
    if (!auction || auction.status !== 'open' || auction.next_bid == null || pendingRef.current) return;
    pendingRef.current = true;
    setPending(true);
    setError(null);
    try {
      const next = await placeAuctionBid(auction.id, auction.next_bid);
      return applyState(next);
    } catch (err) {
      const code = err instanceof Error ? err.message : 'UNKNOWN';
      setError(code);
      await refresh().catch(() => undefined);
      throw err;
    } finally {
      pendingRef.current = false;
      setPending(false);
    }
  }, [applyState, refresh]);

  const pass = useCallback(async () => {
    const auction = stateRef.current?.auction;
    if (!auction || auction.status !== 'open' || pendingRef.current) return;
    pendingRef.current = true;
    setPending(true);
    setError(null);
    try {
      const next = await passAuction(auction.id);
      return applyState(next);
    } catch (err) {
      const code = err instanceof Error ? err.message : 'UNKNOWN';
      setError(code);
      await refresh().catch(() => undefined);
      throw err;
    } finally {
      pendingRef.current = false;
      setPending(false);
    }
  }, [applyState, refresh]);

  const give = useCallback(
    async (targetId?: string | null) => {
      const auction = stateRef.current?.auction;
      if (!auction || auction.status !== 'open' || pendingRef.current) return;
      pendingRef.current = true;
      setPending(true);
      setError(null);
      try {
        const next = await giveAuction(auction.id, targetId);
        return applyState(next);
      } catch (err) {
        const code = err instanceof Error ? err.message : 'UNKNOWN';
        setError(code);
        await refresh().catch(() => undefined);
        throw err;
      } finally {
        pendingRef.current = false;
        setPending(false);
      }
    },
    [applyState, refresh],
  );

  return {
    state,
    clockOffsetMs,
    loading,
    error,
    pending,
    refresh,
    bid,
    pass,
    give,
  };
}
