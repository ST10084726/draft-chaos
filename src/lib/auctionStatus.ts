export type AuctionLiveStatus =
  | 'ready'
  | 'leading'
  | 'passed'
  | 'cannot_afford'
  | 'no_passes'
  | 'squad_full'
  | 'disconnected';

const LABELS: Record<AuctionLiveStatus, string> = {
  ready: 'Ready to bid',
  leading: 'Leading bid',
  passed: 'Passed',
  cannot_afford: 'Cannot afford',
  no_passes: 'No passes left',
  squad_full: 'Squad full',
  disconnected: 'Disconnected',
};

export function auctionStatusLabel(status: string | undefined | null): string {
  if (!status) return '—';
  return LABELS[status as AuctionLiveStatus] ?? status;
}

export function auctionStatusTone(status: string | undefined | null): string {
  switch (status) {
    case 'leading':
      return 'text-[#B9F52C] border-[#B9F52C]/40 bg-[#B9F52C]/10';
    case 'passed':
      return 'text-[#A1A1AA] border-[#303238] bg-[#22242A]/60';
    case 'cannot_afford':
      return 'text-[#FB7185] border-[#FB7185]/35 bg-[#FB7185]/10';
    case 'no_passes':
      return 'text-[#FBBF24] border-[#FBBF24]/35 bg-[#FBBF24]/10';
    case 'squad_full':
      return 'text-[#FBBF24] border-[#FBBF24]/40 bg-[#FBBF24]/08';
    case 'disconnected':
      return 'text-[#71717A] border-[#303238] bg-[#17191E]';
    default:
      return 'text-[#F5F5F5] border-[#303238] bg-[#22242A]/50';
  }
}