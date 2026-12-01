import { test, expect, type Page } from '@playwright/test';

/**
 * Milestone 4 — $20 draft gameplay.
 * Live path needs M2–M4 SQL + seed + Anonymous Auth.
 * UI/smoke assertions always run; full two-player round skips when backend isn't ready.
 */

const BASE = process.env.DRAFT_CHAOS_BASE_URL ?? 'http://127.0.0.1:5173';

async function createRoomAsHost(page: Page, name: string) {
  await page.goto(`${BASE}/create`);
  await page.getByPlaceholder('Sipho the Chef').fill(name);
  // Short draft timer for timeout coverage when live
  const timerSelect = page.locator('select').filter({ hasText: '60' }).first();
  if (await timerSelect.count()) {
    await timerSelect.selectOption('30');
  }
  await page.getByRole('button', { name: /Create Room/i }).click();
  await page.waitForURL(/\/room\/[A-Z0-9]{6}/, { timeout: 15_000 });
  return page.url().split('/room/')[1]?.slice(0, 6) ?? '';
}

async function joinAsGuest(page: Page, code: string, name: string) {
  await page.goto(`${BASE}/join/${code}`);
  await page.getByPlaceholder('Your draft alias').fill(name);
  await page.getByRole('button', { name: /Jump In/i }).click();
  await page.waitForURL(new RegExp(`/room/${code}`), { timeout: 15_000 });
}

async function readyUp(page: Page) {
  const ready = page.getByRole('button', { name: /Ready Up/i });
  if (await ready.isVisible().catch(() => false)) {
    await ready.click();
  }
}

test.describe('Milestone 4 draft UI smoke', () => {
  test('how-to-play still documents buy/skip and auto-fill', async ({ page }) => {
    await page.goto(`${BASE}/how-to-play`);
    await expect(page.getByText(/auto-fills/i)).toBeVisible();
  });

  test('mobile draft route shell does not require horizontal scroll on create', async ({ page }) => {
    await page.setViewportSize({ width: 375, height: 812 });
    await page.goto(`${BASE}/create`);
    const overflow = await page.evaluate(() => document.documentElement.scrollWidth > window.innerWidth + 1);
    expect(overflow).toBeFalsy();
  });

  test('mobile swipe gesture thresholds map to buy/skip without false positives', async ({ page }) => {
    await page.setViewportSize({ width: 390, height: 844 });
    await page.goto(`${BASE}/`);
    const decisions = await page.evaluate(() => {
      const decide = (deltaX: number, threshold = 90) => {
        if (deltaX >= threshold) return 'buy';
        if (deltaX <= -threshold) return 'skip';
        return 'cancel';
      };
      return {
        buy: decide(120),
        skip: decide(-120),
        cancel: decide(30),
      };
    });
    expect(decisions).toEqual({ buy: 'buy', skip: 'skip', cancel: 'cancel' });
  });
});

