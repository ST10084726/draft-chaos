import { useState } from 'react';
import { X, Check } from 'lucide-react';

interface JoinModalProps {
  open: boolean;
  onClose: () => void;
  onSubmit: (code: string) => void;
}

export function JoinModal({ open, onClose, onSubmit }: JoinModalProps) {
  const [code, setCode] = useState('');

  if (!open) return null;

  const submit = () => {
    const clean = code.trim().toUpperCase();
    if (clean.length === 6) onSubmit(clean);
  };

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-charcoal-950/80 backdrop-blur-sm p-4" onClick={onClose}>
      <div
        className="glass-strong w-full max-w-md rounded-3xl p-8 animate-pop-in"
        onClick={(e) => e.stopPropagation()}
      >
        <div className="flex items-start justify-between">
          <div>
            <h2 className="font-display text-2xl uppercase">Join a Room</h2>
            <p className="mt-1 text-sm text-white/60">Got the code? Let&apos;s go.</p>
          </div>
          <button
            onClick={onClose}
            className="rounded-full glass p-2 text-white/60 hover:text-white cursor-pointer"
            aria-label="Close"
          >
            <X className="h-5 w-5" />
          </button>
        </div>

        <input
          value={code}
          onChange={(e) => setCode(e.target.value.toUpperCase().slice(0, 6))}
          onKeyDown={(e) => e.key === 'Enter' && submit()}
          placeholder="ABC123"
          autoFocus
          className="mt-6 w-full rounded-2xl bg-charcoal-900 border-2 border-white/10 focus:border-lime-400 outline-none px-5 py-4 text-center font-display text-3xl tracking-[0.4em] uppercase placeholder:text-white/20 transition-colors"
        />

        <button
          onClick={submit}
          disabled={code.trim().length !== 6}
          className="btn-primary mt-5 w-full disabled:opacity-40 disabled:pointer-events-none"
        >
          <Check className="h-4 w-4" /> Jump In
        </button>
        <p className="mt-4 text-center text-xs text-white/40">
          Multiplayer rooms arrive in Phase 2 — the lobby is being built.
        </p>
      </div>
    </div>
  );
}
