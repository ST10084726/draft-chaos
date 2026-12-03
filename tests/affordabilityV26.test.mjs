import assert from 'node:assert/strict';
import test from 'node:test';

/** Mirrors src/lib/affordability.ts for node:test without a TS loader. */

function parseMoneyAmount(raw) {
  if (typeof raw === 'number') {
    if (!Number.isFinite(raw) || !Number.isInteger(raw) || raw < 0) {
      return { ok: false, reason: 'INVALID_AMOUNT' };
    }
    return { ok: true, value: raw };
  }
  if (typeof raw === 'string' && raw.trim() !== '') {
    const n = Number(raw);
    if (!Number.isFinite(n) || !Number.isInteger(n) || n < 0) {
      return { ok: false, reason: 'INVALID_AMOUNT' };
    }
    return { ok: true, value: n };
  }
  return { ok: false, reason: 'INVALID_AMOUNT' };
}

function isAffordable(balance, price) {
  const bal = parseMoneyAmount(balance);
  const cost = parseMoneyAmount(price);
  if (!bal.ok || !cost.ok) return { ok: false, reason: 'INVALID_AMOUNT' };
  if (cost.value > bal.value) return { ok: false, reason: 'INSUFFICIENT_FUNDS' };
  return { ok: true, remaining: bal.value - cost.value };
}

function checkBudgetIntegrity({ startingBudget = 20, remainingBudget, settledSpending }) {
  const issues = [];
  if (!Number.isInteger(remainingBudget) || remainingBudget < 0) issues.push('remaining_budget_invalid');
  if (!Number.isInteger(settledSpending) || settledSpending < 0) issues.push('settled_spending_invalid');
  if (remainingBudget > startingBudget) issues.push('remaining_exceeds_starting');
  const expectedRemaining = startingBudget - settledSpending;
  if (remainingBudget !== expectedRemaining) issues.push('balance_mismatch');
  return { ok: issues.length === 0, expectedRemaining, issues };
}

function hasCategoryFamilyCapacity(uniqueFamilies, playerCount) {
  return uniqueFamilies >= playerCount * 5;
}

test('parameterized affordability for every balance/price $0–$20', () => {
  for (let balance = 0; balance <= 20; balance++) {
    for (let price = 0; price <= 20; price++) {
      const res = isAffordable(balance, price);
      if (price <= balance) {
        assert.equal(res.ok, true, `${balance}/${price} should allow`);
        assert.equal(res.remaining, balance - price);
      } else {
        assert.equal(res.ok, false, `${balance}/${price} should reject`);
        assert.equal(res.reason, 'INSUFFICIENT_FUNDS');
      }
    }
  }
});

test('regression: $12 buying $10 car leaves $2', () => {
  const res = isAffordable(12, 10);
  assert.equal(res.ok, true);
  assert.equal(res.remaining, 2);
});

test('spend entire remaining balance is allowed', () => {
  assert.equal(isAffordable(12, 12).ok, true);
  assert.equal(isAffordable(12, 12).remaining, 0);
  assert.equal(isAffordable(20, 20).ok, true);
  assert.equal(isAffordable(5, 5).ok, true);
  assert.equal(isAffordable(0, 0).ok, true);
});

test('insufficient balance rejects', () => {
  assert.equal(isAffordable(12, 13).reason, 'INSUFFICIENT_FUNDS');
  assert.equal(isAffordable(0, 1).reason, 'INSUFFICIENT_FUNDS');
});

test('invalid / non-finite / negative amounts rejected', () => {
  assert.equal(isAffordable(10.5, 1).reason, 'INVALID_AMOUNT');
  assert.equal(isAffordable(10, -1).reason, 'INVALID_AMOUNT');
  assert.equal(isAffordable(NaN, 1).reason, 'INVALID_AMOUNT');
  assert.equal(isAffordable(10, Infinity).reason, 'INVALID_AMOUNT');
  assert.equal(isAffordable('nope', 1).reason, 'INVALID_AMOUNT');
  assert.equal(isAffordable(null, 1).reason, 'INVALID_AMOUNT');
  assert.equal(parseMoneyAmount('7').ok, true);
});

test('budget integrity invariant', () => {
  assert.equal(checkBudgetIntegrity({ remainingBudget: 8, settledSpending: 12 }).ok, true);
  assert.equal(checkBudgetIntegrity({ remainingBudget: 7, settledSpending: 12 }).ok, false);
  assert.equal(checkBudgetIntegrity({ remainingBudget: -1, settledSpending: 21 }).ok, false);
});

test('six/eight player family capacity', () => {
  assert.equal(hasCategoryFamilyCapacity(30, 6), true);
  assert.equal(hasCategoryFamilyCapacity(29, 6), false);
  assert.equal(hasCategoryFamilyCapacity(40, 8), true);
  assert.equal(hasCategoryFamilyCapacity(39, 8), false);
});
