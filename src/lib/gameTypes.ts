export type RoomStatus =
  | 'lobby'
  | 'nominating'
  | 'category_select'
  | 'category_vote'
  | 'wheel'
  | 'category_reveal'
  | 'preparing'
  | 'drafting'
  | 'auctioning'
  | 'reveal'
  | 'voting'
  | 'round_results'
  | 'finished';

export type StartHandshakePhase = 'loading' | 'countdown' | 'failed';

export interface StartHandshake {
  attempt_id?: string;
  mode?: string;
  category_slug?: string | null;
  roster_user_ids?: string[];
  prepare_expires_at?: string | null;
  countdown_ends_at?: string | null;
  phase?: StartHandshakePhase | string;
  fail_reason?: string | null;
  failed_user_ids?: string[];
  failed_names?: string[];
  failed_at?: string | null;
}

export type RoundStatus =
  | 'nominating'
  | 'category_select'
  | 'category_vote'
  | 'wheel'
  | 'category_reveal'
  | 'drafting'
  | 'auctioning'
  | 'reveal'
  | 'voting'
  | 'complete';

export interface WheelSegment {
  index: number;
  slug: string;
  name: string;
  emoji: string;
  accent: string;
  objective?: string;
  weight: number;
  is_mystery: boolean;
}

export interface WheelPayload {
  mode?: string;
  segments: WheelSegment[];
  built_at?: string;
  winner?: WheelSegment;
}

export interface VoteOption {
  slug: string;
  name: string;
  emoji: string;
  accent: string;
  objective?: string;
}

export interface GameRound {
  id: string;
  room_id: string;
  round_number: number;
  status: RoundStatus;
  selected_category_id: string | null;
  selected_category_slug: string | null;
  was_mystery_slice: boolean;
  wheel_payload: WheelPayload;
  vote_options: VoteOption[];
  nomination_ends_at: string | null;
  phase_started_at: string;
  phase_ends_at: string | null;
  spin_started_at: string | null;
  spin_duration_ms: number | null;
  target_rotation_deg: number | null;
  winning_segment_index: number | null;
  reveal_ends_at: string | null;
  scoring_applied?: boolean;
  result_payload?: ResultPayload;
  group_skips_remaining?: number;
  group_skips_total?: number;
}

export interface ResultPayload {
  headline?: string;
  is_draw?: boolean;
  winner_ids?: string[];
  winner_count?: number;
  max_votes?: number;
  reaction?: string;
}

export interface DraftLineupPick {
  slot_index: number;
  category_item_id: string;
  item_name: string;
  item_family?: string | null;
  price_paid: number;
  is_auto_filled: boolean;
  allocation_kind?: string | null;
  image_url?: string | null;
  image_verified?: boolean | null;
  image_review_status?: string | null;
  meme_tag?: string | null;
  description?: string | null;
}

export interface DraftLineup {
  room_player_id: string;
  display_name: string;
  avatar: string;
  color_theme: ColorTheme;
  score: number;
  is_self: boolean;
  is_host?: boolean;
  budget_remaining: number;
  money_spent: number;
  draft_title: string;
  draft_status: string;
  picks: DraftLineupPick[];
}

export interface RoundScoreRow {
  id?: string;
  round_id: string;
  room_id: string;
  room_player_id: string;
  vote_count: number;
  placement: number;
  points_awarded: number;
  is_winner: boolean;
  meme_award: string | null;
  money_spent: number;
}

export interface LeaderboardRow {
  room_player_id: string;
  display_name: string;
  avatar: string;
  color_theme: ColorTheme;
  score: number;
  rounds_won: number;
  votes_received: number;
  meme_awards: string[];
}

export interface PostDraftCategory {
  id: string;
  slug: string;
  name: string;
  emoji: string;
  objective: string;
  accent: string;
}

export interface PostDraftVoting {
  open: boolean;
  votes_cast: number;
  eligible_voters: number;
  my_vote_target_id: string | null;
  show_totals: boolean;
  totals: Array<{
    room_player_id: string;
    display_name: string;
    avatar: string;
    vote_count: number;
  }>;
  phase_ends_at: string | null;
}

