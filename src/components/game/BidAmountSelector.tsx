import { Minus, Plus } from 'lucide-react';
import { clampBidAmount, nextBidAmount } from '@/lib/auctionFeasibility';

interface Props {
  minNext: number;
  budget: number;
  startingPrice: number;
  currentBid: number | null;
  amount: number;
  onChange: (value: number) => void;
  disabled?: boolean;
  compact?: boolean;
}

export function BidAmountSelector({
  minNext,
  budget,
  startingPrice,
  currentBid,
  amount,
  onChange,
  disabled,
  compact,
}: Props) {
  const floor = nextBidAmount(startingPrice, currentBid);
  const effectiveMin = Math.max(minNext, floor);
  const atMin = amount <= effectiveMin;
  const atMax = amount >= budget;

  const step = (delta: number) => {
    const next = clampBidAmount({ amount: amount + delta, minNext: effectiveMin, budget });
    onChange(next);
  };

  return (
    <div
      className="flex items-center justify-center gap-2"
      data-testid="bid-amount-selector"
      aria-label="Bid amount"
    >
      <button
        type="button"
        className="flex h-11 min-w-[44px] items-center justify-center rounded-xl border border-[#303238] bg-[#17191E] text-[#F5F5F5] disabled:opacity-40"
        disabled={disabled || atMin}
        aria-label="Decrease bid"
        onClick={() => step(-1)}
      >
        <Minus className="h-4 w-4" />
      </button>
      <div
        className={`rounded-xl border border-[#303238] bg-[#0C0D10] text-center ${
          compact ? 'min-w-[4.5rem] px-2 py-1.5' : 'min-w-[5rem] px-3 py-2'
        }`}
      >
        {!compact ? <p className="text-[9px] uppercase tracking-wide text-[#A1A1AA]">Your bid</p> : null}
        <p className={`font-display tabular-nums text-[#B9F52C] ${compact ? 'text-xl' : 'text-2xl'}`}>
          ${amount}
        </p>
      </div>
      <button
        type="button"
        className="flex h-11 min-w-[44px] items-center justify-center rounded-xl border border-[#303238] bg-[#17191E] text-[#F5F5F5] disabled:opacity-40"
        disabled={disabled || atMax}
        aria-label="Increase bid"
        onClick={() => step(1)}
      >
        <Plus className="h-4 w-4" />
      </button>
    </div>
  );
}