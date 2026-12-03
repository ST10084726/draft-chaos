import { Link, useLocation } from 'react-router-dom';
import { Zap, Menu, X } from 'lucide-react';
import { useState } from 'react';
import { MuteButton } from '@/components/MuteButton';
import { playSfx, unlockAudio } from '@/lib/sfx';

const LINKS = [
  { to: '/solo', label: 'Solo' },
  { to: '/how-to-play', label: 'How to Play' },
  { to: '/create', label: 'Create' },
  { to: '/join', label: 'Join' },
];

export function Navbar() {
  const { pathname } = useLocation();
  const [open, setOpen] = useState(false);
  const inRoom = pathname.startsWith('/room/');

  return (
    <header className="sticky top-0 z-40 border-b border-[#303238]/80 bg-[#0C0D10]/90 backdrop-blur-xl">
      <div className={`mx-auto flex items-center justify-between gap-2 px-4 ${inRoom ? 'h-12 max-w-[90rem]' : 'h-16 max-w-6xl'}`}>
        <Link
          to="/"
          className="flex items-center gap-2 group"
          onClick={() => {
            unlockAudio();
            playSfx('click');
          }}
        >
          <span className="flex h-9 w-9 items-center justify-center rounded-xl bg-lime-400 text-charcoal-950 transition-transform duration-300 group-hover:rotate-12">
            <Zap className="h-5 w-5" />
          </span>
          <span className="font-display text-lg uppercase tracking-tight">
            Draft<span className="text-lime-300">Chaos</span>
          </span>
        </Link>

        <nav className="hidden sm:flex items-center gap-1">
          {LINKS.map((l) => (
            <Link
              key={l.to}
              to={l.to}
              onClick={() => playSfx('click')}
              className={`rounded-xl px-4 py-2 text-sm font-semibold transition-colors ${
                pathname === l.to ? 'text-lime-300 bg-lime-400/10' : 'text-white/60 hover:text-white hover:bg-white/5'
              }`}
            >
              {l.label}
            </Link>
          ))}
          <MuteButton className="ml-2" />
        </nav>

        <div className="flex items-center gap-2 sm:hidden">
          <MuteButton />
          <button
            className="touch-target rounded-xl glass p-2 cursor-pointer"
            onClick={() => {
              playSfx('click');
              setOpen((o) => !o);
            }}
            aria-label="Toggle menu"
          >
            {open ? <X className="h-5 w-5" /> : <Menu className="h-5 w-5" />}
          </button>
        </div>
      </div>

      {open && (
        <nav className="sm:hidden border-t border-white/5 bg-charcoal-900/95 px-4 py-3 animate-slide-up">
          {LINKS.map((l) => (
            <Link
              key={l.to}
              to={l.to}
              onClick={() => setOpen(false)}
              className={`block rounded-xl px-4 py-3 text-sm font-semibold transition-colors ${
                pathname === l.to ? 'text-lime-300 bg-lime-400/10' : 'text-white/70 hover:bg-white/5'
              }`}
            >
              {l.label}
            </Link>
          ))}
        </nav>
      )}
    </header>
  );
}
