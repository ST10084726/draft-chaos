import { PROTECTED_PASSES_START } from '@/lib/protectedPasses';
import { Shield, ShieldOff } from 'lucide-react';

export function PassShields({
  remaining,
  compact = false,
}: {
  remaining: number;
  compact?: boolean;
}) {
  const safe = Math.max(0, Math.min(PROTECTED_PASSES_START, Math.floor(remaining || 0)));
  return (
    <div
      className={`flex items-center gap-1 ${compact ? 'mt-1' : 'mt-1.5'}`}
      title={`${safe}/${PROTECTED_PASSES_START} protected passes`}
      aria-label={`${safe} of ${PROTECTED_PASSES_START} protected passes remaining`}
    >
      {Array.from({ length: PROTECTED_PASSES_START }, (_, i) => {
        const active = i < safe;
        return active ? (
          <Shield
            key={i}
            className={`${compact ? 'h-3.5 w-3.5' : 'h-4 w-4'} text-[#B9F52C] transition-opacity duration-300`}
            fill="currentColor"
            fillOpacity={0.25}
          />
        ) : (
          <ShieldOff
            key={i}
            className={`${compact ? 'h-3.5 w-3.5' : 'h-4 w-4'} text-[#71717A] opacity-60 transition-opacity duration-300`}
          />
        );
      })}
      <span className={`tabular-nums text-[#A1A1AA] ${compact ? 'text-[10px]' : 'text-xs'}`}>
        {safe}/{PROTECTED_PASSES_START}
      </span>
    </div>
  );
}
