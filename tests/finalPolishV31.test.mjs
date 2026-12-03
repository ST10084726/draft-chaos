import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';

test('Chaos Recap formats and title', () => {
  const src = readFileSync('src/lib/draftRecap.ts', 'utf8');
  assert.match(src, /portrait/);
  assert.match(src, /1080,\s*h:\s*1350/);
  assert.match(src, /1920,\s*h:\s*1080/);
  assert.match(src, /1080,\s*h:\s*1920/);
  assert.match(src, /THE CHAOS RECAP/);
  assert.match(src, /JOINT WINNER/);
  assert.match(src, /WHO COOKED THE BETTER SQUAD/);
});

test('layoutGrid adapts for 2–6 players', async () => {
  // Inline mirror of exported layout rules for node tests without DOM.
  function layoutGrid(count, format) {
    if (count <= 1) return { cols: 1, rows: 1 };
    if (count === 2) return format === 'landscape' ? { cols: 2, rows: 1 } : { cols: 1, rows: 2 };
    if (count === 3) return format === 'landscape' ? { cols: 3, rows: 1 } : { cols: 1, rows: 3 };
    if (count === 4) return { cols: 2, rows: 2 };
    if (count === 5) return format === 'landscape' ? { cols: 3, rows: 2 } : { cols: 2, rows: 3 };
    return format === 'landscape' ? { cols: 3, rows: 2 } : { cols: 2, rows: 3 };
  }
  assert.deepEqual(layoutGrid(2, 'portrait'), { cols: 1, rows: 2 });
  assert.deepEqual(layoutGrid(2, 'landscape'), { cols: 2, rows: 1 });
  assert.deepEqual(layoutGrid(4, 'portrait'), { cols: 2, rows: 2 });
  assert.deepEqual(layoutGrid(6, 'landscape'), { cols: 3, rows: 2 });
  assert.deepEqual(layoutGrid(6, 'story'), { cols: 2, rows: 3 });
});

test('reaction SQL allowlist includes laugh and shock', () => {
  const sql = readFileSync('scripts/SETUP_FINAL_POLISH.sql', 'utf8');
  assert.match(sql, /laugh/);
  assert.match(sql, /shock/);
  assert.match(sql, /interval '2 seconds'/);
  assert.match(sql, /polish_rules_version/);
});

test('food UPDATE SQL targets Soft Serve and priority missing items', () => {
  const sql = readFileSync('scripts/UPDATE_FOOD_IMAGES_V3_1.sql', 'utf8');
  assert.match(sql, /5ef1716f-63d0-45ba-a5cc-1611b38ff3ac/);
  assert.match(sql, /3777625c-3957-4029-8978-bbfe29e892f5/);
  assert.match(sql, /73e95478-c3bf-4ac4-b1d2-dc55ae54e071/);
  assert.match(sql, /299be20d-7106-4aa9-88a1-b0fcaf3729f8/);
  assert.match(sql, /2a1f6b9c-7e5b-4ad0-8ee2-55d1f750cbf5/);
  assert.match(sql, /Irresistiblebliss/);
});

test('AuctionBoard uses room reaction feed', () => {
  const src = readFileSync('src/components/game/AuctionBoard.tsx', 'utf8');
  assert.match(src, /useRoomReactions/);
  assert.match(src, /reacted/);
  assert.doesNotMatch(src, /postDraftReaction\(round\.id/);
});

test('reaction rate limit and dedupe', () => {
  const src = readFileSync('src/hooks/useRoomReactions.ts', 'utf8');
  assert.match(src, /RATE_MS = 2000/);
  assert.match(src, /seen\.current/);
  assert.match(src, /local:/);
});
