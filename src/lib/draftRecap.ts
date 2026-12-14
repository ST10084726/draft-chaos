import { formatAcquisitionPrice, sumActualSpending } from '@/lib/acquisitionPrice';
import { recapImageKey, preloadRecapImages } from '@/lib/recapImagePrep';
import {
  measureSquadCardHeight,
  recapContentWidth,
  recapGridSpec,
  recapPaddingX,
  recapRowGap,
  RECAP_WIDTH,
} from '@/lib/recapLayout';
import { formatPlacementLabel } from '@/lib/sessionRanking';

export type RecapFormat = 'portrait' | 'landscape' | 'story';

export interface RecapPick {
  item_name: string;
  price_paid: number;
  allocation_kind?: string | null;
  is_auto_filled?: boolean;
  image_url?: string | null;
  image_verified?: boolean | null;
  image_review_status?: string | null;
  category_item_id?: string | null;
}

export interface RecapSquad {
  room_player_id: string;
  display_name: string;
  avatar?: string | null;
  budget_remaining?: number;
  picks: RecapPick[];
  is_winner?: boolean;
  vote_count?: number;
  draft_title?: string | null;
  placement_label?: string | null;
  rank?: number;
}

export interface RecapPayload {
  category_name: string;
  category_slug?: string | null;
  site_url?: string;
  starting_budget?: number;
  is_draw?: boolean;
  winner_names?: string[];
  winner_heading?: string | null;
  player_count?: number;
  result_caption?: string | null;
  vote_totals?: Array<{ display_name: string; votes: number }>;
  squads: RecapSquad[];
}

export const RECAP_SIZES: Record<RecapFormat, { w: number; minH: number; fixedH?: number }> = {
  portrait: { w: 1080, minH: 1350 },
  landscape: { w: 1920, minH: 1080, fixedH: 1080 },
  story: { w: 1080, minH: 1920, fixedH: 1920 },
};

const EXPORT_SCALE = 2;

const SHARE_CAPTIONS = [
  'WHO COOKED THE BETTER SQUAD?',
  'THE GROUP CHAT NEEDS TO SETTLE THIS.',
  '$20. FIVE PICKS. ZERO REGRETS.',
  'SOMEONE DEFINITELY OVERPAID.',
  "THE DRAFT IS OVER. THE ARGUMENT ISN'T.",
  'THIS SQUAD NEEDS TO BE STUDIED.',
] as const;

export function pickRecapCaption(seed = Date.now()): string {
  return SHARE_CAPTIONS[Math.abs(seed) % SHARE_CAPTIONS.length]!;
}

export function recapWinnerHeading(payload: RecapPayload): string {
  if (payload.winner_heading) return payload.winner_heading;
  if (payload.is_draw) return 'DRAW';
  const winners = payload.squads.filter((s) => s.is_winner);
  if (winners.length >= 4) return 'JOINT WINNERS';
  if (winners.length === 3) return 'THREE-WAY TIE';
  if (winners.length === 2) return 'TWO-WAY TIE';
  if (winners.length === 1) return 'WINNER';
  return '';
}

export function layoutGrid(count: number, format: RecapFormat): { cols: number; rows: number } {
  const spec = recapGridSpec(count, format, recapContentWidth(format));
  return { cols: spec.cols, rows: spec.rows };
}

function roundRect(
  ctx: CanvasRenderingContext2D,
  x: number,
  y: number,
  w: number,
  h: number,
  r: number,
) {
  const radius = Math.min(r, w / 2, h / 2);
  ctx.beginPath();
  ctx.moveTo(x + radius, y);
  ctx.arcTo(x + w, y, x + w, y + h, radius);
  ctx.arcTo(x + w, y + h, x, y + h, radius);
  ctx.arcTo(x, y + h, x, y, radius);
  ctx.arcTo(x, y, x + w, y, radius);
  ctx.closePath();
}

