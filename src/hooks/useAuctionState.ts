import { useCallback, useEffect, useRef, useState } from 'react';
import { getSupabase } from '@/lib/supabase';
import type { AuctionStatePayload } from '@/lib/gameTypes';
import { estimateClockOffsetMs, remainingMs, shouldAcceptAuctionState } from '@/lib/auctionClock';
import {
  AUCTION_RPC_TIMEOUT_MS,
  finalizeAuction,
  getAuctionState,
  placeAuctionBid,
  passAuction,
} from '@/lib/auctionApi';
import { newClientActionId } from '@/lib/rpcTimeout';

const REFRESH_DEBOUNCE_MS = 180;
const POLL_MS = 6000;
/** Hard UI ceiling so SUBMITTING… can never stick if an await path stalls. */
const PENDING_WATCHDOG_MS = AUCTION_RPC_TIMEOUT_MS + 4_000;
const RESYNC_CODES = new Set([
  'OUTBID',
  'INVALID_BID',
  'AUCTION_CLOSED',
  'AUCTION_ALREADY_OPEN',
  'TIMER_EXPIRED',
  'AUCTION_NOT_FOUND',
  'ALREADY_LEADING',
  'ALREADY_PASSED',
  'BID_TIMEOUT',
  'PASS_TIMEOUT',
  'STATE_TIMEOUT',
]);

function bidLooksApplied(
  beforeAuctionId: string | null | undefined,
  amount: number,
  meId: string | null | undefined,
  next: AuctionStatePayload | null,
): boolean {
  if (!next?.auction || !meId || !beforeAuctionId) return false;
  if (next.auction.id !== beforeAuctionId) {
    // Lot advanced — bid may have closed the item early; treat as settled.
    return true;
  }
  if (next.me?.is_leading && typeof next.auction.current_bid === 'number' && next.auction.current_bid >= amount) {
    return true;
  }
  // Bid committed then outbid: current floor reached our amount (or higher).
  if (typeof next.auction.current_bid === 'number' && next.auction.current_bid >= amount) {
    const meRow = next.players?.find((p) => p.room_player_id === meId);
    if (meRow?.has_bid_this_auction || next.auction.highest_bidder_id === meId) return true;
  }
  return false;
}

function passLooksApplied(
  beforeAuctionId: string | null | undefined,
  next: AuctionStatePayload | null,
): boolean {
  if (!next?.auction || !beforeAuctionId) return false;
  if (next.auction.id !== beforeAuctionId) return true;
  return Boolean(next.me?.has_passed);
}

