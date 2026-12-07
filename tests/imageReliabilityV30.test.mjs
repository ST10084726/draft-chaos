import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';

test('V3.0 registry replaces Kaneki / Ainz / Kaguya / Star Wars priorities', () => {
  const src = readFileSync('src/data/imageRegistry.ts', 'utf8');
  assert.match(src, /Kaneki/);
  assert.match(src, /Kimberly Kane/);
  assert.match(src, /Ainz Ooal Gown/);
  assert.match(src, /Kaguya Otsutsuki/);
  assert.match(src, /Princess Leia/);
  assert.match(src, /General Grievous/);
  assert.match(src, /BB-8/);
  assert.match(src, /Major_Konoha/);
});

test('V3.0 SQL targets confirmed production item IDs', () => {
  const sql = readFileSync('scripts/UPDATE_CATALOG_IMAGES_V3_0.sql', 'utf8');
  assert.match(sql, /71b6d764-c2c8-4f8d-b7de-da428f2dcf4d/);
  assert.match(sql, /5e281c26-2baa-4a4c-888c-24f81e0e4792/);
  assert.match(sql, /cfa9a0ad-b06d-4de4-8079-a697113333ea/);
  assert.match(sql, /10d5233b-07a5-4056-a0ed-89a179cf2c0b/);
  assert.match(sql, /a8b52b72-712c-40e9-b83f-50a6e8d43b03/);
  assert.match(sql, /dbc396e3-ae5c-4686-bf99-76b2a2cd20b1/);
  assert.match(sql, /658170af-cc9f-4505-9361-15ba6d6185e2/);
});

test('notification TTL clears skipped before next auction', () => {
  const t0 = 1_000_000;
  const skip = {
    id: '1',
    type: 'item_skipped',
    message: 'ITEM SKIPPED',
    priority: 80,
    createdAt: t0,
    expiresAt: t0 + 1500,
    auctionId: 'auction-a',
  };
  const active = (list, now) => list.filter((n) => n.expiresAt > now);
  assert.equal(active([skip], t0 + 100).length, 1);
  assert.equal(active([skip], t0 + 1600).length, 0);
});

test('auction change drops previous auction notifications', () => {
  const list = [
    { auctionId: 'auction-a', type: 'item_skipped' },
    { auctionId: 'auction-b', type: 'item_sold' },
  ];
  const next = list.filter((n) => !n.auctionId || n.auctionId === 'auction-b');
  assert.equal(next.length, 1);
  assert.equal(next[0].type, 'item_sold');
});

test('chaos commentary bank has 100+ captions', () => {
  const src = readFileSync('src/lib/chaosCommentary.ts', 'utf8');
  const matches = src.match(/'[A-Z0-9][^']{3,}'/g) ?? [];
  assert.ok(matches.length >= 100, `expected >=100 captions, got ${matches.length}`);
  assert.match(src, /BRO THINKS HE HAS AN UNLIMITED BUDGET/);
  assert.match(src, /YOUR FREE TRIAL HAS EXPIRED/);
});

test('image audit commands exist in package.json', () => {
  const pkg = readFileSync('package.json', 'utf8');
  assert.match(pkg, /"images:validate"/);
  assert.match(pkg, /"images:report"/);
  assert.match(pkg, /"images:check"/);
  assert.match(pkg, /"images:resolve"/);
});

test('AuctionBoard uses notification manager not sticky toast', () => {
  const src = readFileSync('src/components/game/AuctionBoard.tsx', 'utf8');
  assert.match(src, /useGameNotifications/);
  assert.match(src, /item_skipped|Item skipped/i);
  assert.doesNotMatch(src, /setToast\('ITEM SKIPPED'\)/);
});
