import test from 'node:test';
import assert from 'node:assert/strict';

function rarityForPrice(price) {
  if (price >= 9) return 'legendary';
  if (price >= 7) return 'epic';
  if (price >= 5) return 'rare';
  if (price >= 3) return 'common';
  return 'budget';
}

test('rarity tiers match cosmetic price bands', () => {
  assert.equal(rarityForPrice(1), 'budget');
  assert.equal(rarityForPrice(2), 'budget');
  assert.equal(rarityForPrice(3), 'common');
  assert.equal(rarityForPrice(4), 'common');
  assert.equal(rarityForPrice(5), 'rare');
  assert.equal(rarityForPrice(6), 'rare');
  assert.equal(rarityForPrice(7), 'epic');
  assert.equal(rarityForPrice(8), 'epic');
  assert.equal(rarityForPrice(9), 'legendary');
  assert.equal(rarityForPrice(10), 'legendary');
});
