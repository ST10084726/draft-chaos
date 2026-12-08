import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import test from 'node:test';

const RETIRED = [
  'south-african-slang',
  'south-african-food',
  'psl-legends',
  'italian-brainrot',
  'tiktok-brainrot',
  'internet-memes',
];

test('categories.ts lists retired slugs and playable filter', () => {
  const src = readFileSync('src/data/categories.ts', 'utf8');
  for (const slug of RETIRED) {
    assert.match(src, new RegExp(`'${slug}'`));
  }
  assert.match(src, /PLAYABLE_CATEGORY_LIBRARY/);
  assert.match(src, /DEACTIVATED_CATEGORY_SLUGS/);
});

test('selection UIs use PLAYABLE_CATEGORY_LIBRARY', () => {
  for (const file of [
    'src/pages/SoloPage.tsx',
    'src/pages/LobbyPage.tsx',
    'src/components/game/HostCategoryStart.tsx',
    'src/components/game/NominationPhase.tsx',
  ]) {
    const body = readFileSync(file, 'utf8');
    assert.match(body, /PLAYABLE_CATEGORY_LIBRARY\.filter/);
  }
});

test('V3.14 SQL deactivates categories by slug', () => {
  const sql = readFileSync('scripts/SETUP_DEACTIVATE_CATEGORIES_V3_14.sql', 'utf8');
  for (const slug of RETIRED) {
    assert.match(sql, new RegExp(slug.replace(/-/g, '\\-')));
  }
  assert.match(sql, /is_active = false/);
});

test('seed generator respects deactivated is_active', () => {
  const gen = readFileSync('scripts/generate-seed.mjs', 'utf8');
  assert.match(gen, /DEACTIVATED_CATEGORY_SLUG_SET/);
  assert.match(gen, /is_active/);
});

test('image admin hides deactivated categories', () => {
  const admin = readFileSync('src/pages/admin/AdminImagesPage.tsx', 'utf8');
  const api = readFileSync('src/lib/imageAdminApi.ts', 'utf8');
  assert.match(admin, /isCatalogCategoryActive/);
  assert.match(api, /catalogRowsForActiveCategories/);
  const sql = readFileSync('scripts/SETUP_IMAGE_ADMIN_ACTIVE_CATEGORIES_V3_14.sql', 'utf8');
  assert.match(sql, /WHERE c\.is_active/);
});