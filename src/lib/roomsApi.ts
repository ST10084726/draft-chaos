import { getSupabase } from '@/lib/supabase';
import type {
  CreateRoomInput,
  JoinRoomInput,
  Room,
  RoomPlayer,
} from '@/lib/gameTypes';
import { extractRpcError, logSupabaseRpcError } from '@/lib/gameTypes';

type RoomPayload = { room: Room; player: RoomPlayer; reconnected?: boolean };

function asRoomPayload(data: unknown): RoomPayload {
  const payload = data as RoomPayload;
  if (!payload?.room?.id || !payload?.player?.id) {
    throw new Error('Malformed room response');
  }
  return payload;
}

export async function createRoom(input: CreateRoomInput): Promise<RoomPayload> {
  const supabase = getSupabase();
  const { data, error } = await supabase.rpc('create_room', {
    p_display_name: input.displayName,
    p_avatar: input.avatar,
    p_color_theme: input.colorTheme,
    p_max_players: input.maxPlayers,
    p_total_rounds: input.totalRounds,
    p_draft_timer_seconds: input.draftTimerSeconds,
    p_category_selection_mode: input.categorySelectionMode,
    p_brainrot_intensity: input.brainrotIntensity,
    p_is_public: input.isPublic,
    p_mystery_slice_enabled: input.mysterySliceEnabled,
    p_wheel_mode: input.wheelMode,
  });
  if (error) throw new Error(extractRpcError(error));
  return asRoomPayload(data);
}

export async function joinRoom(input: JoinRoomInput): Promise<RoomPayload> {
  const supabase = getSupabase();
  const { data, error } = await supabase.rpc('join_room', {
    p_code: input.code.trim().toUpperCase(),
    p_display_name: input.displayName,
    p_avatar: input.avatar,
    p_color_theme: input.colorTheme,
  });
  if (error) throw new Error(extractRpcError(error));
  return asRoomPayload(data);
}

export async function getRoomLobby(code: string): Promise<{ room: Room; players: RoomPlayer[] }> {
  const supabase = getSupabase();
  const { data, error } = await supabase.rpc('get_room_lobby', {
    p_code: code.trim().toUpperCase(),
  });
  if (error) throw new Error(extractRpcError(error));
  const payload = data as { room: Room; players: RoomPlayer[] };
  return { room: payload.room, players: payload.players ?? [] };
}

export async function setReady(roomId: string, ready: boolean) {
  const supabase = getSupabase();
  const { data, error } = await supabase.rpc('set_ready', {
    p_room_id: roomId,
    p_ready: ready,
  });
  if (error) throw new Error(extractRpcError(error));
  return data as { player: RoomPlayer };
}

export async function leaveRoom(roomId: string) {
  const supabase = getSupabase();
  const { data, error } = await supabase.rpc('leave_room', { p_room_id: roomId });
  if (error) throw new Error(extractRpcError(error));
  return data;
}

export async function startGame(roomId: string) {
  return startLiveAuction(roomId, 'random');
}

export type LiveAuctionStartMode = 'random' | 'choose' | 'wheel';

export async function startLiveAuction(
  roomId: string,
  mode: LiveAuctionStartMode = 'random',
  categorySlug?: string | null,
) {
  return beginGamePrepare(roomId, mode, categorySlug);
}

export async function beginGamePrepare(
  roomId: string,
  mode: LiveAuctionStartMode = 'random',
  categorySlug?: string | null,
) {
  const supabase = getSupabase();
  const { data, error } = await supabase.rpc('begin_game_prepare', {
    p_room_id: roomId,
    p_mode: mode,
    p_category_slug: categorySlug ?? null,
  });
  if (error) {
    // Fallback when V3.18 SQL not applied yet — legacy immediate start
    if (/function .*begin_game_prepare/i.test(error.message ?? '')) {
      const legacy = await supabase.rpc('start_live_auction', {
        p_room_id: roomId,
        p_mode: mode,
        p_category_slug: categorySlug ?? null,
      });
      if (legacy.error) {
        logSupabaseRpcError('start_live_auction', legacy.error);
        throw new Error(extractRpcError(legacy.error));
      }
      return legacy.data as { room: Room; already_started?: boolean; mode?: string };
    }
    logSupabaseRpcError('begin_game_prepare', error);
    throw new Error(extractRpcError(error));
  }
  return data as {
    room: Room;
    start_attempt_id?: string;
    already_preparing?: boolean;
    prepare_expires_at?: string;
  };
}

