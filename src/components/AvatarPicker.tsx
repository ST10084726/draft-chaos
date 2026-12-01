import { AVATAR_OPTIONS, type ColorTheme } from '@/lib/gameTypes';

interface AvatarPickerProps {
  avatar: string;
  colorTheme: ColorTheme;
  onAvatarChange: (avatar: string) => void;
  onColorChange: (color: ColorTheme) => void;
}

const COLORS: { id: ColorTheme; label: string; className: string }[] = [
  { id: 'lime', label: 'Lime', className: 'bg-lime-400' },
  { id: 'grape', label: 'Grape', className: 'bg-grape-500' },
  { id: 'punch', label: 'Punch', className: 'bg-punch-500' },
];

export function AvatarPicker({ avatar, colorTheme, onAvatarChange, onColorChange }: AvatarPickerProps) {
  return (
    <div className="space-y-4">
      <div>
        <label className="mb-2 block text-xs font-display uppercase tracking-wide text-white/50">Avatar</label>
        <div className="grid grid-cols-5 sm:grid-cols-10 gap-2">
          {AVATAR_OPTIONS.map((option) => (
            <button
              key={option}
              type="button"
              onClick={() => onAvatarChange(option)}
              className={`h-11 rounded-xl text-xl transition-all ${
                avatar === option
                  ? 'bg-lime-400/20 border-2 border-lime-400 scale-105'
                  : 'glass border border-white/10 hover:border-white/30'
              }`}
              aria-label={`Choose avatar ${option}`}
            >
              {option}
            </button>
          ))}
        </div>
      </div>
      <div>
        <label className="mb-2 block text-xs font-display uppercase tracking-wide text-white/50">Color vibe</label>
        <div className="flex gap-2">
          {COLORS.map((c) => (
            <button
              key={c.id}
              type="button"
              onClick={() => onColorChange(c.id)}
              className={`flex items-center gap-2 rounded-xl px-3 py-2 text-sm font-semibold transition-all ${
                colorTheme === c.id ? 'bg-white/10 border border-lime-400/50' : 'glass'
              }`}
            >
              <span className={`h-3 w-3 rounded-full ${c.className}`} />
              {c.label}
            </button>
          ))}
        </div>
      </div>
    </div>
  );
}