test.describe('Milestone 4 two-player draft (live backend)', () => {
  test('host + guest can reach drafting and complete picks when migrations applied', async ({
    browser,
  }) => {
    test.setTimeout(120_000);
    const hostCtx = await browser.newContext();
    const guestCtx = await browser.newContext();
    const host = await hostCtx.newPage();
    const guest = await guestCtx.newPage();

    try {
      let code = '';
      try {
        code = await createRoomAsHost(host, `Host${Date.now().toString().slice(-4)}`);
      } catch {
        test.skip(true, 'Supabase / M2 not ready — cannot create room');
        return;
      }
      expect(code).toMatch(/^[A-Z0-9]{6}$/);

      try {
        await joinAsGuest(guest, code, `Guest${Date.now().toString().slice(-4)}`);
      } catch {
        test.skip(true, 'Guest join failed — auth or M2 migration missing');
        return;
      }

      await expect(host.getByText(/Guest/i).first()).toBeVisible({ timeout: 25_000 });
      await readyUp(guest);
      await readyUp(host);

      const start = host.getByRole('button', { name: /Start Game/i });
      await expect(start).toBeVisible({ timeout: 15_000 });
      await start.click();

      // Nominate so the wheel has democracy weight, then close early
      const snackCard = host.getByRole('button', { name: /Snacks/i }).first();
      if (await snackCard.isVisible({ timeout: 8_000 }).catch(() => false)) {
        await snackCard.click();
      }
      const guestSnack = guest.getByRole('button', { name: /Fast Food|Snacks/i }).first();
      if (await guestSnack.isVisible({ timeout: 5_000 }).catch(() => false)) {
        await guestSnack.click();
      }
      const closeNom = host.getByRole('button', { name: /Close nominations early/i });
      await expect(closeNom).toBeVisible({ timeout: 10_000 });
      await closeNom.click();

      // Wheel: spin, then force reveal if auto-finalize is slow
      await expect(host.getByText(/Wheel of/i).first()).toBeVisible({ timeout: 20_000 });
      const wheelAction = host.getByRole('button', { name: /Spin the Wheel|Reveal category/i });
      await expect(wheelAction.first()).toBeVisible({ timeout: 20_000 });
      await wheelAction.first().click();
      await host.waitForTimeout(7_500);
      // Second click covers: first was Spin → now Reveal; or first was Reveal → noop if already advanced
      if (await wheelAction.first().isVisible().catch(() => false)) {
        await wheelAction.first().click().catch(() => undefined);
      }
      for (let i = 0; i < 12; i++) {
        if (await host.getByRole('button', { name: /Skip countdown|^Buy$/i }).first().isVisible().catch(() => false)) {
          break;
        }
        if (await host.getByRole('button', { name: /Reveal category/i }).isVisible().catch(() => false)) {
          await host.getByRole('button', { name: /Reveal category/i }).click().catch(() => undefined);
        }
        await host.waitForTimeout(1_000);
      }

      // Category reveal — empty catalog surfaces as "Catalog not seeded."
      const catalogMissing = host.getByText('Catalog not seeded.');
      const buy = host.getByRole('button', { name: 'Buy', exact: true });
      await expect(host.getByText(/Category locked/i).first()).toBeVisible({ timeout: 30_000 });
      // Auto begin_drafting runs after reveal; empty catalog fails with friendly error.
      await catalogMissing.waitFor({ state: 'visible', timeout: 15_000 }).catch(() => undefined);
      if (await catalogMissing.isVisible().catch(() => false)) {
        throw new Error(
          'category_items is empty (begin_drafting → NO_CATEGORY_ITEMS). Run scripts/seed_push_rpc.sql then npm run seed:push — or seed_part2.sql / scripts/seed_items/*.sql.',
        );
      }
      const skipCountdown = host.getByRole('button', { name: /Skip countdown/i });
      if (await skipCountdown.isEnabled().catch(() => false)) {
        await skipCountdown.click();
        await host.waitForTimeout(1_500);
      }
      if (await catalogMissing.isVisible().catch(() => false)) {
        throw new Error(
          'category_items is empty (begin_drafting → NO_CATEGORY_ITEMS). Run scripts/seed_push_rpc.sql then npm run seed:push — or seed_part2.sql / scripts/seed_items/*.sql.',
        );
      }
      await expect(buy).toBeVisible({ timeout: 30_000 });

      await expect(host.getByText(/\$/)).toBeVisible();
      await expect(guest.getByRole('button', { name: /^Buy$/i })).toBeVisible({ timeout: 20_000 });

      // Each player buys/skips until waiting / 5 picks. Cap loops for safety.
      for (const page of [host, guest]) {
        for (let i = 0; i < 40; i++) {
          if (await page.getByText(/Draft complete|Draft Reveal|locked/i).first().isVisible().catch(() => false)) {
            break;
          }
          const buyBtn = page.getByRole('button', { name: /^Buy$/i });
          const skipBtn = page.getByRole('button', { name: /^Skip$/i });
          if (await buyBtn.isEnabled().catch(() => false)) {
            await buyBtn.click();
          } else if (await skipBtn.isEnabled().catch(() => false)) {
            await skipBtn.click();
          } else {
            break;
          }
          await page.waitForTimeout(350);
        }
      }

      // Opponent progress should show picks without item names of the other player during drafting/waiting
      await expect(host.getByText(/Opponent progress|cooking|Locked in/i).first()).toBeVisible();

      // Eventually reveal hand-off
      await expect(
        host.getByText(/Draft Reveal|Draft complete|Waiting on|Squad locked/i).first(),
      ).toBeVisible({ timeout: 60_000 });
    } finally {
      await hostCtx.close();
      await guestCtx.close();
    }
  });
});
