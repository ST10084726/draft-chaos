import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { describe, it } from 'node:test';
import { auctionStatusLabel } from '../src/lib/auctionStatus.ts';

describe('Gameplay UX layout contracts', () => {
  const board = readFileSync('src/components/game/AuctionBoard.tsx', 'utf8');

  it('desktop uses three-column you | auction | opponents', () => {
    assert.match(board, /arena-three-column/);
    assert.match(board, /arena-opponents-rail/);
    assert.doesNotMatch(board, /arena-ragebait-lane/);
  });

  it('bid selector and submitting state', () => {
    assert.match(board, /BidAmountSelector/);
    assert.match(board, /Submitting/);
    assert.match(board, /cannot_afford_next_bid/);
  });

  it('mobile shell keeps bottom navigation without history tab', () => {
    assert.match(board, /arena-mobile-nav/);
    assert.match(board, /mobileTab/);
    assert.doesNotMatch(board, /history.*History/);
    assert.match(board, /ArenaCompactOpponentCard/);
  });

  it('arena has no emoji reaction strip', () => {
    assert.doesNotMatch(board, /arena-reactions/);
    assert.doesNotMatch(board, /useRoomReactions/);
  });
});

describe('auction status labels', () => {
  it('maps auto_passed from cannot_afford', () => {
    assert.equal(auctionStatusLabel('cannot_afford'), 'Cannot afford');
    assert.equal(auctionStatusLabel('auto_passed'), 'Cannot afford');
  });
  it('maps ready', () => {
    assert.equal(auctionStatusLabel('ready'), 'Ready to bid');
  });
});