import { HERO_MESSAGES } from '@/lib/reactions';
import { useReducedMotion } from '@/lib/useReducedMotion';

export function MessageTicker() {
  const reduced = useReducedMotion();
  const items = [...HERO_MESSAGES, ...HERO_MESSAGES];

  return (
    <div className="border-y border-white/5 bg-charcoal-900/60 py-2.5 overflow-hidden" aria-hidden="true">
      {reduced ? (
        <div className="flex justify-center gap-8 px-4">
          {HERO_MESSAGES.slice(0, 3).map((m) => (
            <span key={m} className="font-display text-xs uppercase tracking-widest text-white/35 whitespace-nowrap">
              {m} <span className="text-lime-400/60 mx-2">✦</span>
            </span>
          ))}
        </div>
      ) : (
        <div className="flex w-max gap-8 whitespace-nowrap animate-ticker">
          {items.map((m, i) => (
            <span key={`${m}-${i}`} className="font-display text-xs uppercase tracking-widest text-white/35">
              {m} <span className="text-lime-400/60 mx-2">✦</span>
            </span>
          ))}
        </div>
      )}
    </div>
  );
}