export interface RoundHistoryEntry {
  round_number: number;
  category_slug: string | null;
  result_payload: ResultPayload;
  scores: Array<{
    room_player_id: string;
    placement: number;
    points_awarded: number;
    vote_count: number;
    is_winner: boolean;
    meme_award: string | null;
    display_name: string;
    avatar: string;
  }>;
}

export interface PostDraftState {
  room: Room;
  round: GameRound | null;
  me_room_player_id: string;
  category: PostDraftCategory | null;
  lineups: DraftLineup[];
  voting: PostDraftVoting;
  scores: RoundScoreRow[];
  leaderboard: LeaderboardRow[];
  round_history: RoundHistoryEntry[];
  result_payload: ResultPayload;
  session_payload: Record<string, unknown>;
  server_time: string;
}

export interface CategoryNomination {
  id: string;
  round_id: string;
  room_player_id: string;
  category_slug: string;
  created_at: string;
  updated_at: string;
}

export interface CategoryVote {
  id: string;
  round_id: string;
  room_player_id: string;
  category_slug: string;
  created_at: string;
  updated_at: string;
}

export type CategorySelectionMode = 'wheel_of_brainrot' | 'group_vote' | 'host_pick';
export type WheelMode = 'fair_chaos' | 'democracy_chaos' | 'absolute_brainrot';
export type BrainrotIntensity = 'mild' | 'cooked' | 'unhinged';
export type ColorTheme = 'lime' | 'grape' | 'punch';

export interface Room {
  id: string;
  code: string;
  host_user_id: string;
  status: RoomStatus;
  current_round: number;
  total_rounds: number;
  max_players: number;
  draft_timer_seconds: 30 | 60 | 90 | 120;
  category_selection_mode: CategorySelectionMode;
  wheel_mode: WheelMode;
  brainrot_intensity: BrainrotIntensity;
  is_public: boolean;
  mystery_slice_enabled: boolean;
  no_repeat_categories?: boolean;
  used_category_slugs?: string[];
  nomination_seconds?: number;
  host_grace_seconds: number;
  settings: Record<string, unknown>;
  session_payload?: Record<string, unknown>;
  start_attempt_id?: string | null;
  created_at: string;
  updated_at: string;
  expires_at: string;
}

export interface RoomPlayer {
  id: string;
  room_id: string;
  user_id: string;
  display_name: string;
  avatar: string;
  color_theme: ColorTheme;
  is_host: boolean;
  is_ready: boolean;
  is_connected: boolean;
  is_removed: boolean;
  intentionally_left: boolean;
  prepared_attempt_id?: string | null;
  grace_until?: string | null;
  score: number;
  joined_at: string;
  last_seen_at: string;
}

export function getStartHandshake(room: Room | null | undefined): StartHandshake | null {
  if (!room?.settings || typeof room.settings !== 'object') return null;
  const raw = (room.settings as Record<string, unknown>).start_handshake;
  if (!raw || typeof raw !== 'object') return null;
  return raw as StartHandshake;
}

export interface CreateRoomInput {
  displayName: string;
  avatar: string;
  colorTheme: ColorTheme;
  maxPlayers: number;
  totalRounds: number;
  draftTimerSeconds: 30 | 60 | 90 | 120;
  categorySelectionMode: CategorySelectionMode;
  brainrotIntensity: BrainrotIntensity;
  isPublic: boolean;
  mysterySliceEnabled: boolean;
  wheelMode: WheelMode;
}

export interface JoinRoomInput {
  code: string;
  displayName: string;
  avatar: string;
  colorTheme: ColorTheme;
}

export const AVATAR_OPTIONS = [
  '🎮', '🔥', '💀', '🧠', '🤡', '🐐', '🦊', '🐯', '🦄', '🐸',
  '😎', '😈', '👻', '🤖', '🧃', '🍕', '⚽', '🎯', '🌀', '🇿🇦',
] as const;

export const WAITING_MESSAGES = [
  'Waiting for the squad to lock in…',
  'Someone is still choosing their villain arc.',
  'Negative aura detected in the lobby.',
  'Democracy is buffering.',
  'Host is cooking. Do not disturb.',
  'One more ready check away from chaos.',
] as const;

