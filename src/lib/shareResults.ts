import type { LeaderboardRow, PostDraftState } from '@/lib/gameTypes';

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

export async function renderResultsCard(state: PostDraftState): Promise<Blob> {
  const width = 1080;
  const height = 1920;
  const canvas = document.createElement('canvas');
  canvas.width = width;
  canvas.height = height;
  const ctx = canvas.getContext('2d');
  if (!ctx) throw new Error('CANVAS_UNSUPPORTED');

  const gradient = ctx.createLinearGradient(0, 0, width, height);
  gradient.addColorStop(0, '#101016');
  gradient.addColorStop(0.45, '#1C1C27');
  gradient.addColorStop(1, '#2A1240');
  ctx.fillStyle = gradient;
  ctx.fillRect(0, 0, width, height);

  // Accent blobs
  ctx.fillStyle = 'rgba(184, 240, 42, 0.18)';
  ctx.beginPath();
  ctx.arc(180, 220, 220, 0, Math.PI * 2);
  ctx.fill();
  ctx.fillStyle = 'rgba(147, 51, 255, 0.22)';
  ctx.beginPath();
  ctx.arc(920, 1600, 280, 0, Math.PI * 2);
  ctx.fill();

  ctx.fillStyle = '#B8F02A';
  ctx.font = '800 64px "Archivo Black", system-ui, sans-serif';
  ctx.fillText('DRAFT CHAOS', 80, 140);

  const headline = state.result_payload?.headline ?? 'SESSION RESULTS';
  ctx.fillStyle = '#FFFFFF';
  ctx.font = '800 52px "Archivo Black", system-ui, sans-serif';
  wrapText(ctx, headline, 80, 230, width - 160, 58);

  const reaction = state.result_payload?.reaction ?? 'ABSOLUTE CINEMA';
  ctx.fillStyle = '#AC66FF';
  ctx.font = '700 36px "Space Grotesk", system-ui, sans-serif';
  ctx.fillText(reaction, 80, 360);

  const board = (state.leaderboard ?? []).slice(0, 8) as LeaderboardRow[];
  let y = 460;
  board.forEach((row, index) => {
    roundRect(ctx, 70, y, width - 140, 120, 28);
    ctx.fillStyle = index === 0 ? 'rgba(184, 240, 42, 0.18)' : 'rgba(255,255,255,0.06)';
    ctx.fill();
    ctx.strokeStyle = 'rgba(255,255,255,0.12)';
    ctx.lineWidth = 2;
    ctx.stroke();

    ctx.fillStyle = '#FFFFFF';
    ctx.font = '700 40px "Space Grotesk", system-ui, sans-serif';
    ctx.fillText(`${index + 1}. ${row.avatar} ${row.display_name}`, 100, y + 52);
    ctx.fillStyle = '#B8F02A';
    ctx.font = '800 36px "Archivo Black", system-ui, sans-serif';
    ctx.fillText(`${row.score} pts`, 100, y + 98);
    ctx.fillStyle = 'rgba(255,255,255,0.55)';
    ctx.font = '600 24px "Space Grotesk", system-ui, sans-serif';
    ctx.fillText(`${row.rounds_won} wins · ${row.votes_received} votes`, 420, y + 98);
    y += 140;
  });

  const winnerLineup = state.lineups.find((l) =>
    (state.result_payload?.winner_ids ?? []).includes(l.room_player_id),
  );
  if (winnerLineup) {
    y += 20;
    ctx.fillStyle = '#FFFFFF';
    ctx.font = '800 34px "Archivo Black", system-ui, sans-serif';
    ctx.fillText('WINNING DRAFT', 80, y);
    y += 40;
    ctx.fillStyle = 'rgba(255,255,255,0.7)';
    ctx.font = '600 28px "Space Grotesk", system-ui, sans-serif';
    ctx.fillText(`${winnerLineup.draft_title} · $${winnerLineup.money_spent} spent`, 80, y);
    y += 50;
    winnerLineup.picks.forEach((pick) => {
      ctx.fillStyle = '#F7FFE6';
      ctx.font = '600 28px "Space Grotesk", system-ui, sans-serif';
      ctx.fillText(
        `• ${pick.item_name} (${pick.price_paid === 0 ? 'FREE' : `$${pick.price_paid}`})`,
        100,
        y,
      );
      y += 42;
    });
  }

  ctx.fillStyle = 'rgba(255,255,255,0.45)';
  ctx.font = '600 26px "Space Grotesk", system-ui, sans-serif';
  ctx.fillText('Friendship ending simulator · draftchaos.local', 80, height - 80);

  return new Promise((resolve, reject) => {
    canvas.toBlob((blob) => {
      if (!blob) reject(new Error('BLOB_FAILED'));
      else resolve(blob);
    }, 'image/png');
  });
}

function wrapText(
  ctx: CanvasRenderingContext2D,
  text: string,
  x: number,
  y: number,
  maxWidth: number,
  lineHeight: number,
) {
  const words = text.split(' ');
  let line = '';
  let cursorY = y;
  for (const word of words) {
    const test = line ? `${line} ${word}` : word;
    if (ctx.measureText(test).width > maxWidth && line) {
      ctx.fillText(line, x, cursorY);
      line = word;
      cursorY += lineHeight;
    } else {
      line = test;
    }
  }
  if (line) ctx.fillText(line, x, cursorY);
}

export async function downloadResultsCard(state: PostDraftState, filename = 'draft-chaos-results.png') {
  const blob = await renderResultsCard(state);
  const url = URL.createObjectURL(blob);
  const a = document.createElement('a');
  a.href = url;
  a.download = filename;
  a.click();
  URL.revokeObjectURL(url);
  return blob;
}

export async function shareResultsCard(state: PostDraftState) {
  const blob = await renderResultsCard(state);
  const file = new File([blob], 'draft-chaos-results.png', { type: 'image/png' });
  if (navigator.share && navigator.canShare?.({ files: [file] })) {
    await navigator.share({
      title: 'Draft Chaos Results',
      text: state.result_payload?.headline ?? 'We cooked.',
      files: [file],
    });
    return 'shared';
  }
  await downloadResultsCard(state);
  return 'downloaded';
}
