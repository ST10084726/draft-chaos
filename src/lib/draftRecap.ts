import { formatAcquisitionPrice, sumActualSpending } from '@/lib/acquisitionPrice';
import { resolveGameImageUrl } from '@/lib/imageService';

export type RecapFormat = 'portrait' | 'landscape' | 'story';

export interface RecapPick {
  item_name: string;
  price_paid: number;
  allocation_kind?: string | null;
  is_auto_filled?: boolean;
  image_url?: string | null;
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
}

export interface RecapPayload {
  category_name: string;
  category_slug?: string | null;
  site_url?: string;
  starting_budget?: number;
  is_draw?: boolean;
  winner_names?: string[];
  result_caption?: string | null;
  vote_totals?: Array<{ display_name: string; votes: number }>;
  squads: RecapSquad[];
}

export const RECAP_SIZES: Record<RecapFormat, { w: number; h: number }> = {
  portrait: { w: 1080, h: 1350 },
  landscape: { w: 1920, h: 1080 },
  story: { w: 1080, h: 1920 },
};

const SHARE_CAPTIONS = [
  'WHO COOKED THE BETTER SQUAD?',
  'THE GROUP CHAT NEEDS TO SETTLE THIS.',
  '$20. FIVE PICKS. ZERO REGRETS.',
  'SOMEONE DEFINITELY OVERPAID.',
  'THE DRAFT IS OVER. THE ARGUMENT ISN\'T.',
  'THIS SQUAD NEEDS TO BE STUDIED.',
] as const;

export function pickRecapCaption(seed = Date.now()): string {
  return SHARE_CAPTIONS[Math.abs(seed) % SHARE_CAPTIONS.length]!;
}

