import assert from 'node:assert/strict';
import { readFileSync, existsSync } from 'node:fs';
import test from 'node:test';

test('Phase 1 bid reliability SQL + client timeout helpers exist', () => {
  assert.ok(existsSync('scripts/SETUP_MP_BID_RELIABILITY_V317.sql'));
  const bid = readFileSync('scripts/SETUP_MP_BID_RELIABILITY_V317.sql', 'utf8');
  assert.match(bid, /p_client_action_id/);
  assert.match(bid, /statement_timeout/);

  const api = readFileSync('src/lib/auctionApi.ts', 'utf8');
  assert.match(api, /withRpcTimeout|rpcTimeout|RPC_TIMEOUT|client_action_id|p_client_action_id/);
});

test('Phase 2 lobby ready uses is_ready and server PLAYERS_NOT_READY', () => {
  const lobby = readFileSync('src/pages/LobbyPage.tsx', 'utf8');
  assert.match(lobby, /Ready up|is_ready|setReady/);
  assert.match(lobby, /allConnectedReady|canStart/);

  const sql = readFileSync('scripts/SETUP_LOBBY_READY_V317.sql', 'utf8');
  assert.match(sql, /PLAYERS_NOT_READY/);
  assert.match(sql, /is_ready = false/);
});

test('Phase 3 game-start handshake prepare → ack → countdown → commit', () => {
  const sql = readFileSync('scripts/SETUP_GAME_START_HANDSHAKE_V318.sql', 'utf8');
  assert.match(sql, /begin_game_prepare/);
  assert.match(sql, /ack_game_prepare/);
  assert.match(sql, /advance_game_prepare/);
  assert.match(sql, /commit_live_auction_start/);
  assert.match(sql, /'preparing'/);
  assert.match(sql, /start_attempt_id/);
  assert.doesNotMatch(sql.slice(sql.indexOf('begin_game_prepare'), sql.indexOf('ack_game_prepare')), /start_auction_round/);

  const ui = readFileSync('src/components/game/GameStartHandshake.tsx', 'utf8');
  assert.match(ui, /Preparing Battle/);
  assert.match(ui, /ackGamePrepare/);
  assert.match(ui, /advanceGamePrepare/);
});

test('Phase 4 disconnect grace + auction pause', () => {
  const sql = readFileSync('scripts/SETUP_DISCONNECT_PAUSE_V319.sql', 'utf8');
  assert.match(sql, /grace_until/);
  assert.match(sql, /sync_auction_connection_pause/);
  assert.match(sql, /AUCTION_PAUSED|paused_at/);
  assert.match(sql, /EVERYONE_DISCONNECTED/);
  assert.match(sql, /INSUFFICIENT_PLAYERS/);

  const board = readFileSync('src/components/game/AuctionBoard.tsx', 'utf8');
  assert.match(board, /arena-auction-paused|auctionPaused/);
});

test('Phase 5 recap export forces SVG data URI fallback (not external URL loop)', () => {
  const prep = readFileSync('src/lib/recapImagePrep.ts', 'utf8');
  assert.match(prep, /fallbackImageDataUri/);
  assert.match(prep, /loadSvgFallback/);
  assert.match(prep, /isExportCorsFriendlyUrl/);
  assert.doesNotMatch(prep, /resolveGameImageDisplay/);
});

test('Phase 6 recap layout grows cards into unused canvas space', () => {
  const recap = readFileSync('src/lib/draftRecap.ts', 'utf8');
  assert.match(recap, /Grow cards into unused/);
  const layout = readFileSync('src/lib/recapLayout.ts', 'utf8');
  assert.match(layout, /cardHeight = format === 'landscape' \? 380 : 340/);
});

test('Phase 7 Dream Cast is in public category library + SQL activator', () => {
  const cats = readFileSync('src/data/categories.ts', 'utf8');
  assert.match(cats, /slug: 'dream-cast'/);
  assert.match(cats, /name: 'Dream Cast'/);
  assert.match(cats, /group: 'Celebrities'/);

  assert.ok(existsSync('scripts/SETUP_DREAM_CAST_PUBLIC_V320.sql'));
  const sql = readFileSync('scripts/SETUP_DREAM_CAST_PUBLIC_V320.sql', 'utf8');
  assert.match(sql, /slug = 'dream-cast'/);
  assert.match(sql, /is_active = true/);
  assert.doesNotMatch(sql, /DELETE FROM categor/i);
  assert.doesNotMatch(sql, /approved_asset_id\s*=/);
});
