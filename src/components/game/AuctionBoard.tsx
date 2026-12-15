import { useEffect, useMemo, useRef, useState } from 'react';
import { Gavel, Loader2, MoreHorizontal, SkipForward, Users, Zap } from 'lucide-react';
import { MuteButton } from '@/components/MuteButton';
import { ArenaMobileOpponentStrip } from '@/components/game/ArenaMobileOpponentStrip';
import { ArenaPersonalSquadStrip } from '@/components/game/ArenaPersonalSquadStrip';
import { setMobileArenaChrome } from '@/lib/arenaChrome';
import { ItemImage } from '@/components/ItemImage';
import {
  ArenaSquadDetailModal,
  ArenaSquadPanel,
  type SquadView,
} from '@/components/game/ArenaSquadPanel';
import { ArenaCompactOpponentCard } from '@/components/game/ArenaCompactOpponentCard';
import { GroupSkipsCounter } from '@/components/game/GroupSkipsCounter';
import { GROUP_SKIPS_TOTAL } from '@/lib/groupSkips';
import { BidAmountSelector } from '@/components/game/BidAmountSelector';
import { CountdownRing } from '@/components/game/CountdownRing';
import { desktopArenaLayout, opponentPanelGridClass, type MobileArenaTab } from '@/lib/arenaLayout';
import { nextBidAmount } from '@/lib/auctionFeasibility';
import { pruneExpired } from '@/lib/notificationManager';
import { useAuctionState } from '@/hooks/useAuctionState';
import { AUCTION_DURATION_SECONDS } from '@/lib/auctionConfig';
import { mapRoomError } from '@/lib/gameTypes';
import type { AuctionStatePayload, GameRound, Room, RoomPlayer } from '@/lib/gameTypes';
import { useGameNotifications } from '@/hooks/useGameNotifications';
import { playSfx, unlockAudio } from '@/lib/sfx';
import { leaveRoom } from '@/lib/roomsApi';
import { preloadGameplayImages } from '@/lib/preloadGameplayImages';
import { useNavigate } from 'react-router-dom';

interface Props {
  room: Room;
  round: GameRound;
  players: RoomPlayer[];
  me: RoomPlayer;
  onRoomRefresh: () => Promise<void>;
}

const SQUAD_SIZE = 5;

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
  if (!meState.can_bid && meState.cannot_afford_next_bid) return 'Cannot afford next bid';
  if (!meState.can_bid) return 'Insufficient balance';
  return null;
}

