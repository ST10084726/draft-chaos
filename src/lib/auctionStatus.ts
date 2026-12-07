import type { AuctionPlayerStrip, AuctionView } from '@/lib/gameTypes';

export type AuctionLiveStatus =
  | 'ready'
  | 'leading'
  | 'outbid'
  | 'passed_protected'
  | 'passed_unprotected'
  | 'auto_passed'
  | 'no_passes'
  | 'squad_full'
  | 'disconnected'
  | 'passed'
  | 'cannot_afford';

const LABELS: Record<string, string> = {
  ready: 'Ready to bid',
  leading: 'Leading',
  outbid: 'Outbid',
  passed_protected: 'Passed (shield used)',
  passed_unprotected: 'Passed',
  passed: 'Passed',
  auto_passed: 'Cannot afford',
  cannot_afford: 'Cannot afford',
  no_passes: 'No passes left',
  squad_full: 'Squad full',
  disconnected: 'Disconnected',
};

export function normalizeAuctionStatus(raw: string | undefined | null): string {
  if (!raw) return 'ready';
  if (raw === 'cannot_afford') return 'auto_passed';
  if (raw === 'passed') return 'passed_unprotected';
  return raw;
}

export function resolveAuctionStatus(
  player: Pick<
    AuctionPlayerStrip,
    'auction_status' | 'has_passed' | 'pass_used_protection' | 'has_bid_this_auction' | 'is_leading'
  >,
): string {
  let status = normalizeAuctionStatus(player.auction_status);
  if (player.has_passed) {
    status = player.pass_used_protection ? 'passed_protected' : 'passed_unprotected';
  } else if (player.has_bid_this_auction && !player.is_leading && status === 'ready') {
    status = 'outbid';
  }
  return status;
}

export function auctionStatusLabel(
  status: string | undefined | null,
  opts?: { leadingBid?: number | null },
): string {
  if (!status) return '—';
  const key = normalizeAuctionStatus(status);
  if (key === 'leading' && opts?.leadingBid != null) {
    return `Leading · $${opts.leadingBid}`;
  }
  return LABELS[key] ?? LABELS[status] ?? status;
}

export function auctionStatusTone(status: string | undefined | null): string {
  const key = normalizeAuctionStatus(status ?? '');
  switch (key) {
    case 'leading':
      return 'text-[#B9F52C] border-[#B9F52C]/40 bg-[#B9F52C]/10';
    case 'outbid':
      return 'text-[#FB7185] border-[#FB7185]/35 bg-[#FB7185]/10';
    case 'passed_protected':
    case 'passed_unprotected':
    case 'passed':
      return 'text-[#A1A1AA] border-[#303238] bg-[#22242A]/60';
    case 'auto_passed':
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

export function statusForPlayer(player: AuctionPlayerStrip): string {
  return resolveAuctionStatus(player);
}

export function labelForPlayer(player: AuctionPlayerStrip, auction: AuctionView | null | undefined): string {
  const resolved = statusForPlayer(player);
  const bid = player.is_leading ? (auction?.current_bid ?? null) : null;
  return auctionStatusLabel(resolved, { leadingBid: bid });
}