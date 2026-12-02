import { useEffect, useMemo, useState } from 'react';
import { Gift, Gavel, Loader2, SkipForward } from 'lucide-react';
import { ItemImage } from '@/components/ItemImage';
import { CountdownBar } from '@/components/game/CountdownBar';
import { MuteButton } from '@/components/MuteButton';
import { useAuctionState } from '@/hooks/useAuctionState';
import { mapRoomError } from '@/lib/gameTypes';
import type { GameRound, Room, RoomPlayer } from '@/lib/gameTypes';
import { playSfx, unlockAudio } from '@/lib/sfx';

interface Props {
  room: Room;
  round: GameRound;
  players: RoomPlayer[];
  me: RoomPlayer;
  onRoomRefresh: () => Promise<void>;
}

function outcomeMessage(
  outcome: { kind?: string; item_name?: string; price?: number; room_player_id?: string } | undefined,
  players: { room_player_id: string; display_name: string }[],
): string | null {
  if (!outcome?.kind || !outcome.item_name) return null;
  const name = players.find((p) => p.room_player_id === outcome.room_player_id)?.display_name ?? 'Player';
  if (outcome.kind === 'purchased') return `Sold to ${name} for $${outcome.price ?? 0}.`;
  if (outcome.kind === 'forced') return `Automatically assigned to ${name}.`;
  if (outcome.kind === 'gifted') return `Gifted to ${name}.`;
  return null;
}