function drawCover(
  ctx: CanvasRenderingContext2D,
  img: HTMLImageElement,
  x: number,
  y: number,
  w: number,
  h: number,
  radius = 12,
) {
  const iw = img.naturalWidth || img.width;
  const ih = img.naturalHeight || img.height;
  if (iw <= 0 || ih <= 0) return;
  ctx.save();
  roundRect(ctx, x, y, w, h, radius);
  ctx.clip();
  const scale = Math.max(w / iw, h / ih);
  const dw = iw * scale;
  const dh = ih * scale;
  ctx.drawImage(img, x + (w - dw) / 2, y + (h - dh) / 2, dw, dh);
  ctx.restore();
}

async function canvasToPngBlob(canvas: HTMLCanvasElement): Promise<Blob> {
  const fromToBlob = await new Promise<Blob | null>((resolve) => {
    canvas.toBlob((b) => resolve(b), 'image/png');
  });
  if (fromToBlob && fromToBlob.size > 0) return fromToBlob;
  try {
    const dataUrl = canvas.toDataURL('image/png');
    const res = await fetch(dataUrl);
    const blob = await res.blob();
    if (blob.size > 0) return blob;
  } catch (err) {
    if (import.meta.env.DEV) {
      console.error('[recap-export] canvas encode failed', err);
    }
  }
  throw new Error('BLOB_FAILED');
}

function drawWrappedLines(
  ctx: CanvasRenderingContext2D,
  text: string,
  x: number,
  y: number,
  maxWidth: number,
  lineHeight: number,
  maxLines: number,
): number {
  const words = text.split(/\s+/).filter(Boolean);
  const lines: string[] = [];
  let line = '';
  for (const word of words) {
    const next = line ? `${line} ${word}` : word;
    if (ctx.measureText(next).width <= maxWidth) {
      line = next;
    } else {
      if (line) lines.push(line);
      line = word;
    }
  }
  if (line) lines.push(line);
  const use = lines.slice(0, maxLines);
  if (lines.length > maxLines && use.length) {
    const last = use[use.length - 1]!;
    use[use.length - 1] = last.length > 1 ? `${last.slice(0, Math.max(1, last.length - 1))}…` : last;
  }
  use.forEach((ln, i) => ctx.fillText(ln, x, y + i * lineHeight));
  return use.length * lineHeight;
}

