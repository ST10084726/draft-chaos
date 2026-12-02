import { getSupabase } from '@/lib/supabase';
import { extractRpcError } from '@/lib/gameTypes';
import type { AuctionStatePayload, GameRound, Room } from '@/lib/gameTypes';

export async function getAuctionState(roundId: string) {
  const supabase = getSupabase();
  const { data, error } = await supabase.rpc('get_auction_state', { p_round_id: roundId });
  if (error) throw new Error(extractRpcError(error));
  return data as AuctionStatePayload;
}

export async function lockCategoryForAuction(roundId: string, categorySlug: string) {
  const supabase = getSupabase();
  const { data, error } = await supabase.rpc('lock_category_for_auction', {
    p_round_id: roundId,
    p_category_slug: categorySlug,
  });
  if (error) throw new Error(extractRpcError(error));
  return data as AuctionStatePayload;
}

export async function beginAuctionWheel(roundId: string) {
  const supabase = getSupabase();
  const { data, error } = await supabase.rpc('begin_auction_wheel', { p_round_id: roundId });
  if (error) throw new Error(extractRpcError(error));
  return data as { room: Room; round: GameRound };
}

export async function startAuctionRound(roundId: string) {
  const supabase = getSupabase();
  const { data, error } = await supabase.rpc('start_auction_round', { p_round_id: roundId });
  if (error) throw new Error(extractRpcError(error));
  return data as AuctionStatePayload;
}

export async function placeAuctionBid(auctionId: string, amount: number) {
  const supabase = getSupabase();
  const { data, error } = await supabase.rpc('place_auction_bid', {
    p_auction_id: auctionId,
    p_amount: amount,
  });
  if (error) throw new Error(extractRpcError(error));
  return data as AuctionStatePayload;
}

export async function passAuction(auctionId: string) {
  const supabase = getSupabase();
  const { data, error } = await supabase.rpc('pass_auction', { p_auction_id: auctionId });
  if (error) throw new Error(extractRpcError(error));
  return data as AuctionStatePayload;
}

export async function finalizeAuction(auctionId: string) {
  const supabase = getSupabase();
  const { data, error } = await supabase.rpc('finalize_auction', { p_auction_id: auctionId });
  if (error) throw new Error(extractRpcError(error));
  return data as AuctionStatePayload;
}

/** Gift/Give removed in Arena V2.2 — backend also raises GIVE_DISABLED. */
export async function giveAuction(..._args: unknown[]): Promise<never> {
  void _args;
  throw new Error('GIVE_DISABLED');
}
