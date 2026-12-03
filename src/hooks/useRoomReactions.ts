import { useCallback, useEffect, useRef, useState } from 'react';
import { getSupabase } from '@/lib/supabase';
import { postDraftReaction } from '@/lib/draftApi';

export interface LiveReaction {
  id: string;
  roomId: string;
  roundId: string;
  roomPlayerId: string;
  displayName: string;
  avatar?: string | null;
  reactionKey: string;
  message: string;
  createdAt: string;
  local?: boolean;
}

const RATE_MS = 2000;

export function useRoomReactions(options: {
  roomId?: string | null;
  roundId?: string | null;
  enabled?: boolean;
  nameByPlayerId?: Map<string, { display_name: string; avatar?: string | null }>;
}) {
  const [latest, setLatest] = useState<LiveReaction | null>(null);
  const [busy, setBusy] = useState(false);
  const seen = useRef(new Set<string>());
  const lastSentAt = useRef(0);

  const publish = useCallback(
    (reaction: LiveReaction) => {
      if (seen.current.has(reaction.id)) return;
      seen.current.add(reaction.id);
      if (seen.current.size > 120) {
        seen.current = new Set([...seen.current].slice(-60));
      }
      setLatest(reaction);
    },
    [],
  );

  useEffect(() => {
    if (!options.enabled || !options.roundId || !options.roomId) return;
    const supabase = getSupabase();
    const channel = supabase
      .channel(`room-reactions:${options.roundId}`)
      .on(
        'postgres_changes',
        {
          event: 'INSERT',
          schema: 'public',
          table: 'room_reactions',
          filter: `round_id=eq.${options.roundId}`,
        },
        (payload) => {
          const row = payload.new as {
            id: string;
            room_id: string;
            round_id: string;
            room_player_id: string;
            reaction_key: string;
            message: string;
            created_at: string;
          };
          const who = options.nameByPlayerId?.get(row.room_player_id);
          publish({
            id: row.id,
            roomId: row.room_id,
            roundId: row.round_id,
            roomPlayerId: row.room_player_id,
            displayName: who?.display_name ?? 'Player',
            avatar: who?.avatar,
            reactionKey: row.reaction_key,
            message: row.message,
            createdAt: row.created_at,
          });
        },
      )
      .subscribe();
    return () => {
      void supabase.removeChannel(channel);
    };
  }, [options.enabled, options.roundId, options.roomId, options.nameByPlayerId, publish]);

  // Clear reaction toast when auction/round context changes
  useEffect(() => {
    setLatest(null);
  }, [options.roundId]);

  const react = useCallback(
    async (reactionKey: string, self?: { roomPlayerId: string; displayName: string; avatar?: string | null }) => {
      if (!options.roundId || busy) return null;
      const now = Date.now();
      if (now - lastSentAt.current < RATE_MS) return null;
      lastSentAt.current = now;
      setBusy(true);
      const optimisticId = `local:${now}:${reactionKey}`;
      if (self) {
        publish({
          id: optimisticId,
          roomId: options.roomId ?? '',
          roundId: options.roundId,
          roomPlayerId: self.roomPlayerId,
          displayName: self.displayName,
          avatar: self.avatar,
          reactionKey,
          message: reactionKey,
          createdAt: new Date(now).toISOString(),
          local: true,
        });
      }
      try {
        const data = (await postDraftReaction(options.roundId, reactionKey)) as {
          reaction?: {
            id: string;
            room_id: string;
            round_id: string;
            room_player_id: string;
            display_name?: string;
            avatar?: string | null;
            reaction_key: string;
            message: string;
            created_at: string;
          };
        };
        const r = data?.reaction;
        if (r?.id) {
          // Replace optimistic id with server id for dedupe of realtime echo
          seen.current.add(r.id);
          publish({
            id: r.id,
            roomId: r.room_id,
            roundId: r.round_id,
            roomPlayerId: r.room_player_id,
            displayName: r.display_name ?? self?.displayName ?? 'Player',
            avatar: r.avatar ?? self?.avatar,
            reactionKey: r.reaction_key,
            message: r.message,
            createdAt: r.created_at,
          });
        }
        return data;
      } finally {
        window.setTimeout(() => setBusy(false), RATE_MS);
      }
    },
    [options.roundId, options.roomId, busy, publish],
  );

  const clear = useCallback(() => setLatest(null), []);

  return { latest, react, busy, clear };
}