export function mapRoomError(code: string): { title: string; hint: string } {
  switch (code) {
    case 'ROOM_NOT_FOUND':
      return { title: "Bro, that room code doesn't exist.", hint: 'Double-check the six characters or ask your host to resend the invite.' };
    case 'ROOM_FULL':
      return { title: "The room is cooked. It's full.", hint: 'Ask the host to raise the player cap or open a new room.' };
    case 'GAME_ALREADY_STARTED':
      return { title: 'Your friends already started without you.', hint: 'If you were already in, refresh to reconnect. Otherwise wait for the next lobby.' };
    case 'ROOM_EXPIRED':
      return { title: 'This room has negative aura.', hint: 'It expired. Create a fresh room and share a new code.' };
    case 'PLAYER_REMOVED':
      return { title: 'You got removed from the lobby.', hint: 'Ask the host for a rematch invite — or start your own room.' };
    case 'DISPLAY_NAME_TAKEN':
      return { title: 'That display name is already cooking in this room.', hint: 'Pick a different name and try again.' };
    case 'INVALID_DISPLAY_NAME':
      return { title: 'That name is not it.', hint: 'Use 1–20 characters. No empty vibes.' };
    case 'NEED_MORE_PLAYERS':
      return { title: 'Need at least two players.', hint: 'Share the invite link and wait for one more friend.' };
    case 'PLAYERS_NOT_READY':
      return {
        title: 'Not everyone is ready.',
        hint: 'Every connected player (including the host) must Ready up. Remove disconnected seats before starting.',
      };
    case 'PREPARE_TIMEOUT':
      return {
        title: 'Battle prep timed out.',
        hint: 'A player failed to load in time. Ready up again and retry Start Game.',
      };
    case 'PLAYER_DISCONNECT_PREPARE':
    case 'PLAYER_DISCONNECT_COUNTDOWN':
      return {
        title: 'A player dropped during start.',
        hint: 'Returned to lobby. The disconnected player must Ready up again.',
      };
    case 'PREPARE_FAILED':
    case 'PREPARE_ACK_LOST':
    case 'PREPARE_INVALID':
      return {
        title: 'Could not start the battle.',
        hint: 'Everyone is back in the lobby. Ready up and try again.',
      };
    case 'NOT_IN_START_ROSTER':
      return {
        title: 'You are not in this start roster.',
        hint: 'Wait for the host to return to lobby and start again.',
      };
    case 'INVALID_ATTEMPT':
    case 'PREPARE_NOT_ACTIVE':
    case 'COUNTDOWN_NOT_READY':
      return {
        title: 'Start handshake out of sync.',
        hint: 'Refreshing lobby state — if stuck, ask the host to cancel and retry.',
      };
    case 'HOST_ONLY':
      return { title: 'Host-only move.', hint: 'Only the host can change settings, remove players, or start the game.' };
    case 'NOT_AUTHENTICATED':
      return { title: 'Auth buffer empty.', hint: 'Refresh the page to get a secure anonymous session, then try again.' };
    case 'NOT_A_MEMBER':
      return { title: "You're not in this lobby.", hint: 'Join with the room code first.' };
    case 'NOMINATIONS_CLOSED':
      return { title: 'Nominations already closed.', hint: 'Wait for the wheel or vote phase.' };
    case 'SPIN_ALREADY_STARTED':
      return { title: 'The wheel is already cooking.', hint: 'Duplicate spins are blocked. Watch the spin.' };
    case 'SPIN_IN_PROGRESS':
      return { title: 'Spin still in progress.', hint: 'Let the animation finish before revealing.' };
    case 'WHEEL_NOT_READY':
      return { title: 'Wheel not ready.', hint: 'Close nominations first so segments can be built.' };
    case 'NO_ELIGIBLE_CATEGORIES':
      return { title: 'No eligible categories left.', hint: 'Disable no-repeat or add more categories.' };
    case 'INVALID_CATEGORY':
      return { title: 'That category is not eligible.', hint: 'Pick another from the live library.' };
    case 'INSUFFICIENT_FUNDS':
      return { title: 'Wallet empty. Negative aura.', hint: 'Skip this card or wait for something cheaper.' };
    case 'DRAFT_FULL':
      return { title: 'Five slots locked.', hint: 'Your draft is complete — wait for the squad.' };
    case 'DUPLICATE_ITEM':
      return { title: 'Already drafted that one.', hint: 'No clones. Skip and keep cooking.' };
    case 'DUPLICATE_FAMILY':
      return { title: 'Family feud blocked.', hint: 'You already own a variant of this character.' };
    case 'FEASIBILITY_BLOCK':
      return {
        title: 'Not enough unique items left.',
        hint: 'Skipping here would leave too few eligible cards to finish five picks.',
      };
    case 'INVALID_AMOUNT':
      return { title: 'Invalid price or balance.', hint: 'Amounts must be whole virtual dollars (0 or more).' };
    case 'TIMER_EXPIRED':
      return { title: 'Clock ran out.', hint: 'The server auto-fills remaining slots with affordable cards.' };
    case 'NO_CATEGORY_ITEMS':
      return {
        title: 'Catalog not seeded.',
        hint: 'In Supabase SQL Editor run scripts/SETUP_SEED_AND_REALTIME.sql, then locally: npm run seed:push',
      };
    case 'CATEGORY_NOT_FEASIBLE':
      return { title: 'Category cannot finish a $20 draft.', hint: 'Re-seed with balanced pricing (min five ≤ $20).' };
    case 'CATEGORY_CAPACITY':
      return {
        title: 'Category too small for this lobby.',
        hint: 'Need at least 5 unique characters per player (30 for 6 players). Pick another category or fewer people.',
      };
    case 'OUTBID':
      return {
        title: 'Someone bid first.',
        hint: 'The minimum just went up — your amount was too low. Try again.',
      };
    case 'BID_TIMEOUT':
    case 'PASS_TIMEOUT':
    case 'RPC_TIMEOUT':
    case 'STATE_TIMEOUT':
    case 'FINALIZE_TIMEOUT':
      return {
        title: 'Server took too long.',
        hint: 'Syncing the live auction — check if your bid already landed before tapping again.',
      };
    case 'ACTION_IN_FLIGHT':
      return {
        title: 'Still submitting.',
        hint: 'Wait for the current bid or pass to finish before sending another.',
      };
    case 'AUCTION_PAUSED':
      return {
        title: 'Auction paused.',
        hint: 'Waiting for enough players to reconnect. Your bid and squad are safe.',
      };
    case 'INVALID_BID':
      return {
        title: 'Bid amount rejected.',
        hint: 'Bid must be at least the minimum legal next bid and not above your budget.',
      };
    case 'AUCTION_ALREADY_OPEN':
      return {
        title: 'Next item already live.',
        hint: 'Syncing the current auction — wait a beat and continue.',
      };
    case 'AUCTION_SCHEMA_MISMATCH':
      return {
        title: 'Auction database rules out of date.',
        hint:
          'Apply scripts/SETUP_AUCTION_ZERO_START_V2_8_1.sql in Supabase (starting_price $0). Check the browser console for the exact Postgres error.',
      };
    case 'CANNOT_PASS_WHILE_LEADING':
      return { title: 'You are winning this item.', hint: 'Stay on the bid or wait out the clock.' };
    case 'ALREADY_PASSED':
      return { title: 'You already passed.', hint: 'Wait for the next item.' };
    case 'AUCTION_CLOSED':
      return { title: 'Auction already closed.', hint: 'Watch for the next item.' };
    case 'AUCTION_NOT_FOUND':
      return { title: 'Auction missing.', hint: 'Refresh — the next lot may already be live.' };
    case 'TIMER_NOT_EXPIRED':
      return { title: 'Clock still ticking.', hint: 'Bids stay open until the timer hits zero.' };
    case 'NO_GIVES_LEFT':
      return { title: 'No give-aways left.', hint: 'You get two per round by default.' };
    case 'NOT_OPENER':
      return { title: 'Not your open.', hint: 'Only the current opener can Give before a bid.' };
    case 'GIVE_AFTER_BID':
      return { title: 'Bidding already started.', hint: 'Give is only available before the first bid.' };
    case 'NO_SELF_GIVE':
      return { title: 'Cannot gift yourself.', hint: 'Pick another player with an open slot.' };
    case 'NO_GIVE_TARGET':
      return { title: 'Nobody left to gift.', hint: 'Everyone else already has five picks.' };
    case 'INVALID_GIVE_TARGET':
      return { title: 'That player cannot receive this.', hint: 'They may already have a full lineup.' };
    case 'ALREADY_LEADING':
      return {
        title: "You're already winning.",
        hint: 'You cannot raise your own bid. Wait for another player or the clock.',
      };
    case 'GIVE_DISABLED':
      return { title: 'Give is disabled.', hint: 'Arena V2.2 uses Bid and Pass only.' };
    case 'DRAFT_NOT_READY':
      return { title: 'Draft decks not dealt yet.', hint: 'Apply the Milestone 4 SQL migration and re-enter drafting.' };
    case 'REACTION_RATE_LIMIT':
      return { title: 'Slow down, reaction merchant.', hint: 'Wait a couple seconds between emoji spam.' };
    case 'INVALID_REACTION':
      return { title: 'Unknown reaction.', hint: 'Use one of the preset reaction buttons.' };
    case 'REVEAL_NOT_READY':
      return { title: 'Reveal not ready.', hint: 'Wait until every draft is locked.' };
    case 'NO_SELF_VOTE':
      return { title: 'Self-voting is allowed now.', hint: 'Refresh if you still see this — apply the V2.6 SQL script.' };
    case 'INVALID_VOTE_TARGET':
      return { title: 'That draft is not eligible.', hint: 'Vote for an active player in this round.' };
    case 'VOTING_CLOSED':
      return { title: 'Voting is closed.', hint: 'Wait for the results screen.' };
    case 'NOT_READY_FOR_NEXT_ROUND':
      return { title: 'Next round is locked.', hint: 'Finish voting first, or the session is already complete.' };
    case 'SESSION_COMPLETE':
      return { title: 'Session complete.', hint: 'Check the final leaderboard or hit Play Again.' };
    case 'NOT_READY_FOR_PLAY_AGAIN':
      return { title: 'Play Again is locked.', hint: 'Finish the session before resetting the room.' };
    case 'SESSION_NOT_FINISHED':
      return { title: 'This game is still being finalised.', hint: 'Finish results first, then Return to Lobby.' };
    case 'DUPLICATE_ROUND':
    case 'START_CONFLICT':
      return {
        title: 'Unable to start the game. Please retry.',
        hint: 'The previous session may still be settling. Wait a second and try Start Game again.',
      };
    case 'INVALID_DRAFT_TIMER':
      return { title: 'Invalid timer setting.', hint: 'Choose 10, 15, 20, 30, 45, or 60 seconds.' };
    default:
      return {
        title: 'Unable to start the game. Please retry.',
        hint: 'If it keeps failing, wait a moment or ask the host to Return to Lobby again.',
      };
  }
}

