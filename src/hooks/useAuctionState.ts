import { useCallback, useEffect, useRef, useState } from 'react';
import { getSupabase } from '@/lib/supabase';
import type { AuctionStatePayload } from '@/lib/gameTypes';
import { estimateClockOffsetMs, remainingMs, shouldAcceptAuctionState } from '@/lib/auctionClock';
import {
  finalizeAuction,
  getAuctionState,
  placeAuctionBid,
  passAuction,
} from '@/lib/auctionApi';

const REFRESH_DEBOUNCE_MS = 120;
const POLL_MS = 5000;

export function useAuctionState(roundId: string | undefined, enabled: boolean) {
  const [state, setState] = useState<AuctionStatePayload | null>(null);
  const [clockOffsetMs, setClockOffsetMs] = useState(0);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [pending, setPending] = useState(false);
  const channelRef = useRef<ReturnType<ReturnType<typeof getSupabase>['channel']> | null>(null);
  const pendingRef = useRef(false);
  const bidAuctionIdRef = useRef<string | null>(null);
  const finalizeLock = useRef(false);
  const stateRef = useRef<AuctionStatePayload | null>(null);
  const refreshTimerRef = useRef<number | undefined>(undefined);
  const auctionIdRef = useRef<string | null>(null);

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
    auctionIdRef.current = next.auction?.id ?? null;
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

  const scheduleRefresh = useCallback(() => {
    if (refreshTimerRef.current) window.clearTimeout(refreshTimerRef.current);
    refreshTimerRef.current = window.setTimeout(() => {
      refreshTimerRef.current = undefined;
      void refresh().catch(() => undefined);
    }, REFRESH_DEBOUNCE_MS);
  }, [refresh]);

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
            () => scheduleRefresh(),
          )
          .on(
            'postgres_changes',
            { event: 'INSERT', schema: 'public', table: 'auction_bids' },
            (payload) => {
              const aid = (payload.new as { auction_id?: string })?.auction_id;
              if (aid && auctionIdRef.current && aid !== auctionIdRef.current) return;
              scheduleRefresh();
            },
          )
          .on(
            'postgres_changes',
            { event: 'INSERT', schema: 'public', table: 'auction_passes' },
            (payload) => {
              const aid = (payload.new as { auction_id?: string })?.auction_id;
              if (aid && auctionIdRef.current && aid !== auctionIdRef.current) return;
              scheduleRefresh();
            },
          )
          .on(
            'postgres_changes',
            { event: '*', schema: 'public', table: 'draft_picks', filter: `round_id=eq.${roundId}` },
            () => scheduleRefresh(),
          )
          .on(
            'postgres_changes',
            { event: 'UPDATE', schema: 'public', table: 'rounds', filter: `id=eq.${roundId}` },
            () => scheduleRefresh(),
          )
          .subscribe();
        channelRef.current = channel;
        pollTimer = window.setInterval(() => {
          void refresh().catch(() => undefined);
        }, POLL_MS);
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
      if (refreshTimerRef.current) window.clearTimeout(refreshTimerRef.current);
      if (channelRef.current) {
        void getSupabase().removeChannel(channelRef.current);
        channelRef.current = null;
      }
    };
  }, [roundId, enabled, refresh, scheduleRefresh]);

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

  const bid = useCallback(
    async (amount: number) => {
      const auction = stateRef.current?.auction;
      if (!auction || auction.status !== 'open' || pendingRef.current) return;
      const min = auction.min_next_bid ?? auction.next_bid;
      if (min == null || !Number.isInteger(amount) || amount < min) return;
      pendingRef.current = true;
      bidAuctionIdRef.current = auction.id;
      setPending(true);
      setError(null);
      try {
        const next = await placeAuctionBid(auction.id, amount);
        return applyState(next);
      } catch (err) {
        const code = err instanceof Error ? err.message : 'UNKNOWN';
        setError(code);
        await refresh().catch(() => undefined);
        throw err;
      } finally {
        pendingRef.current = false;
        bidAuctionIdRef.current = null;
        setPending(false);
      }
    },
    [applyState, refresh],
  );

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

  return {
    state,
    clockOffsetMs,
    loading,
    error,
    pending,
    refresh,
    bid,
    pass,
  };
}