import { loadMuted } from '@/lib/mute';

type SfxName =
  | 'click'
  | 'tick'
  | 'countdown'
  | 'buy'
  | 'skip'
  | 'complete'
  | 'wheel'
  | 'reveal'
  | 'win'
  | 'whoosh';

let ctx: AudioContext | null = null;
let unlocked = false;

function getCtx(): AudioContext | null {
  if (typeof window === 'undefined') return null;
  try {
    if (!ctx) {
      const Ctx = window.AudioContext || (window as unknown as { webkitAudioContext: typeof AudioContext }).webkitAudioContext;
      ctx = new Ctx();
    }
    if (ctx.state === 'suspended') void ctx.resume();
    return ctx;
  } catch {
    return null;
  }
}

/** Call from a user gesture so browsers allow audio. */
export function unlockAudio() {
  unlocked = true;
  const c = getCtx();
  if (!c) return;
  void c.resume();
}

function beep(
  freq: number,
  duration: number,
  type: OscillatorType = 'square',
  volume = 0.04,
  slideTo?: number,
) {
  if (loadMuted() || !unlocked) return;
  const c = getCtx();
  if (!c) return;
  try {
    const osc = c.createOscillator();
    const gain = c.createGain();
    osc.type = type;
    osc.frequency.setValueAtTime(freq, c.currentTime);
    if (slideTo != null) {
      osc.frequency.exponentialRampToValueAtTime(Math.max(40, slideTo), c.currentTime + duration);
    }
    gain.gain.setValueAtTime(volume, c.currentTime);
    gain.gain.exponentialRampToValueAtTime(0.0001, c.currentTime + duration);
    osc.connect(gain);
    gain.connect(c.destination);
    osc.start();
    osc.stop(c.currentTime + duration + 0.02);
  } catch {
    /* optional */
  }
}

export function playSfx(name: SfxName) {
  if (loadMuted()) return;
  unlockAudio();
  switch (name) {
    case 'click':
      beep(640, 0.05, 'triangle', 0.03);
      break;
    case 'tick':
      beep(880, 0.025, 'square', 0.025);
      break;
    case 'countdown':
      beep(520, 0.06, 'square', 0.035);
      break;
    case 'buy':
      beep(420, 0.08, 'sawtooth', 0.035, 880);
      window.setTimeout(() => beep(990, 0.07, 'triangle', 0.03), 70);
      break;
    case 'skip':
      beep(280, 0.1, 'triangle', 0.03, 120);
      break;
    case 'complete':
      beep(523, 0.08, 'triangle', 0.04);
      window.setTimeout(() => beep(659, 0.08, 'triangle', 0.04), 90);
      window.setTimeout(() => beep(784, 0.12, 'triangle', 0.045), 180);
      break;
    case 'wheel':
      beep(220 + Math.random() * 400, 0.03, 'square', 0.02);
      break;
    case 'reveal':
      beep(180, 0.15, 'sawtooth', 0.04, 720);
      window.setTimeout(() => beep(880, 0.12, 'triangle', 0.04), 120);
      break;
    case 'win':
      beep(392, 0.1, 'triangle', 0.045);
      window.setTimeout(() => beep(523, 0.1, 'triangle', 0.045), 100);
      window.setTimeout(() => beep(659, 0.14, 'triangle', 0.05), 200);
      window.setTimeout(() => beep(784, 0.2, 'triangle', 0.05), 320);
      break;
    case 'whoosh':
      beep(900, 0.12, 'sawtooth', 0.02, 180);
      break;
    default:
      break;
  }
}
