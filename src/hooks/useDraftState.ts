import { useCallback, useEffect, useRef, useState } from 'react';
import { getSupabase } from '@/lib/supabase';
import type { DraftStatePayload } from '@/lib/gameTypes';
import {
  draftAction,
  finalizeDraftTimeouts,
  getDraftState,
  newClientActionId,
  postDraftReaction,
  tryAdvanceDraftToReveal,
} from '@/lib/draftApi';

export function useDraftState(roundId: string | undefined, enabled: boolean) {
  const [state, setState] = useState<DraftStatePayload | null>(null);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [pending, setPending] = useState(false);
  const channelRef = useRef<ReturnType<ReturnType<typeof getSupabase>['channel']> | null>(null);
  const pendingRef = useRef(false);
  const lastActionRef = useRef<string | null>(null);

  const refresh = useCallback(async () => {
    if (!roundId || !enabled) return null;
    try {
      const next = await getDraftState(roundId);
      setState(next);
      setError(null);
      return next;
    } catch (err) {
      const code = err instanceof Error ? err.message : 'UNKNOWN';
      setError(code);
      throw err;
    }
  }, [roundId, enabled]);

  useEffect(() => {
    let cancelled = false;
    let pollTimer: number | undefined;
    async function boot() {
      if (!roundId || !enabled) {
        setState(null);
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
          .channel(`draft-state:${roundId}`)
          .on(
            'postgres_changes',
            { event: '*', schema: 'public', table: 'player_round_states', filter: `round_id=eq.${roundId}` },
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
            { event: '*', schema: 'public', table: 'room_reactions' },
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
        pollTimer = window.setInterval(() => {
          if (!pendingRef.current) void refresh().catch(() => undefined);
        }, 3000);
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

  // Shared deadline: finalize when timer expires (idempotent recovery)
  useEffect(() => {
    if (!roundId || !enabled || !state?.round.phase_ends_at) return;
    const ends = new Date(state.round.phase_ends_at).getTime();
    const ms = ends - Date.now();
    const run = () => {
      void finalizeDraftTimeouts(roundId)
        .then(() => refresh())
        .catch(() => {
          void tryAdvanceDraftToReveal(roundId).then(() => refresh()).catch(() => undefined);
        });
    };
    if (ms <= 0) {
      run();
      return;
    }
    const id = window.setTimeout(run, ms + 80);
    return () => window.clearTimeout(id);
  }, [roundId, enabled, state?.round.phase_ends_at, refresh]);

  const act = useCallback(
    async (action: 'buy' | 'skip') => {
      if (!roundId || pendingRef.current) return;
      const actionId = newClientActionId();
      lastActionRef.current = actionId;
      pendingRef.current = true;
      setPending(true);
      setError(null);
      try {
        const next = await draftAction(roundId, action, actionId);
        setState(next);
        return next;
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
    [roundId, refresh],
  );

  const react = useCallback(
    async (reactionKey: string) => {
      if (!roundId) return;
      try {
        const next = await postDraftReaction(roundId, reactionKey);
        // V3.1 returns { ok, reaction }; older builds returned full draft state.
        if (next && typeof next === 'object' && 'reactions' in next) {
          setState(next);
        } else {
          await refresh();
        }
      } catch (err) {
        setError(err instanceof Error ? err.message : 'UNKNOWN');
      }
    },
    [roundId, refresh],
  );

  return {
    state,
    loading,
    error,
    pending,
    refresh,
    buy: () => act('buy'),
    skip: () => act('skip'),
    react,
  };
}
