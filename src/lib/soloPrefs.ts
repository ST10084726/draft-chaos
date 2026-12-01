export type SoloCategoryMethod = 'pick' | 'random' | 'wheel';
export type SoloBrainrot = 'mild' | 'cooked' | 'unhinged';
export type SoloTimerSeconds = 30 | 60 | 90 | 120;

export interface SoloPrefs {
  timerEnabled: boolean;
  timerSeconds: SoloTimerSeconds;
  brainrot: SoloBrainrot;
  soundEnabled: boolean;
  categoryMethod: SoloCategoryMethod;
}

const KEY = 'draft-chaos-solo-prefs';

export const DEFAULT_SOLO_PREFS: SoloPrefs = {
  timerEnabled: true,
  timerSeconds: 60,
  brainrot: 'cooked',
  soundEnabled: true,
  categoryMethod: 'pick',
};

export function loadSoloPrefs(): SoloPrefs {
  try {
    const raw = localStorage.getItem(KEY);
    if (!raw) return { ...DEFAULT_SOLO_PREFS };
    const parsed = JSON.parse(raw) as Partial<SoloPrefs>;
    return {
      ...DEFAULT_SOLO_PREFS,
      ...parsed,
      timerSeconds: ([30, 60, 90, 120].includes(Number(parsed.timerSeconds))
        ? Number(parsed.timerSeconds)
        : 60) as SoloTimerSeconds,
      brainrot: (['mild', 'cooked', 'unhinged'].includes(String(parsed.brainrot))
        ? parsed.brainrot
        : 'cooked') as SoloBrainrot,
      categoryMethod: (['pick', 'random', 'wheel'].includes(String(parsed.categoryMethod))
        ? parsed.categoryMethod
        : 'pick') as SoloCategoryMethod,
    };
  } catch {
    return { ...DEFAULT_SOLO_PREFS };
  }
}

export function saveSoloPrefs(prefs: SoloPrefs) {
  try {
    localStorage.setItem(KEY, JSON.stringify(prefs));
  } catch {
    /* ignore */
  }
}
