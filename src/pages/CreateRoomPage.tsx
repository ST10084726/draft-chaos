import { useEffect, useMemo, useRef, useState, type FormEvent } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { ArrowLeft, Loader2 } from 'lucide-react';
import { useAuth } from '@/lib/auth';
import { loadIdentity, saveIdentity } from '@/lib/types';
import { mapRoomError, type ColorTheme } from '@/lib/gameTypes';
import { createRoom } from '@/lib/roomsApi';

const DEFAULTS = {
  maxPlayers: 8,
  totalRounds: 1,
  draftTimerSeconds: 60 as const,
  categorySelectionMode: 'host_pick' as const,
  brainrotIntensity: 'cooked' as const,
  isPublic: false,
  mysterySliceEnabled: true,
  wheelMode: 'fair_chaos' as const,
};

export function CreateRoomPage() {
  const navigate = useNavigate();
  const { ensureAnonymousSession, configured, projectHost, error: authError } = useAuth();
  const saved = useMemo(() => loadIdentity(), []);
  const autoRef = useRef(false);

  const [displayName, setDisplayName] = useState(saved?.name ?? '');
  const [submitting, setSubmitting] = useState(false);
  const [errorCode, setErrorCode] = useState<string | null>(null);

  const create = async (name: string) => {
    if (!configured) throw new Error('NOT_AUTHENTICATED');
    await ensureAnonymousSession();
    const avatar = saved?.avatar ?? '🎮';
    const colorTheme: ColorTheme = saved?.colorTheme ?? 'lime';
    saveIdentity({ name: name.trim(), avatar, colorTheme });
    const result = await createRoom({
      displayName: name.trim(),
      avatar,
      colorTheme,
      ...DEFAULTS,
    });
    navigate(`/room/${result.room.code}`, { replace: true });
  };

  useEffect(() => {
    if (!configured || !saved?.name || autoRef.current) return;
    autoRef.current = true;
    setSubmitting(true);
    void create(saved.name).catch((err) => {
      setErrorCode(err instanceof Error ? err.message : 'UNKNOWN');
      setSubmitting(false);
    });
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [configured, saved?.name]);

  const onSubmit = async (e: FormEvent) => {
    e.preventDefault();
    setErrorCode(null);
    setSubmitting(true);
    try {
      await create(displayName);
    } catch (err) {
      setErrorCode(err instanceof Error ? err.message : 'UNKNOWN');
      setSubmitting(false);
    }
  };

  const friendly = errorCode ? mapRoomError(errorCode) : null;
  const showForm = !submitting || Boolean(friendly);

  return (
    <div className="mx-auto max-w-md px-4 py-10 animate-slide-up">
      <Link to="/" className="inline-flex items-center gap-2 text-sm text-white/50 hover:text-lime-300">
        <ArrowLeft className="h-4 w-4" /> Home
      </Link>

      <h1 className="mt-6 font-display text-3xl uppercase">Create Game</h1>
      <p className="mt-2 text-sm text-white/55">We’ll make a room code and drop you in the lobby.</p>

      {!configured && (
        <div className="mt-6 rounded-2xl border border-warning-500/40 bg-warning-500/10 p-4 text-sm text-warning-400">
          Supabase is not configured. Add env vars from `.env.example`.
        </div>
      )}
      {configured && authError?.toLowerCase().includes('anonymous') && (
        <div className="mt-6 rounded-2xl border border-warning-500/40 bg-warning-500/10 p-4 text-sm text-warning-400">
          Enable Anonymous Auth on <span className="font-mono">{projectHost}</span>.
        </div>
      )}

      {submitting && !friendly && (
        <div className="mt-10 text-center">
          <Loader2 className="mx-auto h-8 w-8 animate-spin text-lime-300" />
          <p className="mt-3 text-sm text-white/50">Creating room…</p>
        </div>
      )}

      {showForm && (!saved?.name || friendly) && (
        <form onSubmit={onSubmit} className="mt-8 space-y-4">
          <label className="block">
            <span className="mb-2 block text-xs font-display uppercase text-white/50">Display name</span>
            <input
              value={displayName}
              onChange={(e) => setDisplayName(e.target.value.slice(0, 20))}
              required
              minLength={1}
              maxLength={20}
              autoFocus
              placeholder="Your name"
              className="w-full rounded-2xl border border-white/10 bg-charcoal-900 px-4 py-3 outline-none focus:border-lime-400/50"
            />
          </label>
          {friendly && (
            <div className="rounded-2xl border border-danger-500/40 bg-danger-500/10 p-4">
              <p className="font-display text-sm uppercase text-danger-400">{friendly.title}</p>
              <p className="mt-1 text-sm text-white/60">{friendly.hint}</p>
            </div>
          )}
          <button type="submit" className="btn-primary w-full" disabled={!configured || submitting}>
            {submitting ? <Loader2 className="h-4 w-4 animate-spin" /> : null}
            Create Game
          </button>
        </form>
      )}
    </div>
  );
}
