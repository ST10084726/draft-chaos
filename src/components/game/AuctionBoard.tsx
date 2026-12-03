import { useEffect, useMemo, useRef, useState } from 'react';
import { Gavel, Loader2, MoreHorizontal, SkipForward } from 'lucide-react';
import { ItemImage } from '@/components/ItemImage';
import { BudgetMeter } from '@/components/game/BudgetMeter';
import { CountdownRing } from '@/components/game/CountdownRing';
import { PassShields } from '@/components/game/PassShields';
import { useAuctionState } from '@/hooks/useAuctionState';
import { AUCTION_DURATION_SECONDS } from '@/lib/auctionConfig';
import { formatAcquisitionPrice } from '@/lib/acquisitionPrice';
import { PROTECTED_PASSES_START } from '@/lib/protectedPasses';
import { mapRoomError } from '@/lib/gameTypes';
import type { AuctionStatePayload, GameRound, Room, RoomPlayer } from '@/lib/gameTypes';
import { ARENA_REACTIONS } from '@/lib/reactions';
import { reactionCaption, reactionEmoji } from '@/lib/reactionCaptions';
import { commentaryFor } from '@/lib/chaosCommentary';
import { loadCommentaryMode, saveCommentaryMode, type CommentaryMode } from '@/lib/commentaryPrefs';
import { useGameNotifications } from '@/hooks/useGameNotifications';
import { useRoomReactions } from '@/hooks/useRoomReactions';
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

const STARTING_BUDGET = 20;
const SQUAD_SIZE = 5;

function priceLabel(price: number, kind?: string | null) {
  return formatAcquisitionPrice(price, kind);
}

