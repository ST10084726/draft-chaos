import { useEffect, useMemo, useState } from 'react';
import { Gavel, Loader2, SkipForward } from 'lucide-react';
import { ItemImage } from '@/components/ItemImage';
import { CountdownBar } from '@/components/game/CountdownBar';
import { MemeToast } from '@/components/game/MemeToast';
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

export function AuctionBoard({ room, round, onRoomRefresh }: Props) {
  const { state, loading, error, pending, bid, pass } = useAuctionState(
    round.id,
    round.status === 'auctioning' || room.status === 'auctioning',
  );
  const [meme, setMeme] = useState<string | null>(null);
  const [flash, setFlash] = useState<'bid' | 'pass' | null>(null);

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

  useEffect(() => {
    if (!auction?.extended) return;
    setMeme('Clock extended — late money talks.');
    playSfx('tick');
  }, [auction?.extended, auction?.ends_at]);

  const onBid = async () => {
    if (pending || !meState?.can_bid) return;
    unlockAudio();
    setFlash('bid');
    try {
      await bid();
      playSfx('buy');
      if (auction?.next_bid && auction.next_bid >= 8) {
        setMeme('Wallet bleeding for the culture.');
      }
    } catch {
      /* mapped below */
    } finally {
      window.setTimeout(() => setFlash(null), 280);
    }
  };

  const onPass = async () => {
    if (pending || !meState?.can_pass) return;
    unlockAudio();
    setFlash('pass');
    try {
      await pass();
      playSfx('skip');
    } catch {
      /* mapped */
    } finally {
      window.setTimeout(() => setFlash(null), 280);
    }
  };

  if (loading && !state) {
    return (
      <div className="py-16 text-center">
        <Loader2 className="mx-auto h-8 w-8 animate-spin text-lime-300" />
        <p className="mt-3 text-white/50">Opening the floor…</p>
      </div>
    );
  }

  if (!state || !auction) {
    return (
      <div className="glass rounded-3xl p-6 text-center">
        <p className="font-display uppercase text-warning-400">Auction not ready</p>
        <p className="mt-2 text-sm text-white/60">
          Apply `scripts/SETUP_LIVE_AUCTION.sql` in Supabase, then start a new room.
        </p>
      </div>
    );
  }

  const item = auction.item;
  const leading = auction.highest_bidder_name
    ? `${auction.highest_bidder_avatar ?? ''} ${auction.highest_bidder_name}`.trim()
    : 'No bids yet';

  return (
    <div className="game-shell space-y-4">
      <div className="flex items-center justify-between gap-3">
        <div>
          <p className="text-[10px] font-display uppercase tracking-[0.2em] text-white/40">Live auction</p>
          <h2 className="font-display text-xl uppercase text-white">
            {state.category?.emoji} {state.category?.name ?? 'Category'}
          </h2>
        </div>
        <div className="flex items-center gap-2">
          <span className="chip">${meState?.budget_remaining ?? 0} left</span>
          <MuteButton />
        </div>
      </div>

      <div className="flex gap-2 overflow-x-auto pb-1">
        {(state.players ?? []).map((p) => (
          <div
            key={p.room_player_id}
            className={`min-w-[7.5rem] shrink-0 rounded-2xl border px-3 py-2 ${
              p.is_self ? 'border-lime-400/50 bg-lime-400/10' : 'border-white/10 bg-white/[0.03]'
            }`}
          >
            <p className="truncate text-sm font-semibold">
              {p.avatar} {p.display_name}
            </p>
            <p className="text-[11px] text-white/50">
              ${p.budget_remaining} · {p.picks_count}/5
              {p.is_spectator ? ' · done' : ''}
            </p>
          </div>
        ))}
      </div>

      {friendly && (
        <div className="rounded-2xl border border-danger-500/40 bg-danger-500/10 p-3">
          <p className="font-display text-xs uppercase text-danger-400">{friendly.title}</p>
          <p className="mt-1 text-sm text-white/60">{friendly.hint}</p>
        </div>
      )}

      <div
        className={`relative overflow-hidden rounded-3xl border border-white/10 bg-charcoal-900/80 p-5 ${
          flash === 'bid' ? 'ring-2 ring-lime-400/60' : flash === 'pass' ? 'ring-2 ring-white/20' : ''
        }`}
      >
        <div className="absolute inset-0 bg-[radial-gradient(ellipse_at_top,_rgba(184,240,42,0.08),_transparent_55%)]" />
        <div className="relative grid gap-5 sm:grid-cols-[1fr_1.1fr] sm:items-center">
          <div className="mx-auto w-full max-w-[220px]">
            {item ? (
              <div className="flex justify-center">
                <ItemImage name={item.name} imageUrl={item.image_url} size="xl" />
              </div>
            ) : (
              <div className="flex aspect-square items-center justify-center rounded-2xl border border-dashed border-white/20 text-white/40">
                Waiting…
              </div>
            )}
          </div>
          <div className="space-y-3 text-center sm:text-left">
            <p className="text-[10px] font-display uppercase tracking-[0.25em] text-white/40">
              Lot #{auction.sequence_index}
              {auction.extended ? ' · extended' : ''}
            </p>
            <h3 className="font-display text-2xl uppercase leading-tight sm:text-3xl">
              {item?.name ?? '—'}
            </h3>
            {item?.description && (
              <p className="text-sm text-white/55 line-clamp-2">{item.description}</p>
            )}
            <div className="flex flex-wrap items-end justify-center gap-4 sm:justify-start">
              <div>
                <p className="text-[10px] uppercase tracking-wider text-white/40">Current</p>
                <p className="font-display text-3xl text-lime-300">
                  ${auction.current_bid ?? auction.starting_price}
                  {auction.current_bid == null ? (
                    <span className="ml-2 text-sm text-white/40">start</span>
                  ) : null}
                </p>
              </div>
              <div>
                <p className="text-[10px] uppercase tracking-wider text-white/40">Leading</p>
                <p className="text-sm font-semibold text-white/80">{leading}</p>
              </div>
            </div>
            {auction.status === 'open' && auction.ends_at && (
              <CountdownBar endsAt={auction.ends_at} label="Bidding closes" />
            )}
          </div>
        </div>
      </div>

      {meState && !meState.is_spectator && auction.status === 'open' ? (
        <div className="grid grid-cols-2 gap-3">
          <button
            type="button"
            className="btn-primary !py-4 disabled:opacity-40"
            disabled={pending || !meState.can_bid}
            onClick={() => void onBid()}
          >
            <Gavel className="h-4 w-4" />
            Bid ${auction.next_bid ?? auction.starting_price}
          </button>
          <button
            type="button"
            className="btn-secondary !py-4 disabled:opacity-40"
            disabled={pending || !meState.can_pass}
            onClick={() => void onPass()}
          >
            <SkipForward className="h-4 w-4" />
            Pass
          </button>
        </div>
      ) : (
        <div className="rounded-2xl border border-white/10 bg-white/[0.03] px-4 py-3 text-center text-sm text-white/55">
          {meState?.is_spectator
            ? 'Lineup locked — spectating the floor.'
            : meState?.has_passed
              ? 'You passed this lot.'
              : 'Waiting for the next lot…'}
        </div>
      )}

      <div className="grid grid-cols-5 gap-2">
        {slots.map((pick, i) => (
          <div
            key={i}
            className="flex min-h-[4.5rem] flex-col items-center justify-center rounded-xl border border-white/10 bg-white/[0.03] px-1 py-2 text-center"
          >
            {pick ? (
              <>
                <p className="line-clamp-2 text-[10px] font-semibold leading-tight">{pick.item_name}</p>
                <p className="mt-1 text-[10px] text-lime-300">${pick.price_paid}</p>
              </>
            ) : (
              <p className="text-[10px] text-white/30">Slot {i + 1}</p>
            )}
          </div>
        ))}
      </div>

      <MemeToast message={meme} />
    </div>
  );
}
