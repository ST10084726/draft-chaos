import { getSupabase } from '@/lib/supabase';
import { extractRpcError } from '@/lib/gameTypes';
import type { AuctionStatePayload, GameRound, Room } from '@/lib/gameTypes';
import { withTimeout } from '@/lib/rpcTimeout';

/** Soft client ceiling — server statement_timeout should be similar (see SETUP_MP_BID_RELIABILITY_V317.sql). */
export const AUCTION_RPC_TIMEOUT_MS = 10_000;
export const AUCTION_REFRESH_TIMEOUT_MS = 8_000;

export async function getAuctionState(roundId: string, timeoutMs = AUCTION_REFRESH_TIMEOUT_MS) {
  const supabase = getSupabase();
  const data = await withTimeout(
    (async () => {
      const { data, error } = await supabase.rpc('get_auction_state', { p_round_id: roundId });
      if (error) throw new Error(extractRpcError(error));
      return data as AuctionStatePayload;
    })(),
    timeoutMs,
    'STATE_TIMEOUT',
  );
  return data;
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

function isUnknownRpcArg(error: { message?: string; code?: string; details?: string } | null): boolean {
  const blob = `${error?.message ?? ''} ${error?.details ?? ''} ${error?.code ?? ''}`.toLowerCase();
  return (
    blob.includes('could not find the function') ||
    blob.includes('p_client_action_id') ||
    blob.includes('pgrst202') ||
    blob.includes('does not exist')
  );
}

export async function placeAuctionBid(
  auctionId: string,
  amount: number,
  clientActionId?: string | null,
  timeoutMs = AUCTION_RPC_TIMEOUT_MS,
) {
  const supabase = getSupabase();
  return withTimeout(
    (async () => {
      const withId = Boolean(clientActionId);
      let { data, error } = await supabase.rpc('place_auction_bid', {
        p_auction_id: auctionId,
        p_amount: amount,
        ...(withId ? { p_client_action_id: clientActionId } : {}),
      });
      if (error && withId && isUnknownRpcArg(error)) {
        ({ data, error } = await supabase.rpc('place_auction_bid', {
          p_auction_id: auctionId,
          p_amount: amount,
        }));
      }
      if (error) throw new Error(extractRpcError(error));
      return data as AuctionStatePayload;
    })(),
    timeoutMs,
    'BID_TIMEOUT',
  );
}

export async function passAuction(
  auctionId: string,
  clientActionId?: string | null,
  timeoutMs = AUCTION_RPC_TIMEOUT_MS,
) {
  const supabase = getSupabase();
  return withTimeout(
    (async () => {
      const withId = Boolean(clientActionId);
      let { data, error } = await supabase.rpc('pass_auction', {
        p_auction_id: auctionId,
        ...(withId ? { p_client_action_id: clientActionId } : {}),
      });
      if (error && withId && isUnknownRpcArg(error)) {
        ({ data, error } = await supabase.rpc('pass_auction', {
          p_auction_id: auctionId,
        }));
      }
      if (error) throw new Error(extractRpcError(error));
      return data as AuctionStatePayload;
    })(),
    timeoutMs,
    'PASS_TIMEOUT',
  );
}

export async function finalizeAuction(auctionId: string, timeoutMs = AUCTION_RPC_TIMEOUT_MS) {
  const supabase = getSupabase();
  return withTimeout(
    (async () => {
      const { data, error } = await supabase.rpc('finalize_auction', { p_auction_id: auctionId });
      if (error) throw new Error(extractRpcError(error));
      return data as AuctionStatePayload;
    })(),
    timeoutMs,
    'FINALIZE_TIMEOUT',
  );
}

/** Gift/Give removed in Arena V2.2 — backend also raises GIVE_DISABLED. */
export async function giveAuction(..._args: unknown[]): Promise<never> {
  void _args;
  throw new Error('GIVE_DISABLED');
}
