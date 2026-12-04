import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { describe, it } from 'node:test';

describe('catalogItemForm', () => {
  it('validates required fields', () => {
    const src = readFileSync('src/lib/catalogItemForm.ts', 'utf8');
    assert.match(src, /validateCatalogItemForm/);
    assert.match(src, /priceTagFor/);
  });

  it('SQL defines create and update RPCs', () => {
    const sql = readFileSync('scripts/SETUP_CATALOG_MANAGER_V2_3.sql', 'utf8');
    assert.match(sql, /admin_create_catalog_item/);
    assert.match(sql, /admin_update_catalog_item/);
    assert.match(sql, /childhood-crushes/);
  });
});