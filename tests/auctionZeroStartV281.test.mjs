import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import test from 'node:test';

function assertZeroStartMigration(sql) {
  assert.match(sql, /DROP CONSTRAINT IF EXISTS auctions_starting_price_check/);
  assert.match(sql, /starting_price >= 0/);
  assert.match(sql, /auction_bids_amount_check/);
  assert.match(sql, /amount >= 0/);
  assert.match(sql, /WHEN p_auction\.current_bid IS NULL THEN 0/);
}

test('V2.8.1 migration relaxes auctions.starting_price to allow $0', () => {
  assertZeroStartMigration(readFileSync('scripts/SETUP_AUCTION_ZERO_START_V2_8_1.sql', 'utf8'));
});

test('V2.8.2 migration is idempotent production parity', () => {
  const sql = readFileSync('scripts/SETUP_AUCTION_ZERO_START_V2_8_2.sql', 'utf8');
  assertZeroStartMigration(sql);
  assert.match(sql, /auctions_enforce_zero_start_ins/);
  assert.match(sql, /open_next_auction/);
  assert.match(sql, /\b0, NULL, 'open'/);
  assert.match(sql, /v2\.8\.2/);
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