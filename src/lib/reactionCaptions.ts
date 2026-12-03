import type { CommentaryMode } from '@/lib/commentaryPrefs';
import { pickOne } from '@/lib/reactions';

const CAPTIONS: Record<string, readonly string[]> = {
  fire: ['LET HIM COOK!', 'FLAMES ONLY.', 'THIS IS HEAT.', 'ABSOLUTE CINEMA.'],
  laugh: ['NAH, THAT BID IS CRAZY.', 'LOL WHAT.', 'THE CHAT IS DYING.', 'BRO SAID WHAT.'],
  skull: ['BRO IS FINISHED.', 'RIP BUDGET.', 'CERTIFIED DEATH.', 'PACK IT UP.'],
  shock: ["AIN'T NO WAY!", 'WAIT WHAT.', 'THE ROOM GASPED.', 'PLOT TWIST.'],
};

export function reactionCaption(key: string, mode: CommentaryMode): string | null {
  if (mode === 'off') return null;
  const list = CAPTIONS[key];
  if (!list?.length) return null;
  return pickOne(list);
}

export function reactionEmoji(key: string): string {
  switch (key) {
    case 'fire':
      return '🔥';
    case 'laugh':
      return '😂';
    case 'skull':
      return '💀';
    case 'shock':
      return '😱';
    default:
      return '✨';
  }
}
