import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { describe, it } from 'node:test';
import { arenaSquadGridClass } from '../src/lib/arenaLayout.ts';

describe('Arena 3.0 layout helpers', () => {
  it('uses three columns for six players on laptop breakpoints', () => {
    const cls = arenaSquadGridClass(6);
    assert.match(cls, /lg:grid-cols-3/);
    assert.match(cls, /md:grid-cols-3/);
  });

  it('returns empty grid for two-player side layout', () => {
    assert.equal(arenaSquadGridClass(2), '');
  });
});

describe('Arena 3.0 source contracts', () => {
  const board = readFileSync('src/components/game/AuctionBoard.tsx', 'utf8');
  const squad = readFileSync('src/components/game/ArenaSquadPanel.tsx', 'utf8');

  it('AuctionBoard splits ragebait from status flash', () => {
    assert.match(board, /rageCaption/);
    assert.match(board, /statusFlash/);
    assert.match(board, /arena-ragebait-lane/);
    assert.match(board, /arena-status-flash/);
  });

  it('multi-player desktop places auction above squad grid', () => {
    assert.match(board, /arena-multi-layout/);
    assert.match(board, /arena-squad-grid/);
    assert.doesNotMatch(board, /max-h-\[72vh\].*overflow-y-auto/s);
  });

  it('mobile shell has bottom navigation without unmounting hooks', () => {
    assert.match(board, /arena-mobile-nav/);
    assert.match(board, /mobileTab/);
    assert.match(board, /useAuctionState/);
  });

  it('compact squads use horizontal pick slots', () => {
    assert.match(squad, /grid-cols-5/);
    assert.match(squad, /layout === 'compact'/);
  });

  it('still uses centralized notifications', () => {
    assert.match(board, /useGameNotifications/);
  });
});