export function extractRpcError(err: unknown): string {
  if (!err || typeof err !== 'object') return 'UNKNOWN';
  const maybe = err as { message?: string; code?: string; details?: string; hint?: string };
  const raw = `${maybe.message ?? ''} ${maybe.details ?? ''} ${maybe.hint ?? ''}`.toUpperCase();
  const known = [
    'ROOM_NOT_FOUND',
    'ROOM_FULL',
    'GAME_ALREADY_STARTED',
    'ROOM_EXPIRED',
    'PLAYER_REMOVED',
    'DISPLAY_NAME_TAKEN',
    'INVALID_DISPLAY_NAME',
    'NEED_MORE_PLAYERS',
    'PLAYERS_NOT_READY',
    'PREPARE_TIMEOUT',
    'PLAYER_DISCONNECT_PREPARE',
    'PLAYER_DISCONNECT_COUNTDOWN',
    'PREPARE_FAILED',
    'PREPARE_ACK_LOST',
    'PREPARE_INVALID',
    'NOT_IN_START_ROSTER',
    'INVALID_ATTEMPT',
    'PREPARE_NOT_ACTIVE',
    'COUNTDOWN_NOT_READY',
    'HOST_ONLY',
    'NOT_AUTHENTICATED',
    'NOT_A_MEMBER',
    'INVALID_MAX_PLAYERS',
    'INVALID_ROUNDS',
    'INVALID_DRAFT_TIMER',
    'MAX_PLAYERS_BELOW_CURRENT',
    'NOMINATIONS_CLOSED',
    'SPIN_ALREADY_STARTED',
    'SPIN_IN_PROGRESS',
    'WHEEL_NOT_READY',
    'NO_ELIGIBLE_CATEGORIES',
    'INVALID_CATEGORY',
    'VOTING_CLOSED',
    'ROUND_NOT_FOUND',
    'INSUFFICIENT_FUNDS',
    'DRAFT_FULL',
    'DUPLICATE_ITEM',
    'DUPLICATE_FAMILY',
    'FEASIBILITY_BLOCK',
    'INVALID_AMOUNT',
    'TIMER_EXPIRED',
    'TIMER_NOT_EXPIRED',
    'NO_CATEGORY_ITEMS',
    'CATEGORY_NOT_FEASIBLE',
    'CATEGORY_CAPACITY',
    'DRAFT_NOT_READY',
    'DRAFT_CLOSED',
    'DRAFT_ALREADY_COMPLETE',
    'NO_CARD',
    'INVALID_ACTION',
    'INVALID_BID',
    'OUTBID',
    'CANNOT_PASS_WHILE_LEADING',
    'ALREADY_PASSED',
    'AUCTION_CLOSED',
    'AUCTION_NOT_FOUND',
    'AUCTION_ALREADY_OPEN',
    'AUCTION_PAUSED',
    'NO_GIVES_LEFT',
    'NOT_OPENER',
    'GIVE_AFTER_BID',
    'NO_SELF_GIVE',
    'NO_GIVE_TARGET',
    'INVALID_GIVE_TARGET',
    'ALREADY_LEADING',
    'GIVE_DISABLED',
    'REACTION_RATE_LIMIT',
    'INVALID_REACTION',
    'REVEAL_NOT_READY',
    'NO_SELF_VOTE',
    'INVALID_VOTE_TARGET',
    'NOT_READY_FOR_NEXT_ROUND',
    'SESSION_COMPLETE',
    'NOT_READY_FOR_PLAY_AGAIN',
    'SESSION_NOT_FINISHED',
    'DUPLICATE_ROUND',
    'START_CONFLICT',
    'INVALID_DRAFT_TIMER',
  ];
  for (const code of known) {
    if (raw.includes(code)) return code;
  }
  // Postgres unique_violation when round_number collides (pre-V2.4 bug)
  if (maybe.code === '23505' || raw.includes('ROUNDS_ROOM_ID_ROUND_NUMBER') || raw.includes('DUPLICATE KEY')) {
    return 'DUPLICATE_ROUND';
  }
  if (
    maybe.code === '23514' ||
    raw.includes('CHECK CONSTRAINT') ||
    raw.includes('VIOLATES CHECK')
  ) {
    return 'AUCTION_SCHEMA_MISMATCH';
  }
  return maybe.message || 'UNKNOWN';
}

