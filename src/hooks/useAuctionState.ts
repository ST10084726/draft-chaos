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

const REFRESH_DEBOUNCE_MS = 180;
const POLL_MS = 6000;
const RESYNC_CODES = new Set([
  'OUTBID',
  'INVALID_BID',
  'AUCTION_CLOSED',
  'AUCTION_ALREADY_OPEN',
  'TIMER_EXPIRED',
  'AUCTION_NOT_FOUND',
  'ALREADY_LEADING',
  'ALREADY_PASSED',
]);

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
  const refreshTimerRef = useRef<number | undefined>(undefined);
  const auctionIdRef = useRef<string | null>(null);
  const versionRef = useRef(0);
  const inFlightRef = useRef<Promise<AuctionStatePayload | null> | null>(null);
  const forceNextRef = useRef(false);

  const applyState = useCallback((next: AuctionStatePayload, force = false) => {
    const prevAuction = stateRef.current?.auction;
    const nextAuction = next.auction;
    const prevVersion = versionRef.current || stateRef.current?.state_version || 0;
    const nextVersion = next.state_version ?? 0;

    if (
      !force &&
      nextAuction &&
      !shouldAcceptAuctionState(prevAuction, nextAuction, prevVersion, nextVersion || null)
    ) {
      return stateRef.current;
    }

    if (next.server_time) {
      setClockOffsetMs(estimateClockOffsetMs(next.server_time));
    }
    stateRef.current = next;
    if (typeof next.state_version === 'number') {
      versionRef.current = Math.max(versionRef.current, next.state_version);
    }
    setState(next);
    auctionIdRef.current = next.auction?.id ?? null;
    setError(null);
    return next;
  }, []);

  const refresh = useCallback(
    async (force = false) => {
      if (!roundId || !enabled) return null;
      if (inFlightRef.current && !force) {
        return inFlightRef.current;
      }
      const run = (async () => {
        try {
          const next = await getAuctionState(roundId);
          const forced = force || forceNextRef.current;
          forceNextRef.current = false;
          return applyState(next, forced);
        } catch (err) {
          const code = err instanceof Error ? err.message : 'UNKNOWN';
          setError(code);
          throw err;
        } finally {
          inFlightRef.current = null;
        }
      })();
      inFlightRef.current = run;
      return run;
    },
    [roundId, enabled, applyState],
  );

  const scheduleRefresh = useCallback(() => {
    if (refreshTimerRef.current) window.clearTimeout(refreshTimerRef.current);
    refreshTimerRef.current = window.setTimeout(() => {
      refreshTimerRef.current = undefined;
      void refresh(false).catch(() => undefined);
    }, REFRESH_DEBOUNCE_MS);
  }, [refresh]);

  useEffect(() => {
    let cancelled = false;
    let pollTimer: number | undefined;

    async function boot() {
      if (!roundId || !enabled) {
        setState(null);
        stateRef.current = null;
        versionRef.current = 0;
        return;
      }
      setLoading(true);
      try {
        forceNextRef.current = true;
        await refresh(true);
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
              // Ignore global noise when we do not yet know the active lot,
              // and ignore other rooms' auctions.
              if (!aid || !auctionIdRef.current || aid !== auctionIdRef.current) return;
              scheduleRefresh();
            },
          )
          .on(
            'postgres_changes',
            { event: 'INSERT', schema: 'public', table: 'auction_passes' },
            (payload) => {
              const aid = (payload.new as { auction_id?: string })?.auction_id;
              if (!aid || !auctionIdRef.current || aid !== auctionIdRef.current) return;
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
          .subscribe((status) => {
            if (status === 'SUBSCRIBED') {
              void refresh(true).catch(() => undefined);
            }
          });
        channelRef.current = channel;
        pollTimer = window.setInterval(() => {
          void refresh(false).catch(() => undefined);
        }, POLL_MS);
      } catch {
        /* error already set */
      } finally {
        if (!cancelled) setLoading(false);
      }
    }
    void boot();

    const onVisible = () => {
      if (document.visibilityState === 'visible' && roundId && enabled) {
        forceNextRef.current = true;
        void refresh(true).catch(() => undefined);
      }
    };
    document.addEventListener('visibilitychange', onVisible);
    window.addEventListener('online', onVisible);

    return () => {
      cancelled = true;
      document.removeEventListener('visibilitychange', onVisible);
      window.removeEventListener('online', onVisible);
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
        .then((next) => applyState(next, true))
        .catch(() => {
          forceNextRef.current = true;
          void refresh(true).catch(() => undefined);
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
      setPending(true);
      setError(null);
      try {
        const next = await placeAuctionBid(auction.id, amount);
        return applyState(next, true);
      } catch (err) {
        const code = err instanceof Error ? err.message : 'UNKNOWN';
        setError(code);
        forceNextRef.current = true;
        await refresh(true).catch(() => undefined);
        if (RESYNC_CODES.has(code)) {
          /* state refreshed — surface code for UI */
        }
        throw err;
      } finally {
        pendingRef.current = false;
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
      return applyState(next, true);
    } catch (err) {
      const code = err instanceof Error ? err.message : 'UNKNOWN';
      setError(code);
      forceNextRef.current = true;
      await refresh(true).catch(() => undefined);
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