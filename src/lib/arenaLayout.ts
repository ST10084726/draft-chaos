/** Responsive arena layout helpers. */

export type MobileArenaTab = 'auction' | 'squads';

export type DesktopArenaLayout = 'duel' | 'sidebar' | 'grid' | 'dense';

export function desktopArenaLayout(playerCount: number): DesktopArenaLayout {
  if (playerCount <= 2) return 'duel';
  if (playerCount <= 4) return 'sidebar';
  if (playerCount <= 6) return 'grid';
  return 'dense';
}

/** Opponent rail / grid classes on desktop (right column). */
export function opponentPanelGridClass(layout: DesktopArenaLayout): string {
  if (layout === 'sidebar') return 'space-y-2';
  if (layout === 'grid') return 'grid grid-cols-1 gap-2 xl:grid-cols-2';
  return 'grid grid-cols-2 gap-2 lg:grid-cols-2 xl:grid-cols-3';
}

export const ARENA_DESKTOP_MIN = 'lg';