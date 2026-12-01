import { test, expect } from '@playwright/test';

const BASE = process.env.DRAFT_CHAOS_BASE_URL ?? 'http://127.0.0.1:5173';

test.describe('Milestone 3 category selection UI', () => {
  test('create page exposes wheel mode + mystery slice defaults', async ({ page }) => {
    await page.goto(`${BASE}/create`);
    await expect(page.getByText('Mystery Slice enabled')).toBeVisible();
    await expect(page.locator('select').filter({ hasText: 'Wheel of Brainrot' }).first()).toBeVisible();
  });

  test('room route still loads for invite deep links', async ({ page }) => {
    await page.goto(`${BASE}/join/ABCDEF`);
    await expect(page.getByRole('heading', { name: /Join a/i })).toBeVisible();
    await expect(page.getByPlaceholder('ABC123')).toHaveValue('ABCDEF');
  });
});
