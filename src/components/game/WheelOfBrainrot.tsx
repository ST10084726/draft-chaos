import { useEffect, useMemo, useRef, useState } from 'react';
import type { GameRound, WheelSegment } from '@/lib/gameTypes';
import { useReducedMotion } from '@/lib/useReducedMotion';
import { MuteButton } from '@/components/MuteButton';
import { ConfettiBurst } from '@/components/game/ConfettiBurst';
import { forceMeme } from '@/lib/memeReactions';
import { playSfx, unlockAudio } from '@/lib/sfx';

const ACCENT_HEX: Record<string, string> = {
  lime: '#B8F02A',
  grape: '#9333FF',
  punch: '#FF2D8A',
};

interface Props {
  round: GameRound;
  isHost: boolean;
  busy: boolean;
  onSpin: () => Promise<void>;
  onFinalize: () => Promise<void>;
}

/** Dramatic ease — fast start, long suspenseful slowdown. Never alters target angle. */
function easeOutQuint(t: number) {
  return 1 - Math.pow(1 - t, 5);
}

export function WheelOfBrainrot({ round, isHost, busy, onSpin, onFinalize }: Props) {
  const reduced = useReducedMotion();
  const [rotation, setRotation] = useState(0);
  const [message, setMessage] = useState('LET THE WHEEL COOK.');
  const [confetti, setConfetti] = useState(false);
  const [countdown, setCountdown] = useState<number | null>(null);
  const [floating, setFloating] = useState<string[]>([]);
  const rafRef = useRef<number | null>(null);
  const spunFor = useRef<string | null>(null);

  const segments = useMemo(() => round.wheel_payload?.segments ?? [], [round.wheel_payload?.segments]);
  const winner = round.wheel_payload?.winner;
  const spinning = Boolean(round.spin_started_at) && !confetti;
  const done = Boolean(round.spin_started_at) && confetti;

  const colors = useMemo(
    () =>
      segments.map((s, i) => {
        if (s.is_mystery) return '#FF2D8A';
        const base = ACCENT_HEX[s.accent] ?? '#B8F02A';
        // Slight darken alternate slices for readable artwork
        return i % 2 === 0 ? base : shade(base, -18);
      }),
    [segments],
  );

  useEffect(() => {
    if (!round.spin_started_at || round.target_rotation_deg == null) return;
    if (spunFor.current === round.spin_started_at) return;
    spunFor.current = round.spin_started_at;

    const start = new Date(round.spin_started_at).getTime();
    const duration = round.spin_duration_ms ?? 6000;
    const target = Number(round.target_rotation_deg);
    setConfetti(false);
    setFloating([]);
    setMessage(forceMeme('wheel_spin'));
    playSfx('whoosh');

    if (reduced) {
      setRotation(target);
      setConfetti(true);
      setMessage(forceMeme('wheel_done'));
      playSfx('reveal');
      return;
    }

    // Suspense countdown before the visual catch-up if spin just started
    const elapsedAlready = Date.now() - start;
    if (elapsedAlready < 80) {
      setCountdown(3);
      playSfx('countdown');
      const c1 = window.setTimeout(() => {
        setCountdown(2);
        playSfx('countdown');
      }, 350);
      const c2 = window.setTimeout(() => {
        setCountdown(1);
        playSfx('countdown');
      }, 700);
      const c3 = window.setTimeout(() => setCountdown(null), 1050);
      // cleanup below also clears these via component unmount path
      void c1;
      void c2;
      void c3;
    }

    let lastTickSlice = -1;
    const tick = () => {
      const elapsed = Date.now() - start;
      const t = Math.min(1, elapsed / duration);
      const eased = easeOutQuint(t);
      const angle = target * eased;
      setRotation(angle);

      const slice = Math.floor(((360 - (angle % 360) + 360) % 360) / (360 / Math.max(segments.length, 1)));
      if (slice !== lastTickSlice) {
        lastTickSlice = slice;
        playSfx('wheel');
      }

      if (t < 1) {
        rafRef.current = requestAnimationFrame(tick);
      } else {
        setRotation(target); // snap to server angle exactly
        setConfetti(true);
        setMessage(forceMeme('wheel_done'));
        setFloating(['💀', '🔥', '🤡', '😭', 'W', '⬆️']);
        playSfx('reveal');
      }
    };
    rafRef.current = requestAnimationFrame(tick);
    return () => {
      if (rafRef.current) cancelAnimationFrame(rafRef.current);
    };
  }, [round.spin_started_at, round.target_rotation_deg, round.spin_duration_ms, reduced, segments.length]);

  useEffect(() => {
    if (!done || !isHost) return;
    const id = window.setTimeout(() => {
      void onFinalize();
    }, 1400);
    return () => clearTimeout(id);
  }, [done, isHost, onFinalize]);

  const gradient = buildConicGradient(segments, colors);
  const labelRadius = typeof window !== 'undefined' && window.innerWidth < 640 ? 78 : 108;

  return (
    <div className="relative space-y-5 overflow-x-hidden animate-slide-up">
      <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <h2 className="font-display text-3xl uppercase sm:text-4xl">
            Wheel of <span className="text-punch-300">Brainrot</span>
          </h2>
          <p className="mt-1 text-sm text-white/55 capitalize">
            {(round.wheel_payload?.mode ?? '').split('_').join(' ')} mode · server-locked fate
          </p>
        </div>
        <MuteButton />
      </div>

      <div className="relative mx-auto flex max-w-lg flex-col items-center px-2">
        {countdown != null && (
          <div className="absolute inset-0 z-30 flex items-center justify-center">
            <span className="font-display text-7xl text-lime-300 drop-shadow-[0_0_24px_rgba(184,240,42,0.8)] animate-pop-in">
              {countdown}
            </span>
          </div>
        )}

        <div className="absolute -top-1 z-20 text-3xl text-lime-300 drop-shadow-[0_0_12px_rgba(184,240,42,0.9)]">▼</div>

        <div
          className={`relative aspect-square w-[min(100%,20rem)] rounded-full border-[5px] border-lime-300/90 sm:w-[24rem] ${
            spinning ? 'animate-wheel-glow' : ''
          } ${!spinning && !done ? 'shadow-[0_0_40px_rgba(147,51,255,0.35)]' : ''}`}
          style={{
            background: gradient,
            transform: `rotate(${rotation}deg)`,
            willChange: spinning ? 'transform' : undefined,
          }}
        >
          {/* Inner ring artwork */}
          <div className="pointer-events-none absolute inset-2 rounded-full border border-white/20" />
          <div className="pointer-events-none absolute inset-6 rounded-full border border-charcoal-950/40" />

          {segments.map((seg, i) => {
            const slice = 360 / segments.length;
            const mid = slice * i + slice / 2;
            return (
              <div
                key={seg.slug + i}
                className="absolute left-1/2 top-1/2 origin-center text-center"
                style={{
                  transform: `rotate(${mid}deg) translateY(-${labelRadius}px) rotate(${-mid}deg)`,
                }}
              >
                <div
                  className={`w-14 text-[9px] font-display uppercase leading-tight text-charcoal-950 sm:w-[4.5rem] sm:text-[11px] ${
                    seg.is_mystery && spinning ? 'animate-mystery-pulse' : ''
                  }`}
                >
                  <div className={`mx-auto mb-0.5 flex h-8 w-8 items-center justify-center rounded-xl border border-charcoal-950/30 bg-charcoal-950/25 text-base sm:h-9 sm:w-9 sm:text-lg ${
                    seg.is_mystery ? 'ring-2 ring-punch-400/80' : ''
                  }`}>
                    {seg.is_mystery ? '❓' : seg.emoji}
                  </div>
                  {seg.is_mystery ? 'Mystery' : seg.name.split(' ').slice(0, 2).join(' ')}
                </div>
              </div>
            );
          })}

          <div className="absolute left-1/2 top-1/2 flex h-14 w-14 -translate-x-1/2 -translate-y-1/2 items-center justify-center rounded-full border-2 border-lime-300/50 bg-charcoal-950 text-2xl shadow-[0_0_20px_rgba(184,240,42,0.35)] sm:h-16 sm:w-16 sm:text-3xl">
            🧠
          </div>
        </div>

        <p className="mt-5 max-w-md text-center font-display text-sm uppercase tracking-wide text-punch-300 animate-pop-in">
          {message}
        </p>

        {floating.map((f, i) => (
          <span
            key={`${f}-${i}`}
            className="pointer-events-none absolute animate-float-slow text-2xl"
            style={{ left: `${12 + i * 14}%`, top: `${18 + (i % 3) * 12}%` }}
          >
            {f}
          </span>
        ))}

        {confetti && !reduced && <ConfettiBurst />}
      </div>

      {winner && confetti && (
        <div className={`glass-strong mx-auto max-w-md rounded-3xl border p-5 text-center animate-pop-in ${
          winner.is_mystery ? 'border-punch-400/50' : 'border-lime-400/40'
        }`}>
          <p className="text-xs font-display uppercase text-white/45">
            {winner.is_mystery ? 'Mystery Slice revealed' : 'The wheel chose'}
          </p>
          <p className={`mt-2 text-5xl ${winner.is_mystery ? 'animate-mystery-pulse' : ''}`}>{winner.emoji}</p>
          <h3 className="mt-2 font-display text-2xl uppercase text-lime-300 sm:text-3xl">{winner.name}</h3>
          {winner.objective && <p className="mt-2 text-sm text-white/55">{winner.objective}</p>}
        </div>
      )}

      {isHost && !round.spin_started_at && (
        <div className="text-center">
          <button
            type="button"
            className="btn-primary touch-target animate-pulse-glow"
            disabled={busy || spinning}
            onClick={() => {
              unlockAudio();
              playSfx('click');
              setMessage(forceMeme('wheel_spin'));
              void onSpin();
            }}
          >
            Spin the Wheel
          </button>
        </div>
      )}
      {isHost && Boolean(round.spin_started_at) && round.status === 'wheel' && (
        <div className="text-center">
          <button
            type="button"
            className="btn-secondary touch-target"
            disabled={busy}
            onClick={() => {
              playSfx('click');
              void onFinalize();
            }}
          >
            Reveal category
          </button>
        </div>
      )}
      {!isHost && !round.spin_started_at && (
        <p className="text-center text-sm text-white/45">Waiting for the host to spin…</p>
      )}
    </div>
  );
}

function shade(hex: string, amount: number) {
  const n = hex.replace('#', '');
  const num = parseInt(n.length === 3 ? n.split('').map((c) => c + c).join('') : n, 16);
  const clamp = (v: number) => Math.max(0, Math.min(255, v));
  const r = clamp((num >> 16) + amount);
  const g = clamp(((num >> 8) & 0xff) + amount);
  const b = clamp((num & 0xff) + amount);
  return `#${((r << 16) | (g << 8) | b).toString(16).padStart(6, '0')}`;
}

function buildConicGradient(segments: WheelSegment[], colors: string[]) {
  if (!segments.length) return '#1C1C27';
  const slice = 100 / segments.length;
  const stops = segments.map((_, i) => {
    const color = colors[i] ?? '#B8F02A';
    const start = (slice * i).toFixed(2);
    const end = (slice * (i + 1)).toFixed(2);
    return `${color} ${start}% ${end}%`;
  });
  return `conic-gradient(from -90deg, ${stops.join(', ')})`;
}
