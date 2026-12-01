import { useCallback, useEffect, useRef, useState } from 'react';
import { getSupabase } from '@/lib/supabase';
import type {
  CategoryNomination,
  CategoryVote,
  GameRound,
  Room,
} from '@/lib/gameTypes';
import { getRoundState } from '@/lib/roundApi';

export function useRoundState(roomId: string | undefined, roomStatus: string | undefined) {
  const [round, setRound] = useState<GameRound | null>(null);
  const [nominations, setNominations] = useState<CategoryNomination[]>([]);
  const [votes, setVotes] = useState<CategoryVote[]>([]);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const channelRef = useRef<ReturnType<ReturnType<typeof getSupabase>['channel']> | null>(null);

  const refresh = useCallback(async () => {
    if (!roomId || !roomStatus || roomStatus === 'lobby') {
      setRound(null);
      setNominations([]);
      setVotes([]);
      return;
    }
    const state = await getRoundState(roomId);
    setRound(state.round);
    setNominations(state.nominations);
    setVotes(state.votes);
    setError(null);
    return state.room as Room;
  }, [roomId, roomStatus]);

  useEffect(() => {
    let cancelled = false;
    let pollTimer: number | undefined;
    async function boot() {
      if (!roomId || !roomStatus || roomStatus === 'lobby') return;
      setLoading(true);
      try {
        await refresh();
        if (cancelled) return;
        const supabase = getSupabase();
        if (channelRef.current) {
          await supabase.removeChannel(channelRef.current);
        }
        const channel = supabase
          .channel(`round-state:${roomId}`)
          .on('postgres_changes', { event: '*', schema: 'public', table: 'rounds', filter: `room_id=eq.${roomId}` }, () => {
            void refresh();
          })
          .on('postgres_changes', { event: '*', schema: 'public', table: 'category_nominations' }, () => {
            void refresh();
          })
          .on('postgres_changes', { event: '*', schema: 'public', table: 'category_votes' }, () => {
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
  }, [roomId, roomStatus, refresh]);

  return { round, nominations, votes, loading, error, refresh, setRound };
}
