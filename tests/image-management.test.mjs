import assert from 'node:assert/strict';
import { describe, it } from 'node:test';
import {
  approvalStatus,
  flagsForUrl,
  isUnsafeUrl,
  minUniqueItemsForPlayers,
  probeDimensions,
  sha256,
} from '../scripts/image-management/shared.mjs';

describe('image-management shared', () => {
  it('flags unsafe fingerprints', () => {
    assert.equal(isUnsafeUrl('https://x/Tekken_Characters.jpg'), true);
    assert.equal(isUnsafeUrl('https://upload.wikimedia.org/foo/Levi.png'), false);
  });

  it('approval prefers review_status then verified legacy', () => {
    assert.equal(approvalStatus({ image_review_status: 'approved' }), 'approved');
    assert.equal(
      approvalStatus({
        image_review_status: 'pending',
        image_verified: true,
        image_url: 'https://example.com/a.png',
      }),
      'approved',
    );
    assert.equal(approvalStatus({ image_url: null }), 'missing');
  });

  it('deck capacity scales with players', () => {
    assert.equal(minUniqueItemsForPlayers(6), 30);
    assert.equal(minUniqueItemsForPlayers(2), 10);
  });

  it('probes png dimensions', () => {
    const buf = Buffer.alloc(24);
    buf[0] = 0x89;
    buf[1] = 0x50;
    buf[2] = 0x4e;
    buf[3] = 0x47;
    buf.writeUInt32BE(400, 16);
    buf.writeUInt32BE(600, 20);
    const dim = probeDimensions(buf);
    assert.equal(dim.width, 400);
    assert.equal(dim.height, 600);
  });

  it('sha256 stable', () => {
    assert.equal(sha256(Buffer.from('abc')), sha256(Buffer.from('abc')));
  });

  it('flags group poster hints', () => {
    const f = flagsForUrl('https://x/foo_Characters.jpg');
    assert.ok(f.includes('suspect_group_or_poster') || f.includes('unsafe'));
  });
});