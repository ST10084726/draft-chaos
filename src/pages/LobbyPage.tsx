import { useEffect, useMemo, useState } from 'react';
import { Link, useNavigate, useParams } from 'react-router-dom';
import { Check, ChevronDown, Copy, Crown, Link2, Loader2, LogOut, Share2, Trash2 } from 'lucide-react';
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
  const [showAdvanced, setShowAdvanced] = useState(false);
  const waitingMessage = useMemo(
    () => WAITING_MESSAGES[Math.floor(Date.now() / 8000) % WAITING_MESSAGES.length],
    // eslint-disable-next-line react-hooks/exhaustive-deps
    [players.length, room?.updated_at],
  );

  const inviteUrl = useMemo(() => {
    if (!room) return '';
    return `${window.location.origin}/join/${room.code}`;
  }, [room]);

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
        /* fall through */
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
        <p className="mt-4 text-white/60">Syncing lobby…</p>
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
  const inGame = room.status !== 'lobby';

  return (
    <div className="mx-auto max-w-3xl px-4 py-8 animate-slide-up">
      <div className="flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
        <div>
          <p className="text-[10px] font-display uppercase tracking-[0.25em] text-white/40">Live auction lobby</p>
          <h1 className="mt-2 font-display text-4xl uppercase">
            <span className="text-lime-300">{room.code}</span>
          </h1>
          <p className="mt-2 text-sm text-white/55">{waitingMessage}</p>
        </div>
        <div className="flex flex-wrap gap-2">
          <button type="button" className="btn-secondary !px-4 !py-2.5 text-xs" onClick={() => void copyText(room.code, 'code')}>
            {copied === 'code' ? <Check className="h-4 w-4" /> : <Copy className="h-4 w-4" />}
            Code
          </button>
          <button type="button" className="btn-secondary !px-4 !py-2.5 text-xs" onClick={() => void copyText(inviteUrl, 'link')}>
            {copied === 'link' ? <Check className="h-4 w-4" /> : <Link2 className="h-4 w-4" />}
            Invite
          </button>
          <button type="button" className="btn-secondary !px-4 !py-2.5 text-xs" onClick={() => void shareInvite()}>
            <Share2 className="h-4 w-4" /> Share
          </button>
        </div>
      </div>

      {inGame && (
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

      {!inGame && (
        <div className="mt-8 space-y-6">
          <section className="rounded-3xl border border-white/10 bg-white/[0.03] p-5">
            <div className="flex items-center justify-between gap-3">
              <h2 className="font-display text-sm uppercase text-white/70">Players</h2>
              <span className="chip">{players.length}/{room.max_players}</span>
            </div>
            <div className="mt-4 space-y-2">
              {players.map((p) => (
                <div
                  key={p.id}
                  className={`flex items-center gap-3 rounded-2xl border px-4 py-3 ${
                    p.user_id === me.user_id ? 'border-lime-400/40 bg-lime-400/10' : 'border-white/10 bg-transparent'
                  }`}
                >
                  <span className="flex h-11 w-11 items-center justify-center rounded-xl border border-white/10 bg-charcoal-850 text-2xl">
                    {p.avatar}
                  </span>
                  <div className="min-w-0 flex-1">
                    <div className="flex items-center gap-2">
                      <p className="truncate font-semibold">{p.display_name}</p>
                      {p.is_host && (
                        <span className="inline-flex items-center gap-1 text-[10px] font-display uppercase text-lime-300">
                          <Crown className="h-3 w-3" /> Host
                        </span>
                      )}
                    </div>
                    <p className="text-xs text-white/45">
                      {p.is_connected ? 'Connected' : 'Reconnecting…'} · {p.is_ready ? 'Ready' : 'Not ready'}
                    </p>
                  </div>
                  {isHost && p.user_id !== me.user_id && (
                    <button
                      type="button"
                      className="rounded-xl p-2 text-white/40 hover:bg-danger-500/10 hover:text-danger-400"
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
                  <span className="text-sm">Waiting for invite…</span>
                </div>
              ))}
            </div>
          </section>

          <div className="rounded-3xl border border-white/10 bg-white/[0.03]">
            <button
              type="button"
              className="flex w-full items-center justify-between px-5 py-4 text-left"
              onClick={() => setShowAdvanced((v) => !v)}
            >
              <span className="font-display text-xs uppercase tracking-wide text-white/50">Advanced settings</span>
              <ChevronDown className={`h-4 w-4 text-white/40 transition ${showAdvanced ? 'rotate-180' : ''}`} />
            </button>
            {showAdvanced && (
              <div className="space-y-3 border-t border-white/10 px-5 pb-5 pt-3">
                <p className="text-xs text-white/45">
                  Gameplay is live auction · Default 1 round · Category chosen after Start
                </p>
                {isHost && (
                  <>
                    <label className="block text-xs text-white/50">
                      Brainrot intensity
                      <select
                        className="mt-1 w-full rounded-xl border border-white/10 bg-charcoal-900 px-3 py-2"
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
                      Mystery Slice (wheel)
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
                  </>
                )}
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
            <button type="button" className="btn-secondary w-full" disabled={busy} onClick={() => void onToggleReady()}>
              {me.is_ready ? 'Not Ready' : 'Ready Up'}
            </button>
            {isHost && (
              <button
                type="button"
                className="btn-primary w-full disabled:opacity-40"
                disabled={!canStart || busy}
                onClick={() => void onStart()}
              >
                {busy ? <Loader2 className="h-4 w-4 animate-spin" /> : null}
                Start Auction
              </button>
            )}
            {!canStart && isHost && (
              <p className="text-center text-xs text-white/40">
                Need ≥2 ready players ({connectedReadyCount}/{players.length})
              </p>
            )}
            <button
              type="button"
              className="btn-secondary w-full !text-danger-400 hover:!border-danger-500/50"
              disabled={busy}
              onClick={() => void onLeave()}
            >
              <LogOut className="h-4 w-4" /> Leave Room
            </button>
          </div>
        </div>
      )}

      {inGame && (
        <div className="mt-6">
          <button
            type="button"
            className="btn-secondary w-full !text-danger-400 hover:!border-danger-500/50"
            disabled={busy}
            onClick={() => void onLeave()}
          >
            <LogOut className="h-4 w-4" /> Leave Room
          </button>
        </div>
      )}
    </div>
  );
}