function SquadPanel({
  squad,
  role,
  dense = false,
  highlightPickId,
  categorySlug,
}: {
  squad: SquadView;
  role: 'you' | 'opponent' | 'player';
  dense?: boolean;
  highlightPickId?: string | null;
  categorySlug?: string | null;
}) {
  const slots = Array.from({ length: SQUAD_SIZE }, (_, i) => squad.picks.find((p) => p.slot_index === i) ?? null);
  const roleLabel = role === 'you' ? 'Your Squad' : role === 'opponent' ? 'Opponent' : 'Squad';

  return (
    <section
      className={`flex h-fit flex-col rounded-2xl border bg-[#17191E] ${
        squad.is_self ? 'border-[#B9F52C]/55' : 'border-[#303238]'
      } ${dense ? 'p-2.5' : 'p-3.5'}`}
    >
      <div className="mb-3 flex items-start justify-between gap-2">
        <div className="min-w-0">
          <p className="text-[10px] font-semibold uppercase tracking-[0.18em] text-[#A1A1AA]">{roleLabel}</p>
          <p className="truncate font-display text-sm uppercase tracking-wide text-[#F5F5F5]" title={squad.display_name}>
            {squad.avatar} {squad.display_name}
          </p>
          <p className="mt-0.5 text-[11px] text-[#A1A1AA]">
            {squad.squad_locked ? 'Squad Locked' : `${squad.picks_count}/${SQUAD_SIZE} picks`}
          </p>
        </div>
        {squad.squad_locked && (
          <span className="shrink-0 rounded-md border border-[#B9F52C]/40 bg-[#B9F52C]/10 px-2 py-1 text-[10px] font-semibold uppercase text-[#B9F52C]">
            Locked
          </span>
        )}
      </div>

      <BudgetMeter remaining={squad.budget_remaining} starting={STARTING_BUDGET} compact={dense} />
      <PassShields remaining={squad.protected_passes ?? PROTECTED_PASSES_START} compact={dense} />

      <div className={`mt-3 ${dense ? 'space-y-1.5' : 'space-y-2'}`}>
        {slots.map((pick, i) => {
          const isNew = Boolean(pick && highlightPickId && pick.category_item_id === highlightPickId);
          return (
            <div
              key={i}
              className={`flex items-center gap-2.5 rounded-xl border px-2 py-1.5 transition-colors duration-300 ${
                pick
                  ? isNew
                    ? 'border-[#B9F52C]/50 bg-[#B9F52C]/10'
                    : 'border-[#303238] bg-[#22242A]/60'
                  : 'border-dashed border-[#303238] bg-transparent'
              }`}
            >
              {pick ? (
                <>
                  <ItemImage
                    itemId={pick.category_item_id}
                    name={pick.item_name}
                    imageUrl={pick.image_url}
                    categorySlug={categorySlug}
                    size={dense ? 'sm' : 'md'}
                    rounded="lg"
                  />
                  <div className="min-w-0 flex-1">
                    <p className="truncate text-sm font-semibold text-[#F5F5F5]" title={pick.item_name}>
                      {pick.item_name}
                    </p>
                    <p
                      className={`text-xs font-semibold tabular-nums ${
                        priceLabel(pick.price_paid, pick.allocation_kind) === 'FREE'
                          ? 'text-[#A1A1AA]'
                          : 'text-[#B9F52C]'
                      }`}
                    >
                      {priceLabel(pick.price_paid, pick.allocation_kind)}
                    </p>
                  </div>
                </>
              ) : (
                <>
                  <div className="flex h-11 w-11 shrink-0 items-center justify-center rounded-lg border border-dashed border-[#303238] text-xs text-[#A1A1AA]/60">
                    {i + 1}
                  </div>
                  <p className="text-xs text-[#A1A1AA]/70">Empty slot</p>
                </>
              )}
            </div>
          );
        })}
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
  if (outcome.kind === 'purchased') return `${who} wins ${outcome.item_name ?? 'pick'} for $${outcome.price ?? 0}.`;
  if (outcome.kind === 'forced') {
    if (outcome.item_name === 'Squad auto-completed') return `${who} has locked their squad.`;
    return `${who} receives a free pick.`;
  }
  return null;
}

function bidBlockedReason(meState: AuctionStatePayload['me'] | undefined): string | null {
  if (!meState) return null;
  if (meState.is_spectator) return 'Squad Locked';
  if (meState.is_leading) return "You're winning — wait for others";
  if (meState.has_passed) return 'PASSED — Waiting for next pick';
  if (!meState.can_bid) return 'Insufficient balance';
  return null;
}

export function AuctionBoard({ room, round, players, me, onRoomRefresh }: Props) {
  const navigate = useNavigate();
  const { state, clockOffsetMs, loading, error, pending, bid, pass } = useAuctionState(
    round.id,
    round.status === 'auctioning' || room.status === 'auctioning',
  );
  const [menuOpen, setMenuOpen] = useState(false);
  const [leaving, setLeaving] = useState(false);
  const [pricePulse, setPricePulse] = useState(false);
  const [highlightPickId, setHighlightPickId] = useState<string | null>(null);
  const [itemEnterKey, setItemEnterKey] = useState(0);
  const [soldFlash, setSoldFlash] = useState(false);
  const [commentaryMode, setCommentaryMode] = useState<CommentaryMode>(() => loadCommentaryMode());
  const lastPrice = useRef<number | null>(null);
  const lastReactionId = useRef<string | null>(null);
  const lastOutcomeAt = useRef<string | null>(null);
  const lastResolution = useRef<string | null>(null);
  const lastItemId = useRef<string | null>(null);
  const bidderHistory = useRef<string[]>([]);
  const actionLock = useRef(false);
  const warActive = useRef(false);

  const auction = state?.auction;
  const { primary: commentary, push: pushNote } = useGameNotifications({
    roomId: room.id,
    roundId: round.id,
    auctionId: auction?.id ?? null,
  });
  const meState = state?.me;
  const friendly = error ? mapRoomError(error) : null;
  const categorySlug = round.selected_category_slug ?? null;
  const squads = useMemo(() => state?.squads ?? [], [state?.squads]);
  const nameByPlayerId = useMemo(() => {
    const map = new Map<string, { display_name: string; avatar?: string | null }>();
    for (const p of players) {
      map.set(p.id, { display_name: p.display_name, avatar: p.avatar });
    }
    return map;
  }, [players]);
  const {
    latest: liveReaction,
    react,
    busy: reactBusy,
  } = useRoomReactions({
    roomId: room.id,
    roundId: round.id,
    enabled: true,
    nameByPlayerId,
  });

  const meSquad = useMemo(() => squads.find((s) => s.is_self), [squads]);
  const others = useMemo(() => squads.filter((s) => !s.is_self), [squads]);
  const twoPlayer = squads.length === 2;

  useEffect(() => {
    if (!liveReaction || liveReaction.id === lastReactionId.current) return;
    lastReactionId.current = liveReaction.id;
    const emoji = reactionEmoji(liveReaction.reactionKey);
    const line = `${liveReaction.displayName} reacted ${emoji}`;
    pushNote('reaction', line, `react:${liveReaction.id}`);
    const cap = reactionCaption(liveReaction.reactionKey, commentaryMode);
    if (cap) pushNote('ragebait', cap, `react-cap:${liveReaction.id}`);
  }, [liveReaction, pushNote, commentaryMode]);

  const totalSlots = Math.max(1, squads.length) * SQUAD_SIZE;
  const filledSlots = squads.reduce((n, s) => n + s.picks_count, 0);

  const setMode = (mode: CommentaryMode) => {
    setCommentaryMode(mode);
    saveCommentaryMode(mode);
  };

  useEffect(() => {
    if (room.status === 'reveal' || round.status === 'reveal') void onRoomRefresh();
  }, [room.status, round.status, onRoomRefresh]);

  useEffect(() => {
    const outcome = state?.last_outcome;
    const msg = outcomeLine(outcome, squads);
    const at = outcome?.at ?? null;
    if (!msg || !at || at === lastOutcomeAt.current) return;
    lastOutcomeAt.current = at;
    const kind = outcome?.kind;
    const eventKey = `outcome:${at}`;
    if (kind === 'purchased') {
      pushNote('item_sold', msg, eventKey);
      const price = outcome?.price ?? 0;
      const trigger =
        price <= 2 ? 'cheap_buy' : price >= 12 ? 'overspend' : 'win_bid';
      const cap = commentaryFor(commentaryMode, trigger, { price });
      if (cap) pushNote('ragebait', cap, `cap:${eventKey}`);
    } else if (kind === 'forced') {
      pushNote('free_pick', msg, eventKey);
      const cap = commentaryFor(commentaryMode, 'free_pick', { isFree: true, price: 0 });
      if (cap) pushNote('ragebait', cap, `cap:${eventKey}`);
    } else {
      pushNote('generic', msg, eventKey);
    }
    if (kind === 'purchased' || kind === 'forced') {
      setSoldFlash(true);
      window.setTimeout(() => setSoldFlash(false), 450);
      const winner = squads.find((s) => s.room_player_id === outcome?.room_player_id);
      const newest = winner?.picks?.[winner.picks.length - 1];
      if (newest?.category_item_id) {
        setHighlightPickId(newest.category_item_id);
        window.setTimeout(() => setHighlightPickId(null), 350);
      }
      if (winner?.squad_locked || (winner?.picks_count ?? 0) >= 5) {
        pushNote('squad_complete', 'SQUAD LOCKED', `squad:${winner?.room_player_id}:${at}`);
        const cap = commentaryFor(commentaryMode, 'squad_locked');
        if (cap) pushNote('ragebait', cap, `cap-squad:${at}`);
      }
    }
    bidderHistory.current = [];
    warActive.current = false;
  }, [state?.last_outcome, squads, pushNote, commentaryMode]);

  useEffect(() => {
    const res = state?.last_resolution ?? null;
    if (!res || res === lastResolution.current) return;
    lastResolution.current = res;
    if (res === 'skipped') {
      const key = `skipped:${auction?.id ?? round.id}:${res}`;
      pushNote('item_skipped', 'ITEM SKIPPED', key);
      const cap = commentaryFor(commentaryMode, 'skipped');
      if (cap) pushNote('ragebait', cap, `cap:${key}`);
    }
  }, [state?.last_resolution, auction?.id, round.id, pushNote, commentaryMode]);

  useEffect(() => {
    const id = auction?.item?.id ?? null;
    if (id && id !== lastItemId.current) {
      lastItemId.current = id;
      setItemEnterKey((k) => k + 1);
      setSoldFlash(false);
      bidderHistory.current = [];
      warActive.current = false;
    }
  }, [auction?.item?.id]);

  // Low-budget commentary once when cash first drops into the danger zone
  const prevBudget = useRef<number | null>(null);
  useEffect(() => {
    const budget = meState?.budget_remaining;
    if (budget == null) return;
    const prev = prevBudget.current;
    prevBudget.current = budget;
    if (prev == null || budget > 5 || prev <= 5) return;
    const key = `lowbud:${round.id}:${meSquad?.room_player_id ?? 'me'}`;
    const cap = commentaryFor(commentaryMode, 'low_budget');
    if (cap) pushNote('ragebait', cap, key);
  }, [meState?.budget_remaining, meSquad?.room_player_id, round.id, pushNote, commentaryMode]);

  const livePrice = auction?.current_bid ?? auction?.starting_price ?? 0;
  useEffect(() => {
    if (lastPrice.current !== null && livePrice !== lastPrice.current) {
      setPricePulse(true);
      const id = window.setTimeout(() => setPricePulse(false), 280);
      lastPrice.current = livePrice;
      return () => clearTimeout(id);
    }
    lastPrice.current = livePrice;
  }, [livePrice]);

  // Bidding war: distinct players repeatedly outbidding each other on same item
  useEffect(() => {
    const bidder = auction?.highest_bidder_id;
    if (!bidder || !auction?.item?.id) return;
    const hist = bidderHistory.current;
    if (hist[hist.length - 1] === bidder) return;
    hist.push(bidder);
    if (hist.length > 6) hist.shift();
    const unique = new Set(hist);
    if (unique.size >= 2 && hist.length >= 3 && !warActive.current) {
      warActive.current = true;
      const key = `war:${auction.item.id}:${hist.join('>')}`;
      pushNote('bidding_war', 'BIDDING WAR', key);
      const cap = commentaryFor(commentaryMode, 'bidding_war');
      if (cap) pushNote('ragebait', cap, `cap:${key}`);
    }
  }, [auction?.highest_bidder_id, auction?.item?.id, pushNote, commentaryMode]);

  const onBid = async () => {
    if (pending || actionLock.current || !meState?.can_bid) return;
    actionLock.current = true;
    unlockAudio();
    try {
      await bid();
      playSfx('buy');
    } catch {
      /* mapped */
    } finally {
      actionLock.current = false;
    }
  };

  const onPass = async () => {
    if (pending || actionLock.current || !meState?.can_pass) return;
    actionLock.current = true;
    unlockAudio();
    try {
      await pass();
      playSfx('skip');
    } catch {
      /* mapped */
    } finally {
      actionLock.current = false;
    }
  };

  const bidRef = useRef(onBid);
  const passRef = useRef(onPass);
  bidRef.current = onBid;
  passRef.current = onPass;

  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      const tag = (e.target as HTMLElement | null)?.tagName;
      if (tag === 'INPUT' || tag === 'TEXTAREA' || (e.target as HTMLElement | null)?.isContentEditable) return;
      if (e.repeat) return;
      if (e.key === 'b' || e.key === 'B') {
        e.preventDefault();
        void bidRef.current();
      } else if (e.key === 'p' || e.key === 'P') {
        e.preventDefault();
        void passRef.current();
      }
    };
    window.addEventListener('keydown', onKey);
    return () => window.removeEventListener('keydown', onKey);
  }, []);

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
        <Loader2 className="mx-auto h-8 w-8 animate-spin text-[#B9F52C]" />
        <p className="mt-3 text-[#A1A1AA]">Entering The Arena…</p>
      </div>
    );
  }

  if (!state || !auction) {
    return (
      <div className="rounded-2xl border border-[#303238] bg-[#17191E] p-6 text-center">
        <p className="font-display uppercase text-[#FBBF24]">Arena not ready</p>
        <p className="mt-2 text-sm text-[#A1A1AA]">Apply Arena SQL, then start a new game.</p>
      </div>
    );
  }

  const item = auction.item;
  const blocked = bidBlockedReason(meState);
  const durationSec = Number(room.settings?.auction_seconds) > 0
    ? Number(room.settings?.auction_seconds)
    : AUCTION_DURATION_SECONDS;
  const myPasses = meState?.protected_passes ?? meSquad?.protected_passes ?? PROTECTED_PASSES_START;
  const passLabel = `PASS (${myPasses}/${PROTECTED_PASSES_START})`;

  const center = (
    <section className="relative rounded-2xl border border-[#303238] bg-[#17191E] p-4 sm:p-5">
      <div className="mb-3 flex items-start justify-between gap-3">
        <div className="min-w-0">
          <p className="text-[10px] font-semibold uppercase tracking-[0.22em] text-[#B9F52C]">Live Pick</p>
          <p className="truncate text-sm text-[#A1A1AA]">
            {state.category?.emoji} {state.category?.name} · #{auction.sequence_index}
          </p>
          <p className="mt-1 text-[11px] tabular-nums text-[#A1A1AA]">
            {filledSlots}/{totalSlots} picks completed
          </p>
        </div>
        <div className="relative flex items-center gap-2">
          {auction.status === 'open' && (
            <CountdownRing
              endsAt={auction.ends_at}
              clockOffsetMs={clockOffsetMs}
              durationSec={durationSec}
            />
          )}
          <button
            type="button"
            className="rounded-xl border border-[#303238] p-2 text-[#A1A1AA] hover:text-[#F5F5F5] focus-visible:outline focus-visible:outline-2 focus-visible:outline-[#B9F52C]"
            onClick={() => setMenuOpen((v) => !v)}
            aria-label="Arena menu"
          >
            <MoreHorizontal className="h-4 w-4" />
          </button>
          {menuOpen && (
            <div className="absolute right-0 top-12 z-20 min-w-[12rem] rounded-xl border border-[#303238] bg-[#0C0D10] p-1 shadow-xl">
              <p className="px-3 py-1.5 text-[10px] uppercase tracking-wide text-[#A1A1AA]">
                Commentary
              </p>
              {(['off', 'classic', 'ragebait'] as const).map((mode) => (
                <button
                  key={mode}
                  type="button"
                  className={`w-full rounded-lg px-3 py-2 text-left text-sm capitalize hover:bg-[#22242A] ${
                    commentaryMode === mode ? 'text-[#B9F52C]' : 'text-[#F5F5F5]'
                  }`}
                  onClick={() => {
                    setMode(mode);
                    setMenuOpen(false);
                  }}
                >
                  {mode}
                </button>
              ))}
              <div className="my-1 border-t border-[#303238]" />
              <button
                type="button"
                className="w-full rounded-lg px-3 py-2 text-left text-sm text-[#FB7185] hover:bg-[#22242A]"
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
        <div className="mb-3 rounded-xl border border-[#FB7185]/40 bg-[#FB7185]/10 p-3">
          <p className="font-display text-xs uppercase text-[#FB7185]">{friendly.title}</p>
          <p className="mt-1 text-sm text-[#A1A1AA]">{friendly.hint}</p>
        </div>
      )}

      {/* Reserved commentary lane — does not overlay image/price/controls */}
      <div
        className="mb-3 flex min-h-[2.5rem] items-center justify-center rounded-xl border border-[#303238]/80 bg-[#0C0D10]/60 px-3 py-2 text-center"
        aria-live="polite"
      >
        <p
          className={`font-display text-xs uppercase tracking-wide transition-opacity duration-200 motion-reduce:transition-none ${
            commentary
              ? commentary.type === 'bidding_war'
                ? 'text-amber-300'
                : commentary.type === 'item_skipped'
                  ? 'text-[#FBBF24]'
                  : 'text-[#B9F52C]'
              : 'text-transparent'
          }`}
        >
          {commentary?.message ?? '\u00a0'}
        </p>
      </div>

      <div className="grid gap-4 sm:grid-cols-[minmax(0,11rem)_1fr] sm:items-center lg:grid-cols-[minmax(0,13rem)_1fr]">
        <div
          key={itemEnterKey}
          className="relative mx-auto w-full max-w-[13rem] animate-slide-up motion-reduce:animate-none"
        >
          {item ? (
            <ItemImage
              itemId={item.id}
              name={item.name}
              imageUrl={item.image_url}
              categorySlug={categorySlug}
              size="portrait"
              priority
              rounded="2xl"
              className="mx-auto"
            />
          ) : (
            <div className="aspect-[3/4] w-full rounded-2xl border border-dashed border-[#303238] text-[#A1A1AA]">
              …
            </div>
          )}
          {soldFlash ? (
            <div className="pointer-events-none absolute inset-0 flex items-center justify-center rounded-2xl bg-[#0C0D10]/55">
              <span className="font-display text-2xl uppercase tracking-wide text-[#B9F52C]">
                {state?.last_resolution === 'forced' || state?.last_outcome?.kind === 'forced'
                  ? 'FREE PICK'
                  : 'SOLD'}
              </span>
            </div>
          ) : null}
        </div>
        <div className="space-y-3 text-center sm:text-left">
          <h2
            key={`name-${itemEnterKey}`}
            className="font-display text-3xl uppercase leading-none text-[#F5F5F5] animate-slide-up motion-reduce:animate-none sm:text-4xl"
            title={item?.name}
          >
            <span className="line-clamp-2">{item?.name ?? '—'}</span>
          </h2>
          <div className="flex flex-wrap items-end justify-center gap-5 sm:justify-start">
            <div>
              <p className="text-[10px] uppercase tracking-wide text-[#A1A1AA]">Current price</p>
              <p
                className={`font-display text-5xl tabular-nums text-[#B9F52C] transition-transform duration-200 ${
                  pricePulse ? 'scale-110' : 'scale-100'
                }`}
              >
                ${livePrice}
              </p>
            </div>
            <div>
              <p className="text-[10px] uppercase tracking-wide text-[#A1A1AA]">In the Lead</p>
              <p className="text-sm font-semibold text-[#F5F5F5]">
                {auction.highest_bidder_name
                  ? `${auction.highest_bidder_avatar ?? ''} ${auction.highest_bidder_name}`
                  : 'Waiting for first bid'}
              </p>
            </div>
          </div>
        </div>
      </div>

      <div className="mt-4">
        {meState?.is_spectator || meSquad?.squad_locked ? (
          <div className="rounded-xl border border-[#303238] bg-[#22242A]/50 px-4 py-3 text-center text-sm text-[#A1A1AA]">
            <p className="font-display text-sm uppercase text-[#B9F52C]">Squad Locked</p>
            <p className="mt-1">Spectating The Arena</p>
          </div>
        ) : meState?.is_leading ? (
          <div className="rounded-xl border border-[#B9F52C]/40 bg-[#B9F52C]/10 px-4 py-3 text-center">
            <p className="font-display text-sm uppercase text-[#B9F52C]">You&apos;re winning</p>
            <p className="mt-1 text-sm text-[#A1A1AA]">
              Accepted bid ${livePrice}. Self-bidding disabled.
            </p>
            {!meState.can_pass && (
              <p className="mt-1 text-xs text-[#A1A1AA]/80">Leading bids cannot be withdrawn.</p>
            )}
          </div>
        ) : meState?.has_passed ? (
          <div className="rounded-xl border border-[#303238] px-4 py-3 text-center text-sm text-[#A1A1AA]">
            PASSED — Waiting for next pick
          </div>
        ) : (
          <div className="grid grid-cols-2 gap-2">
            <button
              type="button"
              className="btn-primary !py-4 disabled:cursor-not-allowed disabled:opacity-40"
              disabled={pending || !meState?.can_bid}
              onClick={() => void onBid()}
              aria-keyshortcuts="b"
            >
              <Gavel className="h-4 w-4" />
              Bid ${auction.next_bid ?? auction.starting_price}
            </button>
            <button
              type="button"
              className="btn-secondary !py-4 disabled:cursor-not-allowed disabled:opacity-40"
              disabled={pending || !meState?.can_pass}
              onClick={() => void onPass()}
              aria-keyshortcuts="p"
            >
              <SkipForward className="h-4 w-4" />
              {passLabel}
            </button>
          </div>
        )}
        {!meState?.is_leading &&
          !meState?.is_spectator &&
          !meSquad?.squad_locked &&
          !meState?.has_passed &&
          myPasses <= 0 && (
            <p className="mt-2 text-center text-xs text-[#FBBF24]">
              No protection remaining. You may receive this item for free.
            </p>
          )}
        {blocked && !meState?.is_leading && !meState?.is_spectator && !meSquad?.squad_locked && !meState?.has_passed && (
          <p className="mt-2 text-center text-xs text-[#A1A1AA]">{blocked}</p>
        )}
      </div>
    </section>
  );

  const onReact = async (key: string) => {
    unlockAudio();
    playSfx('click');
    try {
      await react(key, {
        roomPlayerId: me.id,
        displayName: me.display_name,
        avatar: me.avatar,
      });
    } catch {
      /* rate limited / mapped — toast not required */
    }
  };

  return (
    <div className="mx-auto w-full max-w-[90rem] bg-[#0C0D10] px-2 sm:px-3">
      <div className="mb-2 flex min-h-[2rem] items-center justify-center gap-1.5">
        {ARENA_REACTIONS.map((r) => (
          <button
            key={r.id}
            type="button"
            className={`rounded-lg border border-[#303238] bg-[#17191E] px-2.5 py-1 text-base transition motion-reduce:transition-none disabled:opacity-50 ${
              liveReaction?.reactionKey === r.id && liveReaction.local
                ? 'scale-110 border-[#B9F52C]/60'
                : ''
            }`}
            disabled={reactBusy}
            title={r.label}
            onClick={() => void onReact(r.id)}
          >
            {r.emoji}
          </button>
        ))}
      </div>
      {twoPlayer ? (
        <div className="hidden gap-3 lg:grid lg:grid-cols-[minmax(0,0.27fr)_minmax(0,0.46fr)_minmax(0,0.27fr)]">
          {meSquad && (
            <SquadPanel
              squad={meSquad}
              role="you"
              highlightPickId={highlightPickId}
              categorySlug={categorySlug}
            />
          )}
          {center}
          {others[0] && (
            <SquadPanel
              squad={others[0]}
              role="opponent"
              highlightPickId={highlightPickId}
              categorySlug={categorySlug}
            />
          )}
        </div>
      ) : (
        <div className="hidden gap-3 lg:grid lg:grid-cols-[minmax(0,1fr)_minmax(0,1.35fr)]">
          <div className="grid max-h-[72vh] gap-2 overflow-y-auto pr-1 sm:grid-cols-2">
            {squads.map((s) => (
              <SquadPanel
                key={s.room_player_id}
                squad={s}
                role={s.is_self ? 'you' : 'player'}
                dense
                highlightPickId={highlightPickId}
                categorySlug={categorySlug}
              />
            ))}
          </div>
          {center}
        </div>
      )}

      <div className="space-y-3 lg:hidden">
        <div className="flex gap-2 overflow-x-auto pb-1">
          {squads.map((s) => (
            <div
              key={s.room_player_id}
              className={`min-w-[9.5rem] rounded-xl border px-3 py-2 ${
                s.is_self ? 'border-[#B9F52C]/50 bg-[#B9F52C]/10' : 'border-[#303238] bg-[#17191E]'
              }`}
            >
              <p className="truncate text-xs font-semibold text-[#F5F5F5]" title={s.display_name}>
                {s.avatar} {s.display_name}
              </p>
              <p className="text-sm font-display tabular-nums text-[#B9F52C]">${s.budget_remaining}</p>
              <PassShields remaining={s.protected_passes ?? PROTECTED_PASSES_START} compact />
              <p className="text-[10px] text-[#A1A1AA]">
                {s.squad_locked ? 'Locked' : `${s.picks_count}/5`}
              </p>
            </div>
          ))}
        </div>
        {center}
        <div className="grid gap-2 sm:grid-cols-2">
          {squads.map((s) => (
            <SquadPanel
              key={s.room_player_id}
              squad={s}
              role={s.is_self ? 'you' : 'player'}
              dense
              highlightPickId={highlightPickId}
              categorySlug={categorySlug}
            />
          ))}
        </div>
      </div>
    </div>
  );
}