function drawSquadCard(
  ctx: CanvasRenderingContext2D,
  squad: RecapSquad,
  x: number,
  y: number,
  w: number,
  h: number,
  startingBudget: number,
  categorySlug: string | null | undefined,
  images: Map<string, HTMLImageElement | null>,
) {
  roundRect(ctx, x, y, w, h, 22);
  ctx.fillStyle = squad.is_winner ? 'rgba(185, 245, 44, 0.12)' : 'rgba(255,255,255,0.04)';
  ctx.fill();
  ctx.strokeStyle = squad.is_winner ? 'rgba(251, 191, 36, 0.85)' : 'rgba(48,50,56,0.95)';
  ctx.lineWidth = squad.is_winner ? 2.5 : 1.5;
  ctx.stroke();

  const pad = 14;
  const title = `${squad.avatar ? `${squad.avatar} ` : ''}${squad.display_name}`;
  ctx.fillStyle = '#F5F5F5';
  ctx.font = '700 20px "Space Grotesk", system-ui, sans-serif';
  drawWrappedLines(ctx, title, x + pad, y + 24, w - pad * 2 - 80, 22, 2);

  const status =
    squad.placement_label ??
    (squad.is_winner
      ? 'WINNER'
      : typeof squad.rank === 'number'
        ? formatPlacementLabel(squad.rank)
        : '');
  if (status) {
    ctx.fillStyle = squad.is_winner ? '#FBBF24' : '#A1A1AA';
    ctx.font = '800 12px "Archivo Black", system-ui, sans-serif';
    ctx.textAlign = 'right';
    ctx.fillText(status.slice(0, 22), x + w - pad, y + 22);
    ctx.textAlign = 'left';
  }

  const spent = sumActualSpending(squad.picks);
  const remaining =
    typeof squad.budget_remaining === 'number' ? squad.budget_remaining : startingBudget - spent;
  const votes =
    typeof squad.vote_count === 'number' ? ` · ${squad.vote_count} vote${squad.vote_count === 1 ? '' : 's'}` : '';
  ctx.fillStyle = '#B9F52C';
  ctx.font = '600 13px "Space Grotesk", system-ui, sans-serif';
  ctx.fillText(`Spent $${spent} · $${remaining} left${votes}`, x + pad, y + 52);

  const gap = 8;
  const slotW = (w - pad * 2 - gap * 4) / 5;
  // Prefer larger portraits — use more of the panel height when available.
  const slotImgH = Math.min((h - 64) * 0.72, Math.max(88, slotW * 1.42));
  const slotH = slotImgH + 36;
  const slotY = y + 58;

  for (let i = 0; i < 5; i++) {
    const pick = squad.picks[i];
    const sx = x + pad + i * (slotW + gap);
    roundRect(ctx, sx, slotY, slotW, slotH, 14);
    ctx.fillStyle = '#0C0D10';
    ctx.fill();

    if (pick) {
      const key = recapImageKey(
        {
          name: pick.item_name,
          imageUrl: pick.image_url,
          imageVerified: pick.image_verified,
          imageReviewStatus: pick.image_review_status,
          itemId: pick.category_item_id,
          categorySlug,
        },
        categorySlug,
      );
      const img = images.get(key) ?? null;
      if (img) {
        drawCover(ctx, img, sx + 2, slotY + 2, slotW - 4, slotImgH - 2, 12);
      } else {
        // Should be rare — preloadRecapImages always supplies SVG data URIs on raster failure.
        ctx.fillStyle = '#22242A';
        roundRect(ctx, sx + 2, slotY + 2, slotW - 4, slotImgH - 2, 12);
        ctx.fill();
        ctx.fillStyle = '#B9F52C';
        ctx.font = '700 13px "Archivo Black", system-ui, sans-serif';
        ctx.textAlign = 'center';
        ctx.fillText((pick.item_name[0] || '?').toUpperCase(), sx + slotW / 2, slotY + slotImgH / 2 + 4);
        ctx.textAlign = 'left';
      }

      ctx.fillStyle = '#F5F5F5';
      ctx.font = '600 11px "Space Grotesk", system-ui, sans-serif';
      drawWrappedLines(ctx, pick.item_name, sx + 3, slotY + slotImgH + 14, slotW - 4, 13, 2);
      ctx.fillStyle = '#B9F52C';
      ctx.font = '800 11px "Archivo Black", system-ui, sans-serif';
      const kind = pick.allocation_kind ?? (pick.is_auto_filled ? 'free_autofill' : 'purchased');
      ctx.fillText(formatAcquisitionPrice(pick.price_paid, kind), sx + 3, slotY + slotH - 4);
    }
  }
}

export interface RenderRecapResult {
  blob: Blob;
  failedImages: string[];
}

export async function renderDraftRecap(
  payload: RecapPayload,
  format: RecapFormat = 'portrait',
  options?: { onlyPlayerId?: string | null; caption?: string | null },
): Promise<Blob> {
  const result = await renderDraftRecapDetailed(payload, format, options);
  return result.blob;
}

