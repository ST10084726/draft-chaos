import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { describe, it } from 'node:test';
import {
  clampPageIndex,
  pageRangeLabel,
  totalPages,
  visiblePageNumbers,
} from '../src/lib/catalogAdminFilters.ts';

describe('catalog admin filters', () => {
  it('computes total pages and clamps page index', () => {
    assert.equal(totalPages(1524, 30), 51);
    assert.equal(clampPageIndex(99, 1524, 30), 50);
    assert.equal(clampPageIndex(0, 0, 30), 0);
  });

  it('formats showing range label', () => {
    assert.equal(pageRangeLabel(0, 30, 1524), 'Showing 1–30 of 1,524 items');
    assert.equal(pageRangeLabel(50, 30, 1524), 'Showing 1,501–1,524 of 1,524 items');
  });

  it('visible page numbers stay within bounds', () => {
    const pages = visiblePageNumbers(24, 51, 7);
    assert.ok(pages.length <= 7);
    assert.ok(pages.every((p) => p >= 1 && p <= 51));
  });

  it('AdminImagesPage reloads catalog when filters change', () => {
    const src = readFileSync('src/pages/admin/AdminImagesPage.tsx', 'utf8');
    assert.match(src, /catalogLoadSeq/);
    assert.match(src, /filterKey/);
    assert.match(src, /countImageCatalogAdmin/);
    assert.doesNotMatch(src, /eslint-disable-line react-hooks\/exhaustive-deps[\s\S]{0,80}\[\s*categorySlug/s);
  });

  it('SQL v2.2 defines count and stable ordering', () => {
    const sql = readFileSync('scripts/SETUP_IMAGE_MANAGER_V2_2.sql', 'utf8');
    assert.match(sql, /count_image_catalog_admin/);
    assert.match(sql, /ORDER BY c\.slug, lower\(ci\.name\), ci\.id/);
    assert.match(sql, /p_category_id/u);
  });
});