/** Log full PostgREST / Postgres payload for RPC failures (devtools). */
export function logSupabaseRpcError(scope: string, err: unknown): void {
  if (typeof console === 'undefined' || !err || typeof err !== 'object') return;
  const e = err as { message?: string; code?: string; details?: string; hint?: string };
  console.error(`[${scope}]`, {
    message: e.message,
    code: e.code,
    details: e.details,
    hint: e.hint,
  });
}

export interface DraftCardView {
  item_id?: string;
  key?: string;
  name: string;
  price: number;
  description?: string;
  meme_tag?: string | null;
  family?: string | null;
  image_url?: string | null;
}

export interface DraftPickView {
  id: string;
  slot_index: number;
  price_paid: number;
  item_name: string;
  item_family?: string | null;
  category_item_id: string;
  is_auto_filled: boolean;
}

export interface DraftOpponentProgress {
  room_player_id: string;
  display_name: string;
  avatar: string;
  color_theme: ColorTheme;
  picks_count: number;
  draft_status: 'drafting' | 'completed' | 'timeout_completed';
  is_connected: boolean;
  is_self: boolean;
}

export interface DraftReactionView {
  id: string;
  reaction_key: string;
  message: string | null;
  room_player_id: string;
  display_name: string;
  avatar: string;
  created_at: string;
}

