import { useMemo, useState, type FormEvent } from 'react';
import { Link, useNavigate, useParams } from 'react-router-dom';
import { ArrowLeft, Loader2 } from 'lucide-react';
import { AvatarPicker } from '@/components/AvatarPicker';
import { useAuth } from '@/lib/auth';
import { loadIdentity, saveIdentity } from '@/lib/types';
import { mapRoomError, type ColorTheme } from '@/lib/gameTypes';
import { joinRoom } from '@/lib/roomsApi';

export function JoinRoomPage() {
  const { code: codeParam } = useParams();
  const navigate = useNavigate();
  const { ensureAnonymousSession, configured } = useAuth();
  const saved = useMemo(() => loadIdentity(), []);

  const [code, setCode] = useState((codeParam ?? '').toUpperCase().slice(0, 6));
  const [displayName, setDisplayName] = useState(saved?.name ?? '');
  const [avatar, setAvatar] = useState(saved?.avatar ?? '🔥');
  const [colorTheme, setColorTheme] = useState<ColorTheme>(saved?.colorTheme ?? 'grape');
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
      const result = await joinRoom({
        code: code.trim().toUpperCase(),
        displayName: displayName.trim(),
        avatar,
        colorTheme,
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
    <div className="mx-auto max-w-2xl px-4 py-10 animate-slide-up">
      <Link to="/" className="inline-flex items-center gap-2 text-sm text-white/50 hover:text-lime-300 transition-colors">
        <ArrowLeft className="h-4 w-4" /> Back home
      </Link>

      <h1 className="mt-6 font-display text-4xl uppercase">
        Join a <span className="text-grape-300">Room</span>
      </h1>
      <p className="mt-2 text-white/60">Got the code? Pick a vibe and jump in.</p>

      {!configured && (
        <div className="mt-6 rounded-2xl border border-warning-500/40 bg-warning-500/10 p-4 text-sm text-warning-400">
          Supabase is not configured. See `docs/SUPABASE_SETUP.md`.
        </div>
      )}

      <form onSubmit={onSubmit} className="mt-8 space-y-6">
        <div className="glass rounded-3xl p-5 space-y-4">
          <label className="block">
            <span className="mb-2 block text-xs font-display uppercase tracking-wide text-white/50">Room code</span>
            <input
              value={code}
              onChange={(e) => setCode(e.target.value.toUpperCase().replace(/[^A-Z0-9]/g, '').slice(0, 6))}
              required
              minLength={6}
              maxLength={6}
              placeholder="ABC123"
              className="w-full rounded-2xl bg-charcoal-900 border-2 border-white/10 focus:border-grape-400 outline-none px-4 py-4 text-center font-display text-3xl tracking-[0.35em] uppercase"
            />
          </label>
          <label className="block">
            <span className="mb-2 block text-xs font-display uppercase tracking-wide text-white/50">Display name</span>
            <input
              value={displayName}
              onChange={(e) => setDisplayName(e.target.value.slice(0, 20))}
              required
              minLength={1}
              maxLength={20}
              placeholder="Your draft alias"
              className="w-full rounded-2xl bg-charcoal-900 border border-white/10 focus:border-grape-400 outline-none px-4 py-3"
            />
          </label>
          <AvatarPicker
            avatar={avatar}
            colorTheme={colorTheme}
            onAvatarChange={setAvatar}
            onColorChange={setColorTheme}
          />
        </div>

        {friendly && (
          <div className="rounded-2xl border border-danger-500/40 bg-danger-500/10 p-4">
            <p className="font-display text-sm uppercase text-danger-400">{friendly.title}</p>
            <p className="mt-1 text-sm text-white/60">{friendly.hint}</p>
            <div className="mt-3 flex flex-wrap gap-2">
              <Link to="/create" className="btn-secondary !py-2 !px-4 text-xs">Create a new room</Link>
              <button type="button" onClick={() => setErrorCode(null)} className="btn-secondary !py-2 !px-4 text-xs">
                Try again
              </button>
            </div>
          </div>
        )}

        <button
          type="submit"
          disabled={submitting || !configured || code.length !== 6}
          className="btn-primary w-full sm:w-auto disabled:opacity-40"
        >
          {submitting ? <Loader2 className="h-4 w-4 animate-spin" /> : '🚪'} Jump In
        </button>
      </form>
    </div>
  );
}
