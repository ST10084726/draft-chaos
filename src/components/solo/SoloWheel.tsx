import { useEffect, useMemo, useRef, useState } from 'react';
import type { CategoryDef } from '@/data/categories';
import { useReducedMotion } from '@/lib/useReducedMotion';
import { playSfx, unlockAudio } from '@/lib/sfx';
import { forceMeme } from '@/lib/memeReactions';
import { ConfettiBurst } from '@/components/game/ConfettiBurst';

const ACCENT_HEX: Record<string, string> = {
  lime: '#B8F02A',
  grape: '#9333FF',
  punch: '#FF2D8A',
};

interface Props {
  categories: CategoryDef[];
  onLanded: (category: CategoryDef) => void;
}

function easeOutQuint(t: number) {
  return 1 - Math.pow(1 - t, 5);
}

export function SoloWheel({ categories, onLanded }: Props) {
  const reduced = useReducedMotion();
  const segments = useMemo(() => categories.slice(0, 8), [categories]);
  const [rotation, setRotation] = useState(0);
  const [spinning, setSpinning] = useState(false);
  const [winner, setWinner] = useState<CategoryDef | null>(null);
  const [message, setMessage] = useState('LET THE WHEEL COOK.');
  const rafRef = useRef<number | null>(null);
  const winnerRef = useRef<CategoryDef | null>(null);

  const colors = segments.map((s, i) => {
    const base = ACCENT_HEX[s.accent] ?? '#B8F02A';
    return i % 2 === 0 ? base : '#AC66FF';
  });

  const gradient = useMemo(() => {
    if (!segments.length) return '#1C1C27';
    const slice = 100 / segments.length;
    return `conic-gradient(from -90deg, ${segments
      .map((_, i) => `${colors[i]} ${(slice * i).toFixed(2)}% ${(slice * (i + 1)).toFixed(2)}%`)
      .join(', ')})`;
  }, [segments, colors]);

  useEffect(
    () => () => {
      if (rafRef.current) cancelAnimationFrame(rafRef.current);
    },
    [],
  );

  const spin = () => {
    if (spinning || !segments.length) return;
    unlockAudio();
    playSfx('whoosh');
    setMessage(forceMeme('wheel_spin'));
    setWinner(null);
    setSpinning(true);

    const winnerIndex = Math.floor(Math.random() * segments.length);
    const chosen = segments[winnerIndex];
    winnerRef.current = chosen;

    const slice = 360 / segments.length;
    // Pointer at top (-90deg in conic). Land mid-slice under pointer.
    const targetMod = (360 - (winnerIndex * slice + slice / 2) + 360) % 360;
    const spins = 4 + Math.floor(Math.random() * 3);
    const startRotation = rotation % 360;
    const target = startRotation + spins * 360 + ((targetMod - (startRotation % 360) + 360) % 360);
    const duration = reduced ? 400 : 6200;
    const start = Date.now();
    let lastSlice = -1;

    if (reduced) {
      setRotation(target);
      setSpinning(false);
      setWinner(chosen);
      setMessage(forceMeme('wheel_done'));
      playSfx('reveal');
      window.setTimeout(() => onLanded(chosen), 700);
      return;
    }

    const tick = () => {
      const t = Math.min(1, (Date.now() - start) / duration);
      const angle = startRotation + (target - startRotation) * easeOutQuint(t);
      setRotation(angle);
      const sliceIdx = Math.floor(((360 - (angle % 360) + 360) % 360) / slice);
      if (sliceIdx !== lastSlice) {
        lastSlice = sliceIdx;
        playSfx('wheel');
      }
      if (t < 1) {
        rafRef.current = requestAnimationFrame(tick);
      } else {
        setRotation(target);
        setSpinning(false);
        setWinner(chosen);
        setMessage(forceMeme('wheel_done'));
        playSfx('reveal');
        window.setTimeout(() => {
          if (winnerRef.current) onLanded(winnerRef.current);
        }, 900);
      }
    };
    rafRef.current = requestAnimationFrame(tick);
  };

  const labelRadius = typeof window !== 'undefined' && window.innerWidth < 640 ? 78 : 100;

  return (
    <div className="relative space-y-5 text-center">
      <div className="relative mx-auto flex max-w-md flex-col items-center">
        <div className="absolute -top-1 z-20 text-3xl text-lime-300">▼</div>
        <div
          className={`relative aspect-square w-[min(100%,18rem)] rounded-full border-[5px] border-lime-300/90 sm:w-[22rem] ${
            spinning ? 'animate-wheel-glow' : 'shadow-[0_0_36px_rgba(147,51,255,0.35)]'
          }`}
          style={{ background: gradient, transform: `rotate(${rotation}deg)` }}
        >
          {segments.map((seg, i) => {
            const slice = 360 / segments.length;
            const mid = slice * i + slice / 2;
            return (
              <div
                key={seg.slug}
                className="absolute left-1/2 top-1/2 origin-center text-center"
                style={{
                  transform: `rotate(${mid}deg) translateY(-${labelRadius}px) rotate(${-mid}deg)`,
                }}
              >
                <div className="w-14 text-[9px] font-display uppercase leading-tight text-charcoal-950 sm:w-16 sm:text-[10px]">
                  <div className="text-base sm:text-lg">{seg.emoji}</div>
                  {seg.name.split(' ').slice(0, 2).join(' ')}
                </div>
              </div>
            );
          })}
          <div className="absolute left-1/2 top-1/2 flex h-14 w-14 -translate-x-1/2 -translate-y-1/2 items-center justify-center rounded-full border-2 border-lime-300/40 bg-charcoal-950 text-2xl">
            🧠
          </div>
        </div>
        {winner && !reduced && <ConfettiBurst />}
      </div>

      <p className="font-display text-sm uppercase text-punch-300">{message}</p>

      {winner ? (
        <div className="glass-strong mx-auto max-w-sm rounded-3xl border border-lime-400/30 p-4">
          <p className="text-xs uppercase text-white/45">Wheel locked</p>
          <p className="mt-1 text-3xl">{winner.emoji}</p>
          <p className="font-display text-xl uppercase text-lime-300">{winner.name}</p>
        </div>
      ) : (
        <button type="button" className="btn-primary touch-target animate-pulse-glow" disabled={spinning} onClick={spin}>
          {spinning ? 'Spinning…' : 'Spin the Wheel'}
        </button>
      )}
    </div>
  );
}
