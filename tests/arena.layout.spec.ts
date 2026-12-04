import { test, expect } from '@playwright/test';

const BASE = process.env.DRAFT_CHAOS_BASE_URL ?? 'http://127.0.0.1:5173';

const VIEWPORTS = [
  { width: 320, height: 568 },
  { width: 375, height: 812 },
  { width: 390, height: 844 },
  { width: 430, height: 932 },
  { width: 768, height: 1024 },
  { width: 1366, height: 768 },
  { width: 1440, height: 900 },
  { width: 1920, height: 1080 },
] as const;

async function assertNoHorizontalOverflow(page: import('@playwright/test').Page) {
  const overflow = await page.evaluate(() => document.documentElement.scrollWidth > window.innerWidth + 2);
  expect(overflow).toBeFalsy();
}

test.describe('Arena 3.0 responsive shell', () => {
  for (const vp of VIEWPORTS) {
    test(`no horizontal overflow on home @ ${vp.width}×${vp.height}`, async ({ page }) => {
      await page.setViewportSize(vp);
      await page.goto(`${BASE}/`);
      await assertNoHorizontalOverflow(page);
    });
  }

  test('how-to-play documents arena controls at laptop width', async ({ page }) => {
    await page.setViewportSize({ width: 1366, height: 768 });
    await page.goto(`${BASE}/how-to-play`);
    await expect(page.getByText(/bid/i).first()).toBeVisible();
    await assertNoHorizontalOverflow(page);
  });

  test('live multiplayer arena layout (optional)', async ({ page }) => {
    const code = process.env.ARENA_E2E_CODE;
    test.skip(!code, 'Set ARENA_E2E_CODE to a room already in auctioning for live layout checks');

    await page.setViewportSize({ width: 1366, height: 768 });
    await page.goto(`${BASE}/room/${code}`);
    await expect(page.getByTestId('arena-board')).toBeVisible({ timeout: 20_000 });

    const count = await page.getByTestId('arena-board').getAttribute('data-player-count');
    const players = Number(count ?? '0');
    if (players >= 3) {
      await expect(page.getByTestId('arena-multi-layout')).toBeVisible();
      await expect(page.getByTestId('arena-squad-grid')).toBeVisible();
    }

    await page.setViewportSize({ width: 390, height: 844 });
    await expect(page.getByTestId('arena-mobile-nav')).toBeVisible();
    await page.getByRole('button', { name: /^Squads$/i }).click();
    await expect(page.getByTestId('arena-mobile-squads')).toBeVisible();
    await page.getByRole('button', { name: /^Auction$/i }).click();
    await expect(page.getByTestId('arena-live-auction')).toBeVisible();
    await assertNoHorizontalOverflow(page);
  });
});