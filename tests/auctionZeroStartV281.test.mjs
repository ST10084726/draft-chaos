import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import test from 'node:test';

test('V2.8.1 migration relaxes auctions.starting_price to allow $0', () => {
  const sql = readFileSync('scripts/SETUP_AUCTION_ZERO_START_V2_8_1.sql', 'utf8');
  assert.match(sql, /DROP CONSTRAINT IF EXISTS auctions_starting_price_check/);
  assert.match(sql, /starting_price >= 0/);
  assert.match(sql, /auction_bids_amount_check/);
  assert.match(sql, /amount >= 0/);
  assert.match(sql, /WHEN p_auction\.current_bid IS NULL THEN 0/);
});

test('extractRpcError maps check violations', async () => {
  const { extractRpcError } = await import('../src/lib/gameTypes.ts');
  assert.equal(
    extractRpcError({
      code: '23514',
      message: 'new row for relation "auctions" violates check constraint',
    }),
    'AUCTION_SCHEMA_MISMATCH',
  );
});