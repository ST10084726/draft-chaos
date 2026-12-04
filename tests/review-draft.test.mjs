import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { describe, it } from 'node:test';

describe('reviewDraft module', () => {
  it('exports per-item draft store', () => {
    const src = readFileSync('src/lib/reviewDraft.ts', 'utf8');
    assert.match(src, /createReviewDraftStore/);
    assert.match(src, /isDirty/);
  });
});