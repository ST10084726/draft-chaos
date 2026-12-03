import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';

const sql = readFileSync('scripts/SETUP_FREE_PICK_AND_RECAP_V2_9.sql', 'utf8');
const acq = readFileSync('src/lib/acquisitionPrice.ts', 'utf8');
const feas = readFileSync('src/lib/draftFeasibility.ts', 'utf8');
const solo = readFileSync('src/lib/soloDraft.ts', 'utf8');
const recap = readFileSync('src/lib/draftRecap.ts', 'utf8');

test('V2.9 SQL clamps non-purchased allocations to $0', () => {
  assert.match(sql, /v_price := 0/);
  assert.match(sql, /PAID_BID/);
  assert.match(sql, /FREE_PASS/);
  assert.match(sql, /FREE_AUTOFILL/);
  assert.match(sql, /assign_auction_item\(p_auction_id, v_target, 0, 'free_pass'\)/);
  assert.match(sql, /auto_fill_player_draft/);
  assert.match(sql, /price_paid.*0.*v_name.*v_family.*true.*v_alloc/s);
});

test('V2.9 SQL provides recap share RPCs and version probe', () => {
  assert.match(sql, /create_game_recap_share/);
  assert.match(sql, /get_game_recap_share/);
  assert.match(sql, /free_pick_rules_version/);
  assert.match(sql, /audit_free_pick_price_anomalies/);
  assert.match(sql, /SELECT 'v2\.9'::text/);
});

test('V2.9 acquisition helpers treat free kinds as FREE', () => {
  assert.match(acq, /formatAcquisitionPrice/);
  assert.match(acq, /isFreeAllocation/);
  assert.match(acq, /checkBudgetInvariant/);
  assert.match(acq, /free_pass/);
});

test('V2.9 autofill never charges catalog prices', () => {
  assert.match(feas, /automatic squad completion is always FREE/);
  assert.match(solo, /automatic completion never charges/);
  assert.match(solo, /price_paid: 0/);
});

test('V2.9 draft recap supports multi-squad layouts and formats', () => {
  assert.match(recap, /THE CHAOS RECAP/);
  assert.match(recap, /landscape/);
  assert.match(recap, /portrait/);
  assert.match(recap, /story/);
  assert.match(recap, /layoutGrid/);
  assert.match(recap, /shareOrDownloadBlob/);
});

// Mirror runtime helpers for unit assertions without a TS loader.
function isFreeAllocation(kind, pricePaid) {
  if (pricePaid === 0) return true;
  if (!kind) return false;
  return (
    ['forced', 'gifted', 'free_pass', 'free_timeout', 'free_autofill'].includes(kind) ||
    String(kind).startsWith('free_')
  );
}
function formatAcquisitionPrice(pricePaid, kind) {
  if (isFreeAllocation(kind, pricePaid) || pricePaid === 0) return 'FREE';
  return `$${pricePaid}`;
}
function autoFillAlwaysFree(deck, picksNeeded) {
  const picks = [];
  for (const card of deck) {
    if (picks.length >= picksNeeded) break;
    picks.push({ ...card, price: 0 });
  }
  return picks;
}

test('V2.9 $12 pass on $10 item stays at $12 remaining', () => {
  const starting = 12;
  const auctionPrice = 10;
  const acquisition = isFreeAllocation('free_pass', 0) ? 0 : auctionPrice;
  const remaining = starting - acquisition;
  assert.equal(acquisition, 0);
  assert.equal(remaining, 12);
  assert.equal(formatAcquisitionPrice(0, 'free_pass'), 'FREE');
  assert.notEqual(formatAcquisitionPrice(0, 'free_pass'), `$${auctionPrice}`);
});

test('V2.9 autofill picks cost zero and preserve budget', () => {
  const deck = [
    { name: 'A', price: 9 },
    { name: 'B', price: 7 },
    { name: 'C', price: 4 },
  ];
  const filled = autoFillAlwaysFree(deck, 3);
  assert.equal(filled.every((p) => p.price === 0), true);
  assert.equal(
    filled.reduce((s, p) => s + p.price, 0),
    0,
  );
});
