import { useMemo, useState, type FormEvent } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { ArrowLeft, Loader2 } from 'lucide-react';
import { AvatarPicker } from '@/components/AvatarPicker';
import { useAuth } from '@/lib/auth';
import { loadIdentity, saveIdentity } from '@/lib/types';
import {
  mapRoomError,
  type BrainrotIntensity,
  type CategorySelectionMode,
  type ColorTheme,
  type WheelMode,
} from '@/lib/gameTypes';
import { createRoom } from '@/lib/roomsApi';

const DEFAULTS = {
  maxPlayers: 8,
  totalRounds: 3,
  draftTimerSeconds: 60 as 30 | 60 | 90 | 120,
  categorySelectionMode: 'wheel_of_brainrot' as CategorySelectionMode,
  brainrotIntensity: 'cooked' as BrainrotIntensity,
  isPublic: false,
  mysterySliceEnabled: true,
  wheelMode: 'fair_chaos' as WheelMode,
};

export function CreateRoomPage() {
  const navigate = useNavigate();
  const { ensureAnonymousSession, configured, projectHost, error: authError } = useAuth();
  const saved = useMemo(() => loadIdentity(), []);

  const [displayName, setDisplayName] = useState(saved?.name ?? '');
  const [avatar, setAvatar] = useState(saved?.avatar ?? '🎮');
  const [colorTheme, setColorTheme] = useState<ColorTheme>(saved?.colorTheme ?? 'lime');
  const [maxPlayers, setMaxPlayers] = useState(DEFAULTS.maxPlayers);
  const [totalRounds, setTotalRounds] = useState(DEFAULTS.totalRounds);
  const [draftTimerSeconds, setDraftTimerSeconds] = useState(DEFAULTS.draftTimerSeconds);
  const [categorySelectionMode, setCategorySelectionMode] = useState(DEFAULTS.categorySelectionMode);
  const [brainrotIntensity, setBrainrotIntensity] = useState(DEFAULTS.brainrotIntensity);
  const [isPublic, setIsPublic] = useState(DEFAULTS.isPublic);
  const [mysterySliceEnabled, setMysterySliceEnabled] = useState(DEFAULTS.mysterySliceEnabled);
  const [wheelMode, setWheelMode] = useState(DEFAULTS.wheelMode);
  const [submitting, setSubmitting] = useState(false);
  const [errorCode, setErrorCode] = useState<string | null>(null);

  const onSubmit = async (e: FormEvent) => {
    e.preventDefault();
    setErrorCode(null);
    setSubmitting(true);
    try {
      if (!configured) throw new Error('NOT_AUTHENTICATED');
      await ensureAnonymousSession();
      saveIdentity({ name: displayName.trim(), avatar, colorTheme });
      const result = await createRoom({
        displayName: displayName.trim(),
        avatar,
        colorTheme,
        maxPlayers,
        totalRounds,
        draftTimerSeconds,
        categorySelectionMode,
        brainrotIntensity,
        isPublic,
        mysterySliceEnabled,
        wheelMode,
      });
      navigate(`/room/${result.room.code}`, { replace: true });
    } catch (err) {
      setErrorCode(err instanceof Error ? err.message : 'UNKNOWN');
    } finally {
      setSubmitting(false);
    }
  };

  const friendly = errorCode ? mapRoomError(errorCode) : null;

  return (
    <div className="mx-auto max-w-3xl px-4 py-10 animate-slide-up">
      <Link to="/" className="inline-flex items-center gap-2 text-sm text-white/50 hover:text-lime-300 transition-colors">
        <ArrowLeft className="h-4 w-4" /> Back home
      </Link>

      <h1 className="mt-6 font-display text-4xl uppercase">
        Create a <span className="text-lime-300">Room</span>
      </h1>
      <p className="mt-2 text-white/60">Configure the chaos, grab a code, drag your friends in.</p>

      {!configured && (
        <div className="mt-6 rounded-2xl border border-warning-500/40 bg-warning-500/10 p-4 text-sm text-warning-400">
          Supabase is not configured locally. Add env vars from `.env.example`. See `docs/SUPABASE_SETUP.md`.
        </div>
      )}
      {configured && authError?.toLowerCase().includes('anonymous') && (
        <div className="mt-6 rounded-2xl border border-warning-500/40 bg-warning-500/10 p-4 text-sm text-warning-400">
          Anonymous Auth may be disabled on project host <span className="font-mono">{projectHost}</span>. Enable it in Supabase Auth providers.
        </div>
      )}

      <form onSubmit={onSubmit} className="mt-8 space-y-6">
        <div className="glass rounded-3xl p-5 space-y-4">
          <label className="block">
            <span className="mb-2 block text-xs font-display uppercase tracking-wide text-white/50">Display name</span>
            <input
              value={displayName}
              onChange={(e) => setDisplayName(e.target.value.slice(0, 20))}
              required
              minLength={1}
              maxLength={20}
              placeholder="Sipho the Chef"
              className="w-full rounded-2xl bg-charcoal-900 border border-white/10 focus:border-lime-400 outline-none px-4 py-3"
            />
          </label>
          <AvatarPicker
            avatar={avatar}
            colorTheme={colorTheme}
            onAvatarChange={setAvatar}
            onColorChange={setColorTheme}
          />
        </div>

        <div className="glass rounded-3xl p-5 grid gap-4 sm:grid-cols-2">
          <label className="block">
            <span className="mb-2 block text-xs font-display uppercase tracking-wide text-white/50">Max players</span>
            <input
              type="number"
              min={2}
              max={10}
              value={maxPlayers}
              onChange={(e) => setMaxPlayers(Math.min(10, Math.max(2, Number(e.target.value) || 2)))}
              className="w-full rounded-2xl bg-charcoal-900 border border-white/10 focus:border-lime-400 outline-none px-4 py-3"
            />
          </label>
          <label className="block">
            <span className="mb-2 block text-xs font-display uppercase tracking-wide text-white/50">Rounds</span>
            <input
              type="number"
              min={1}
              max={10}
              value={totalRounds}
              onChange={(e) => setTotalRounds(Math.min(10, Math.max(1, Number(e.target.value) || 1)))}
              className="w-full rounded-2xl bg-charcoal-900 border border-white/10 focus:border-lime-400 outline-none px-4 py-3"
            />
          </label>
          <label className="block">
            <span className="mb-2 block text-xs font-display uppercase tracking-wide text-white/50">Draft timer</span>
            <select
              value={draftTimerSeconds}
              onChange={(e) => setDraftTimerSeconds(Number(e.target.value) as 30 | 60 | 90 | 120)}
              className="w-full rounded-2xl bg-charcoal-900 border border-white/10 focus:border-lime-400 outline-none px-4 py-3"
            >
              <option value={30}>30 seconds</option>
              <option value={60}>60 seconds</option>
              <option value={90}>90 seconds</option>
              <option value={120}>120 seconds</option>
            </select>
          </label>
          <label className="block">
            <span className="mb-2 block text-xs font-display uppercase tracking-wide text-white/50">Category selection</span>
            <select
              value={categorySelectionMode}
              onChange={(e) => setCategorySelectionMode(e.target.value as CategorySelectionMode)}
              className="w-full rounded-2xl bg-charcoal-900 border border-white/10 focus:border-lime-400 outline-none px-4 py-3"
            >
              <option value="wheel_of_brainrot">Wheel of Brainrot</option>
              <option value="group_vote">Group Vote</option>
              <option value="host_pick">Host Pick</option>
            </select>
          </label>
          <label className="block">
            <span className="mb-2 block text-xs font-display uppercase tracking-wide text-white/50">Brainrot intensity</span>
            <select
              value={brainrotIntensity}
              onChange={(e) => setBrainrotIntensity(e.target.value as BrainrotIntensity)}
              className="w-full rounded-2xl bg-charcoal-900 border border-white/10 focus:border-lime-400 outline-none px-4 py-3"
            >
              <option value="mild">Mild</option>
              <option value="cooked">Cooked</option>
              <option value="unhinged">Unhinged</option>
            </select>
          </label>
          <label className="block">
            <span className="mb-2 block text-xs font-display uppercase tracking-wide text-white/50">Wheel mode</span>
            <select
              value={wheelMode}
              onChange={(e) => setWheelMode(e.target.value as WheelMode)}
              className="w-full rounded-2xl bg-charcoal-900 border border-white/10 focus:border-lime-400 outline-none px-4 py-3"
            >
              <option value="fair_chaos">Fair Chaos</option>
              <option value="democracy_chaos">Democracy Chaos</option>
              <option value="absolute_brainrot">Absolute Brainrot</option>
            </select>
          </label>
          <label className="flex items-center gap-3 rounded-2xl glass px-4 py-3 cursor-pointer">
            <input type="checkbox" checked={!isPublic} onChange={(e) => setIsPublic(!e.target.checked)} />
            <span className="text-sm">Private room (invite code only)</span>
          </label>
          <label className="flex items-center gap-3 rounded-2xl glass px-4 py-3 cursor-pointer">
            <input
              type="checkbox"
              checked={mysterySliceEnabled}
              onChange={(e) => setMysterySliceEnabled(e.target.checked)}
            />
            <span className="text-sm">Mystery Slice enabled</span>
          </label>
        </div>

        {friendly && (
          <div className="rounded-2xl border border-danger-500/40 bg-danger-500/10 p-4">
            <p className="font-display text-sm uppercase text-danger-400">{friendly.title}</p>
            <p className="mt-1 text-sm text-white/60">{friendly.hint}</p>
          </div>
        )}

        <button type="submit" disabled={submitting || !configured} className="btn-primary w-full sm:w-auto disabled:opacity-40">
          {submitting ? <Loader2 className="h-4 w-4 animate-spin" /> : '🎮'} Create Room
        </button>
      </form>
    </div>
  );
}