export function layoutGrid(count: number, format: RecapFormat): { cols: number; rows: number } {
  if (count <= 1) return { cols: 1, rows: 1 };
  if (count === 2) {
    if (format === 'landscape') return { cols: 2, rows: 1 };
    return { cols: 1, rows: 2 };
  }
  if (count === 3) {
    if (format === 'landscape') return { cols: 3, rows: 1 };
    return { cols: 1, rows: 3 };
  }
  if (count === 4) return { cols: 2, rows: 2 };
  if (count === 5) {
    if (format === 'landscape') return { cols: 3, rows: 2 };
    return { cols: 2, rows: 3 };
  }
  // six
  if (format === 'landscape') return { cols: 3, rows: 2 };
  if (format === 'story') return { cols: 2, rows: 3 };
  return { cols: 2, rows: 3 };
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

function loadImage(url: string): Promise<HTMLImageElement | null> {
  return new Promise((resolve) => {
    if (!url) {
      resolve(null);
      return;
    }
    const img = new Image();
    if (!url.startsWith('data:')) img.crossOrigin = 'anonymous';
    const timer = window.setTimeout(() => resolve(null), 8000);
    img.onload = () => {
      window.clearTimeout(timer);
      resolve(img);
    };
    img.onerror = () => {
      window.clearTimeout(timer);
      resolve(null);
    };
    img.src = url;
  });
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
  ctx.save();
  roundRect(ctx, x, y, w, h, radius);
  ctx.clip();
  const scale = Math.max(w / img.width, h / img.height);
  const dw = img.width * scale;
  const dh = img.height * scale;
  ctx.drawImage(img, x + (w - dw) / 2, y + (h - dh) / 2, dw, dh);
  ctx.restore();
}

async function drawSquadCard(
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
  ctx.fillStyle = '#F5F5F5';
  ctx.font = '700 22px "Space Grotesk", system-ui, sans-serif';
  const title = `${squad.avatar ? `${squad.avatar} ` : ''}${squad.display_name}`;
  ctx.fillText(title.slice(0, 26), x + pad, y + 28);

  const status = squad.placement_label ?? (squad.is_winner ? 'WINNER' : '');
  if (status) {
    ctx.fillStyle = squad.is_winner ? '#FBBF24' : '#A1A1AA';
    ctx.font = '800 14px "Archivo Black", system-ui, sans-serif';
    ctx.textAlign = 'right';
    ctx.fillText(status, x + w - pad, y + 26);
    ctx.textAlign = 'left';
  }

  const spent = sumActualSpending(squad.picks);
  const remaining =
    typeof squad.budget_remaining === 'number' ? squad.budget_remaining : startingBudget - spent;
  const votes =
    typeof squad.vote_count === 'number' ? ` · ${squad.vote_count} vote${squad.vote_count === 1 ? '' : 's'}` : '';
  ctx.fillStyle = '#B9F52C';
  ctx.font = '600 14px "Space Grotesk", system-ui, sans-serif';
  ctx.fillText(`Spent $${spent} · $${remaining} left${votes}`, x + pad, y + 48);

  const gap = 8;
  const slotW = (w - pad * 2 - gap * 4) / 5;
  const slotH = Math.min(h - 68, Math.max(110, slotW * 1.25));
  const slotY = y + 58;

  for (let i = 0; i < 5; i++) {
    const pick = squad.picks[i];
    const sx = x + pad + i * (slotW + gap);
    roundRect(ctx, sx, slotY, slotW, slotH, 14);
    ctx.fillStyle = '#0C0D10';
    ctx.fill();

    const imgH = slotH - 36;
    if (pick) {
      const resolved = resolveGameImageUrl({
        categorySlug,
        name: pick.item_name,
        imageUrl: pick.image_url,
        itemId: pick.category_item_id,
      }) ?? pick.image_url ?? '';
      const img = images.get(resolved) ?? null;
      if (img) {
        drawCover(ctx, img, sx + 2, slotY + 2, slotW - 4, imgH - 2, 12);
      } else {
        ctx.fillStyle = '#303238';
        roundRect(ctx, sx + 2, slotY + 2, slotW - 4, imgH - 2, 12);
        ctx.fill();
        ctx.fillStyle = '#A1A1AA';
        ctx.font = '700 18px "Archivo Black", system-ui, sans-serif';
        ctx.fillText((pick.item_name[0] || '?').toUpperCase(), sx + slotW / 2 - 6, slotY + imgH / 2);
      }

      ctx.fillStyle = '#F5F5F5';
      ctx.font = '600 11px "Space Grotesk", system-ui, sans-serif';
      const name = pick.item_name.length > 13 ? `${pick.item_name.slice(0, 11)}…` : pick.item_name;
      ctx.fillText(name, sx + 4, slotY + slotH - 18);
      ctx.fillStyle = '#B9F52C';
      ctx.font = '800 12px "Archivo Black", system-ui, sans-serif';
      const kind = pick.allocation_kind ?? (pick.is_auto_filled ? 'free_autofill' : 'purchased');
      ctx.fillText(formatAcquisitionPrice(pick.price_paid, kind), sx + 4, slotY + slotH - 4);
    }
  }
}

export async function renderDraftRecap(
  payload: RecapPayload,
  format: RecapFormat = 'portrait',
  options?: { onlyPlayerId?: string | null; caption?: string | null },
): Promise<Blob> {
  const squads = options?.onlyPlayerId
    ? payload.squads.filter((s) => s.room_player_id === options.onlyPlayerId)
    : payload.squads;
  if (!squads.length) throw new Error('NO_SQUADS');

  if (typeof document !== 'undefined' && document.fonts?.ready) {
    await document.fonts.ready.catch(() => undefined);
  }

  const urls = new Set<string>();
  for (const squad of squads) {
    for (const pick of squad.picks) {
      const resolved =
        resolveGameImageUrl({
          categorySlug: payload.category_slug,
          name: pick.item_name,
          imageUrl: pick.image_url,
          itemId: pick.category_item_id,
        }) ?? pick.image_url;
      if (resolved) urls.add(resolved);
    }
  }

  const images = new Map<string, HTMLImageElement | null>();
  await Promise.all(
    [...urls].map(async (url) => {
      images.set(url, await loadImage(url));
    }),
  );

  const loaded = [...images.values()].filter(Boolean).length;
  if (urls.size > 0 && loaded === 0) {
    throw new Error('IMAGES_FAILED');
  }

  const { w, h } = RECAP_SIZES[format];
  const canvas = document.createElement('canvas');
  canvas.width = w;
  canvas.height = h;
  const ctx = canvas.getContext('2d');
  if (!ctx) throw new Error('CANVAS_UNSUPPORTED');

  const gradient = ctx.createLinearGradient(0, 0, w, h);
  gradient.addColorStop(0, '#0C0D10');
  gradient.addColorStop(0.45, '#14161A');
  gradient.addColorStop(1, '#10140C');
  ctx.fillStyle = gradient;
  ctx.fillRect(0, 0, w, h);

  ctx.fillStyle = 'rgba(185, 245, 44, 0.08)';
  ctx.beginPath();
  ctx.arc(w * 0.85, h * 0.08, w * 0.22, 0, Math.PI * 2);
  ctx.fill();

  ctx.fillStyle = '#B9F52C';
  ctx.font = '800 42px "Archivo Black", system-ui, sans-serif';
  ctx.fillText('DRAFT CHAOS', 40, 56);
  ctx.fillStyle = '#F5F5F5';
  ctx.font = '800 34px "Archivo Black", system-ui, sans-serif';
  ctx.fillText('THE CHAOS RECAP', 40, 98);

  ctx.fillStyle = '#A1A1AA';
  ctx.font = '600 20px "Space Grotesk", system-ui, sans-serif';
  ctx.fillText(payload.category_name, 40, 130);

  const resultLine = payload.is_draw
    ? 'DRAW · JOINT WINNERS'
    : payload.winner_names?.length
      ? `WINNER · ${payload.winner_names.join(' · ')}`
      : '';
  if (resultLine) {
    ctx.fillStyle = payload.is_draw ? '#AC66FF' : '#FBBF24';
    ctx.font = '700 22px "Space Grotesk", system-ui, sans-serif';
    ctx.fillText(resultLine, 40, 160);
  }

  const caption = options?.caption ?? payload.result_caption ?? pickRecapCaption();
  ctx.fillStyle = 'rgba(185, 245, 44, 0.85)';
  ctx.font = '700 16px "Space Grotesk", system-ui, sans-serif';
  ctx.fillText(caption, 40, 186);

  const { cols, rows } = layoutGrid(squads.length, format);
  const padX = 28;
  const padTop = 210;
  const padBottom = 56;
  const gap = 14;
  const cellW = (w - padX * 2 - gap * (cols - 1)) / cols;
  const cellH = (h - padTop - padBottom - gap * (rows - 1)) / rows;
  const starting = payload.starting_budget ?? 20;

  for (let i = 0; i < squads.length; i++) {
    const col = i % cols;
    const row = Math.floor(i / cols);
    const x = padX + col * (cellW + gap);
    const y = padTop + row * (cellH + gap);
    await drawSquadCard(
      ctx,
      squads[i],
      x,
      y,
      cellW,
      Math.min(cellH, 320),
      starting,
      payload.category_slug,
      images,
    );
  }

  ctx.fillStyle = 'rgba(255,255,255,0.45)';
  ctx.font = '600 16px "Space Grotesk", system-ui, sans-serif';
  ctx.fillText(payload.site_url ?? 'https://draft-chaos.vercel.app/', 40, h - 24);
  ctx.textAlign = 'right';
  ctx.fillText(caption.slice(0, 42), w - 40, h - 24);
  ctx.textAlign = 'left';

  return new Promise((resolve, reject) => {
    canvas.toBlob((blob) => {
      if (!blob) reject(new Error('BLOB_FAILED'));
      else resolve(blob);
    }, 'image/png');
  });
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
  }>;
  scores?: Array<{ room_player_id: string; vote_count: number; is_winner?: boolean }>;
  result_payload?: { winner_ids?: string[]; is_draw?: boolean; headline?: string } | null;
  round?: { selected_category_slug?: string | null };
  category_name?: string;
}): RecapPayload {
  const winnerIds = new Set(state.result_payload?.winner_ids ?? []);
  const isDraw = Boolean(state.result_payload?.is_draw);
  const scores = state.scores ?? [];
  return {
    category_name: state.category_name ?? state.round?.selected_category_slug ?? 'Draft',
    category_slug: state.round?.selected_category_slug,
    site_url: 'https://draft-chaos.vercel.app/',
    starting_budget: 20,
    is_draw: isDraw,
    result_caption: pickRecapCaption(),
    winner_names: state.lineups
      .filter((l) => winnerIds.has(l.room_player_id))
      .map((l) => l.display_name),
    vote_totals: scores.map((s) => {
      const lineup = state.lineups.find((l) => l.room_player_id === s.room_player_id);
      return { display_name: lineup?.display_name ?? 'Player', votes: s.vote_count };
    }),
    squads: state.lineups.map((l) => {
      const isWinner = winnerIds.has(l.room_player_id);
      return {
        room_player_id: l.room_player_id,
        display_name: l.display_name,
        avatar: l.avatar,
        draft_title: l.draft_title,
        is_winner: isWinner,
        placement_label: isDraw && isWinner ? 'JOINT WINNER' : isWinner ? 'WINNER' : null,
        vote_count: scores.find((s) => s.room_player_id === l.room_player_id)?.vote_count,
        picks: l.picks,
        budget_remaining: Math.max(0, 20 - sumActualSpending(l.picks)),
      };
    }),
  };
}
