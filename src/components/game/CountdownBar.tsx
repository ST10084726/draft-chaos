import { useEffect, useRef, useState } from 'react';
import { playSfx } from '@/lib/sfx';

export function CountdownBar({ endsAt, label }: { endsAt: string | null | undefined; label?: string }) {
  const [remaining, setRemaining] = useState(0);
  const lastSecond = useRef<number | null>(null);

  useEffect(() => {
    if (!endsAt) {
      setRemaining(0);
      return;
    }
    const tick = () => {
      const ms = new Date(endsAt).getTime() - Date.now();
      const secs = Math.max(0, Math.ceil(ms / 1000));
      setRemaining(secs);
      if (secs > 0 && secs <= 5 && lastSecond.current !== secs) {
        lastSecond.current = secs;
        playSfx('countdown');
      }
    };
    tick();
    const id = window.setInterval(tick, 250);
    return () => clearInterval(id);
  }, [endsAt]);

  if (!endsAt) return null;

  return (
    <div className="flex items-center justify-between gap-3 rounded-2xl border border-lime-400/20 bg-lime-400/10 px-4 py-3">
      <span className="text-sm text-white/70">{label ?? 'Time left'}</span>
      <span
        className={`font-display text-2xl tabular-nums ${
          remaining <= 5 ? 'text-punch-300 animate-pulse' : 'text-lime-300'
        }`}
      >
        {remaining}s
      </span>
    </div>
  );
}
