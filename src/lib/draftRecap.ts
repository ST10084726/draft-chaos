import { formatAcquisitionPrice, sumActualSpending } from '@/lib/acquisitionPrice';

export type RecapFormat = 'landscape' | 'square' | 'story';

export interface RecapPick {
  item_name: string;
  price_paid: number;
  allocation_kind?: string | null;
  is_auto_filled?: boolean;
  image_url?: string | null;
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
}

export interface RecapPayload {
  category_name: string;
  category_slug?: string | null;
  site_url?: string;
  starting_budget?: number;
  is_draw?: boolean;
  winner_names?: string[];
  vote_totals?: Array<{ display_name: string; votes: number }>;
  squads: RecapSquad[];
}

const SIZES: Record<RecapFormat, { w: number; h: number }> = {
  landscape: { w: 1920, h: 1080 },
  square: { w: 1080, h: 1080 },
  story: { w: 1080, h: 1920 },
};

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
    if (!url || url.startsWith('data:')) {
      const img = new Image();
      img.onload = () => resolve(img);
      img.onerror = () => resolve(null);
      img.src = url;
      return;
    }
    const img = new Image();
    img.crossOrigin = 'anonymous';
    img.onload = () => resolve(img);
    img.onerror = () => resolve(null);
    img.src = url;
  });
}

function layoutGrid(count: number): { cols: number; rows: number } {
  if (count <= 1) return { cols: 1, rows: 1 };
  if (count === 2) return { cols: 2, rows: 1 };
  if (count === 3) return { cols: 3, rows: 1 };
  if (count === 4) return { cols: 2, rows: 2 };
  return { cols: 3, rows: 2 };
}

async function drawSquad(
  ctx: CanvasRenderingContext2D,
  squad: RecapSquad,
  x: number,
  y: number,
  w: number,
  h: number,
  startingBudget: number,
) {
  roundRect(ctx, x, y, w, h, 28);
  ctx.fillStyle = squad.is_winner ? 'rgba(184, 240, 42, 0.14)' : 'rgba(255,255,255,0.05)';
  ctx.fill();
  ctx.strokeStyle = squad.is_winner ? 'rgba(251, 191, 36, 0.75)' : 'rgba(255,255,255,0.12)';
  ctx.lineWidth = squad.is_winner ? 3 : 2;
  ctx.stroke();

  ctx.fillStyle = '#F5F5F5';
  ctx.font = '700 28px "Space Grotesk", system-ui, sans-serif';
  const title = `${squad.avatar ? `${squad.avatar} ` : ''}${squad.display_name}`;
  ctx.fillText(title.slice(0, 28), x + 20, y + 40);

  if (squad.is_winner) {
    ctx.fillStyle = '#FBBF24';
    ctx.font = '800 18px "Archivo Black", system-ui, sans-serif';
    ctx.fillText('WINNER', x + w - 110, y + 38);
  }

  const spent = sumActualSpending(squad.picks);
  const remaining =
    typeof squad.budget_remaining === 'number'
      ? squad.budget_remaining
      : startingBudget - spent;
  ctx.fillStyle = '#B9F52C';
  ctx.font = '600 18px "Space Grotesk", system-ui, sans-serif';
  ctx.fillText(`Spent $${spent} · $${remaining} left`, x + 20, y + 68);

  const slotW = (w - 40 - 4 * 8) / 5;
  const slotH = Math.min(h - 100, 150);
  const slotY = y + 88;

  for (let i = 0; i < 5; i++) {
    const pick = squad.picks[i];
    const sx = x + 20 + i * (slotW + 8);
    roundRect(ctx, sx, slotY, slotW, slotH, 16);
    ctx.fillStyle = 'rgba(12,13,16,0.85)';
    ctx.fill();
    ctx.strokeStyle = 'rgba(48,50,56,0.9)';
    ctx.stroke();

    if (pick?.image_url) {
      const img = await loadImage(pick.image_url);
      if (img) {
        const iw = img.width;
        const ih = img.height;
        const scale = Math.max(slotW / iw, (slotH - 42) / ih);
        const dw = iw * scale;
        const dh = ih * scale;
        ctx.save();
        roundRect(ctx, sx, slotY, slotW, slotH - 42, 16);
        ctx.clip();
        ctx.drawImage(img, sx + (slotW - dw) / 2, slotY + (slotH - 42 - dh) / 2, dw, dh);
        ctx.restore();
      }
    } else if (pick) {
      ctx.fillStyle = '#A1A1AA';
      ctx.font = '700 22px "Archivo Black", system-ui, sans-serif';
      ctx.fillText((pick.item_name[0] || '?').toUpperCase(), sx + slotW / 2 - 8, slotY + 48);
    }

    if (pick) {
      ctx.fillStyle = '#F5F5F5';
      ctx.font = '600 12px "Space Grotesk", system-ui, sans-serif';
      const name = pick.item_name.length > 14 ? `${pick.item_name.slice(0, 12)}…` : pick.item_name;
      ctx.fillText(name, sx + 6, slotY + slotH - 22);
      ctx.fillStyle = '#B9F52C';
      ctx.font = '800 13px "Archivo Black", system-ui, sans-serif';
      const kind = pick.allocation_kind ?? (pick.is_auto_filled ? 'free_autofill' : 'purchased');
      ctx.fillText(formatAcquisitionPrice(pick.price_paid, kind), sx + 6, slotY + slotH - 6);
    }
  }
}