export function useAuctionState(roundId: string | undefined, enabled: boolean) {
  const [state, setState] = useState<AuctionStatePayload | null>(null);
  const [clockOffsetMs, setClockOffsetMs] = useState(0);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [pending, setPending] = useState(false);
  const [finalizing, setFinalizing] = useState(false);
  const channelRef = useRef<ReturnType<ReturnType<typeof getSupabase>['channel']> | null>(null);
  const pendingRef = useRef(false);
  const pendingWatchdogRef = useRef<number | undefined>(undefined);
  const finalizeLock = useRef(false);
  const finalizeBackoffUntilRef = useRef(0);
  const lastActionRef = useRef<{
    kind: 'bid' | 'pass';
    auctionId: string;
    amount?: number;
    meId: string | null;
    actionId: string;
  } | null>(null);
  const stateRef = useRef<AuctionStatePayload | null>(null);
  const refreshTimerRef = useRef<number | undefined>(undefined);
  const auctionIdRef = useRef<string | null>(null);
  const versionRef = useRef(0);
  const inFlightRef = useRef<Promise<AuctionStatePayload | null> | null>(null);
  const forceNextRef = useRef(false);
  const actionGenRef = useRef(0);
  const refreshRef = useRef<(force?: boolean) => Promise<AuctionStatePayload | null>>(async () => null);

  const clearPending = useCallback(() => {
    pendingRef.current = false;
    setPending(false);
    if (pendingWatchdogRef.current) {
      window.clearTimeout(pendingWatchdogRef.current);
      pendingWatchdogRef.current = undefined;
    }
  }, []);

  const armPending = useCallback(() => {
    pendingRef.current = true;
    setPending(true);
    if (pendingWatchdogRef.current) window.clearTimeout(pendingWatchdogRef.current);
    const gen = ++actionGenRef.current;
    pendingWatchdogRef.current = window.setTimeout(() => {
      if (actionGenRef.current !== gen) return;
      pendingRef.current = false;
      setPending(false);
      const action = lastActionRef.current;
      const live = stateRef.current;
      if (
        action?.kind === 'bid' &&
        bidLooksApplied(action.auctionId, action.amount ?? 0, action.meId, live)
      ) {
        setError(null);
      } else if (action?.kind === 'pass' && passLooksApplied(action.auctionId, live)) {
        setError(null);
      } else {
        setError(action?.kind === 'pass' ? 'PASS_TIMEOUT' : 'BID_TIMEOUT');
      }
      forceNextRef.current = true;
      void refreshRef.current(true).catch(() => undefined);
    }, PENDING_WATCHDOG_MS);
  }, []);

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

    const action = lastActionRef.current;
    if (
      (action?.kind === 'bid' &&
        bidLooksApplied(action.auctionId, action.amount ?? 0, action.meId, next)) ||
      (action?.kind === 'pass' && passLooksApplied(action.auctionId, next))
    ) {
      lastActionRef.current = null;
    }
    if (next.auction?.status !== 'open' || (next.auction?.ends_at && remainingMs(next.auction.ends_at, 0) > 0)) {
      setFinalizing(false);
    }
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
  refreshRef.current = refresh;

  const scheduleRefresh = useCallback(() => {
    // While a bid/pass is in flight, coalesce harder — avoid stacking get_auction_state
    // on the same locks the pending RPC may still hold.
    const delay = pendingRef.current ? Math.max(REFRESH_DEBOUNCE_MS, 450) : REFRESH_DEBOUNCE_MS;
    if (refreshTimerRef.current) window.clearTimeout(refreshTimerRef.current);
    refreshTimerRef.current = window.setTimeout(() => {
      refreshTimerRef.current = undefined;
      void refresh(false).catch(() => undefined);
    }, delay);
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
      if (pendingWatchdogRef.current) window.clearTimeout(pendingWatchdogRef.current);
      pendingRef.current = false;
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
    if (!roundId || !enabled || !auctionId || auctionStatus !== 'open' || !auctionEndsAt) {
      setFinalizing(false);
      return;
    }
    // Use live clock offset at schedule time only — do NOT re-arm finalize whenever
    // refresh tweaks clockOffsetMs (that caused zero-second finalize thrash).
    const ms = remainingMs(auctionEndsAt, clockOffsetMs);
    const run = () => {
      if (finalizeLock.current) return;
      if (Date.now() < finalizeBackoffUntilRef.current) return;
      finalizeLock.current = true;
      setFinalizing(true);
      void finalizeAuction(auctionId)
        .then((next) => {
          finalizeBackoffUntilRef.current = 0;
          applyState(next, true);
        })
        .catch((err) => {
          const code = err instanceof Error ? err.message : 'UNKNOWN';
          // Back off so every client does not hammer finalize on the same past deadline.
          const delay = code === 'TIMER_NOT_EXPIRED' ? 1200 : 2500;
          finalizeBackoffUntilRef.current = Date.now() + delay;
          forceNextRef.current = true;
          void refresh(true).catch(() => undefined);
          window.setTimeout(() => {
            if (stateRef.current?.auction?.id === auctionId && stateRef.current.auction.status === 'open') {
              setFinalizing(true);
            }
          }, delay);
        })
        .finally(() => {
          finalizeLock.current = false;
        });
    };
    if (ms <= 0) {
      run();
      return;
    }
    setFinalizing(false);
    const id = window.setTimeout(run, ms + 80);
    return () => window.clearTimeout(id);
    // eslint-disable-next-line react-hooks/exhaustive-deps -- clockOffsetMs read once per ends_at change
  }, [roundId, enabled, auctionId, auctionStatus, auctionEndsAt, refresh, applyState]);

  const reconcileAfterAction = useCallback(
    async (opts: {
      kind: 'bid' | 'pass';
      auctionId: string;
      amount?: number;
      meId: string | null;
      timeoutCode: string;
    }) => {
      // Prefer already-applied realtime state before another RPC under contention.
      const live = stateRef.current;
      if (opts.kind === 'bid' && bidLooksApplied(opts.auctionId, opts.amount ?? 0, opts.meId, live)) {
        setError(null);
        return live;
      }
      if (opts.kind === 'pass' && passLooksApplied(opts.auctionId, live)) {
        setError(null);
        return live;
      }

      forceNextRef.current = true;
      try {
        const next = await refresh(true);
        if (opts.kind === 'bid' && bidLooksApplied(opts.auctionId, opts.amount ?? 0, opts.meId, next)) {
          setError(null);
          return next;
        }
        if (opts.kind === 'pass' && passLooksApplied(opts.auctionId, next)) {
          setError(null);
          return next;
        }
        // Refresh succeeded but outcome unclear — keep timeout only if still unresolved.
        if (
          opts.kind === 'bid' &&
          bidLooksApplied(opts.auctionId, opts.amount ?? 0, opts.meId, stateRef.current)
        ) {
          setError(null);
          return stateRef.current;
        }
        setError(opts.timeoutCode);
        return next;
      } catch {
        if (
          opts.kind === 'bid' &&
          bidLooksApplied(opts.auctionId, opts.amount ?? 0, opts.meId, stateRef.current)
        ) {
          setError(null);
          return stateRef.current;
        }
        if (opts.kind === 'pass' && passLooksApplied(opts.auctionId, stateRef.current)) {
          setError(null);
          return stateRef.current;
        }
        setError(opts.timeoutCode);
        return null;
      }
    },
    [refresh],
  );

  const bid = useCallback(
    async (amount: number) => {
      const snapshot = stateRef.current;
      const auction = snapshot?.auction;
      if (!auction || auction.status !== 'open') return;
      if (pendingRef.current) {
        setError('ACTION_IN_FLIGHT');
        return;
      }
      const min = auction.min_next_bid ?? auction.next_bid;
      if (min == null || !Number.isInteger(amount) || amount < min) return;

      const auctionId = auction.id;
      const meId = snapshot?.me_room_player_id ?? null;
      const actionId = newClientActionId();
      lastActionRef.current = { kind: 'bid', auctionId, amount, meId, actionId };
      armPending();
      setError(null);
      try {
        const next = await placeAuctionBid(auctionId, amount, actionId);
        lastActionRef.current = null;
        return applyState(next, true);
      } catch (err) {
        const code = err instanceof Error ? err.message : 'UNKNOWN';
        if (code === 'BID_TIMEOUT' || code === 'RPC_TIMEOUT') {
          const reconciled = await reconcileAfterAction({
            kind: 'bid',
            auctionId,
            amount,
            meId,
            timeoutCode: 'BID_TIMEOUT',
          });
          if (reconciled && bidLooksApplied(auctionId, amount, meId, reconciled)) {
            lastActionRef.current = null;
            return reconciled;
          }
          throw new Error('BID_TIMEOUT');
        }
        setError(code);
        forceNextRef.current = true;
        await refresh(true).catch(() => undefined);
        throw err;
      } finally {
        clearPending();
      }
    },
    [applyState, refresh, armPending, clearPending, reconcileAfterAction],
  );

  const pass = useCallback(async () => {
    const snapshot = stateRef.current;
    const auction = snapshot?.auction;
    if (!auction || auction.status !== 'open') return;
    if (pendingRef.current) {
      setError('ACTION_IN_FLIGHT');
      return;
    }

    const auctionId = auction.id;
    const meId = snapshot?.me_room_player_id ?? null;
    const actionId = newClientActionId();
    lastActionRef.current = { kind: 'pass', auctionId, meId, actionId };
    armPending();
    setError(null);
    try {
      const next = await passAuction(auctionId, actionId);
      lastActionRef.current = null;
      return applyState(next, true);
    } catch (err) {
      const code = err instanceof Error ? err.message : 'UNKNOWN';
      if (code === 'PASS_TIMEOUT' || code === 'RPC_TIMEOUT') {
        const reconciled = await reconcileAfterAction({
          kind: 'pass',
          auctionId,
          meId,
          timeoutCode: 'PASS_TIMEOUT',
        });
        if (reconciled && passLooksApplied(auctionId, reconciled)) {
          lastActionRef.current = null;
          return reconciled;
        }
        throw new Error('PASS_TIMEOUT');
      }
      setError(code);
      forceNextRef.current = true;
      await refresh(true).catch(() => undefined);
      throw err;
    } finally {
      clearPending();
    }
  }, [applyState, refresh, armPending, clearPending, reconcileAfterAction]);

  return {
    state,
    clockOffsetMs,
    loading,
    error,
    pending,
    finalizing,
    refresh,
    bid,
    pass,
  };
}