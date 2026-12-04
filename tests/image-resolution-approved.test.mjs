import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { describe, it } from 'node:test';

describe('approved DB images beat client registry', () => {
  it('resolveCatalogImage documents approved DB precedence', () => {
    const src = readFileSync('src/data/imageRegistry.ts', 'utf8');
    assert.match(src, /imageReviewStatus === 'approved'/);
    assert.match(src, /hostedCatalog/);
    assert.match(src, /if \(\(dbApproved \|\| hostedCatalog\) && db\)/);
  });
});