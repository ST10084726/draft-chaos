import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { describe, it } from 'node:test';

describe('P0 image regression guards', () => {
  it('legacy gameplay payloads without review metadata may use DB image_url', () => {
    const src = readFileSync('src/data/imageRegistry.ts', 'utf8');
    assert.match(src, /canUseCategoryItemImageUrl/);
    assert.match(src, /imageReviewStatus == null && options\.imageVerified == null/);
  });

  it('ItemImage does not block renders on session failed-url cache', () => {
    const src = readFileSync('src/components/ItemImage.tsx', 'utf8');
    assert.doesNotMatch(src, /isImageUrlFailed/);
    assert.match(src, /syncLoadedFromDom/);
  });

  it('initials overlay only when failed or no remote URL', () => {
    const src = readFileSync('src/components/ItemImage.tsx', 'utf8');
    assert.match(src, /failed \|\| !resolvedRemote/);
    assert.doesNotMatch(src, /showSkeleton \|\| failed \|\| !resolvedRemote/);
  });

  it('rejected review statuses cannot use DB url', () => {
    const src = readFileSync('src/data/imageRegistry.ts', 'utf8');
    assert.match(src, /rejected.*excluded|excluded.*rejected/s);
  });
});