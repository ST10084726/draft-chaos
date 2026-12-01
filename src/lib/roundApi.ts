import { getSupabase } from '@/lib/supabase';
import { extractRpcError } from '@/lib/gameTypes';
import type {
  CategoryNomination,
  CategoryVote,
  GameRound,
  Room,
} from '@/lib/gameTypes';

export async function getRoundState(roomId: string) {
  const supabase = getSupabase();
  const { data, error } = await supabase.rpc('get_round_state', { p_room_id: roomId });
  if (error) throw new Error(extractRpcError(error));
  const payload = data as {
    room: Room;
    round: GameRound | null;
    nominations: CategoryNomination[];
    votes: CategoryVote[];
    server_time: string;
  };
  return {
    room: payload.room,
    round: payload.round,
    nominations: payload.nominations ?? [],
    votes: payload.votes ?? [],
    serverTime: payload.server_time,
  };
}

export async function nominateCategory(roundId: string, categorySlug: string) {
  const supabase = getSupabase();
  const { data, error } = await supabase.rpc('nominate_category', {
    p_round_id: roundId,
    p_category_slug: categorySlug,
  });
  if (error) throw new Error(extractRpcError(error));
  return data;
}

export async function closeNominations(roundId: string) {
  const supabase = getSupabase();
  const { data, error } = await supabase.rpc('close_nominations', { p_round_id: roundId });
  if (error) throw new Error(extractRpcError(error));
  return data as { room: Room; round: GameRound };
}

export async function spinWheel(roundId: string) {
  const supabase = getSupabase();
  const { data, error } = await supabase.rpc('spin_wheel', { p_round_id: roundId });
  if (error) throw new Error(extractRpcError(error));
  return data;
}

export async function finalizeWheelReveal(roundId: string) {
  const supabase = getSupabase();
  const { data, error } = await supabase.rpc('finalize_wheel_reveal', { p_round_id: roundId });
  if (error) throw new Error(extractRpcError(error));
  return data as { room: Room; round: GameRound };
}

export async function castCategoryVote(roundId: string, categorySlug: string) {
  const supabase = getSupabase();
  const { data, error } = await supabase.rpc('cast_category_vote', {
    p_round_id: roundId,
    p_category_slug: categorySlug,
  });
  if (error) throw new Error(extractRpcError(error));
  return data;
}

export async function finalizeCategoryVotes(roundId: string) {
  const supabase = getSupabase();
  const { data, error } = await supabase.rpc('finalize_category_votes', { p_round_id: roundId });
  if (error) throw new Error(extractRpcError(error));
  return data as { room: Room; round: GameRound };
}

export async function beginDrafting(roundId: string) {
  const supabase = getSupabase();
  const { data, error } = await supabase.rpc('begin_drafting', { p_round_id: roundId });
  if (error) throw new Error(extractRpcError(error));
  return data as { room: Room; round: GameRound; draft_engine_ready: boolean; message: string };
}
