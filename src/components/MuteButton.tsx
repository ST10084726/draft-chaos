import { useEffect, useState } from 'react';
import { Volume2, VolumeX } from 'lucide-react';
import { loadMuted, saveMuted, subscribeMute } from '@/lib/mute';
import { unlockAudio, playSfx } from '@/lib/sfx';

export function MuteButton({ className = '' }: { className?: string }) {
  const [muted, setMuted] = useState(() => loadMuted());

  useEffect(() => subscribeMute(setMuted), []);

  return (
    <button
      type="button"
      className={`inline-flex items-center gap-1.5 rounded-xl border border-white/10 bg-white/5 px-3 py-2 text-xs font-semibold text-white/70 transition hover:border-lime-400/40 hover:text-lime-300 ${className}`}
      aria-label={muted ? 'Unmute sounds' : 'Mute sounds'}
      title={muted ? 'Sound off' : 'Sound on'}
      onClick={() => {
        unlockAudio();
        const next = !muted;
        saveMuted(next);
        setMuted(next);
        if (!next) playSfx('click');
      }}
    >
      {muted ? <VolumeX className="h-4 w-4" /> : <Volume2 className="h-4 w-4" />}
      <span className="hidden sm:inline">{muted ? 'Muted' : 'Sound'}</span>
    </button>
  );
}
