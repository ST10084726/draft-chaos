import type { ColorTheme } from '@/lib/gameTypes';

export type Screen = 'home' | 'how-to-play' | 'create' | 'join' | 'room';

/** Local preference cache only — never used as proof of identity. */
export interface PlayerIdentity {
  name: string;
  avatar: string;
  colorTheme: ColorTheme;
}

export const IDENTITY_STORAGE_KEY = 'draft-chaos-identity';

export function loadIdentity(): PlayerIdentity | null {
  try {
    const raw = localStorage.getItem(IDENTITY_STORAGE_KEY);
    if (!raw) return null;
    const parsed = JSON.parse(raw) as PlayerIdentity;
    if (!parsed?.name || !parsed?.avatar || !parsed?.colorTheme) return null;
    return parsed;
  } catch {
    return null;
  }
}

export function saveIdentity(identity: PlayerIdentity) {
  localStorage.setItem(IDENTITY_STORAGE_KEY, JSON.stringify(identity));
}
