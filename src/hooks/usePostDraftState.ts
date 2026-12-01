import { useCallback, useEffect, useRef, useState } from 'react';
import { getSupabase } from '@/lib/supabase';
import type { PostDraftState } from '@/lib/gameTypes';
import { getPostDraftState } from '@/lib/resultsApi';

const POST_DRAFT_STATUSES = new Set([
  'reveal',
  'voting',
  'round_results',
  'finished',
]);

export function usePostDraftState(roomId: string | undefined, roomStatus: string | undefined) {
  const [state, setState] = useState<PostDraftState | null>(null);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const channelRef = useRef<ReturnType<ReturnType<typeof getSupabase>['channel']> | null>(null);
  const enabled = Boolean(roomId && roomStatus && POST_DRAFT_STATUSES.has(roomStatus));

  const refresh = useCallback(async () => {
    if (!roomId || !enabled) {
      setState(null);
      return null;
    }
    const next = await getPostDraftState(roomId);
    setState(next);
    setError(null);
    return next;
  }, [roomId, enabled]);

  useEffect(() => {
    let cancelled = false;
    let pollTimer: number | undefined;
    async function boot() {
      if (!roomId || !enabled) {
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
          .channel(`post-draft:${roomId}`)
          .on('postgres_changes', { event: '*', schema: 'public', table: 'rounds', filter: `room_id=eq.${roomId}` }, () => {
            void refresh();
          })
          .on('postgres_changes', { event: '*', schema: 'public', table: 'draft_votes' }, () => {
            void refresh();
          })
          .on('postgres_changes', { event: '*', schema: 'public', table: 'round_scores' }, () => {
            void refresh();
          })
          .on('postgres_changes', { event: '*', schema: 'public', table: 'room_players', filter: `room_id=eq.${roomId}` }, () => {
            void refresh();
          })
          .on('postgres_changes', { event: '*', schema: 'public', table: 'rooms', filter: `id=eq.${roomId}` }, () => {
            void refresh();
          })
          .subscribe();
        channelRef.current = channel;
        pollTimer = window.setInterval(() => {
          void refresh().catch(() => undefined);
        }, 3000);
      } catch (err) {
        if (!cancelled) setError(err instanceof Error ? err.message : 'UNKNOWN');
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
  }, [roomId, enabled, refresh]);

  return { state, loading, error, refresh, setState, enabled };
}
