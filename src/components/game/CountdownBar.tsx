import { useEffect, useRef, useState } from 'react';
import { playSfx } from '@/lib/sfx';
import { remainingSeconds } from '@/lib/auctionClock';

export function CountdownBar({
  endsAt,
  clockOffsetMs = 0,
  label,
}: {
  endsAt: string | null | undefined;
  /** server_time - local receive time; keeps multiplayer countdowns aligned */
  clockOffsetMs?: number;
  label?: string;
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

  return (
    <div className="flex items-center justify-between gap-3 rounded-2xl border border-lime-400/20 bg-lime-400/10 px-4 py-2.5">
      <span className="text-sm text-white/70">{label ?? 'Time left'}</span>
      <span
        className={`font-display text-2xl tabular-nums ${
          remaining <= 5 ? 'text-punch-300' : 'text-lime-300'
        }`}
      >
        {remaining}s
      </span>
    </div>
  );
}
