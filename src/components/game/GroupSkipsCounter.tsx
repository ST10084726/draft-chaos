import { GROUP_SKIPS_TOTAL } from '@/lib/groupSkips';

export function GroupSkipsCounter({
  remaining,
  compact = false,
}: {
  remaining: number;
  compact?: boolean;
}) {
  const safe = Math.max(0, Math.min(GROUP_SKIPS_TOTAL, Math.floor(remaining)));
  return (
    <p
      className={`font-medium tabular-nums text-[#F5F5F5] ${compact ? 'text-[11px]' : 'text-sm'}`}
      data-testid="group-skips-counter"
    >
      Group skips remaining:{' '}
      <span className="text-[#B9F52C]">
        {safe}/{GROUP_SKIPS_TOTAL}
      </span>
    </p>
  );
}