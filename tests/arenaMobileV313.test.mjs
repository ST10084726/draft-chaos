import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import test from 'node:test';

test('mobile arena uses single chrome and docked bid panel', () => {
  const board = readFileSync('src/components/game/AuctionBoard.tsx', 'utf8');
  const app = readFileSync('src/App.tsx', 'utf8');
  assert.match(board, /arena-mobile-bid-dock/);
  assert.match(board, /grid-rows-\[auto_1fr_auto_auto\]/);
  const css = readFileSync('src/index.css', 'utf8');
  assert.match(css, /html\.arena-mobile-chrome/);
  assert.match(board, /ArenaPersonalSquadStrip/);
  assert.match(board, /arena-mobile-item-name/);
  assert.match(app, /subscribeMobileArenaChrome/);
  assert.match(app, /max-lg:hidden/);
});

test('group skips counter appears once in mobile header path', () => {
  const board = readFileSync('src/components/game/AuctionBoard.tsx', 'utf8');
  const mobileChunk = board.split('data-testid="arena-mobile"')[1]?.split('arena-desktop')[0] ?? '';
  const skipCount = (mobileChunk.match(/GroupSkipsCounter/g) ?? []).length;
  assert.equal(skipCount, 1);
});

test('mobile bid button shows amount', () => {
  const board = readFileSync('src/components/game/AuctionBoard.tsx', 'utf8');
  assert.match(board, /Bid \$\$\{bidAmount\}/);
});