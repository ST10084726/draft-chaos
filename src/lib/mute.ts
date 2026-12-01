const MUTE_KEY = 'draft-chaos-mute';
const LEGACY_KEY = 'dc_sound';

export function loadMuted(): boolean {
  try {
    const legacy = localStorage.getItem(LEGACY_KEY);
    if (legacy === 'off') return true;
    if (legacy === 'on') return false;
    return localStorage.getItem(MUTE_KEY) === '1';
  } catch {
    return false;
  }
}

export function saveMuted(muted: boolean) {
  try {
    localStorage.setItem(MUTE_KEY, muted ? '1' : '0');
    localStorage.setItem(LEGACY_KEY, muted ? 'off' : 'on');
    window.dispatchEvent(new CustomEvent('dc-mute', { detail: { muted } }));
  } catch {
    /* ignore */
  }
}

export function subscribeMute(listener: (muted: boolean) => void): () => void {
  const onStorage = (e: StorageEvent) => {
    if (e.key === MUTE_KEY || e.key === LEGACY_KEY) listener(loadMuted());
  };
  const onCustom = (e: Event) => {
    const detail = (e as CustomEvent<{ muted: boolean }>).detail;
    listener(detail?.muted ?? loadMuted());
  };
  window.addEventListener('storage', onStorage);
  window.addEventListener('dc-mute', onCustom);
  return () => {
    window.removeEventListener('storage', onStorage);
    window.removeEventListener('dc-mute', onCustom);
  };
}