export async function renderDraftRecapDetailed(
  payload: RecapPayload,
  format: RecapFormat = 'portrait',
  options?: { onlyPlayerId?: string | null; caption?: string | null },
): Promise<RenderRecapResult> {
  const squads = options?.onlyPlayerId
    ? payload.squads.filter((s) => s.room_player_id === options.onlyPlayerId)
    : payload.squads;
  if (!squads.length) throw new Error('NO_SQUADS');

  if (typeof document !== 'undefined' && document.fonts?.ready) {
    await document.fonts.ready.catch(() => undefined);
  }

  const pickRefs = squads.flatMap((s) =>
    (s.picks ?? []).map((pick) => ({
      name: pick.item_name,
      imageUrl: pick.image_url,
      imageVerified: pick.image_verified,
      imageReviewStatus: pick.image_review_status,
      itemId: pick.category_item_id,
      categorySlug: payload.category_slug,
    })),
  );
  const { images, failed } = await preloadRecapImages(pickRefs);

  const w = RECAP_WIDTH[format];
  const contentW = recapContentWidth(format);
  const grid = recapGridSpec(squads.length, format, contentW);
  const cardH = Math.max(grid.cardHeight, measureSquadCardHeight(grid.cardWidth));

  const headerH = 168;
  const footerH = 48;
  const rowGap = recapRowGap();
  const spec = RECAP_SIZES[format];
  let totalGridH = grid.rows * cardH + Math.max(0, grid.rows - 1) * rowGap;
  let fittedCardH = cardH;

  if (spec.fixedH) {
    const maxGridH = spec.fixedH - headerH - footerH - 28;
    if (totalGridH > maxGridH && grid.rows > 0) {
      fittedCardH = Math.floor((maxGridH - Math.max(0, grid.rows - 1) * rowGap) / grid.rows);
      fittedCardH = Math.max(160, fittedCardH);
      totalGridH = grid.rows * fittedCardH + Math.max(0, grid.rows - 1) * rowGap;
    } else if (totalGridH < maxGridH && grid.rows > 0) {
      // Grow cards into unused fixed canvas height instead of leaving a dead footer band.
      const extra = maxGridH - totalGridH;
      fittedCardH += Math.floor(extra / grid.rows);
      totalGridH = grid.rows * fittedCardH + Math.max(0, grid.rows - 1) * rowGap;
    }
  }

  let h: number;
  if (spec.fixedH) {
    h = spec.fixedH;
  } else {
    const contentH = headerH + totalGridH + footerH + 28;
    if (contentH < spec.minH && grid.rows > 0) {
      const extra = spec.minH - contentH;
      fittedCardH += Math.floor(extra / grid.rows);
      totalGridH = grid.rows * fittedCardH + Math.max(0, grid.rows - 1) * rowGap;
      h = headerH + totalGridH + footerH + 28;
    } else {
      h = contentH;
    }
  }

  const canvas = document.createElement('canvas');
  canvas.width = w * EXPORT_SCALE;
  canvas.height = h * EXPORT_SCALE;
  const ctx = canvas.getContext('2d');
  if (!ctx) throw new Error('CANVAS_UNSUPPORTED');
  ctx.scale(EXPORT_SCALE, EXPORT_SCALE);

  const gradient = ctx.createLinearGradient(0, 0, w, h);
  gradient.addColorStop(0, '#0C0D10');
  gradient.addColorStop(0.45, '#14161A');
  gradient.addColorStop(1, '#10140C');
  ctx.fillStyle = gradient;
  ctx.fillRect(0, 0, w, h);

  ctx.fillStyle = 'rgba(185, 245, 44, 0.08)';
  ctx.beginPath();
  ctx.arc(w * 0.85, h * 0.06, w * 0.18, 0, Math.PI * 2);
  ctx.fill();

  const padX = recapPaddingX();
  ctx.fillStyle = '#B9F52C';
  ctx.font = '800 36px "Archivo Black", system-ui, sans-serif';
  ctx.fillText('DRAFT CHAOS', padX, 48);
  ctx.fillStyle = '#F5F5F5';
  ctx.font = '800 28px "Archivo Black", system-ui, sans-serif';
  ctx.fillText('THE CHAOS RECAP', padX, 82);

  const players = payload.player_count ?? squads.length;
  ctx.fillStyle = '#A1A1AA';
  ctx.font = '600 18px "Space Grotesk", system-ui, sans-serif';
  ctx.fillText(`${payload.category_name} · ${players} player${players === 1 ? '' : 's'}`, padX, 108);

  const heading = recapWinnerHeading(payload);
  const names = payload.winner_names?.length ? payload.winner_names.join(' · ') : '';
  if (heading) {
    ctx.fillStyle = payload.is_draw ? '#AC66FF' : '#FBBF24';
    ctx.font = '800 20px "Archivo Black", system-ui, sans-serif';
    ctx.fillText(heading, padX, 134);
    if (names) {
      ctx.fillStyle = '#F5F5F5';
      ctx.font = '600 16px "Space Grotesk", system-ui, sans-serif';
      ctx.fillText(names.slice(0, 64), padX, 156);
    }
  }

  const starting = payload.starting_budget ?? 20;
  const padTop = headerH;
  for (let i = 0; i < squads.length; i++) {
    const col = i % grid.cols;
    const row = Math.floor(i / grid.cols);
    const x = padX + col * (grid.cardWidth + grid.gapX);
    const y = padTop + row * (cardH + rowGap);
    drawSquadCard(
      ctx,
      squads[i]!,
      x,
      y,
      grid.cardWidth,
      fittedCardH,
      starting,
      payload.category_slug,
      images,
    );
  }

  const slogan = options?.caption ?? payload.result_caption ?? pickRecapCaption();
  const footerY = padTop + totalGridH + 20;
  ctx.fillStyle = 'rgba(255,255,255,0.5)';
  ctx.font = '600 15px "Space Grotesk", system-ui, sans-serif';
  ctx.fillText(payload.site_url ?? 'https://draft-chaos.vercel.app/', padX, footerY);
  ctx.textAlign = 'right';
  ctx.fillStyle = 'rgba(185, 245, 44, 0.75)';
  ctx.fillText(slogan.slice(0, 48), w - padX, footerY);
  ctx.textAlign = 'left';

  const blob = await canvasToPngBlob(canvas);
  return { blob, failedImages: failed };
}