export interface DraftStatePayload {
  room: Room;
  round: Pick<
    GameRound,
    | 'id'
    | 'room_id'
    | 'round_number'
    | 'status'
    | 'selected_category_id'
    | 'selected_category_slug'
    | 'phase_started_at'
    | 'phase_ends_at'
    | 'was_mystery_slice'
  >;
  me: {
    room_player_id: string;
    budget_remaining: number;
    picks_count: number;
    current_card_index: number;
    draft_status: 'drafting' | 'completed' | 'timeout_completed';
    draft_title: string | null;
    completed_at: string | null;
    current_card: DraftCardView | null;
    can_buy: boolean;
    can_skip: boolean;
    buy_block_reason?: string | null;
    skip_block_reason?: string | null;
    picks: DraftPickView[];
  };
  opponents: DraftOpponentProgress[];
  reactions: DraftReactionView[];
  server_time: string;
  deadline_passed: boolean;
}

export interface AuctionItemView {
  id: string;
  name: string;
  price_catalog: number;
  description?: string | null;
  image_url?: string | null;
  image_verified?: boolean | null;
  image_review_status?: string | null;
  meme_tag?: string | null;
}

export interface AuctionView {
  id: string;
  status: 'open' | 'awarded' | 'skipped' | 'cancelled';
  sequence_index: number;
  starting_price: number;
  current_bid: number | null;
  display_price?: number;
  next_bid: number | null;
  min_next_bid?: number | null;
  waiting_for_first_bid?: boolean;
  opens_at?: string;
  ends_at: string;
  extended: boolean;
  highest_bidder_id: string | null;
  highest_bidder_name?: string | null;
  highest_bidder_avatar?: string | null;
  opener_room_player_id?: string | null;
  allocation_kind?: 'purchased' | 'forced' | 'gifted' | null;
  passed_ids: string[];
  item: AuctionItemView | null;
}

