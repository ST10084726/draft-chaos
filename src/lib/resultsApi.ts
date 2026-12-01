import { getSupabase } from '@/lib/supabase';
import { extractRpcError } from '@/lib/gameTypes';
import type { PostDraftState, Room } from '@/lib/gameTypes';

export async function getPostDraftState(roomId: string): Promise<PostDraftState> {
  const supabase = getSupabase();
  const { data, error } = await supabase.rpc('get_post_draft_state', { p_room_id: roomId });
  if (error) throw new Error(extractRpcError(error));
  return data as PostDraftState;
}

export async function beginDraftVoting(roundId: string) {
  const supabase = getSupabase();
  const { data, error } = await supabase.rpc('begin_draft_voting', { p_round_id: roundId });
  if (error) throw new Error(extractRpcError(error));
  return data as PostDraftState;
}

export async function tryAdvanceRevealToVoting(roundId: string) {
  const supabase = getSupabase();
  const { data, error } = await supabase.rpc('try_advance_reveal_to_voting', { p_round_id: roundId });
  if (error) throw new Error(extractRpcError(error));
  return data as PostDraftState;
}

export async function castDraftVote(roundId: string, targetRoomPlayerId: string) {
  const supabase = getSupabase();
  const { data, error } = await supabase.rpc('cast_draft_vote', {
    p_round_id: roundId,
    p_target_room_player_id: targetRoomPlayerId,
  });
  if (error) throw new Error(extractRpcError(error));
  return data as PostDraftState;
}

export async function finalizeDraftVotes(roundId: string) {
  const supabase = getSupabase();
  const { data, error } = await supabase.rpc('finalize_draft_votes', { p_round_id: roundId });
  if (error) throw new Error(extractRpcError(error));
  return data as PostDraftState;
}

export async function startNextRound(roomId: string) {
  const supabase = getSupabase();
  const { data, error } = await supabase.rpc('start_next_round', { p_room_id: roomId });
  if (error) throw new Error(extractRpcError(error));
  return data as { room: Room; round: unknown };
}

export async function playAgain(roomId: string) {
  const supabase = getSupabase();
  const { data, error } = await supabase.rpc('play_again', { p_room_id: roomId });
  if (error) throw new Error(extractRpcError(error));
  return data as { room: Room; reset: boolean };
}

export async function returnToLobby(roomId: string) {
  const supabase = getSupabase();
  const { data, error } = await supabase.rpc('return_to_lobby', { p_room_id: roomId });
  if (error) throw new Error(extractRpcError(error));
  return data as { room: Room };
}