export async function downloadBlob(blob: Blob, filename: string) {
  const url = URL.createObjectURL(blob);
  const a = document.createElement('a');
  a.href = url;
  a.download = filename;
  a.click();
  URL.revokeObjectURL(url);
}

export async function shareOrDownloadBlob(
  blob: Blob,
  filename: string,
  title: string,
  text: string,
): Promise<'shared' | 'downloaded'> {
  const file = new File([blob], filename, { type: 'image/png' });
  if (navigator.share && navigator.canShare?.({ files: [file] })) {
    await navigator.share({ title, text, files: [file] });
    return 'shared';
  }
  await downloadBlob(blob, filename);
  return 'downloaded';
}

export function buildRecapPayloadFromPostDraft(state: {
  lineups: Array<{
    room_player_id: string;
    display_name: string;
    avatar?: string;
    money_spent?: number;
    draft_title?: string | null;
    picks: RecapPick[];
    budget_remaining?: number;
  }>;
  scores?: Array<{ room_player_id: string; vote_count: number; is_winner?: boolean; placement?: number }>;
  result_payload?: { winner_ids?: string[]; is_draw?: boolean; headline?: string } | null;
  round?: { selected_category_slug?: string | null };
  category_name?: string;
  winner_heading?: string | null;
  placements?: Array<{ room_player_id: string; rank: number; placement_label?: string }>;
}): RecapPayload {
  const winnerIds = new Set(state.result_payload?.winner_ids ?? []);
  const isDraw = Boolean(state.result_payload?.is_draw);
  const scores = state.scores ?? [];
  const placementById = new Map(
    (state.placements ?? []).map((p) => [p.room_player_id, p] as const),
  );

  const squads = state.lineups.map((l) => {
    const isWinner = winnerIds.has(l.room_player_id);
    const place = placementById.get(l.room_player_id);
    const scoreRow = scores.find((s) => s.room_player_id === l.room_player_id);
    const rank = place?.rank ?? scoreRow?.placement;
    return {
      room_player_id: l.room_player_id,
      display_name: l.display_name,
      avatar: l.avatar,
      draft_title: l.draft_title,
      is_winner: isWinner,
      rank,
      placement_label:
        place?.placement_label ??
        (isDraw && isWinner ? 'JOINT WINNER' : isWinner ? 'WINNER' : rank ? undefined : null),
      vote_count: scoreRow?.vote_count,
      picks: l.picks,
      budget_remaining:
        typeof l.budget_remaining === 'number'
          ? l.budget_remaining
          : Math.max(0, 20 - sumActualSpending(l.picks)),
    };
  });

  return {
    category_name: state.category_name ?? state.round?.selected_category_slug ?? 'Draft',
    category_slug: state.round?.selected_category_slug,
    site_url: 'https://draft-chaos.vercel.app/',
    starting_budget: 20,
    player_count: state.lineups.length,
    is_draw: isDraw,
    result_caption: pickRecapCaption(),
    winner_heading: state.winner_heading ?? null,
    winner_names: state.lineups.filter((l) => winnerIds.has(l.room_player_id)).map((l) => l.display_name),
    vote_totals: scores.map((s) => {
      const lineup = state.lineups.find((l) => l.room_player_id === s.room_player_id);
      return { display_name: lineup?.display_name ?? 'Player', votes: s.vote_count };
    }),
    squads,
  };
}