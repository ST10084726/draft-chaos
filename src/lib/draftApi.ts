import { getSupabase } from '@/lib/supabase';
import { extractRpcError } from '@/lib/gameTypes';
import type { DraftStatePayload, GameRound, Room } from '@/lib/gameTypes';

export async function getDraftState(roundId: string) {
  const supabase = getSupabase();
  const { data, error } = await supabase.rpc('get_draft_state', { p_round_id: roundId });
  if (error) throw new Error(extractRpcError(error));
  return data as DraftStatePayload;
}

export async function draftAction(
  roundId: string,
  action: 'buy' | 'skip',
  clientActionId: string,
) {
  const supabase = getSupabase();
  const { data, error } = await supabase.rpc('draft_action', {
    p_round_id: roundId,
    p_action: action,
    p_client_action_id: clientActionId,
  });
  if (error) throw new Error(extractRpcError(error));
  return data as DraftStatePayload & {
    action?: string;
    feed_message?: string;
    idempotent?: boolean;
  };
}

export async function finalizeDraftTimeouts(roundId: string) {
  const supabase = getSupabase();
  const { data, error } = await supabase.rpc('finalize_draft_timeouts', {
    p_round_id: roundId,
  });
  if (error) throw new Error(extractRpcError(error));
  return data as { room: Room; round: GameRound; advanced?: boolean; timeout_pass?: boolean };
}

export async function tryAdvanceDraftToReveal(roundId: string) {
  const supabase = getSupabase();
  const { data, error } = await supabase.rpc('try_advance_draft_to_reveal', {
    p_round_id: roundId,
  });
  if (error) throw new Error(extractRpcError(error));
  return data as { room: Room; round: GameRound; advanced: boolean };
}

export async function postDraftReaction(roundId: string, reactionKey: string) {
  const supabase = getSupabase();
  const { data, error } = await supabase.rpc('post_draft_reaction', {
    p_round_id: roundId,
    p_reaction_key: reactionKey,
  });
  if (error) throw new Error(extractRpcError(error));
  // V3.1 SETUP_FINAL_POLISH returns { ok, reaction }; older builds returned draft state.
  return data as
    | DraftStatePayload
    | {
        ok?: boolean;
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
}

export function newClientActionId() {
  if (typeof crypto !== 'undefined' && 'randomUUID' in crypto) {
    return crypto.randomUUID();
  }
  return `act_${Date.now()}_${Math.random().toString(36).slice(2, 10)}`;
}