export async function renderDraftRecap(
  payload: RecapPayload,
  format: RecapFormat = 'landscape',
  options?: { onlyPlayerId?: string | null },
): Promise<Blob> {
  const squads = options?.onlyPlayerId
    ? payload.squads.filter((s) => s.room_player_id === options.onlyPlayerId)
    : payload.squads;
  if (!squads.length) throw new Error('NO_SQUADS');

  const { w, h } = SIZES[format];
  const canvas = document.createElement('canvas');
  canvas.width = w;
  canvas.height = h;
  const ctx = canvas.getContext('2d');
  if (!ctx) throw new Error('CANVAS_UNSUPPORTED');

  const gradient = ctx.createLinearGradient(0, 0, w, h);
  gradient.addColorStop(0, '#0C0D10');
  gradient.addColorStop(0.55, '#17191E');
  gradient.addColorStop(1, '#1a1024');
  ctx.fillStyle = gradient;
  ctx.fillRect(0, 0, w, h);

  ctx.fillStyle = 'rgba(185, 245, 44, 0.12)';
  ctx.beginPath();
  ctx.arc(w * 0.12, h * 0.18, w * 0.18, 0, Math.PI * 2);
  ctx.fill();

  ctx.fillStyle = '#B9F52C';
  ctx.font = '800 54px "Archivo Black", system-ui, sans-serif';
  ctx.fillText('DRAFT CHAOS', 48, 70);
  ctx.fillStyle = '#FBBF24';
  ctx.font = '800 36px "Archivo Black", system-ui, sans-serif';
  ctx.fillText('THE DRAFT RECAP', 48, 118);

  ctx.fillStyle = '#F5F5F5';
  ctx.font = '700 28px "Space Grotesk", system-ui, sans-serif';
  ctx.fillText(payload.category_name, 48, 162);

  const winnerLine = payload.is_draw
    ? 'DRAW'
    : payload.winner_names?.length
      ? `Winner: ${payload.winner_names.join(' · ')}`
      : '';
  if (winnerLine) {
    ctx.fillStyle = '#AC66FF';
    ctx.font = '700 22px "Space Grotesk", system-ui, sans-serif';
    ctx.fillText(winnerLine, 48, 196);
  }

  const { cols, rows } = layoutGrid(squads.length);
  const padX = 40;
  const padTop = 230;
  const padBottom = 70;
  const gap = 18;
  const cellW = (w - padX * 2 - gap * (cols - 1)) / cols;
  const cellH = (h - padTop - padBottom - gap * (rows - 1)) / rows;
  const starting = payload.starting_budget ?? 20;

  for (let i = 0; i < squads.length; i++) {
    const col = i % cols;
    const row = Math.floor(i / cols);
    const x = padX + col * (cellW + gap);
    const y = padTop + row * (cellH + gap);
    await drawSquad(ctx, squads[i], x, y, cellW, cellH, starting);
  }

  ctx.fillStyle = 'rgba(255,255,255,0.45)';
  ctx.font = '600 20px "Space Grotesk", system-ui, sans-serif';
  ctx.fillText(payload.site_url ?? 'https://draft-chaos.vercel.app/', 48, h - 28);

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
  const scores = state.scores ?? [];
  return {
    category_name: state.category_name ?? state.round?.selected_category_slug ?? 'Draft',
    category_slug: state.round?.selected_category_slug,
    site_url: 'https://draft-chaos.vercel.app/',
    starting_budget: 20,
    is_draw: Boolean(state.result_payload?.is_draw),
    winner_names: state.lineups
      .filter((l) => winnerIds.has(l.room_player_id))
      .map((l) => l.display_name),
    vote_totals: scores.map((s) => {
      const lineup = state.lineups.find((l) => l.room_player_id === s.room_player_id);
      return { display_name: lineup?.display_name ?? 'Player', votes: s.vote_count };
    }),
    squads: state.lineups.map((l) => ({
      room_player_id: l.room_player_id,
      display_name: l.display_name,
      avatar: l.avatar,
      draft_title: l.draft_title,
      is_winner: winnerIds.has(l.room_player_id),
      vote_count: scores.find((s) => s.room_player_id === l.room_player_id)?.vote_count,
      picks: l.picks,
      budget_remaining: Math.max(0, 20 - sumActualSpending(l.picks)),
    })),
  };
}
