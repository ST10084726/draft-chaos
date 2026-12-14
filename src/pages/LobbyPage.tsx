import { useEffect, useMemo, useState } from 'react';
import { Link, useNavigate, useParams } from 'react-router-dom';
import { Check, ChevronDown, Copy, Crown, Link2, Loader2, LogOut, Share2, Trash2 } from 'lucide-react';
import { useRoomLobby } from '@/hooks/useRoomLobby';
import { useAuth } from '@/lib/auth';
import {
  leaveRoom,
  removePlayer,
  setAuctionPreferences,
  setReady,
  startLiveAuction,
  updateRoomSettings,
  joinRoom,
  type LiveAuctionStartMode,
} from '@/lib/roomsApi';
import { loadIdentity, saveIdentity } from '@/lib/types';
import { getStartHandshake, mapRoomError, type BrainrotIntensity } from '@/lib/gameTypes';
import { GamePhaseRouter } from '@/components/game/GamePhaseRouter';
import { GameStartHandshake } from '@/components/game/GameStartHandshake';
import { CATEGORY_GROUPS, PLAYABLE_CATEGORY_LIBRARY, categoryMatchesQuery } from '@/data/categories';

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
  const [categoryMode, setCategoryMode] = useState<LiveAuctionStartMode>('random');
  const [chosenSlug, setChosenSlug] = useState<string | null>(null);
  const [catQuery, setCatQuery] = useState('');
  const [catGroup, setCatGroup] = useState('All');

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
  const connectedPlayers = players.filter((p) => p.is_connected);
  const connectedCount = connectedPlayers.length;
  const readyConnectedCount = connectedPlayers.filter((p) => p.is_ready).length;
  const allConnectedReady =
    connectedCount >= 2 && readyConnectedCount === connectedCount && connectedPlayers.every((p) => p.is_ready);
  const canStart =
    isHost &&
    room?.status === 'lobby' &&
    allConnectedReady &&
    (categoryMode !== 'choose' || Boolean(chosenSlug));

  const onToggleReady = async () => {
    if (!room || busy || !me) return;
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
    if (!room || busy) return;
    setBusy(true);
    setActionError(null);
    try {
      await startLiveAuction(
        room.id,
        categoryMode,
        categoryMode === 'choose' ? chosenSlug : null,
      );
      await refresh();
    } catch (err) {
      console.error('[LobbyPage] start_live_auction failed', err);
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

  const filteredCats = useMemo(() => {
    return PLAYABLE_CATEGORY_LIBRARY.filter((c) => {
      if (catGroup !== 'All' && c.group !== catGroup) return false;
      return categoryMatchesQuery(c, catQuery);
    });
  }, [catQuery, catGroup]);

  if (!configured) {
    return (
      <div className="mx-auto max-w-xl px-4 py-16 text-center">
        <p className="font-display text-xl uppercase text-warning-400">Supabase not configured</p>
      </div>
    );
  }

  if (loading) {
    return (
      <div className="mx-auto max-w-xl px-4 py-24 text-center">
        <Loader2 className="mx-auto h-8 w-8 animate-spin text-lime-300" />
        <p className="mt-4 text-white/60">Loading lobby…</p>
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
          <Link to="/create" className="btn-secondary">Create a game</Link>
        </div>
      </div>
    );
  }

  if (!room || !me) {
    return (
      <div className="mx-auto max-w-xl px-4 py-16 text-center">
        <Loader2 className="mx-auto h-8 w-8 animate-spin text-lime-300" />
      </div>
    );
  }

  const actionFriendly = actionError ? mapRoomError(actionError) : null;
  const handshake = getStartHandshake(room);
  const prepareFailed =
    room.status === 'lobby' && handshake?.phase === 'failed' ? handshake : null;
  const inPreparing = room.status === 'preparing';
  const inGame = room.status !== 'lobby' && !inPreparing;
  const inArena = room.status === 'auctioning' || room.status === 'drafting';

  if (inPreparing) {
    return (
      <GameStartHandshake
        room={room}
        players={players}
        me={me}
        isHost={isHost}
        onRoomRefresh={refresh}
      />
    );
  }

  if (inGame) {
    return (
      <div
        className={`mx-auto w-full animate-slide-up ${
          inArena
            ? 'max-w-[90rem] max-lg:flex max-lg:min-h-0 max-lg:flex-1 max-lg:flex-col max-lg:px-0 max-lg:py-0 px-2 py-2 sm:px-3'
            : 'max-w-3xl px-4 py-6'
        }`}
      >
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
    );
  }

  return (
    <div className="mx-auto max-w-2xl px-4 py-6 animate-slide-up">
      {prepareFailed && (
        <div className="mb-4 rounded-xl border border-warning-400/30 bg-warning-400/10 px-4 py-3 text-sm">
          <p className="font-medium text-warning-300">
            {mapRoomError(prepareFailed.fail_reason ?? 'PREPARE_FAILED').title}
          </p>
          <p className="mt-1 text-white/60">
            {(prepareFailed.failed_names ?? []).length > 0
              ? `Could not load: ${(prepareFailed.failed_names ?? []).join(', ')}. Ready up again.`
              : mapRoomError(prepareFailed.fail_reason ?? 'PREPARE_FAILED').hint}
          </p>
        </div>
      )}
      <div className="flex flex-col gap-3 sm:flex-row sm:items-end sm:justify-between">
        <div>
          <p className="text-[10px] font-display uppercase tracking-[0.25em] text-white/40">Lobby</p>
          <h1 className="mt-1 font-display text-4xl uppercase text-lime-300">{room.code}</h1>
        </div>
        <div className="flex flex-wrap gap-2">
          <button type="button" className="btn-secondary !px-3 !py-2 text-xs" onClick={() => void copyText(room.code, 'code')}>
            {copied === 'code' ? <Check className="h-4 w-4" /> : <Copy className="h-4 w-4" />}
            Code
          </button>
          <button type="button" className="btn-secondary !px-3 !py-2 text-xs" onClick={() => void copyText(inviteUrl, 'link')}>
            {copied === 'link' ? <Check className="h-4 w-4" /> : <Link2 className="h-4 w-4" />}
            Invite
          </button>
          <button type="button" className="btn-secondary !px-3 !py-2 text-xs" onClick={() => void shareInvite()}>
            <Share2 className="h-4 w-4" />
          </button>
        </div>
      </div>

      <div className="mt-6 space-y-4">
          <section className="rounded-2xl border border-white/10 bg-white/[0.03] p-4">
            <div className="mb-3 flex items-center justify-between gap-2">
              <h2 className="font-display text-xs uppercase text-white/50">Players</h2>
              <div className="flex flex-wrap justify-end gap-1.5">
                <span className="chip">{connectedCount}/{room.max_players} connected</span>
                <span className="chip">{readyConnectedCount}/{Math.max(connectedCount, 1)} ready</span>
              </div>
            </div>
            <ul className="space-y-2">
              {players.map((p) => (
                <li
                  key={p.id}
                  className={`flex items-center gap-3 rounded-xl border px-3 py-2 ${
                    p.user_id === me.user_id ? 'border-lime-400/40 bg-lime-400/10' : 'border-white/10'
                  }`}
                >
                  <span className="text-xl">{p.avatar}</span>
                  <div className="min-w-0 flex-1">
                    <p className="truncate text-sm font-semibold">
                      {p.display_name}
                      {p.is_host ? (
                        <span className="ml-2 inline-flex items-center gap-1 text-[10px] font-display uppercase text-lime-300">
                          <Crown className="h-3 w-3" /> Host
                        </span>
                      ) : null}
                    </p>
                    <p className="text-[11px] text-white/40">
                      {p.is_connected ? 'Connected' : 'Disconnected'}
                      {' · '}
                      <span className={p.is_ready && p.is_connected ? 'text-lime-300' : 'text-white/35'}>
                        {p.is_connected ? (p.is_ready ? 'Ready' : 'Not ready') : 'Not ready'}
                      </span>
                    </p>
                  </div>
                  {isHost && p.user_id !== me.user_id && (
                    <button
                      type="button"
                      className="rounded-lg p-2 text-white/35 hover:text-danger-400"
                      disabled={busy}
                      onClick={() => void onRemove(p.user_id)}
                      aria-label={`Remove ${p.display_name}`}
                      title={p.is_connected ? `Remove ${p.display_name}` : 'Remove disconnected player'}
                    >
                      <Trash2 className="h-4 w-4" />
                    </button>
                  )}
                </li>
              ))}
            </ul>
            <button
              type="button"
              className={`mt-3 w-full rounded-xl border px-3 py-2.5 text-sm font-display uppercase ${
                me.is_ready
                  ? 'border-lime-400/50 bg-lime-400/15 text-lime-200'
                  : 'border-white/15 bg-white/[0.04] text-white/80 hover:border-lime-400/30'
              }`}
              disabled={busy || !me.is_connected}
              onClick={() => void onToggleReady()}
            >
              {busy ? <Loader2 className="mx-auto h-4 w-4 animate-spin" /> : me.is_ready ? 'Unready' : 'Ready up'}
            </button>
          </section>

          {isHost ? (
            <section className="rounded-2xl border border-white/10 bg-white/[0.03] p-4">
              <h2 className="font-display text-xs uppercase text-white/50">Category</h2>
              <div className="mt-3 grid grid-cols-3 gap-2">
                {(
                  [
                    ['random', 'Random'],
                    ['choose', 'Choose'],
                    ['wheel', 'Wheel'],
                  ] as const
                ).map(([mode, label]) => (
                  <button
                    key={mode}
                    type="button"
                    onClick={() => setCategoryMode(mode)}
                    className={`rounded-xl border px-2 py-2.5 text-xs font-display uppercase ${
                      categoryMode === mode
                        ? 'border-lime-400/50 bg-lime-400/15 text-lime-200'
                        : 'border-white/10 text-white/50'
                    }`}
                  >
                    {label}
                  </button>
                ))}
              </div>

              {categoryMode === 'random' && (
                <p className="mt-3 text-sm text-white/50">Start picks a random eligible category and opens the auction.</p>
              )}
              {categoryMode === 'wheel' && (
                <p className="mt-3 text-sm text-white/50">Start spins the Wheel of Brainrot, then opens the auction.</p>
              )}
              {categoryMode === 'choose' && (
                <div className="mt-3 space-y-2">
                  <input
                    value={catQuery}
                    onChange={(e) => setCatQuery(e.target.value)}
                    placeholder="Search categories"
                    className="w-full rounded-xl border border-white/10 bg-charcoal-900 px-3 py-2 text-sm outline-none focus:border-lime-400/40"
                  />
                  <div className="flex flex-wrap gap-1.5">
                    {['All', ...CATEGORY_GROUPS].map((g) => (
                      <button
                        key={g}
                        type="button"
                        onClick={() => setCatGroup(g)}
                        className={`rounded-full border px-2 py-0.5 text-[10px] ${
                          catGroup === g ? 'border-lime-400/40 text-lime-200' : 'border-white/10 text-white/40'
                        }`}
                      >
                        {g}
                      </button>
                    ))}
                  </div>
                  <div className="max-h-40 space-y-1 overflow-y-auto pr-1">
                    {filteredCats.map((cat) => (
                      <button
                        key={cat.slug}
                        type="button"
                        onClick={() => setChosenSlug(cat.slug)}
                        className={`flex w-full items-center gap-2 rounded-xl border px-3 py-2 text-left text-sm ${
                          chosenSlug === cat.slug
                            ? 'border-lime-400/50 bg-lime-400/10'
                            : 'border-white/10 hover:border-white/25'
                        }`}
                      >
                        <span>{cat.emoji}</span>
                        <span className="truncate font-medium">{cat.name}</span>
                      </button>
                    ))}
                  </div>
                </div>
              )}
            </section>
          ) : (
            <div className="rounded-2xl border border-white/10 bg-white/[0.03] px-4 py-6 text-center">
              <p className="font-display text-sm uppercase">Waiting for Host</p>
              <p className="mt-1 text-sm text-white/50">
                Ready up below, then the host starts once everyone connected is ready ({readyConnectedCount}/
                {connectedCount}).
              </p>
            </div>
          )}

          <div className="rounded-2xl border border-white/10">
            <button
              type="button"
              className="flex w-full items-center justify-between px-4 py-3 text-left"
              onClick={() => setShowAdvanced((v) => !v)}
            >
              <span className="font-display text-[10px] uppercase tracking-wide text-white/45">Advanced</span>
              <ChevronDown className={`h-4 w-4 text-white/35 transition ${showAdvanced ? 'rotate-180' : ''}`} />
            </button>
            {showAdvanced && (
              <div className="space-y-2 border-t border-white/10 px-4 pb-4 text-sm text-white/50">
                <p>The Arena · $20 · 5 squad slots · 30s Live Picks · bid-to-zero · max 8</p>
                {isHost && (
                  <>
                    <label className="flex items-center gap-2">
                      <input
                        type="checkbox"
                        checked={Boolean(room.settings?.keep_reserve)}
                        disabled={busy}
                        onChange={(e) => {
                          setBusy(true);
                          void setAuctionPreferences(room.id, { keepReserve: e.target.checked })
                            .then(() => refresh())
                            .catch((err) => setActionError(err instanceof Error ? err.message : 'UNKNOWN'))
                            .finally(() => setBusy(false));
                        }}
                      />
                      Keep a reserve (optional — default allows bidding to $0)
                    </label>
                    <label className="flex items-center gap-2">
                      <input
                        type="checkbox"
                        checked={room.mystery_slice_enabled}
                        disabled={busy}
                        onChange={(e) => void onSetting({ mysterySliceEnabled: e.target.checked })}
                      />
                      Mystery Slice (wheel)
                    </label>
                  </>
                )}
                {isHost && (
                  <label className="block text-xs">
                    Brainrot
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

          {isHost && (
            <>
              <button
                type="button"
                className="btn-primary w-full disabled:opacity-40"
                disabled={!canStart || busy}
                onClick={() => void onStart()}
              >
                {busy ? <Loader2 className="h-4 w-4 animate-spin" /> : null}
                Start Game
              </button>
              {!canStart && (
                <p className="text-center text-xs text-white/40">
                  {connectedCount < 2
                    ? `Need at least 2 connected players (${connectedCount}/2)`
                    : !allConnectedReady
                      ? `Everyone connected must ready up (${readyConnectedCount}/${connectedCount}) — including you`
                      : categoryMode === 'choose' && !chosenSlug
                        ? 'Pick a category first'
                        : 'Waiting…'}
                </p>
              )}
            </>
          )}

          <button
            type="button"
            className="btn-secondary w-full !text-danger-400"
            disabled={busy}
            onClick={() => void onLeave()}
          >
            <LogOut className="h-4 w-4" /> Leave
          </button>
      </div>
    </div>
  );
}
