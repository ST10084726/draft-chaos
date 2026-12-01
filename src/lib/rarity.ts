export type RarityTier = 'budget' | 'common' | 'rare' | 'epic' | 'legendary';

export interface RarityInfo {
  tier: RarityTier;
  label: string;
  className: string;
  borderClass: string;
  glowClass: string;
  badgeClass: string;
}

/** Cosmetic only — does not affect prices or draft rules. */
export function rarityForPrice(price: number): RarityInfo {
  if (price >= 9) {
    return {
      tier: 'legendary',
      label: 'Legendary',
      className: 'from-amber-300/25 via-lime-400/10 to-transparent',
      borderClass: 'border-amber-300/70',
      glowClass: 'shadow-[0_0_36px_rgba(251,191,36,0.35)]',
      badgeClass: 'bg-amber-300/20 text-amber-200 border-amber-300/40',
    };
  }
  if (price >= 7) {
    return {
      tier: 'epic',
      label: 'Epic',
      className: 'from-grape-400/30 via-punch-400/10 to-transparent',
      borderClass: 'border-grape-300/70',
      glowClass: 'shadow-[0_0_32px_rgba(147,51,255,0.35)]',
      badgeClass: 'bg-grape-500/25 text-grape-200 border-grape-300/40',
    };
  }
  if (price >= 5) {
    return {
      tier: 'rare',
      label: 'Rare',
      className: 'from-sky-400/20 via-lime-400/5 to-transparent',
      borderClass: 'border-sky-300/50',
      glowClass: 'shadow-[0_0_24px_rgba(56,189,248,0.25)]',
      badgeClass: 'bg-sky-400/15 text-sky-200 border-sky-300/35',
    };
  }
  if (price >= 3) {
    return {
      tier: 'common',
      label: 'Common',
      className: 'from-white/10 to-transparent',
      borderClass: 'border-white/20',
      glowClass: '',
      badgeClass: 'bg-white/10 text-white/70 border-white/20',
    };
  }
  return {
    tier: 'budget',
    label: 'Budget',
    className: 'from-lime-400/15 to-transparent',
    borderClass: 'border-lime-400/35',
    glowClass: '',
    badgeClass: 'bg-lime-400/15 text-lime-300 border-lime-400/30',
  };
}
