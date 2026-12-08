import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';

test('V3.15 SQL excludes disconnected players from auction_incomplete_players', () => {
  const sql = readFileSync('supabase/migrations/20261208160000_mobile_mp_v315.sql', 'utf8');
  assert.match(sql, /apply_room_presence_stale/);
  assert.match(sql, /room_presence_grace_seconds/);
  assert.match(sql, /AND rp\.is_connected = true/);
  assert.match(sql, /image_review_status/);
});

test('useRoomPresence wired in gameplay router', () => {
  const src = readFileSync('src/components/game/GamePhaseRouter.tsx', 'utf8');
  assert.match(src, /useRoomPresence/);
});

test('useAuctionState debounces realtime refresh and scopes bid/pass events', () => {
  const src = readFileSync('src/hooks/useAuctionState.ts', 'utf8');
  assert.match(src, /REFRESH_DEBOUNCE_MS/);
  assert.match(src, /auction_id/);
  assert.match(src, /filter: `round_id=eq\.\$\{roundId\}`/);
});

test('ItemImage uses resolveGameImageUrl and load cache', () => {
  const src = readFileSync('src/components/ItemImage.tsx', 'utf8');
  assert.match(src, /resolveGameImageUrl/);
  assert.match(src, /referrerPolicy/);
  assert.match(src, /syncLoadedFromDom/);
  assert.match(src, /clearImageUrlFailure/);
});

test('Arena mobile squad shows names and FREE badge', () => {
  const src = readFileSync('src/components/game/ArenaPersonalSquadStrip.tsx', 'utf8');
  assert.match(src, /line-clamp-2/);
  assert.match(src, /FREE/);
  assert.match(src, /arena-squad-meta/);
});

test('AuctionBoard free pick banner and preload', () => {
  const src = readFileSync('src/components/game/AuctionBoard.tsx', 'utf8');
  assert.match(src, /free-pick-banner/);
  assert.match(src, /preloadGameplayImages/);
  assert.match(src, /FREE PICK ACQUIRED/);
});