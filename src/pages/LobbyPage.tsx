import { useEffect, useMemo, useState } from 'react';
import { Link, useNavigate, useParams } from 'react-router-dom';
import { Check, Copy, Crown, Link2, Loader2, LogOut, Share2, Trash2 } from 'lucide-react';
import { useRoomLobby } from '@/hooks/useRoomLobby';
import { useAuth } from '@/lib/auth';
import {
  leaveRoom,
  removePlayer,
  setReady,
  startGame,
  updateRoomSettings,
  joinRoom,
} from '@/lib/roomsApi';
import { loadIdentity, saveIdentity } from '@/lib/types';
import {
  WAITING_MESSAGES,
  mapRoomError,
  type BrainrotIntensity,
  type CategorySelectionMode,
} from '@/lib/gameTypes';
import { GamePhaseRouter } from '@/components/game/GamePhaseRouter';

export function LobbyPage() {
  const { code = '' } = useParams();
  const navigate = useNavigate();
  const { user, ensureAnonymousSession, configured } = useAuth();
  const { room, players, me, loading, error, refresh } = useRoomLobby(code);
  const [actionError, setActionError] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);
  const [copied, setCopied] = useState<'code' | 'link' | null>(null);
  const [autoJoinTried, setAutoJoinTried] = useState(false);
  const waitingMessage = useMemo(
    () => WAITING_MESSAGES[Math.floor(Date.now() / 8000) % WAITING_MESSAGES.length],
    // refresh label when player count changes
    // eslint-disable-next-line react-hooks/exhaustive-deps
    [players.length, room?.updated_at],
  );

  const inviteUrl = useMemo(() => {
    if (!room) return '';
    return `${window.location.origin}/join/${room.code}`;
  }, [room]);

  // If user opens /room/:code without membership, bounce through join with prefilled code
  // or attempt reconnect using saved identity after auth.
  useEffect(() => {
    if (loading || autoJoinTried || !configured || !error) return;
    if (error !== 'NOT_A_MEMBER' && error !== 'ROOM_NOT_FOUND') return;

    const run = async () => {
      setAutoJoinTried(true);
      if (error === 'ROOM_NOT_FOUND') return;
      const identity = loadIdentity();
      if (!identity || !code) {
        navigate(`/join/${code}`, { replace: true });
        return;
      }
      try {
        await ensureAnonymousSession();
        await joinRoom({
          code,
          displayName: identity.name,
          avatar: identity.avatar,
          colorTheme: identity.colorTheme,
        });
        await refresh();
      } catch {
        navigate(`/join/${code}`, { replace: true });
      }
    };
    void run();
  }, [loading, error, autoJoinTried, configured, code, ensureAnonymousSession, navigate, refresh]);

  useEffect(() => {
    if (!me) return;
    // Preference cache only — auth.uid() remains the identity.
    saveIdentity({ name: me.display_name, avatar: me.avatar, colorTheme: me.color_theme });
  }, [me]);

  const isHost = Boolean(me?.is_host || (user && room && room.host_user_id === user.id));
  const connectedReadyCount = players.filter((p) => p.is_connected && p.is_ready).length;
  const canStart = isHost && players.length >= 2 && connectedReadyCount === players.length && room?.status === 'lobby';

  const copyText = async (value: string, kind: 'code' | 'link') => {
    try {
      await navigator.clipboard.writeText(value);
      setCopied(kind);
      window.setTimeout(() => setCopied(null), 1600);
    } catch {
      setActionError('Could not copy. Long-press / select the text instead.');
    }
  };

  const shareInvite = async () => {
    if (!room) return;
    const payload = {
      title: 'Draft Chaos invite',
      text: `Jump into Draft Chaos room ${room.code}`,
      url: inviteUrl,
    };
    if (navigator.share) {
      try {
        await navigator.share(payload);
        return;
      } catch {
        // fall through to copy
      }
    }
    await copyText(inviteUrl, 'link');
  };

  const onToggleReady = async () => {
    if (!room || !me) return;
    setBusy(true);
    setActionError(null);
    try {
      await setReady(room.id, !me.is_ready);
      await refresh();
    } catch (err) {
      setActionError(err instanceof Error ? err.message : 'UNKNOWN');
    } finally {
      setBusy(false);
    }
  };

  const onLeave = async () => {
    if (!room) return;
    setBusy(true);
    try {
      await leaveRoom(room.id);
      navigate('/', { replace: true });
    } catch (err) {
      setActionError(err instanceof Error ? err.message : 'UNKNOWN');
      setBusy(false);
    }
  };

  const onStart = async () => {
    if (!room) return;
    setBusy(true);
    setActionError(null);
    try {
      await startGame(room.id);
      await refresh();
    } catch (err) {
      setActionError(err instanceof Error ? err.message : 'UNKNOWN');
    } finally {
      setBusy(false);
    }
  };

  const onRemove = async (targetUserId: string) => {
    if (!room) return;
    setBusy(true);
    setActionError(null);
    try {
      await removePlayer(room.id, targetUserId);
      await refresh();
    } catch (err) {
      setActionError(err instanceof Error ? err.message : 'UNKNOWN');
    } finally {
      setBusy(false);
    }
  };

  const onSetting = async (patch: Parameters<typeof updateRoomSettings>[1]) => {
    if (!room || !isHost) return;
    setBusy(true);
    setActionError(null);
    try {
      await updateRoomSettings(room.id, patch);
      await refresh();
    } catch (err) {
      setActionError(err instanceof Error ? err.message : 'UNKNOWN');
    } finally {
      setBusy(false);
    }
  };

  if (!configured) {
    return (
      <div className="mx-auto max-w-xl px-4 py-16 text-center">
        <p className="font-display text-xl uppercase text-warning-400">Supabase not configured</p>
        <p className="mt-2 text-white/60">Follow docs/SUPABASE_SETUP.md, then refresh.</p>
      </div>
    );
  }

  if (loading) {
    return (
      <div className="mx-auto max-w-xl px-4 py-24 text-center">
        <Loader2 className="mx-auto h-8 w-8 animate-spin text-lime-300" />
        <p className="mt-4 text-white/60">Syncing lobby aura…</p>
      </div>
    );
  }

  if (error && !room) {
    const friendly = mapRoomError(error);
    return (
      <div className="mx-auto max-w-xl px-4 py-16 text-center animate-slide-up">
        <p className="font-display text-2xl uppercase text-danger-400">{friendly.title}</p>
        <p className="mt-2 text-white/60">{friendly.hint}</p>
        <div className="mt-6 flex flex-wrap justify-center gap-3">
          <Link to={`/join/${code}`} className="btn-primary">Try joining again</Link>
          <Link to="/create" className="btn-secondary">Create a room</Link>
        </div>
      </div>
    );
  }

  if (!room || !me) {
    return (
      <div className="mx-auto max-w-xl px-4 py-16 text-center">
        <Loader2 className="mx-auto h-8 w-8 animate-spin text-lime-300" />
        <p className="mt-4 text-white/60">Pulling you into the lobby…</p>
      </div>
    );
  }

  const emptySlots = Math.max(0, room.max_players - players.length);
  const actionFriendly = actionError ? mapRoomError(actionError) : null;

  return (
    <div className="mx-auto max-w-5xl px-4 py-8 animate-slide-up">
      <div className="flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
        <div>
          <p className="text-xs font-display uppercase tracking-[0.2em] text-white/40">Multiplayer lobby</p>
          <h1 className="mt-2 font-display text-3xl sm:text-4xl uppercase">
            Room <span className="text-lime-300">{room.code}</span>
          </h1>
          <p className="mt-2 text-sm text-white/55">{waitingMessage}</p>
        </div>
        <div className="flex flex-wrap gap-2">
          <button type="button" className="btn-secondary !py-2.5 !px-4 text-xs" onClick={() => void copyText(room.code, 'code')}>
            {copied === 'code' ? <Check className="h-4 w-4" /> : <Copy className="h-4 w-4" />}
            {copied === 'code' ? 'Copied' : 'Copy code'}
          </button>
          <button type="button" className="btn-secondary !py-2.5 !px-4 text-xs" onClick={() => void copyText(inviteUrl, 'link')}>
            {copied === 'link' ? <Check className="h-4 w-4" /> : <Link2 className="h-4 w-4" />}
            Copy invite link
          </button>
          <button type="button" className="btn-secondary !py-2.5 !px-4 text-xs" onClick={() => void shareInvite()}>
            <Share2 className="h-4 w-4" /> Share
          </button>
        </div>
      </div>

      {room.status !== 'lobby' && (
        <div className="mt-8">
          <GamePhaseRouter
            room={room}
            players={players}
            me={me}
            isHost={isHost}
            onRoomRefresh={async () => {
              await refresh();
            }}
          />
        </div>
      )}

      <div className={`mt-8 grid gap-6 lg:grid-cols-[1.4fr_1fr] ${room.status !== 'lobby' ? 'opacity-90' : ''}`}>
        <section className="glass rounded-3xl p-5">
          <div className="flex items-center justify-between gap-3">
            <h2 className="font-display text-sm uppercase text-white/70">Players</h2>
            <span className="chip">{players.length}/{room.max_players}</span>
          </div>
          <div className="mt-4 space-y-2">
            {players.map((p) => (
              <div
                key={p.id}
                className={`flex items-center gap-3 rounded-2xl border px-4 py-3 ${
                  p.user_id === me.user_id ? 'border-lime-400/40 bg-lime-400/10' : 'border-white/10 bg-white/[0.03]'
                }`}
              >
                <span className="flex h-11 w-11 items-center justify-center rounded-xl bg-charcoal-850 text-2xl border border-white/10">
                  {p.avatar}
                </span>
                <div className="min-w-0 flex-1">
                  <div className="flex items-center gap-2">
                    <p className="truncate font-semibold">{p.display_name}</p>
                    {p.is_host && (
                      <span className="inline-flex items-center gap-1 rounded-full bg-grape-500/20 px-2 py-0.5 text-[10px] font-display uppercase text-grape-300">
                        <Crown className="h-3 w-3" /> Host
                      </span>
                    )}
                  </div>
                  <p className="text-xs text-white/45">
                    {p.is_connected ? 'Connected' : 'Reconnecting…'} · {p.is_ready ? 'Ready' : 'Not ready'}
                  </p>
                </div>
                <span className={`rounded-full px-2.5 py-1 text-[10px] font-display uppercase ${p.is_ready ? 'bg-lime-400/20 text-lime-300' : 'bg-white/5 text-white/40'}`}>
                  {p.is_ready ? 'Ready' : 'Wait'}
                </span>
                {isHost && p.user_id !== me.user_id && room.status === 'lobby' && (
                  <button
                    type="button"
                    className="rounded-xl p-2 text-white/40 hover:text-danger-400 hover:bg-danger-500/10"
                    onClick={() => void onRemove(p.user_id)}
                    aria-label={`Remove ${p.display_name}`}
                    disabled={busy}
                  >
                    <Trash2 className="h-4 w-4" />
                  </button>
                )}
              </div>
            ))}
            {Array.from({ length: emptySlots }).map((_, i) => (
              <div
                key={`empty-${i}`}
                className="flex items-center gap-3 rounded-2xl border border-dashed border-white/10 px-4 py-3 text-white/30"
              >
                <span className="flex h-11 w-11 items-center justify-center rounded-xl border border-dashed border-white/15">❔</span>
                <span className="text-sm">Empty slot — send the invite</span>
              </div>
            ))}
          </div>
        </section>

        <section className="space-y-4">
          <div className="glass rounded-3xl p-5">
            <h2 className="font-display text-sm uppercase text-white/70">Room settings</h2>
            <dl className="mt-4 space-y-2 text-sm">
              <div className="flex justify-between gap-3"><dt className="text-white/45">Visibility</dt><dd>{room.is_public ? 'Public' : 'Private'}</dd></div>
              <div className="flex justify-between gap-3"><dt className="text-white/45">Rounds</dt><dd>{room.total_rounds}</dd></div>
              <div className="flex justify-between gap-3"><dt className="text-white/45">Draft timer</dt><dd>{room.draft_timer_seconds}s</dd></div>
              <div className="flex justify-between gap-3"><dt className="text-white/45">Categories</dt><dd className="text-right capitalize">{room.category_selection_mode.split('_').join(' ')}</dd></div>
              <div className="flex justify-between gap-3"><dt className="text-white/45">Brainrot</dt><dd className="capitalize">{room.brainrot_intensity}</dd></div>
              <div className="flex justify-between gap-3"><dt className="text-white/45">Mystery Slice</dt><dd>{room.mystery_slice_enabled ? 'On' : 'Off'}</dd></div>
              <div className="flex justify-between gap-3"><dt className="text-white/45">Wheel mode</dt><dd className="text-right capitalize">{room.wheel_mode.split('_').join(' ')}</dd></div>
            </dl>

            {isHost && room.status === 'lobby' && (
              <div className="mt-4 space-y-3 border-t border-white/10 pt-4">
                <label className="block text-xs text-white/50">
                  Category mode
                  <select
                    className="mt-1 w-full rounded-xl bg-charcoal-900 border border-white/10 px-3 py-2"
                    value={room.category_selection_mode}
                    disabled={busy}
                    onChange={(e) => void onSetting({ categorySelectionMode: e.target.value as CategorySelectionMode })}
                  >
                    <option value="wheel_of_brainrot">Wheel of Brainrot</option>
                    <option value="group_vote">Group Vote</option>
                    <option value="host_pick">Host Pick</option>
                  </select>
                </label>
                <label className="block text-xs text-white/50">
                  Brainrot intensity
                  <select
                    className="mt-1 w-full rounded-xl bg-charcoal-900 border border-white/10 px-3 py-2"
                    value={room.brainrot_intensity}
                    disabled={busy}
                    onChange={(e) => void onSetting({ brainrotIntensity: e.target.value as BrainrotIntensity })}
                  >
                    <option value="mild">Mild</option>
                    <option value="cooked">Cooked</option>
                    <option value="unhinged">Unhinged</option>
                  </select>
                </label>
                <label className="flex items-center gap-2 text-sm text-white/70">
                  <input
                    type="checkbox"
                    checked={room.mystery_slice_enabled}
                    disabled={busy}
                    onChange={(e) => void onSetting({ mysterySliceEnabled: e.target.checked })}
                  />
                  Mystery Slice
                </label>
                <label className="flex items-center gap-2 text-sm text-white/70">
                  <input
                    type="checkbox"
                    checked={room.is_public}
                    disabled={busy}
                    onChange={(e) => void onSetting({ isPublic: e.target.checked })}
                  />
                  Public room
                </label>
              </div>
            )}
          </div>

          {actionFriendly && (
            <div className="rounded-2xl border border-danger-500/40 bg-danger-500/10 p-4">
              <p className="font-display text-xs uppercase text-danger-400">{actionFriendly.title}</p>
              <p className="mt-1 text-sm text-white/60">{actionFriendly.hint}</p>
            </div>
          )}

          <div className="flex flex-col gap-2">
            {room.status === 'lobby' && (
              <button type="button" className="btn-secondary w-full" disabled={busy} onClick={() => void onToggleReady()}>
                {me.is_ready ? 'Set Not Ready' : 'Ready Up'}
              </button>
            )}
            {isHost && room.status === 'lobby' && (
              <button type="button" className="btn-primary w-full disabled:opacity-40" disabled={!canStart || busy} onClick={() => void onStart()}>
                {busy ? <Loader2 className="h-4 w-4 animate-spin" /> : '🚀'} Start Game
              </button>
            )}
            {!canStart && isHost && room.status === 'lobby' && (
              <p className="text-center text-xs text-white/40">
                Need ≥2 players and everyone ready ({connectedReadyCount}/{players.length})
              </p>
            )}
            <button type="button" className="btn-secondary w-full !text-danger-400 hover:!border-danger-500/50" disabled={busy} onClick={() => void onLeave()}>
              <LogOut className="h-4 w-4" /> Leave Room
            </button>
          </div>
        </section>
      </div>
    </div>
  );
}
