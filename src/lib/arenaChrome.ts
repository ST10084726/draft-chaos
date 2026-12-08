/** Hides global Navbar on mobile while live auction UI owns the chrome. */

type Listener = (active: boolean) => void;

let mobileArenaChrome = false;
const listeners = new Set<Listener>();

export function setMobileArenaChrome(active: boolean): void {
  if (mobileArenaChrome === active) return;
  mobileArenaChrome = active;
  if (typeof document !== 'undefined') {
    document.documentElement.classList.toggle('arena-mobile-chrome', active);
  }
  for (const l of listeners) l(active);
}

export function subscribeMobileArenaChrome(listener: Listener): () => void {
  listeners.add(listener);
  listener(mobileArenaChrome);
  return () => listeners.delete(listener);
}