export async function ackGamePrepare(roomId: string, attemptId: string) {
  const supabase = getSupabase();
  const { data, error } = await supabase.rpc('ack_game_prepare', {
    p_room_id: roomId,
    p_attempt_id: attemptId,
  });
  if (error) {
    logSupabaseRpcError('ack_game_prepare', error);
    throw new Error(extractRpcError(error));
  }
  return data as { ok: boolean; stale?: boolean; room: Room };
}

export async function advanceGamePrepare(roomId: string) {
  const supabase = getSupabase();
  const { data, error } = await supabase.rpc('advance_game_prepare', {
    p_room_id: roomId,
  });
  if (error) {
    logSupabaseRpcError('advance_game_prepare', error);
    throw new Error(extractRpcError(error));
  }
  return data as {
    room: Room;
    advanced?: boolean;
    phase?: string;
    cancelled?: boolean;
    fail_reason?: string;
    failed_names?: string[];
    countdown_ends_at?: string;
    waiting_user_ids?: string[];
    already_started?: boolean;
  };
}

export async function cancelGamePrepare(roomId: string, reason = 'HOST_CANCELLED') {
  const supabase = getSupabase();
  const { data, error } = await supabase.rpc('cancel_game_prepare', {
    p_room_id: roomId,
    p_reason: reason,
  });
  if (error) {
    logSupabaseRpcError('cancel_game_prepare', error);
    throw new Error(extractRpcError(error));
  }
  return data as { room: Room; cancelled?: boolean; fail_reason?: string; failed_names?: string[] };
}

export async function removePlayer(roomId: string, targetUserId: string) {
  const supabase = getSupabase();
  const { data, error } = await supabase.rpc('remove_player', {
    p_room_id: roomId,
    p_target_user_id: targetUserId,
  });
  if (error) throw new Error(extractRpcError(error));
  return data;
}

export async function setAuctionPreferences(
  roomId: string,
  patch: Partial<{ keepReserve: boolean; auctionSeconds: number; givesEach: number }>,
) {
  const supabase = getSupabase();
  const { data, error } = await supabase.rpc('set_auction_preferences', {
    p_room_id: roomId,
    p_keep_reserve: patch.keepReserve ?? null,
    p_auction_seconds: patch.auctionSeconds ?? null,
    p_gives_each: patch.givesEach ?? null,
  });
  if (error) throw new Error(extractRpcError(error));
  return data as { room: Room };
}

export async function updateRoomSettings(
  roomId: string,
  patch: Partial<{
    maxPlayers: number;
    totalRounds: number;
    draftTimerSeconds: number;
    categorySelectionMode: string;
    brainrotIntensity: string;
    isPublic: boolean;
    mysterySliceEnabled: boolean;
    wheelMode: string;
  }>,
) {
  const supabase = getSupabase();
  const { data, error } = await supabase.rpc('update_room_settings', {
    p_room_id: roomId,
    p_max_players: patch.maxPlayers ?? null,
    p_total_rounds: patch.totalRounds ?? null,
    p_draft_timer_seconds: patch.draftTimerSeconds ?? null,
    p_category_selection_mode: patch.categorySelectionMode ?? null,
    p_brainrot_intensity: patch.brainrotIntensity ?? null,
    p_is_public: patch.isPublic ?? null,
    p_mystery_slice_enabled: patch.mysterySliceEnabled ?? null,
    p_wheel_mode: patch.wheelMode ?? null,
  });
  if (error) throw new Error(extractRpcError(error));
  return data as { room: Room };
}

export async function heartbeat(roomId: string) {
  const supabase = getSupabase();
  const { data, error } = await supabase.rpc('heartbeat', { p_room_id: roomId });
  if (error) throw new Error(extractRpcError(error));
  return data;
}

export async function markDisconnected(roomId: string) {
  const supabase = getSupabase();
  const { error } = await supabase.rpc('mark_disconnected', { p_room_id: roomId });
  if (error) throw new Error(extractRpcError(error));
}

export async function transferHostIfNeeded(roomId: string) {
  const supabase = getSupabase();
  const { data, error } = await supabase.rpc('transfer_host_if_needed', { p_room_id: roomId });
  if (error) throw new Error(extractRpcError(error));
  return data as { transferred: boolean; room: Room; new_host_user_id?: string };
}
