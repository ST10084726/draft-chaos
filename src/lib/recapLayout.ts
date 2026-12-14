import type { RecapFormat } from '@/lib/draftRecap';

export interface RecapGridSpec {
  cols: number;
  rows: number;
  cardWidth: number;
  cardHeight: number;
  gapX: number;
  gapY: number;
}

export const RECAP_WIDTH: Record<RecapFormat, number> = {
  portrait: 1080,
  landscape: 1920,
  story: 1080,
};

const PAD_X = 36;
const GAP = 16;

/** Portrait cell width for N players (2-column layouts use half width minus gap). */
export function recapGridSpec(playerCount: number, format: RecapFormat, contentWidth: number): RecapGridSpec {
  const gapX = GAP;
  const gapY = GAP;
  let cols = 2;
  if (playerCount <= 2) cols = format === 'landscape' ? 2 : 1;
  else if (playerCount === 3) cols = format === 'landscape' ? 3 : 1;
  else if (playerCount === 4) cols = 2;
  else cols = 2;

  const rows = Math.ceil(playerCount / cols);
  const cardWidth = Math.floor((contentWidth - gapX * (cols - 1)) / cols);

  let cardHeight: number;
  if (playerCount <= 2) cardHeight = format === 'landscape' ? 380 : 340;
  else if (playerCount === 3) cardHeight = format === 'landscape' ? 320 : 300;
  else if (playerCount === 4) cardHeight = 268;
  else if (playerCount <= 6) cardHeight = 248;
  else cardHeight = 228;

  return { cols, rows, cardWidth, cardHeight, gapX, gapY };
}

export function measureSquadCardHeight(cardWidth: number, slotPortraitRatio = 1.42): number {
  const pad = 14;
  const meta = 58;
  const gap = 8;
  const slotW = (cardWidth - pad * 2 - gap * 4) / 5;
  const slotImgH = Math.min(slotW * slotPortraitRatio, 140);
  const nameBand = 38;
  return meta + slotImgH + nameBand + pad;
}

export function recapContentWidth(format: RecapFormat): number {
  return RECAP_WIDTH[format] - PAD_X * 2;
}

export function recapPaddingX(): number {
  return PAD_X;
}

export function recapRowGap(): number {
  return GAP;
}