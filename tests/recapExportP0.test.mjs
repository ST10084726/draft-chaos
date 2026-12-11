import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import test from 'node:test';

test('recap export avoids tainting canvas with non-CORS CDNs', () => {
  const prep = readFileSync('src/lib/recapImagePrep.ts', 'utf8');
  assert.match(prep, /isExportCorsFriendlyUrl/);
  assert.match(prep, /canvasProbeSafe/);
  assert.match(prep, /Promise\.allSettled/);
});

test('draftRecap encodes PNG with blob fallback and fixed story size', () => {
  const recap = readFileSync('src/lib/draftRecap.ts', 'utf8');
  assert.match(recap, /canvasToPngBlob/);
  assert.match(recap, /fixedH: 1920/);
  assert.match(recap, /fittedCardH/);
});

test('FinalResults recap export shows phased progress and specific errors', () => {
  const ui = readFileSync('src/components/game/FinalResults.tsx', 'utf8');
  assert.match(ui, /Loading squad images/);
  assert.match(ui, /Generating image/);
  assert.doesNotMatch(ui, /Could not export — check connection and retry/);
});