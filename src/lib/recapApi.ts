import { getSupabase } from '@/lib/supabase';
import type { RecapPayload } from '@/lib/draftRecap';

export async function createGameRecapShare(roundId: string, payload: RecapPayload) {
  const sb = getSupabase();
  const { data, error } = await sb.rpc('create_game_recap_share', {
    p_round_id: roundId,
    p_payload: payload,
  });
  if (error) throw error;
  return data as { share_token: string; path: string; expires_at?: string };
}

export async function fetchGameRecapShare(token: string) {
  const sb = getSupabase();
  const { data, error } = await sb.rpc('get_game_recap_share', { p_token: token });
  if (error) throw error;
  return data as { share_token: string; payload: RecapPayload; created_at: string; expires_at?: string };
}