export function AuctionBoard({ room, round, onRoomRefresh }: Props) {
  const { state, clockOffsetMs, loading, error, pending, bid, pass, give } = useAuctionState(
    round.id,
    round.status === 'auctioning' || room.status === 'auctioning',
  );
  const [toast, setToast] = useState<string | null>(null);
  const [pickTarget, setPickTarget] = useState(false);

  const auction = state?.auction;
  const meState = state?.me;
  const friendly = error ? mapRoomError(error) : null;

  const slots = useMemo(
    () => Array.from({ length: 5 }, (_, i) => meState?.picks.find((p) => p.slot_index === i) ?? null),
    [meState?.picks],
  );

  useEffect(() => {
    if (room.status === 'reveal' || round.status === 'reveal') {
      void onRoomRefresh();
    }
  }, [room.status, round.status, onRoomRefresh]);

  const lastOutcome = state?.last_outcome;
  useEffect(() => {
    const msg = outcomeMessage(lastOutcome, state?.players ?? []);
    if (!msg) return;
    setToast(msg);
    const id = window.setTimeout(() => setToast(null), 2400);
    return () => clearTimeout(id);
    // eslint-disable-next-line react-hooks/exhaustive-deps -- toast on outcome fingerprint only
  }, [lastOutcome?.at, lastOutcome?.kind, lastOutcome?.item_name, lastOutcome?.room_player_id]);

  useEffect(() => {
    if (meState?.picks_count === 5) {
      setToast('Your lineup is complete.');
    }
  }, [meState?.picks_count]);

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

  const onGive = async (targetId?: string) => {
    if (pending || !meState?.can_give) return;
    const targets = state?.give_targets ?? [];
    if (!targetId && targets.length > 1) {
      setPickTarget(true);
      return;
    }
    unlockAudio();
    setPickTarget(false);
    try {
      await give(targetId ?? targets[0]?.room_player_id);
      playSfx('skip');
    } catch {
      /* mapped */
    }
  };

  if (loading && !state) {
    return (
      <div className="py-12 text-center">
        <Loader2 className="mx-auto h-8 w-8 animate-spin text-lime-300" />
        <p className="mt-3 text-white/50">Opening the floor…</p>
      </div>
    );
  }

  if (!state || !auction) {
    return (
      <div className="rounded-2xl border border-white/10 p-6 text-center">
        <p className="font-display uppercase text-warning-400">Auction not ready</p>
        <p className="mt-2 text-sm text-white/60">Apply `scripts/SETUP_V2_1_AUCTION_RULES.sql`, then start a new room.</p>
      </div>
    );
  }

  const item = auction.item;
  const leading = auction.highest_bidder_name
    ? `${auction.highest_bidder_avatar ?? ''} ${auction.highest_bidder_name}`.trim()
    : 'No bids yet';
  const givesLeft = meState?.gives_remaining ?? 0;

  return (
    <div className="mx-auto w-full max-w-2xl space-y-3 px-1">
      <div className="flex items-center justify-between gap-2">
        <p className="truncate text-sm text-white/60">
          {state.category?.emoji} {state.category?.name}
        </p>
        <div className="flex items-center gap-2">
          <span className="chip">${meState?.budget_remaining ?? 0}</span>
          <MuteButton />
        </div>
      </div>

      <div className="flex gap-2 overflow-x-auto pb-1">
        {(state.players ?? []).map((p) => (
          <div
            key={p.room_player_id}
            className={`min-w-[6.5rem] shrink-0 rounded-xl border px-2.5 py-1.5 ${
              p.is_self ? 'border-lime-400/50 bg-lime-400/10' : 'border-white/10'
            }`}
          >
            <p className="truncate text-xs font-semibold">
              {p.avatar} {p.display_name}
              {p.is_opener ? ' · open' : ''}
            </p>
            <p className="text-[10px] text-white/45">
              ${p.budget_remaining} · {p.picks_count}/5
            </p>
          </div>
        ))}
      </div>

      {friendly && (
        <div className="rounded-xl border border-danger-500/40 bg-danger-500/10 p-3">
          <p className="font-display text-xs uppercase text-danger-400">{friendly.title}</p>
          <p className="mt-1 text-sm text-white/60">{friendly.hint}</p>
        </div>
      )}

      {toast && (
        <div className="rounded-xl border border-lime-400/30 bg-lime-400/10 px-3 py-2 text-center text-sm text-lime-200">
          {toast}
        </div>
      )}

      <div className="rounded-2xl border border-white/10 bg-charcoal-900/70 p-4">
        <div className="grid gap-4 sm:grid-cols-[140px_1fr] sm:items-center">
          <div className="mx-auto">
            {item ? (
              <ItemImage name={item.name} imageUrl={item.image_url} size="xl" />
            ) : (
              <div className="flex h-28 w-28 items-center justify-center rounded-xl border border-dashed border-white/20 text-white/35">
                …
              </div>
            )}
          </div>
          <div className="space-y-2 text-center sm:text-left">
            <p className="text-[10px] font-display uppercase tracking-[0.2em] text-white/40">
              Lot #{auction.sequence_index}
              {auction.extended ? ' · extended' : ''}
            </p>
            <h3 className="font-display text-2xl uppercase leading-tight">{item?.name ?? '—'}</h3>
            <div className="flex flex-wrap items-end justify-center gap-4 sm:justify-start">
              <div>
                <p className="text-[10px] uppercase text-white/40">Price</p>
                <p className="font-display text-3xl text-lime-300">
                  ${auction.current_bid ?? auction.starting_price}
                  {auction.current_bid == null ? <span className="ml-1 text-xs text-white/40">start</span> : null}
                </p>
              </div>
              <div>
                <p className="text-[10px] uppercase text-white/40">Leading</p>
                <p className="text-sm font-semibold text-white/80">{leading}</p>
              </div>
            </div>
            {auction.status === 'open' && (
              <CountdownBar endsAt={auction.ends_at} clockOffsetMs={clockOffsetMs} label="Shared clock" />
            )}
          </div>
        </div>
      </div>

      {meState && !meState.is_spectator && auction.status === 'open' ? (
        <div className="space-y-2">
          <div className="grid grid-cols-3 gap-2">
            <button
              type="button"
              className="btn-primary !px-2 !py-3 text-xs disabled:opacity-40"
              disabled={pending || !meState.can_bid}
              onClick={() => void onBid()}
            >
              <Gavel className="h-4 w-4" />
              Bid ${auction.next_bid ?? auction.starting_price}
            </button>
            <button
              type="button"
              className="btn-secondary !px-2 !py-3 text-xs disabled:opacity-40"
              disabled={pending || !meState.can_pass}
              onClick={() => void onPass()}
            >
              <SkipForward className="h-4 w-4" />
              Pass
            </button>
            <button
              type="button"
              className="btn-secondary !px-2 !py-3 text-xs disabled:opacity-40"
              disabled={pending || !meState.can_give}
              onClick={() => void onGive()}
            >
              <Gift className="h-4 w-4" />
              Give ({givesLeft})
            </button>
          </div>
          {pickTarget && (
            <div className="rounded-xl border border-white/10 p-2">
              <p className="mb-2 text-xs text-white/50">Gift to:</p>
              <div className="flex flex-wrap gap-2">
                {(state.give_targets ?? []).map((t) => (
                  <button
                    key={t.room_player_id}
                    type="button"
                    className="btn-secondary !px-3 !py-2 text-xs"
                    onClick={() => void onGive(t.room_player_id)}
                  >
                    {t.avatar} {t.display_name}
                  </button>
                ))}
                <button type="button" className="text-xs text-white/40" onClick={() => setPickTarget(false)}>
                  Cancel
                </button>
              </div>
            </div>
          )}
        </div>
      ) : (
        <p className="rounded-xl border border-white/10 px-3 py-2 text-center text-sm text-white/50">
          {meState?.is_spectator
            ? 'Lineup locked — spectating.'
            : meState?.has_passed
              ? 'You passed this lot.'
              : 'Waiting…'}
        </p>
      )}

      <div className="grid grid-cols-5 gap-1.5">
        {slots.map((pick, i) => (
          <div
            key={i}
            className="flex min-h-[3.75rem] flex-col items-center justify-center rounded-lg border border-white/10 bg-white/[0.03] px-0.5 py-1 text-center"
          >
            {pick ? (
              <>
                <p className="line-clamp-2 text-[9px] font-semibold leading-tight">{pick.item_name}</p>
                <p className="mt-0.5 text-[9px] text-lime-300">
                  {pick.price_paid === 0 ? 'FREE' : `$${pick.price_paid}`}
                </p>
              </>
            ) : (
              <p className="text-[9px] text-white/25">{i + 1}</p>
            )}
          </div>
        ))}
      </div>
    </div>
  );
}
