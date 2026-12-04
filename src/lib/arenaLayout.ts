/** Responsive arena layout helpers (Arena 3.0). */

export type MobileArenaTab = 'auction' | 'squads' | 'history';

/** Tailwind grid classes for squad cards when player count is 3–6 (desktop). */
export function arenaSquadGridClass(playerCount: number): string {
  if (playerCount <= 2) return '';
  if (playerCount === 3) return 'grid gap-2 sm:grid-cols-2 lg:grid-cols-3';
  if (playerCount === 4) return 'grid gap-2 sm:grid-cols-2 lg:grid-cols-2 xl:grid-cols-4';
  // 5–6: three columns on typical laptop (1366–1920)
  return 'grid gap-2 grid-cols-2 md:grid-cols-3 lg:grid-cols-3 xl:grid-cols-3 2xl:grid-cols-3';
}

export const ARENA_DESKTOP_MIN = 'lg'; // desktop arena from 1024px; tablets keep mobile shell