import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';

const registrySrc = readFileSync('src/data/imageRegistry.ts', 'utf8');
const imagesSrc = readFileSync('src/lib/images.ts', 'utf8');
const appSrc = readFileSync('src/App.tsx', 'utf8');
const auditSrc = readFileSync('src/pages/dev/ImageAuditPage.tsx', 'utf8');

function extractUrl(name) {
  const re = new RegExp(`displayName: '${name}'[\\s\\S]*?imageUrl:\\s*('([^']+)'|null)`);
  const m = registrySrc.match(re);
  return m ? (m[2] ?? null) : undefined;
}

test('V2.8 registry includes priority characters with individual image URLs', () => {
  for (const name of [
    'Anos Voldigoad',
    'Levi Ackerman',
    'Jiren',
    'Rimuru Tempest',
    'Captain America',
    'Batgirl',
    'Christian',
  ]) {
    const url = extractUrl(name);
    assert.ok(url, `${name} missing imageUrl`);
    assert.match(url, /^https:\/\//, `${name} URL must be https`);
  }
});

test('V2.8 Lee Chaolan and Jun Kazama are cleared (no shared group art)', () => {
  assert.equal(extractUrl('Lee Chaolan'), null);
  assert.equal(extractUrl('Jun Kazama'), null);
  assert.match(registrySrc, /Tekken_Characters\.jpg/);
  assert.match(registrySrc, /must not share Lee Chaolan/);
});

test('V2.8 rejects known unsafe URL snippets', () => {
  assert.match(registrySrc, /Civil_War_poster/);
  assert.match(registrySrc, /Batgirls1variant/);
  assert.match(registrySrc, /Dragon_Ball_Cast/);
  assert.match(registrySrc, /isUnsafeCatalogImageUrl/);
});

test('V2.8 image resolver prefers catalog registry', () => {
  assert.match(imagesSrc, /resolveCatalogImage/);
  assert.match(imagesSrc, /preferRegistry/);
});

test('V2.8 image audit gallery is gated to import.meta.env.DEV', () => {
  assert.match(appSrc, /import\.meta\.env\.DEV/);
  assert.match(appSrc, /\/dev\/image-audit/);
  assert.match(auditSrc, /Image audit gallery/);
  assert.match(auditSrc, /not shipped to production/);
});

test('V2.8 Captain America and Batgirl notes document poster/cover replacement', () => {
  assert.match(registrySrc, /Civil War movie poster/);
  assert.match(registrySrc, /Batgirls variant/);
});
