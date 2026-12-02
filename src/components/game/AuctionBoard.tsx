import { useEffect, useMemo, useState } from 'react';
import { Gavel, Loader2, MoreHorizontal, SkipForward } from 'lucide-react';
import { ItemImage } from '@/components/ItemImage';
import { CountdownBar } from '@/components/game/CountdownBar';
import { MuteButton } from '@/components/MuteButton';
import { useAuctionState } from '@/hooks/useAuctionState';
import { mapRoomError } from '@/lib/gameTypes';
import type { AuctionStatePayload, GameRound, Room, RoomPlayer } from '@/lib/gameTypes';
import { playSfx, unlockAudio } from '@/lib/sfx';
import { leaveRoom } from '@/lib/roomsApi';
import { useNavigate } from 'react-router-dom';

interface Props {
  room: Room;
  round: GameRound;
  players: RoomPlayer[];
  me: RoomPlayer;
  onRoomRefresh: () => Promise<void>;
}

type SquadView = NonNullable<AuctionStatePayload['squads']>[number];

function priceLabel(price: number, kind?: string | null) {
  if (price === 0 || kind === 'forced' || kind === 'gifted') return 'FREE';
  return `$${price}`;
}

function SquadPanel({ squad, compact }: { squad: SquadView; compact?: boolean }) {
  const slots = Array.from({ length: 5 }, (_, i) => squad.picks.find((p) => p.slot_index === i) ?? null);
  return (
    <section
      className={`rounded-2xl border ${
        squad.is_self ? 'border-lime-400/40 bg-lime-400/5' : 'border-white/10 bg-white/[0.03]'
      } ${compact ? 'p-2.5' : 'p-3'}`}
    >
      <div className="mb-2 flex items-start justify-between gap-2">
        <div className="min-w-0">
          <p className="truncate font-display text-xs uppercase tracking-wide">
            {squad.avatar} {squad.display_name}
          </p>
          <p className="text-[11px] text-white/45">
            Balance ${squad.budget_remaining}
            {squad.squad_locked ? ' · Squad Locked' : ` · ${squad.picks_count}/5`}
          </p>
        </div>
      </div>
      <div className={`grid grid-cols-5 ${compact ? 'gap-1' : 'gap-1.5'}`}>
        {slots.map((pick, i) => (
          <div
            key={i}
            className="flex flex-col items-center rounded-lg border border-white/10 bg-charcoal-950/40 p-1"
            title={pick ? `${pick.item_name} (${priceLabel(pick.price_paid, pick.allocation_kind)})` : `Slot ${i + 1}`}
          >
            {pick ? (
              <>
                <ItemImage name={pick.item_name} imageUrl={pick.image_url} size="sm" />
                <p className="mt-1 line-clamp-1 w-full text-center text-[9px] leading-tight text-white/70">
                  {pick.item_name}
                </p>
                <p className="text-[9px] text-lime-300">{priceLabel(pick.price_paid, pick.allocation_kind)}</p>
              </>
            ) : (
              <div className="flex h-9 w-9 items-center justify-center rounded-lg border border-dashed border-white/15 text-[10px] text-white/25">
                {i + 1}
              </div>
            )}
          </div>
        ))}
      </div>
    </section>
  );
}

function outcomeLine(
  outcome: AuctionStatePayload['last_outcome'],
  squads: SquadView[],
): string | null {
  if (!outcome?.kind) return null;
  const who = squads.find((s) => s.room_player_id === outcome.room_player_id)?.display_name ?? 'Player';
  if (outcome.kind === 'purchased') return `Sold to ${who} for $${outcome.price ?? 0}.`;
  if (outcome.kind === 'forced') {
    if (outcome.item_name === 'Squad auto-completed') return `${who}'s squad filled with Auto Picks.`;
    return `Auto Pick → ${who}.`;
  }
  return null;
}

