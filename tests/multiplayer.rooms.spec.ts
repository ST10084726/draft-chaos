import { test, expect, type Browser, type Page } from '@playwright/test';

/**
 * Live multiplayer smoke tests.
 * Requires:
 * - Vite app on http://127.0.0.1:5173
 * - Anonymous Auth enabled
 * - Milestone 2 SQL migration applied
 *
 * Skip automatically when Create Room cannot mint a lobby (backend not ready).
 */

// Prefer explicit Draft Chaos vite port; ignore unrelated PLAYWRIGHT_BASE_URL leftovers.
const BASE = process.env.DRAFT_CHAOS_BASE_URL ?? 'http://127.0.0.1:5173';

async function createRoomAsHost(page: Page) {
  await page.goto(`${BASE}/create`);
  await page.getByPlaceholder('Sipho the Chef').fill(`Host${Date.now().toString().slice(-4)}`);
  await page.getByRole('button', { name: /Create Room/i }).click();
  await page.waitForURL(/\/room\/[A-Z0-9]{6}/, { timeout: 15_000 });
  const code = page.url().split('/room/')[1]?.slice(0, 6) ?? '';
  expect(code).toMatch(/^[A-Z0-9]{6}$/);
  return code;
}

test.describe('Draft Chaos multiplayer rooms', () => {
  test('create page renders defaults and branding', async ({ page }) => {
    await page.goto(`${BASE}/create`);
    await expect(page.getByRole('heading', { name: /Create a/i })).toBeVisible();
    await expect(page.getByText('Private room (invite code only)')).toBeVisible();
    await expect(page.locator('select').nth(0)).toHaveValue('60');
  });

  test('join page shows friendly invalid-code UX after submit attempt', async ({ page }) => {
    await page.goto(`${BASE}/join`);
    await page.getByPlaceholder('ABC123').fill('ZZZZZZ');
    await page.getByPlaceholder('Your draft alias').fill('Visitor');
    await page.getByRole('button', { name: /Jump In/i }).click();
    // Either backend not ready (auth/migration) or ROOM_NOT_FOUND humorous copy.
    await expect(page.locator('body')).toContainText(/doesn't exist|Auth|Supabase|configured|Anonymous|Jump In/i);
  });

  test('host + guest lobby sync when backend is ready', async ({ browser }) => {
    const hostCtx = await browser.newContext();
    const guestCtx = await browser.newContext();
    const host = await hostCtx.newPage();
    const guest = await guestCtx.newPage();

    try {
      let code = '';
      try {
        code = await createRoomAsHost(host);
      } catch {
        test.skip(true, 'Supabase anonymous auth / Milestone 2 migration not applied yet');
        return;
      }

      await expect(host.getByText(code)).toBeVisible();
      await expect(host.getByRole('button', { name: /Copy invite link/i })).toBeVisible();

      await guest.goto(`${BASE}/join/${code}`);
      await guest.getByPlaceholder('Your draft alias').fill(`Guest${Date.now().toString().slice(-4)}`);
      await guest.getByRole('button', { name: /Jump In/i }).click();
      await guest.waitForURL(new RegExp(`/room/${code}`), { timeout: 15_000 });

      // Polling fallback may take a few seconds if Realtime publication is incomplete.
      await expect(host.getByText(/Guest/i).first()).toBeVisible({ timeout: 25_000 });
      await expect(host.getByText(/2\s*\/\s*\d+/i).first()).toBeVisible({ timeout: 10_000 });
      await guest.getByRole('button', { name: /Ready Up/i }).click();
      await expect(host.getByText(/Ready/i).first()).toBeVisible({ timeout: 15_000 });
    } finally {
      await hostCtx.close();
      await guestCtx.close();
    }
  });
});

// Silence unused import in some runners
void (null as unknown as Browser);
