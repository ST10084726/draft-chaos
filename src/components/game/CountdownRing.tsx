import { useEffect, useRef, useState } from 'react';
import { AUCTION_DURATION_SECONDS } from '@/lib/auctionConfig';
import { playSfx } from '@/lib/sfx';
import { remainingSeconds } from '@/lib/auctionClock';
const R = 34;
const C = 2 * Math.PI * R;

export function CountdownRing({
  endsAt,
  clockOffsetMs = 0,
  durationSec = AUCTION_DURATION_SECONDS,
}: {
  endsAt: string | null | undefined;
  clockOffsetMs?: number;
  durationSec?: number;
}) {
  const [remaining, setRemaining] = useState(0);
  const lastSecond = useRef<number | null>(null);
  const offsetRef = useRef(clockOffsetMs);
  offsetRef.current = clockOffsetMs;

  useEffect(() => {
    if (!endsAt) {
      setRemaining(0);
      return;
    }
    const tick = () => {
      const secs = remainingSeconds(endsAt, offsetRef.current);
      setRemaining(secs);
      if (secs > 0 && secs <= 5 && lastSecond.current !== secs) {
        lastSecond.current = secs;
        playSfx('countdown');
      }
    };
    tick();
    const id = window.setInterval(tick, 200);
    return () => clearInterval(id);
  }, [endsAt]);

  if (!endsAt) return null;

  const max = Math.max(1, durationSec);
  const progress = Math.max(0, Math.min(1, remaining / max));
  // Lime → amber (≤10s) → red (≤5s)
  const tone = remaining <= 5 ? 'danger' : remaining <= 10 ? 'warn' : 'ok';
  const stroke =
    tone === 'ok' ? '#B9F52C' : tone === 'warn' ? '#FBBF24' : '#FB7185';
  const text =
    tone === 'ok' ? 'text-[#B9F52C]' : tone === 'warn' ? 'text-[#FBBF24]' : 'text-[#FB7185]';
  const pulse = remaining > 0 && remaining <= 5;

  return (
    <div
      className={`relative flex h-[5.25rem] w-[5.25rem] items-center justify-center ${
        pulse ? 'animate-pulse motion-reduce:animate-none' : ''
      }`}
      role="timer"
      aria-live="polite"
      aria-atomic="true"
      aria-label={`${remaining} seconds remaining`}
    >
      <svg viewBox="0 0 80 80" className="absolute inset-0 h-full w-full -rotate-90" aria-hidden>
        <circle cx="40" cy="40" r={R} fill="none" stroke="#303238" strokeWidth="6" />
        <circle
          cx="40"
          cy="40"
          r={R}
          fill="none"
          stroke={stroke}
          strokeWidth="6"
          strokeLinecap="round"
          strokeDasharray={C}
          strokeDashoffset={C * (1 - progress)}
          className="transition-[stroke-dashoffset,stroke] duration-200 ease-linear motion-reduce:transition-none"
        />
      </svg>
      <span className={`font-display text-2xl tabular-nums leading-none ${text}`}>{remaining}</span>
    </div>
  );
}