export function AuctionBoard({ room, round, onRoomRefresh }: Props) {
  const navigate = useNavigate();
  const { state, clockOffsetMs, loading, error, pending, bid, pass } = useAuctionState(
    round.id,
    round.status === 'auctioning' || room.status === 'auctioning',
  );
  const [toast, setToast] = useState<string | null>(null);
  const [menuOpen, setMenuOpen] = useState(false);
  const [leaving, setLeaving] = useState(false);

  const auction = state?.auction;
  const meState = state?.me;
  const friendly = error ? mapRoomError(error) : null;
  const squads = useMemo(() => state?.squads ?? [], [state?.squads]);

  const meSquad = useMemo(() => squads.find((s) => s.is_self), [squads]);
  const others = useMemo(() => squads.filter((s) => !s.is_self), [squads]);
  const twoPlayer = squads.length === 2;

  useEffect(() => {
    if (room.status === 'reveal' || round.status === 'reveal') void onRoomRefresh();
  }, [room.status, round.status, onRoomRefresh]);

  useEffect(() => {
    const msg = outcomeLine(state?.last_outcome, squads);
    if (!msg) return;
    setToast(msg);
    const id = window.setTimeout(() => setToast(null), 2200);
    return () => clearTimeout(id);
  }, [state?.last_outcome, squads]);

  const onBid = async () => {
    if (pending || !meState?.can_bid) return;
    unlockAudio();
    try {
      await bid();
      playSfx('buy');
    } catch {
      /* mapped */
    }
  };

  const onPass = async () => {
    if (pending || !meState?.can_pass) return;
    unlockAudio();
    try {
      await pass();
      playSfx('skip');
    } catch {
      /* mapped */
    }
  };

  const onLeave = async () => {
    if (!confirm('Leave The Arena?')) return;
    setLeaving(true);
    try {
      await leaveRoom(room.id);
      navigate('/', { replace: true });
    } catch {
      setLeaving(false);
    }
  };

  if (loading && !state) {
    return (
      <div className="py-16 text-center">
        <Loader2 className="mx-auto h-8 w-8 animate-spin text-lime-300" />
        <p className="mt-3 text-white/50">Entering The Arena…</p>
      </div>
    );
  }

  if (!state || !auction) {
    return (
      <div className="rounded-2xl border border-white/10 p-6 text-center">
        <p className="font-display uppercase text-warning-400">Arena not ready</p>
        <p className="mt-2 text-sm text-white/60">Apply `scripts/SETUP_ARENA_V2_2.sql`, then start a new game.</p>
      </div>
    );
  }

  const item = auction.item;
  const livePrice = auction.current_bid ?? auction.starting_price;

  const center = (
    <section className="rounded-2xl border border-white/10 bg-charcoal-900/60 p-4 sm:p-5">
      <div className="mb-3 flex items-center justify-between gap-2">
        <div>
          <p className="text-[10px] font-display uppercase tracking-[0.2em] text-white/40">The Arena</p>
          <p className="text-sm text-white/70">
            {state.category?.emoji} {state.category?.name} · Live Pick #{auction.sequence_index}
          </p>
        </div>
        <div className="relative flex items-center gap-1">
          <MuteButton />
          <button
            type="button"
            className="rounded-xl border border-white/10 p-2 text-white/50 hover:text-white"
            onClick={() => setMenuOpen((v) => !v)}
            aria-label="Arena menu"
          >
            <MoreHorizontal className="h-4 w-4" />
          </button>
          {menuOpen && (
            <div className="absolute right-0 top-10 z-20 min-w-[10rem] rounded-xl border border-white/10 bg-charcoal-900 p-1 shadow-xl">
              <button
                type="button"
                className="w-full rounded-lg px-3 py-2 text-left text-sm text-danger-400 hover:bg-white/5"
                disabled={leaving}
                onClick={() => void onLeave()}
              >
                Leave Arena
              </button>
            </div>
          )}
        </div>
      </div>

      {friendly && (
        <div className="mb-3 rounded-xl border border-danger-500/40 bg-danger-500/10 p-3">
          <p className="font-display text-xs uppercase text-danger-400">{friendly.title}</p>
          <p className="mt-1 text-sm text-white/60">{friendly.hint}</p>
        </div>
      )}
      {toast && (
        <div className="mb-3 rounded-xl border border-lime-400/30 bg-lime-400/10 px-3 py-2 text-center text-sm text-lime-200">
          {toast}
        </div>
      )}

      <div className="grid gap-4 sm:grid-cols-[auto_1fr] sm:items-center">
        <div className="mx-auto">
          {item ? (
            <ItemImage
              key={item.id}
              name={item.name}
              imageUrl={item.image_url}
              size="hero"
              priority
            />
          ) : (
            <div className="flex h-40 w-40 items-center justify-center rounded-xl border border-dashed border-white/20 text-white/30">
              …
            </div>
          )}
        </div>
        <div className="space-y-3 text-center sm:text-left">
          <h2 className="font-display text-3xl uppercase leading-none sm:text-4xl">{item?.name ?? '—'}</h2>
          <div className="flex flex-wrap items-end justify-center gap-5 sm:justify-start">
            <div>
              <p className="text-[10px] uppercase tracking-wide text-white/40">Current price</p>
              <p className="font-display text-4xl text-lime-300">${livePrice}</p>
            </div>
            <div>
              <p className="text-[10px] uppercase tracking-wide text-white/40">In the Lead</p>
              <p className="text-sm font-semibold text-white/85">
                {auction.highest_bidder_name
                  ? `${auction.highest_bidder_avatar ?? ''} ${auction.highest_bidder_name}`
                  : 'Waiting for a bid'}
              </p>
            </div>
          </div>
          {auction.status === 'open' && (
            <CountdownBar endsAt={auction.ends_at} clockOffsetMs={clockOffsetMs} label="Shared clock" />
          )}
        </div>
      </div>

      <div className="mt-4">
        {meState?.is_spectator || meSquad?.squad_locked ? (
          <div className="rounded-xl border border-white/10 px-4 py-3 text-center text-sm text-white/55">
            Squad Locked — spectating The Arena
          </div>
        ) : meState?.is_leading ? (
          <div className="rounded-xl border border-lime-400/40 bg-lime-400/10 px-4 py-3 text-center">
            <p className="font-display text-sm uppercase text-lime-300">You&apos;re winning</p>
            <p className="mt-1 text-sm text-white/60">Current amount ${livePrice}. Waiting for others…</p>
            {!meState.can_pass && (
              <p className="mt-1 text-xs text-white/40">Leading bids cannot be withdrawn.</p>
            )}
          </div>
        ) : (
          <div className="grid grid-cols-2 gap-2">
            <button
              type="button"
              className="btn-primary !py-4 disabled:opacity-40"
              disabled={pending || !meState?.can_bid}
              onClick={() => void onBid()}
            >
              <Gavel className="h-4 w-4" />
              Bid ${auction.next_bid ?? auction.starting_price}
            </button>
            <button
              type="button"
              className="btn-secondary !py-4 disabled:opacity-40"
              disabled={pending || !meState?.can_pass}
              onClick={() => void onPass()}
            >
              <SkipForward className="h-4 w-4" />
              Pass
            </button>
          </div>
        )}
        {meState?.has_passed && !meState.is_spectator && (
          <p className="mt-2 text-center text-xs text-white/40">You passed this Live Pick.</p>
        )}
      </div>
    </section>
  );

  return (
    <div className="mx-auto w-full max-w-6xl px-2 sm:px-3">
      {/* Desktop 2-player Arena */}
      {twoPlayer ? (
        <div className="hidden gap-3 lg:grid lg:grid-cols-[1fr_1.35fr_1fr]">
          {meSquad && <SquadPanel squad={meSquad} />}
          {center}
          {others[0] && <SquadPanel squad={others[0]} />}
        </div>
      ) : (
        <div className="hidden gap-3 lg:grid lg:grid-cols-[minmax(0,1fr)_minmax(0,1.4fr)]">
          <div className="grid max-h-[70vh] gap-2 overflow-y-auto pr-1 sm:grid-cols-2">
            {squads.map((s) => (
              <SquadPanel key={s.room_player_id} squad={s} compact />
            ))}
          </div>
          {center}
        </div>
      )}

      {/* Mobile / tablet */}
      <div className="space-y-3 lg:hidden">
        <div className="flex gap-2 overflow-x-auto pb-1">
          {squads.map((s) => (
            <div
              key={s.room_player_id}
              className={`min-w-[7.5rem] rounded-xl border px-2.5 py-2 ${
                s.is_self ? 'border-lime-400/40 bg-lime-400/10' : 'border-white/10'
              }`}
            >
              <p className="truncate text-xs font-semibold">
                {s.avatar} {s.display_name}
              </p>
              <p className="text-[10px] text-white/45">
                ${s.budget_remaining} · {s.picks_count}/5
              </p>
            </div>
          ))}
        </div>
        {center}
        <div className="grid gap-2 sm:grid-cols-2">
          {squads.map((s) => (
            <SquadPanel key={s.room_player_id} squad={s} compact />
          ))}
        </div>
      </div>
    </div>
  );
}