export interface AuctionPlayerStrip {
  room_player_id: string;
  display_name: string;
  avatar: string;
  budget_remaining: number;
  picks_count: number;
  gives_remaining?: number;
  protected_passes?: number;
  is_self: boolean;
  is_spectator: boolean;
  is_connected: boolean;
  is_opener?: boolean;
  has_passed?: boolean;
  is_leading?: boolean;
  auction_status?: string;
  pass_used_protection?: boolean;
  has_bid_this_auction?: boolean;
}

export interface AuctionSquadPick {
  slot_index: number;
  item_name: string;
  price_paid: number;
  allocation_kind?: 'purchased' | 'forced' | 'gifted' | null;
  image_url?: string | null;
  image_verified?: boolean | null;
  image_review_status?: string | null;
  category_item_id?: string;
}

export interface AuctionSquadView {
  room_player_id: string;
  display_name: string;
  avatar: string;
  budget_remaining: number;
  picks_count: number;
  protected_passes?: number;
  is_self: boolean;
  squad_locked: boolean;
  picks: AuctionSquadPick[];
}

export interface AuctionStatePayload {
  room: Room;
  round: GameRound;
  me_room_player_id: string;
  category: {
    id: string;
    slug: string;
    name: string;
    emoji: string;
    objective?: string;
  } | null;
  auction: AuctionView | null;
  me: {
    budget_remaining: number;
    picks_count: number;
    protected_passes?: number;
    draft_status: string;
    picks: DraftPickView[];
    is_spectator: boolean;
    has_passed: boolean;
    is_leading: boolean;
    is_opener?: boolean;
    auction_status?: string;
    cannot_afford_next_bid?: boolean;
    can_bid: boolean;
    can_pass: boolean;
    can_give?: boolean;
  };
  squads?: AuctionSquadView[];
  give_targets?: unknown[];
  last_outcome?: {
    kind?: string;
    item_name?: string;
    price?: number;
    room_player_id?: string;
    at?: string;
  };
  last_resolution?: 'skipped' | 'forced' | 'sold' | null;
  players: AuctionPlayerStrip[];
  server_time: string;
  /** Monotonic-ish server sync token (V3.16+) for rejecting stale Realtime refreshes. */
  state_version?: number;
  keep_reserve?: boolean;
  arena_version?: string;
}
