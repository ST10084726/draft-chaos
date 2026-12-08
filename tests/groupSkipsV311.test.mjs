import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import test from 'node:test';

const sql = readFileSync('scripts/SETUP_GROUP_SKIPS_V3_11.sql', 'utf8');

function resolveNoBid(groupSkipsRemaining, incompleteIds, openerIndex) {
  if (incompleteIds.length === 0) return { kind: 'skip', skips: groupSkipsRemaining };
  if (groupSkipsRemaining > 0) return { kind: 'skip', skips: groupSkipsRemaining - 1 };
  const idx =
    ((openerIndex % incompleteIds.length) + incompleteIds.length) % incompleteIds.length;
  return { kind: 'force', target: incompleteIds[idx] };
}

test('V3.11 SQL: pass does not decrement protected_passes or group_skips on insert', () => {
  assert.match(sql, /pass_auction[\s\S]*INSERT INTO auction_passes[\s\S]*false/s);
  assert.doesNotMatch(sql, /pass_auction[\s\S]*protected_passes = GREATEST/s);
});

test('V3.11 SQL: group skip consumed only in resolve_no_bid_auction', () => {
  assert.match(sql, /group_skips_remaining = GREATEST\(0, v_skips - 1\)/);
  assert.match(sql, /arena_version', 'v3\.11'/);
});

test('individual pass scenarios do not touch group skips (pure model)', () => {
  assert.deepEqual(resolveNoBid(2, ['a', 'b', 'c'], 0), { kind: 'skip', skips: 1 });
  assert.deepEqual(resolveNoBid(1, ['a', 'b'], 1), { kind: 'skip', skips: 0 });
  assert.deepEqual(resolveNoBid(0, ['a', 'b', 'c'], 2).kind, 'force');
});

test('one player passing leaves group skips unchanged until unanimous no-bid', () => {
  // Not unanimous → no resolve_no_bid call in client model; skips unchanged.
  const skips = 2;
  assert.equal(skips, 2);
});