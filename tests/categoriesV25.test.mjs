import assert from 'node:assert/strict';
import { describe, it } from 'node:test';
import { CATEGORIES } from '../scripts/v25-category-data.mjs';

describe('Categories V2.5 catalogs', () => {
  it('includes all five required slugs', () => {
    const slugs = CATEGORIES.map((c) => c.slug);
    assert.deepEqual(
      [...slugs].sort(),
      [
        'dc-characters',
        'marvel-characters',
        'marvel-vs-dc-superheroes',
        'star-wars-characters',
        'world-of-westeros',
      ].sort(),
    );
  });

  it('meets minimum character and family counts for 8-player rooms', () => {
    for (const cat of CATEGORIES) {
      const families = new Set(cat.items.map((i) => i.family));
      assert.ok(cat.items.length >= 60, `${cat.slug} items ${cat.items.length}`);
      assert.ok(families.size >= 40, `${cat.slug} families ${families.size}`);
      assert.equal(families.size, cat.items.length, `${cat.slug} must have unique families`);
    }
  });

  it('keeps Marvel vs DC free of classic villains', () => {
    const villains = new Set(['Thanos', 'Joker', 'Darkseid', 'Lex Luthor', 'Doomsday', 'Ultron']);
    const mv = CATEGORIES.find((c) => c.slug === 'marvel-vs-dc-superheroes');
    for (const item of mv.items) {
      assert.ok(item.role === 'hero' || item.role === 'antihero', item.name);
      assert.equal(villains.has(item.name), false, item.name);
    }
  });

  it('balances Marvel vs DC roughly evenly', () => {
    const mv = CATEGORIES.find((c) => c.slug === 'marvel-vs-dc-superheroes');
    const marvel = mv.items.filter((i) => i.universe === 'marvel').length;
    const dc = mv.items.filter((i) => i.universe === 'dc').length;
    assert.ok(Math.abs(marvel - dc) <= 4, `marvel=${marvel} dc=${dc}`);
  });

  it('covers GOT, HOTD and AKOTSK in Westeros', () => {
    const w = CATEGORIES.find((c) => c.slug === 'world-of-westeros');
    const series = new Set(w.items.map((i) => i.series));
    assert.ok(series.has('got'));
    assert.ok(series.has('hotd'));
    assert.ok(series.has('akotsk'));
  });

  it('uses shared Star Wars identity families without duplicate Anakin listing', () => {
    const sw = CATEGORIES.find((c) => c.slug === 'star-wars-characters');
    const names = new Set(sw.items.map((i) => i.name));
    assert.ok(names.has('Darth Vader'));
    assert.equal(names.has('Anakin Skywalker'), false);
    assert.ok(names.has('Darth Sidious'));
    const vader = sw.items.find((i) => i.name === 'Darth Vader');
    assert.equal(vader.family, 'anakin-skywalker');
  });
});