export function AuctionBoard({ room, round, players, me, onRoomRefresh }: Props) {
  const navigate = useNavigate();
  const { state, clockOffsetMs, loading, error, pending, finalizing, bid, pass } = useAuctionState(
    round.id,
    round.status === 'auctioning' || room.status === 'auctioning',
  );
  const [menuOpen, setMenuOpen] = useState(false);
  const [leaving, setLeaving] = useState(false);
  const [pricePulse, setPricePulse] = useState(false);
  const [highlightPickId, setHighlightPickId] = useState<string | null>(null);
  const [freePickBanner, setFreePickBanner] = useState<{
    itemName: string;
    categoryItemId?: string;
    imageUrl?: string | null;
    imageVerified?: boolean | null;
    imageReviewStatus?: string | null;
    picksCount: number;
    budgetRemaining: number;
  } | null>(null);
  const [itemEnterKey, setItemEnterKey] = useState(0);
  const [soldFlash, setSoldFlash] = useState(false);
  const [outbidPulse, setOutbidPulse] = useState(false);
  const [mobileTab, setMobileTab] = useState<MobileArenaTab>('auction');
  const [expandedSquadId, setExpandedSquadId] = useState<string | null>(null);
  const [bidAmount, setBidAmount] = useState(1);
  const lastPrice = useRef<number | null>(null);
  const lastLeaderId = useRef<string | null>(null);
  const lastOutcomeAt = useRef<string | null>(null);
  const lastResolution = useRef<string | null>(null);
  const lastItemId = useRef<string | null>(null);
  const lastAuctionId = useRef<string | null>(null);
  const actionLock = useRef(false);

  const auction = state?.auction;
  const { push: pushNote, list: notificationList } = useGameNotifications({
    roomId: room.id,
    roundId: round.id,
    auctionId: auction?.id ?? null,
  });

  const statusFlash = useMemo(() => {
    const active = pruneExpired(notificationList);
    return (
      active
        .filter((n) => n.type !== 'ragebait' && n.type !== 'bidding_war')
        .sort((a, b) => b.priority - a.priority || b.createdAt - a.createdAt)[0] ?? null
    );
  }, [notificationList]);
  const meState = state?.me;
  const hideTimeoutWhileLeading =
    Boolean(state?.me?.is_leading) &&
    (error === 'BID_TIMEOUT' || error === 'RPC_TIMEOUT' || error === 'STATE_TIMEOUT');
  const friendly = error && !hideTimeoutWhileLeading ? mapRoomError(error) : null;
  const categorySlug = round.selected_category_slug ?? null;
  const squads = useMemo(() => state?.squads ?? [], [state?.squads]);
  const connectedByPlayerId = useMemo(() => {
    const map = new Map<string, boolean>();
    for (const p of players) map.set(p.id, p.is_connected);
    for (const p of state?.players ?? []) map.set(p.room_player_id, p.is_connected);
    return map;
  }, [players, state?.players]);
  const meSquad = useMemo(() => squads.find((s) => s.is_self), [squads]);
  const others = useMemo(() => squads.filter((s) => !s.is_self), [squads]);
  const playerStrips = useMemo(() => state?.players ?? [], [state?.players]);
  const opponents = useMemo(() => playerStrips.filter((p) => !p.is_self), [playerStrips]);

  const desktopLayout = desktopArenaLayout(squads.length);
  const opponentDuel = desktopLayout === 'duel' ? others[0] : null;

  const totalSlots = Math.max(1, squads.length) * SQUAD_SIZE;
  const filledSlots = squads.reduce((n, s) => n + s.picks_count, 0);

  useEffect(() => {
    if (room.status === 'reveal' || round.status === 'reveal') void onRoomRefresh();
  }, [room.status, round.status, onRoomRefresh]);

  useEffect(() => {
    const mq = window.matchMedia('(max-width: 1023px)');
    const apply = () => setMobileArenaChrome(mq.matches);
    apply();
    mq.addEventListener('change', apply);
    return () => {
      mq.removeEventListener('change', apply);
      setMobileArenaChrome(false);
    };
  }, []);

  useEffect(() => {
    const outcome = state?.last_outcome;
    const msg = outcomeLine(outcome, squads);
    const at = outcome?.at ?? null;
    if (!msg || !at || at === lastOutcomeAt.current) return;
    lastOutcomeAt.current = at;
    const kind = outcome?.kind;
    const eventKey = `outcome:${at}`;
    const winner = squads.find((s) => s.room_player_id === outcome?.room_player_id);
    const isFreeAlloc =
      kind === 'forced' &&
      (outcome?.price ?? 0) === 0 &&
      outcome?.item_name !== 'Squad auto-completed';
    const isMeWinner = outcome?.room_player_id === state?.me_room_player_id;

    if (kind === 'purchased') {
      pushNote('item_sold', msg, eventKey);
    } else if (isFreeAlloc) {
      if (isMeWinner) {
        pushNote(
          'free_pick',
          `FREE PICK ACQUIRED! ${outcome?.item_name ?? 'Pick'} has joined your squad for $0.`,
          `${eventKey}:self`,
          4500,
        );
      } else {
        pushNote('free_pick', msg, `${eventKey}:other`, 3000);
      }
    } else if (kind === 'forced') {
      pushNote('free_pick', msg, eventKey);
    } else {
      pushNote('generic', msg, eventKey);
    }
    if (kind === 'purchased' || kind === 'forced') {
      setSoldFlash(true);
      window.setTimeout(() => setSoldFlash(false), 450);
      const newest = winner?.picks?.[winner.picks.length - 1];
      if (newest?.category_item_id) {
        setHighlightPickId(newest.category_item_id);
        window.setTimeout(() => setHighlightPickId(null), isFreeAlloc && isMeWinner ? 2800 : 900);
      }
      if (isFreeAlloc && isMeWinner && winner) {
        setFreePickBanner({
          itemName: outcome?.item_name ?? newest?.item_name ?? 'Pick',
          categoryItemId: newest?.category_item_id,
          imageUrl: newest?.image_url ?? null,
          imageVerified: newest?.image_verified,
          imageReviewStatus: newest?.image_review_status,
          picksCount: winner.picks_count,
          budgetRemaining: winner.budget_remaining,
        });
        window.setTimeout(() => setFreePickBanner(null), 4500);
      }
      if (winner?.squad_locked || (winner?.picks_count ?? 0) >= 5) {
        pushNote('squad_complete', 'Squad locked', `squad:${winner?.room_player_id}:${at}`);
      }
    }
  }, [state?.last_outcome, state?.me_room_player_id, squads, pushNote]);

  useEffect(() => {
    const res = state?.last_resolution ?? null;
    if (!res || res === lastResolution.current) return;
    lastResolution.current = res;
    if (res === 'skipped') {
      const key = `skipped:${auction?.id ?? round.id}:${res}`;
      pushNote('item_skipped', 'Item skipped', key);
    }
  }, [state?.last_resolution, auction?.id, round.id, pushNote]);

  useEffect(() => {
    const id = auction?.item?.id ?? null;
    if (id && id !== lastItemId.current) {
      lastItemId.current = id;
      setItemEnterKey((k) => k + 1);
      setSoldFlash(false);
      lastLeaderId.current = null;
    }
  }, [auction?.item?.id]);

  useEffect(() => {
    if (!state) return;
    const item = auction?.item;
    const inputs = [];
    if (item) {
      inputs.push({
        name: item.name,
        imageUrl: item.image_url,
        categorySlug,
        itemId: item.id,
        imageVerified: item.image_verified,
        imageReviewStatus: item.image_review_status,
      });
    }
    for (const pick of meSquad?.picks ?? []) {
      inputs.push({
        name: pick.item_name,
        imageUrl: pick.image_url,
        categorySlug,
        itemId: pick.category_item_id,
        imageVerified: pick.image_verified,
        imageReviewStatus: pick.image_review_status,
      });
    }
    preloadGameplayImages(inputs, 6);
  }, [state, auction?.item, categorySlug, meSquad?.picks]);

  useEffect(() => {
    if (!auction?.id) return;
    const min =
      auction.min_next_bid ??
      auction.next_bid ??
      nextBidAmount(auction.starting_price ?? 1, auction.current_bid);
    if (auction.id !== lastAuctionId.current) {
      lastAuctionId.current = auction.id;
      setBidAmount(min);
      return;
    }
    setBidAmount((prev) => (prev < min ? min : Math.min(prev, meState?.budget_remaining ?? prev)));
  }, [
    auction?.id,
    auction?.min_next_bid,
    auction?.next_bid,
    auction?.starting_price,
    auction?.current_bid,
    meState?.budget_remaining,
  ]);

  const waitingFirstBid = auction?.current_bid == null;
  const livePrice = waitingFirstBid
    ? (auction?.starting_price ?? 1)
    : (auction?.current_bid ?? auction?.display_price ?? 1);
  useEffect(() => {
    if (lastPrice.current !== null && livePrice !== lastPrice.current) {
      setPricePulse(true);
      const id = window.setTimeout(() => setPricePulse(false), 280);
      lastPrice.current = livePrice;
      return () => clearTimeout(id);
    }
    lastPrice.current = livePrice;
  }, [livePrice]);

  useEffect(() => {
    const leader = auction?.highest_bidder_id ?? null;
    const itemId = auction?.item?.id;
    if (!leader || !itemId) return;
    const prev = lastLeaderId.current;
    lastLeaderId.current = leader;
    if (prev && prev === me.id && leader !== me.id) {
      const key = `outbid:${itemId}:${leader}:${Date.now()}`;
      pushNote('bid_accepted', 'Outbid — another bid was accepted first', key);
      setOutbidPulse(true);
      const t = window.setTimeout(() => setOutbidPulse(false), 650);
      return () => clearTimeout(t);
    }
  }, [auction?.highest_bidder_id, auction?.item?.id, me.id, pushNote]);

  const onBid = async () => {
    if (pending || actionLock.current || !meState?.can_bid) return;
    actionLock.current = true;
    unlockAudio();
    try {
      await bid(bidAmount);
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
  const pauseMeta = (room.settings?.auction_pause ?? state.room?.settings?.auction_pause) as
    | { active?: boolean; reason?: string; remaining_ms?: number; connected_count?: number }
    | undefined;
  const auctionPaused = Boolean(pauseMeta?.active);
  const pauseEndsAt = auctionPaused
    ? new Date(Date.now() + Math.max(0, Number(pauseMeta?.remaining_ms ?? 0))).toISOString()
    : auction.ends_at;
  const groupSkipsRemaining = state.round?.group_skips_remaining ?? GROUP_SKIPS_TOTAL;
  const passLabel = 'Pass';
  const expandedSquad = squads.find((s) => s.room_player_id === expandedSquadId) ?? null;
  const minNext =
    auction.min_next_bid ??
    auction.next_bid ??
    nextBidAmount(auction.starting_price ?? 1, auction.current_bid);
  const waitingFirst = waitingFirstBid || (auction.waiting_for_first_bid ?? auction.current_bid == null);
  const showLeader = auction.current_bid != null && auction.highest_bidder_id != null;

  const squadRole = (s: SquadView): 'you' | 'opponent' | 'player' => {
    if (s.is_self) return 'you';
    if (squads.length === 2 && others[0]?.room_player_id === s.room_player_id) return 'opponent';
    return 'player';
  };

  const renderBidPass = (className = '', opts?: { compact?: boolean }) => (
    <div className={className} data-testid="arena-bid-pass">
      {meState?.is_spectator || meSquad?.squad_locked ? (
        <div className="rounded-xl border border-[#303238] bg-[#22242A]/50 px-4 py-3 text-center text-sm text-[#A1A1AA]">
          <p className="font-display text-sm uppercase text-[#B9F52C]">Squad Locked</p>
          <p className="mt-1">Spectating The Arena</p>
        </div>
      ) : meState?.is_leading ? (
        <div className="rounded-xl border border-[#B9F52C]/40 bg-[#B9F52C]/10 px-4 py-3 text-center animate-pulse-glow motion-reduce:animate-none">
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
        <div
          className={`${opts?.compact ? 'space-y-1.5' : 'space-y-2'} ${
            outbidPulse ? 'animate-shake motion-reduce:animate-none' : ''
          }`}
        >
          {meState?.cannot_afford_next_bid ? (
            <p className="text-center text-xs text-[#FB7185]">
              Cannot afford next bid (min ${minNext}) · Pass still available
            </p>
          ) : null}
          <BidAmountSelector
            minNext={minNext}
            budget={meState?.budget_remaining ?? 0}
            startingPrice={auction.starting_price ?? 1}
            currentBid={auction.current_bid}
            amount={bidAmount}
            onChange={setBidAmount}
            disabled={pending || auctionPaused || !meState?.can_bid}
            compact={opts?.compact}
          />
          <div className="grid grid-cols-2 gap-2">
            <button
              type="button"
              className={`btn-primary disabled:cursor-not-allowed disabled:opacity-40 ${
                opts?.compact ? 'min-h-[44px] !rounded-xl !py-2.5 !text-xs' : 'min-h-[44px] !py-3'
              }`}
              disabled={pending || auctionPaused || !meState?.can_bid || bidAmount < minNext}
              onClick={() => void onBid()}
              aria-keyshortcuts="b"
            >
              <Gavel className="h-4 w-4 shrink-0" />
              {pending ? 'Submitting…' : opts?.compact ? `Bid $${bidAmount}` : 'Bid'}
            </button>
            <button
              type="button"
              className={`btn-secondary disabled:cursor-not-allowed disabled:opacity-40 ${
                opts?.compact ? 'min-h-[44px] !rounded-xl !py-2.5 !text-xs' : 'min-h-[44px] !py-3'
              }`}
              disabled={pending || auctionPaused || !meState?.can_pass}
              onClick={() => void onPass()}
              aria-keyshortcuts="p"
            >
              <SkipForward className="h-4 w-4" />
              {passLabel}
            </button>
          </div>
        </div>
      )}
      {blocked &&
        !meState?.is_leading &&
        !meState?.is_spectator &&
        !meSquad?.squad_locked &&
        !meState?.has_passed &&
        !meState?.cannot_afford_next_bid && (
          <p className="mt-2 text-center text-xs text-[#A1A1AA]">{blocked}</p>
        )}
      {pending && (
        <p className="mt-2 text-center text-[10px] uppercase tracking-wide text-[#A1A1AA]">Submitting bid…</p>
      )}
    </div>
  );

  const center = (
    <section
      data-testid="arena-live-auction"
      className="relative min-h-0 rounded-2xl border border-[#303238] bg-[#17191E] p-3 sm:p-4 lg:p-5"
    >
      {auctionPaused && (
        <div
          data-testid="arena-auction-paused"
          className="mb-3 rounded-xl border border-warning-400/35 bg-warning-400/10 px-3 py-2 text-center text-sm"
        >
          <p className="font-display text-xs uppercase tracking-wide text-warning-300">Auction paused</p>
          <p className="mt-1 text-[#A1A1AA]">
            {pauseMeta?.reason === 'EVERYONE_DISCONNECTED'
              ? 'Everyone disconnected — waiting for players to return. Bids and squads are preserved.'
              : 'Need at least two connected players. Timer frozen; reconnecting players can resume.'}
          </p>
        </div>
      )}
      <div className="mb-3 hidden items-start justify-between gap-3 lg:flex">
        <div className="min-w-0">
          <p className="text-[10px] font-semibold uppercase tracking-[0.22em] text-[#B9F52C]">Live Pick</p>
          <p className="truncate text-sm text-[#A1A1AA]">
            {state.category?.emoji} {state.category?.name} · #{auction.sequence_index}
          </p>
          <p className="mt-1 text-[11px] tabular-nums text-[#A1A1AA]">
            {filledSlots}/{totalSlots} picks completed
          </p>
          <div className="mt-2 hidden lg:block">
            <GroupSkipsCounter remaining={groupSkipsRemaining} />
          </div>
        </div>
        <div className="relative flex items-center gap-2">
          {auction.status === 'open' && !auctionPaused && (
            <div className="hidden lg:block">
              <CountdownRing
                endsAt={pauseEndsAt}
                clockOffsetMs={clockOffsetMs}
                durationSec={durationSec}
              />
            </div>
          )}
          {auctionPaused && (
            <span className="hidden rounded-lg border border-warning-400/40 px-2 py-1 text-[10px] uppercase tracking-wide text-warning-300 lg:inline">
              Paused
            </span>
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
            <div className="absolute right-0 top-12 z-20 min-w-[10rem] rounded-xl border border-[#303238] bg-[#0C0D10] p-1 shadow-xl">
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

      {finalizing && auction.status === 'open' ? (
        <div
          data-testid="arena-finalising"
          className="mb-2 rounded-lg border border-[#B9F52C]/35 bg-[#B9F52C]/10 px-3 py-1.5 text-center"
        >
          <p className="font-display text-[10px] uppercase tracking-wide text-[#B9F52C]">
            Finalising auction…
          </p>
        </div>
      ) : null}

      {statusFlash ? (
        <div
          className="mb-2 rounded-lg border border-[#303238]/90 bg-[#22242A]/80 px-3 py-1.5 text-center"
          aria-live="assertive"
          data-testid="arena-status-flash"
        >
          <p
            className={`font-display text-[10px] uppercase tracking-wide ${
              statusFlash.type === 'item_skipped'
                ? 'text-[#FBBF24]'
                : statusFlash.type === 'bid_accepted'
                  ? 'text-[#FB7185]'
                  : 'text-[#B9F52C]'
            }`}
          >
            {statusFlash.message}
          </p>
        </div>
      ) : null}

      <div className="flex flex-col gap-3 @container/auction-item lg:grid lg:grid-cols-[minmax(0,min(28%,11rem))_minmax(0,1fr)] lg:items-start lg:gap-4">
        <div
          key={itemEnterKey}
          className="relative mx-auto w-full max-h-[min(26dvh,11rem)] max-w-[min(70vw,12rem)] shrink-0 animate-slide-up motion-reduce:animate-none lg:mx-0 lg:max-h-[min(42vh,14rem)] lg:max-w-full lg:w-full"
        >
          {item ? (
            <ItemImage
              itemId={item.id}
              name={item.name}
              imageUrl={item.image_url}
              imageVerified={item.image_verified}
              imageReviewStatus={item.image_review_status}
              categorySlug={categorySlug}
              size="portrait"
              priority
              rounded="2xl"
              className="mx-auto !h-full !max-h-[min(26dvh,11rem)] !w-auto lg:!max-h-[min(42vh,14rem)] lg:!w-full lg:!max-w-full lg:object-contain"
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
        <div className="min-w-0 space-y-3 text-center lg:text-left">
          <h2
            key={`name-d-${itemEnterKey}`}
            data-testid="arena-desktop-item-name"
            className="hidden min-w-0 break-words font-display text-[clamp(1.25rem,2.6vw,2.25rem)] uppercase leading-tight text-[#F5F5F5] animate-slide-up motion-reduce:animate-none lg:block"
          >
            {item?.name ?? '—'}
          </h2>
          <div className="flex flex-wrap items-end justify-center gap-5 lg:justify-start">
            <div>
              <p className="text-[10px] uppercase tracking-wide text-[#A1A1AA]">
                {waitingFirst ? 'Starting bid' : 'Current bid'}
              </p>
              <p
                className={`font-display text-4xl tabular-nums text-[#B9F52C] transition-transform duration-200 motion-reduce:transition-none lg:text-5xl ${
                  pricePulse ? 'scale-110' : 'scale-100'
                }`}
              >
                ${livePrice}
              </p>
            </div>
            {showLeader ? (
              <div className="min-w-0 max-w-full">
                <p className="text-[10px] uppercase tracking-wide text-[#A1A1AA]">In the lead</p>
                <p
                  className={`break-words text-sm font-semibold text-[#F5F5F5] ${
                    meState?.is_leading ? 'text-[#B9F52C] animate-pulse-glow motion-reduce:animate-none rounded-md px-1' : ''
                  }`}
                >
                  {`${auction.highest_bidder_avatar ?? ''} ${auction.highest_bidder_name ?? ''}`.trim()}
                </p>
              </div>
            ) : null}
          </div>
        </div>
      </div>

      {renderBidPass('mt-3 lg:mt-4 hidden lg:block')}
    </section>
  );

  const renderSquad = (s: SquadView, layout: 'vertical' | 'compact') => (
    <ArenaSquadPanel
      key={s.room_player_id}
      squad={s}
      role={squadRole(s)}
      layout={layout}
      highlightPickId={highlightPickId}
      categorySlug={categorySlug}
      connected={connectedByPlayerId.get(s.room_player_id)}
      onExpand={layout === 'compact' ? () => setExpandedSquadId(s.room_player_id) : undefined}
    />
  );

  return (
    <div
      data-testid="arena-board"
      data-player-count={squads.length}
      className="arena-scrollbar mx-auto flex w-full max-w-[90rem] flex-col bg-[#0C0D10] max-lg:min-h-0 max-lg:flex-1 lg:px-3 lg:pb-3"
    >
      {/* Desktop arena (≥1024px) — You | Auction | Opponents */}
      <div className="hidden lg:block" data-testid="arena-desktop" data-arena-layout={desktopLayout}>
        <div
          className="grid gap-3 lg:grid-cols-[minmax(0,0.26fr)_minmax(0,0.44fr)_minmax(0,0.3fr)] xl:grid-cols-[minmax(0,0.24fr)_minmax(0,0.46fr)_minmax(0,0.3fr)]"
          data-testid="arena-three-column"
        >
          <div className="min-h-0 lg:sticky lg:top-2 lg:max-h-[calc(100vh-4.5rem)] lg:self-start">
            {meSquad && renderSquad(meSquad, 'vertical')}
          </div>
          <div className="min-h-0 lg:sticky lg:top-2 lg:self-start">{center}</div>
          <aside
            className="arena-scrollbar max-h-[calc(100vh-4.5rem)] min-h-0 overflow-y-auto pr-0.5"
            data-testid="arena-opponents-rail"
          >
            {opponentDuel ? (
              renderSquad(opponentDuel, 'vertical')
            ) : (
              <>
                <p className="mb-2 text-[10px] font-semibold uppercase tracking-[0.18em] text-[#A1A1AA]">
                  Players ({opponents.length})
                </p>
                <div className={opponentPanelGridClass(desktopLayout)}>
                  {opponents.map((p) => {
                    const squad = others.find((s) => s.room_player_id === p.room_player_id);
                    return (
                      <ArenaCompactOpponentCard
                        key={p.room_player_id}
                        player={p}
                        squad={squad}
                        categorySlug={categorySlug}
                        auction={auction}
                        onOpenDetail={() => setExpandedSquadId(p.room_player_id)}
                      />
                    );
                  })}
                </div>
              </>
            )}
          </aside>
        </div>
      </div>

      {/* Mobile auction: grid fills parent — no nested 100dvh (fixes body scroll / black gap) */}
      <div
        className="grid min-h-0 flex-1 grid-rows-[auto_1fr_auto_auto] overflow-hidden lg:hidden"
        data-testid="arena-mobile"
      >
        <header
          className="shrink-0 border-b border-[#303238]/60 bg-[#0C0D10] px-2.5 pb-1.5 pt-[max(0.35rem,env(safe-area-inset-top))]"
          data-testid="arena-mobile-header"
        >
          <div className="flex items-center justify-between gap-2">
            <div className="flex min-w-0 items-center gap-1.5">
              <span className="flex h-7 w-7 shrink-0 items-center justify-center rounded-lg bg-[#B9F52C] text-[#0C0D10]">
                <Zap className="h-3.5 w-3.5" />
              </span>
              <span className="truncate font-display text-xs uppercase tracking-tight text-[#F5F5F5]">
                Draft<span className="text-[#B9F52C]">Chaos</span>
              </span>
            </div>
            <div className="relative flex shrink-0 items-center gap-0.5">
              <MuteButton className="!min-h-[44px] !min-w-[44px] !border-[#303238] !bg-transparent !px-2 !py-2" />
              <button
                type="button"
                className="touch-target rounded-lg border border-[#303238] p-2 text-[#A1A1AA]"
                onClick={() => setMenuOpen((v) => !v)}
                aria-label="Arena menu"
              >
                <MoreHorizontal className="h-4 w-4" />
              </button>
              {menuOpen ? (
                <div className="absolute right-0 top-11 z-40 min-w-[10rem] rounded-xl border border-[#303238] bg-[#0C0D10] p-1 shadow-xl">
                  <button
                    type="button"
                    className="w-full rounded-lg px-3 py-2 text-left text-sm text-[#FB7185] hover:bg-[#22242A]"
                    disabled={leaving}
                    onClick={() => void onLeave()}
                  >
                    Leave Arena
                  </button>
                </div>
              ) : null}
            </div>
          </div>

          <div className="mt-1 flex items-center gap-2">
            <p className="min-w-0 flex-1 truncate text-[11px] leading-tight text-[#A1A1AA]">
              {state.category?.emoji} {state.category?.name} · #{auction.sequence_index} · {filledSlots}/
              {totalSlots} picks
            </p>
            {auction.status === 'open' && !auctionPaused ? (
              <CountdownRing
                endsAt={pauseEndsAt}
                clockOffsetMs={clockOffsetMs}
                durationSec={durationSec}
                size="compact"
              />
            ) : null}
            {auctionPaused ? (
              <span className="rounded-md border border-warning-400/40 px-1.5 py-0.5 text-[9px] uppercase tracking-wide text-warning-300">
                Paused
              </span>
            ) : null}
          </div>

          <div className="mt-1 flex items-center justify-between gap-2">
            <p className="font-display text-lg tabular-nums leading-none text-[#B9F52C]">
              ${meSquad?.budget_remaining ?? meState?.budget_remaining ?? '—'}
              <span className="ml-1.5 font-body text-[9px] font-semibold uppercase tracking-wide text-[#A1A1AA]">
                left
              </span>
            </p>
            <GroupSkipsCounter remaining={groupSkipsRemaining} compact />
          </div>
        </header>

        <div
          className={`min-h-0 px-2 pt-1.5 ${
            mobileTab === 'auction' ? 'flex flex-col overflow-hidden' : 'overflow-y-auto overscroll-contain'
          }`}
        >
          {friendly ? (
            <div className="mb-1 shrink-0 rounded-lg border border-[#FB7185]/35 bg-[#FB7185]/10 px-2 py-1.5">
              <p className="font-display text-[10px] uppercase text-[#FB7185]">{friendly.title}</p>
            </div>
          ) : null}

          {statusFlash ? (
            <p
              className={`mb-1 shrink-0 truncate text-center font-display text-[9px] uppercase tracking-wide ${
                statusFlash.type === 'item_skipped'
                  ? 'text-[#FBBF24]'
                  : statusFlash.type === 'bid_accepted'
                    ? 'text-[#FB7185]'
                    : 'text-[#B9F52C]'
              }`}
              aria-live="assertive"
              data-testid="arena-status-flash"
            >
              {statusFlash.message}
            </p>
          ) : null}

          {freePickBanner ? (
            <div
              className="mb-1 shrink-0 rounded-lg border border-[#B9F52C]/45 bg-[#B9F52C]/10 px-2 py-1.5"
              data-testid="free-pick-banner"
              role="status"
              aria-live="polite"
            >
              <p className="font-display text-[10px] uppercase tracking-wide text-[#B9F52C]">
                Free pick acquired!
              </p>
              <div className="mt-1 flex items-center gap-2">
                <ItemImage
                  itemId={freePickBanner.categoryItemId}
                  name={freePickBanner.itemName}
                  imageUrl={freePickBanner.imageUrl}
                  imageVerified={freePickBanner.imageVerified}
                  imageReviewStatus={freePickBanner.imageReviewStatus}
                  categorySlug={categorySlug}
                  size="sm"
                  rounded="md"
                  priority
                />
                <p className="min-w-0 flex-1 text-[10px] leading-snug text-[#F5F5F5]">
                  <span className="font-semibold">{freePickBanner.itemName}</span> joined your squad for{' '}
                  <span className="text-[#B9F52C]">$0</span>.
                  <span className="mt-0.5 block tabular-nums text-[#A1A1AA]">
                    Squad {freePickBanner.picksCount}/{SQUAD_SIZE} · ${freePickBanner.budgetRemaining} left
                  </span>
                </p>
              </div>
            </div>
          ) : null}

          {mobileTab === 'auction' ? (
            <div
              className="flex min-h-0 flex-1 flex-col gap-1.5 overflow-hidden"
              data-testid="arena-mobile-auction"
            >
              {meSquad ? (
                <ArenaPersonalSquadStrip
                  squad={meSquad}
                  categorySlug={categorySlug}
                  highlightPickId={highlightPickId}
                />
              ) : null}

              <ArenaMobileOpponentStrip
                opponents={opponents}
                auction={auction}
                onOpenPlayer={setExpandedSquadId}
              />

              <section className="flex min-h-0 flex-1 flex-col overflow-hidden rounded-xl bg-[#17191E]/35 p-2">
                <h2
                  key={`mobile-name-${itemEnterKey}`}
                  className="min-w-0 shrink-0 break-words px-1 text-center font-display text-[clamp(0.85rem,3.8vw,1.05rem)] uppercase leading-snug text-[#F5F5F5]"
                  data-testid="arena-mobile-item-name"
                >
                  {item?.name ?? '—'}
                </h2>

                <div
                  key={`mobile-img-${itemEnterKey}`}
                  className="relative flex min-h-0 flex-1 items-center justify-center py-1"
                  data-testid="arena-mobile-item-image"
                >
                  {item ? (
                    <ItemImage
                      itemId={item.id}
                      name={item.name}
                      imageUrl={item.image_url}
                      imageVerified={item.image_verified}
                      imageReviewStatus={item.image_review_status}
                      categorySlug={categorySlug}
                      size="portrait"
                      priority
                      rounded="2xl"
                      className="mx-auto !h-full !max-h-full !w-auto !max-w-[min(68vw,10.5rem)] object-contain"
                    />
                  ) : (
                    <div className="flex h-24 w-20 items-center justify-center rounded-xl border border-dashed border-[#303238] text-[#A1A1AA]">
                      …
                    </div>
                  )}
                  {soldFlash ? (
                    <div className="pointer-events-none absolute inset-0 flex items-center justify-center">
                      <span className="rounded-lg bg-[#0C0D10]/85 px-3 py-1.5 font-display text-lg uppercase text-[#B9F52C]">
                        {state?.last_resolution === 'forced' || state?.last_outcome?.kind === 'forced'
                          ? 'FREE PICK'
                          : 'SOLD'}
                      </span>
                    </div>
                  ) : null}
                </div>

                <div
                  className="flex shrink-0 items-center justify-between gap-2 border-t border-[#303238]/50 pt-1.5"
                  data-testid="arena-mobile-price-row"
                >
                  <div>
                    <p className="text-[9px] font-semibold uppercase tracking-wide text-[#A1A1AA]">
                      {waitingFirst ? 'Start' : 'Bid'}
                    </p>
                    <p
                      className={`font-display text-2xl tabular-nums leading-none text-[#B9F52C] transition-transform duration-200 motion-reduce:transition-none ${
                        pricePulse ? 'scale-105' : ''
                      }`}
                    >
                      ${livePrice}
                    </p>
                  </div>
                  {showLeader ? (
                    <p className="min-w-0 max-w-[58%] break-words text-right text-[11px] font-semibold leading-snug text-[#F5F5F5]">
                      <span className="text-[9px] font-semibold uppercase text-[#A1A1AA]">Lead </span>
                      <span className={meState?.is_leading ? 'text-[#B9F52C]' : ''}>
                        {`${auction.highest_bidder_avatar ?? ''} ${auction.highest_bidder_name ?? ''}`.trim()}
                      </span>
                    </p>
                  ) : (
                    <p className="text-[10px] uppercase text-[#A1A1AA]">Open floor</p>
                  )}
                </div>
              </section>
            </div>
          ) : (
            <div className="space-y-3 pb-2" data-testid="arena-mobile-squads">
              {meSquad ? (
                <ArenaPersonalSquadStrip
                  squad={meSquad}
                  categorySlug={categorySlug}
                  highlightPickId={highlightPickId}
                />
              ) : null}
              {meSquad && renderSquad(meSquad, 'compact')}
              <p className="text-[10px] font-semibold uppercase tracking-[0.18em] text-[#A1A1AA]">Opponents</p>
              <div
                className={opponentPanelGridClass(
                  opponents.length > 4 ? 'dense' : opponents.length > 2 ? 'grid' : 'sidebar',
                )}
              >
                {opponents.map((p) => {
                  const squad = others.find((s) => s.room_player_id === p.room_player_id);
                  return (
                    <ArenaCompactOpponentCard
                      key={p.room_player_id}
                      player={p}
                      squad={squad}
                      categorySlug={categorySlug}
                      auction={auction}
                      onOpenDetail={() => setExpandedSquadId(p.room_player_id)}
                    />
                  );
                })}
              </div>
            </div>
          )}
        </div>

        {mobileTab === 'auction' ? (
          <div className="shrink-0 border-t border-[#303238]/70 bg-[#0C0D10] px-2 py-1.5" data-testid="arena-mobile-bid-dock">
            {renderBidPass('', { compact: true })}
          </div>
        ) : null}

        <nav
          className="flex shrink-0 border-t border-[#303238] bg-[#17191E]"
          style={{ paddingBottom: 'max(0px, env(safe-area-inset-bottom))' }}
          data-testid="arena-mobile-nav"
          aria-label="Arena views"
        >
          {(
            [
              { id: 'auction' as const, label: 'Auction', icon: Gavel },
              { id: 'squads' as const, label: 'Squads', icon: Users },
            ] as const
          ).map(({ id, label, icon: Icon }) => (
            <button
              key={id}
              type="button"
              className={`flex min-h-[44px] flex-1 flex-col items-center justify-center gap-0 text-[9px] font-semibold uppercase tracking-wide ${
                mobileTab === id ? 'text-[#B9F52C]' : 'text-[#A1A1AA]'
              }`}
              onClick={() => setMobileTab(id)}
            >
              <Icon className={`h-4 w-4 ${mobileTab === id ? 'text-[#B9F52C]' : ''}`} aria-hidden />
              {label}
            </button>
          ))}
        </nav>
      </div>

      {expandedSquad && (
        <ArenaSquadDetailModal
          squad={expandedSquad}
          role={squadRole(expandedSquad)}
          highlightPickId={highlightPickId}
          categorySlug={categorySlug}
          connected={connectedByPlayerId.get(expandedSquad.room_player_id)}
          onClose={() => setExpandedSquadId(null)}
        />
      )}
    </div>
  );
}
