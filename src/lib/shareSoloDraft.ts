import type { CategoryDef } from '@/data/categories';
import type { SoloDraftState } from '@/lib/soloDraft';
import { SOLO_BUDGET } from '@/lib/soloDraft';
import type { Achievement } from '@/lib/achievements';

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

export async function renderSoloDraftCard(options: {
  state: SoloDraftState;
  category: CategoryDef;
  achievements: Achievement[];
  feedback: string;
}): Promise<Blob> {
  const { state, category, achievements, feedback } = options;
  const width = 1080;
  const height = 1920;
  const canvas = document.createElement('canvas');
  canvas.width = width;
  canvas.height = height;
  const ctx = canvas.getContext('2d');
  if (!ctx) throw new Error('CANVAS_UNSUPPORTED');

  const gradient = ctx.createLinearGradient(0, 0, width, height);
  gradient.addColorStop(0, '#101016');
  gradient.addColorStop(0.5, '#1C1C27');
  gradient.addColorStop(1, '#1a0f2e');
  ctx.fillStyle = gradient;
  ctx.fillRect(0, 0, width, height);

  ctx.fillStyle = 'rgba(184, 240, 42, 0.16)';
  ctx.beginPath();
  ctx.arc(160, 200, 200, 0, Math.PI * 2);
  ctx.fill();

  ctx.fillStyle = '#B8F02A';
  ctx.font = '800 58px "Archivo Black", system-ui, sans-serif';
  ctx.fillText('DRAFT CHAOS', 80, 130);
  ctx.fillStyle = '#AC66FF';
  ctx.font = '700 32px "Space Grotesk", system-ui, sans-serif';
  ctx.fillText('SOLO PRACTICE', 80, 180);

  ctx.fillStyle = '#FFFFFF';
  ctx.font = '800 48px "Archivo Black", system-ui, sans-serif';
  ctx.fillText(`${category.emoji} ${category.name}`, 80, 280);

  ctx.fillStyle = '#B8F02A';
  ctx.font = '800 40px "Archivo Black", system-ui, sans-serif';
  ctx.fillText(state.draftTitle ?? 'Practice Merchant', 80, 350);

  ctx.fillStyle = 'rgba(255,255,255,0.7)';
  ctx.font = '600 28px "Space Grotesk", system-ui, sans-serif';
  const spent = SOLO_BUDGET - state.budget;
  ctx.fillText(`Spent $${spent} · $${state.budget} left`, 80, 410);

  ctx.fillStyle = '#FF559F';
  ctx.font = '700 30px "Space Grotesk", system-ui, sans-serif';
  ctx.fillText(feedback, 80, 470);

  let y = 540;
  for (const pick of state.picks) {
    roundRect(ctx, 70, y, width - 140, 110, 24);
    ctx.fillStyle = 'rgba(255,255,255,0.06)';
    ctx.fill();
    ctx.strokeStyle = 'rgba(255,255,255,0.12)';
    ctx.stroke();
    ctx.fillStyle = '#FFFFFF';
    ctx.font = '700 34px "Space Grotesk", system-ui, sans-serif';
    ctx.fillText(`${pick.slot_index + 1}. ${pick.item_name}`, 100, y + 48);
    ctx.fillStyle = '#B8F02A';
    ctx.font = '800 30px "Archivo Black", system-ui, sans-serif';
    ctx.fillText(pick.price_paid === 0 ? 'FREE' : `$${pick.price_paid}`, 100, y + 90);
    if (pick.is_auto_filled) {
      ctx.fillStyle = 'rgba(255,255,255,0.45)';
      ctx.font = '600 22px "Space Grotesk", system-ui, sans-serif';
      ctx.fillText('auto-fill', 240, y + 90);
    }
    y += 130;
  }

  y += 20;
  ctx.fillStyle = '#FFFFFF';
  ctx.font = '800 28px "Archivo Black", system-ui, sans-serif';
  ctx.fillText('AURA UNLOCKED', 80, y);
  y += 40;
  for (const a of achievements.slice(0, 6)) {
    ctx.fillStyle = 'rgba(172,102,255,0.85)';
    ctx.font = '600 26px "Space Grotesk", system-ui, sans-serif';
    ctx.fillText(`${a.emoji} ${a.title}`, 100, y);
    y += 40;
  }

  ctx.fillStyle = 'rgba(255,255,255,0.4)';
  ctx.font = '600 24px "Space Grotesk", system-ui, sans-serif';
  ctx.fillText('Practice mode · no fake votes · just vibes', 80, height - 80);

  return new Promise((resolve, reject) => {
    canvas.toBlob((blob) => {
      if (!blob) reject(new Error('BLOB_FAILED'));
      else resolve(blob);
    }, 'image/png');
  });
}

export async function shareSoloDraft(options: {
  state: SoloDraftState;
  category: CategoryDef;
  achievements: Achievement[];
  feedback: string;
}) {
  const blob = await renderSoloDraftCard(options);
  const file = new File([blob], 'draft-chaos-solo.png', { type: 'image/png' });
  if (navigator.share && navigator.canShare?.({ files: [file] })) {
    await navigator.share({
      title: 'Draft Chaos Solo',
      text: options.state.draftTitle ?? 'My solo draft',
      files: [file],
    });
    return 'shared' as const;
  }
  const url = URL.createObjectURL(blob);
  const a = document.createElement('a');
  a.href = url;
  a.download = 'draft-chaos-solo.png';
  a.click();
  URL.revokeObjectURL(url);
  return 'downloaded' as const;
}
