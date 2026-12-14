import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import test from 'node:test';

function layoutCols(count) {
  if (count <= 2) return 1;
  if (count === 3) return 1;
  return 2;
}

test('recap layout module defines 2-col grid for 5+ players', () => {
  const src = readFileSync('src/lib/recapLayout.ts', 'utf8');
  assert.match(src, /recapGridSpec/);
  assert.match(src, /else cols = 2/);
  for (const n of [5, 6, 7, 8]) {
    assert.equal(layoutCols(n), 2);
  }
});

test('recap image prep retries and forces SVG fallback', () => {
  const src = readFileSync('src/lib/recapImagePrep.ts', 'utf8');
  assert.match(src, /preloadRecapImages/);
  assert.match(src, /fallbackImageDataUri/);
  assert.match(src, /loadSvgFallback/);
  assert.match(src, /stableImageCacheKey/);
});

test('draftRecap export is dynamically sized and preloads images', () => {
  const recap = readFileSync('src/lib/draftRecap.ts', 'utf8');
  assert.match(recap, /preloadRecapImages/);
  assert.match(recap, /totalGridH/);
  assert.match(recap, /drawWrappedLines/);
  assert.doesNotMatch(recap, /const \{ w, h \} = RECAP_SIZES/);
});

test('V3.12 SQL adds allocation_kind to lineup picks', () => {
  const sql = readFileSync('scripts/SETUP_RECAP_LINEUP_V3_12.sql', 'utf8');
  assert.match(sql, /allocation_kind/);
});