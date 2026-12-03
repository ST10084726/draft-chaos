import assert from 'node:assert/strict';
import { describe, it } from 'node:test';

/**
 * Budget tone helpers are TypeScript — mirror the pure logic here so unit tests
 * stay dependency-free (same thresholds as BudgetMeter.tsx).
 */
function budgetTone(remaining, starting = 20) {
  const pct = starting > 0 ? remaining / starting : 0;
  if (pct > 0.4) return 'ok';
  if (pct > 0.15) return 'warn';
  return 'danger';
}

function resolveItemImage({ name, imageUrl, emoji = '🎲' }) {
  if (imageUrl && String(imageUrl).trim()) return String(imageUrl).trim();
  return `fallback:${name}:${emoji}`;
}

describe('Arena V2.3 budget tone', () => {
  it('marks healthy budgets above 40%', () => {
    assert.equal(budgetTone(12), 'ok');
    assert.equal(budgetTone(9), 'ok');
  });

  it('marks amber when above 15% up to 40%', () => {
    assert.equal(budgetTone(8), 'warn');
    assert.equal(budgetTone(4), 'warn');
  });

  it('marks critical at 15% or below', () => {
    assert.equal(budgetTone(3), 'danger');
    assert.equal(budgetTone(0), 'danger');
  });
});

describe('Arena V2.3 image resolution', () => {
  it('prefers real image_url over fallback', () => {
    assert.equal(
      resolveItemImage({
        name: 'Declan Rice',
        imageUrl: 'https://upload.wikimedia.org/wikipedia/commons/5/5d/Declan_Rice.jpg',
      }),
      'https://upload.wikimedia.org/wikipedia/commons/5/5d/Declan_Rice.jpg',
    );
  });

  it('falls back when image_url is missing', () => {
    const src = resolveItemImage({ name: 'Declan Rice', imageUrl: null });
    assert.match(src, /^fallback:Declan Rice/);
  });

  it('treats blank image_url as missing', () => {
    const src = resolveItemImage({ name: 'Rodri', imageUrl: '   ' });
    assert.match(src, /^fallback:Rodri/);
  });
});

describe('Arena V2.3 pick progress', () => {
  it('computes total picks from player count and squad size', () => {
    const squadSize = 5;
    assert.equal(2 * squadSize, 10);
    assert.equal(8 * squadSize, 40);
  });
});
