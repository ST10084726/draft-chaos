import assert from 'node:assert/strict';
import { readFileSync } from 'fs';
import { dirname, join } from 'path';
import { fileURLToPath } from 'url';
import { transformSync } from 'esbuild';
import test from 'node:test';

const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const source = readFileSync(join(root, 'src/lib/gameTypes.ts'), 'utf8');
const { code } = transformSync(source, { loader: 'ts', format: 'esm' });
const mod = await import(`data:text/javascript;base64,${Buffer.from(code).toString('base64')}`);

test('maps humorous room errors with recovery hints', () => {
  assert.equal(mod.mapRoomError('ROOM_NOT_FOUND').title.includes("doesn't exist"), true);
  assert.equal(mod.mapRoomError('ROOM_FULL').title.includes('full'), true);
  assert.equal(mod.mapRoomError('GAME_ALREADY_STARTED').title.includes('started without you'), true);
  assert.equal(mod.mapRoomError('ROOM_EXPIRED').title.includes('negative aura'), true);
  assert.ok(mod.mapRoomError('ROOM_NOT_FOUND').hint.length > 10);
});

test('extracts RPC error codes from supabase-style messages', () => {
  assert.equal(mod.extractRpcError({ message: 'ROOM_FULL' }), 'ROOM_FULL');
  assert.equal(mod.extractRpcError({ message: 'new row violates', details: 'GAME_ALREADY_STARTED' }), 'GAME_ALREADY_STARTED');
});
