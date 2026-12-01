import { useEffect, useState } from 'react';
import { useReducedMotion } from '@/lib/useReducedMotion';

export function MemeToast({ message }: { message: string | null }) {
  const reduced = useReducedMotion();
  const [visible, setVisible] = useState<string | null>(null);

  useEffect(() => {
    if (!message) return;
    setVisible(message);
    const id = window.setTimeout(() => setVisible(null), reduced ? 1200 : 2200);
    return () => clearTimeout(id);
  }, [message, reduced]);

  if (!visible) return null;

  return (
    <div
      className="pointer-events-none fixed inset-x-0 bottom-24 z-50 flex justify-center px-4 sm:bottom-8"
      role="status"
      aria-live="polite"
    >
      <div className="max-w-md rounded-2xl border border-lime-400/30 bg-charcoal-900/95 px-4 py-3 text-center shadow-[0_0_28px_rgba(184,240,42,0.2)] backdrop-blur-xl animate-pop-in">
        <p className="font-display text-sm uppercase tracking-wide text-lime-300 sm:text-base">{visible}</p>
      </div>
    </div>
  );
}
