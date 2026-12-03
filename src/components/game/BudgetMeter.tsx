import { budgetTone } from '@/lib/budgetTone';

const STARTING = 20;

export function BudgetMeter({
  remaining,
  starting = STARTING,
  compact = false,
}: {
  remaining: number;
  starting?: number;
  compact?: boolean;
}) {
  const spent = Math.max(0, starting - remaining);
  const pct = Math.max(0, Math.min(100, Math.round((remaining / starting) * 100)));
  const tone = budgetTone(remaining, starting);
  const bar =
    tone === 'ok' ? 'bg-[#B9F52C]' : tone === 'warn' ? 'bg-[#FBBF24]' : 'bg-[#FB7185]';
  const amount =
    tone === 'ok' ? 'text-[#B9F52C]' : tone === 'warn' ? 'text-[#FBBF24]' : 'text-[#FB7185]';
  const label = tone === 'ok' ? 'Healthy' : tone === 'warn' ? 'Tight' : 'Critical';

  return (
    <div className={compact ? 'space-y-1' : 'space-y-1.5'}>
      <div className="flex items-end justify-between gap-2">
        <div>
          <p className="text-[10px] font-semibold uppercase tracking-[0.16em] text-[#A1A1AA]">
            Remaining budget
          </p>
          <p className={`font-display tabular-nums leading-none ${compact ? 'text-2xl' : 'text-3xl'} ${amount}`}>
            ${remaining}
            <span className="ml-1 text-sm font-body font-semibold text-[#A1A1AA]">/ ${starting}</span>
          </p>
        </div>
        <span className="rounded-md border border-[#303238] px-2 py-0.5 text-[10px] font-semibold uppercase tracking-wide text-[#A1A1AA]">
          {label}
        </span>
      </div>
      <div
        className="h-2 overflow-hidden rounded-full bg-[#22242A]"
        role="progressbar"
        aria-valuenow={pct}
        aria-valuemin={0}
        aria-valuemax={100}
        aria-label={`Budget ${pct}% remaining`}
      >
        <div
          className={`h-full rounded-full transition-[width] duration-300 ease-out motion-reduce:transition-none ${bar}`}
          style={{ width: `${pct}%` }}
        />
      </div>
      <p className="text-[11px] tabular-nums text-[#A1A1AA]">${spent} spent</p>
    </div>
  );
}
