import { useEffect, useRef, useState, type PointerEvent as ReactPointerEvent } from 'react';
import { Check, Loader2, SkipForward, Wifi, WifiOff } from 'lucide-react';
import { CATEGORY_LIBRARY } from '@/data/categories';
import { CountdownBar } from '@/components/game/CountdownBar';
import { DraftCard } from '@/components/game/DraftCard';
import { MemeToast } from '@/components/game/MemeToast';
import { MuteButton } from '@/components/MuteButton';
import { GAME_REACTIONS } from '@/lib/reactions';
import { useDraftState } from '@/hooks/useDraftState';
import { useReducedMotion } from '@/lib/useReducedMotion';
import { mapRoomError } from '@/lib/gameTypes';
import type { GameRound, Room, RoomPlayer } from '@/lib/gameTypes';
import { decideSwipeAction } from '@/lib/draftGestures';
import { memeAfterBuy, memeAfterSkip } from '@/lib/memeReactions';
import { markSpeedDemon } from '@/lib/achievements';
import { playSfx, unlockAudio } from '@/lib/sfx';

interface Props {
  room: Room;
  round: GameRound;
  players: RoomPlayer[];
  me: RoomPlayer;
  onRoomRefresh: () => Promise<void>;
}

export function DraftBoard({ room, round, me, onRoomRefresh }: Props) {
  const reduced = useReducedMotion();
  const { state, loading, error, pending, buy, skip, react, refresh } = useDraftState(
    round.id,
    round.status === 'drafting' || room.status === 'drafting',
  );
  const [dragX, setDragX] = useState(0);
  const [dragging, setDragging] = useState(false);
  const [meme, setMeme] = useState<string | null>(null);
  const [flash, setFlash] = useState<'buy' | 'skip' | null>(null);
  const [cardKey, setCardKey] = useState(0);
  const pointerId = useRef<number | null>(null);
  const startX = useRef(0);
  const skipStreak = useRef(0);
  const draftStartedAt = useRef<number>(Date.now());
  const speedMarked = useRef(false);

  const cat = CATEGORY_LIBRARY.find((c) => c.slug === round.selected_category_slug);
  const draft = state?.me;
  const card = draft?.current_card ?? null;
  const done = draft?.draft_status === 'completed' || draft?.draft_status === 'timeout_completed';
  const slots = Array.from({ length: 5 }, (_, i) => draft?.picks.find((p) => p.slot_index === i) ?? null);

  useEffect(() => {
    draftStartedAt.current = Date.now();
    speedMarked.current = false;
  }, [round.id]);

  useEffect(() => {
    setCardKey((k) => k + 1);
  }, [card?.item_id, card?.name, card?.price]);

  useEffect(() => {
    if (!done || speedMarked.current) return;
    const elapsed = Date.now() - draftStartedAt.current;
    if (elapsed > 0 && elapsed < 25_000 && draft?.draft_status === 'completed') {
      markSpeedDemon(me.id);
      speedMarked.current = true;
    }
    playSfx('complete');
    setMeme(memeAfterBuy({
      price: 0,
      budgetAfter: draft?.budget_remaining ?? 0,
      picksAfter: 5,
      skipStreak: skipStreak.current,
      spentTotal: 20 - (draft?.budget_remaining ?? 0),
    }));
  }, [done, draft?.draft_status, draft?.budget_remaining, me.id]);

  const runBuy = async () => {
    if (pending || !draft?.can_buy || !card) return;
    unlockAudio();
    const price = card.price;
    const budgetAfter = (draft.budget_remaining ?? 0) - price;
    const picksAfter = (draft.picks_count ?? 0) + 1;
    const spentTotal = 20 - budgetAfter;
    setFlash('buy');
    playSfx('buy');
    skipStreak.current = 0;
    try {
      await buy();
      setMeme(memeAfterBuy({ price, budgetAfter, picksAfter, skipStreak: 0, spentTotal }));
      await onRoomRefresh();
    } catch {
      /* surfaced via error */
    } finally {
      window.setTimeout(() => setFlash(null), reduced ? 0 : 280);
    }
  };

  const runSkip = async () => {
    if (pending || !draft?.can_skip) return;
    unlockAudio();
    skipStreak.current += 1;
    setFlash('skip');
    playSfx('skip');
    try {
      await skip();
      setMeme(memeAfterSkip(skipStreak.current, draft.budget_remaining ?? 0));
      await onRoomRefresh();
    } catch {
      /* surfaced via error */
    } finally {
      window.setTimeout(() => setFlash(null), reduced ? 0 : 280);
    }
  };

  const onPointerDown = (e: ReactPointerEvent) => {
    if (pending || done || !card) return;
    pointerId.current = e.pointerId;
    startX.current = e.clientX;
    setDragging(true);
    (e.currentTarget as HTMLElement).setPointerCapture(e.pointerId);
  };

  const onPointerMove = (e: ReactPointerEvent) => {
    if (!dragging || pointerId.current !== e.pointerId) return;
    setDragX(e.clientX - startX.current);
  };

  const onPointerUp = async (e: ReactPointerEvent) => {
    if (pointerId.current !== e.pointerId) return;
    const dx = e.clientX - startX.current;
    setDragging(false);
    setDragX(0);
    pointerId.current = null;
    const decision = decideSwipeAction(dx);
    if (decision === 'buy') await runBuy();
    else if (decision === 'skip') await runSkip();
  };

  // Room moved to reveal — GamePhaseRouter takes over on next sync
  if (state?.round.status === 'reveal' || room.status === 'reveal') {
    return (
      <div className="mx-auto max-w-xl space-y-4 text-center animate-slide-up">
        <p className="font-display text-3xl uppercase text-lime-300">Drafts locked</p>
        <p className="text-white/60">Lineups incoming…</p>
        <button type="button" className="btn-secondary" onClick={() => void onRoomRefresh()}>
          Refresh room
        </button>
      </div>
    );
  }

  if (loading && !state) {
    return (
      <div className="py-16 text-center">
        <Loader2 className="mx-auto h-8 w-8 animate-spin text-lime-300" />
        <p className="mt-3 text-white/50">Dealing the shared deck…</p>
      </div>
    );
  }

  if (error === 'DRAFT_NOT_READY' || error === 'NO_CATEGORY_ITEMS') {
    const friendly = mapRoomError(error);
    return (
      <div className="glass rounded-3xl p-6 text-center space-y-3">
        <p className="font-display text-sm uppercase text-warning-400">{friendly.title}</p>
        <p className="text-sm text-white/60">{friendly.hint}</p>
        <p className="text-xs text-white/40">
          Apply `20261127140000_draft_gameplay.sql` and seed `category_items`, then refresh.
        </p>
        <button type="button" className="btn-secondary" onClick={() => void refresh()}>
          Retry
        </button>
      </div>
    );
  }

  const friendly = error ? mapRoomError(error) : null;
  const rotate = reduced ? 0 : dragX / 18;
  const buyHint = dragX > 40;
  const skipHint = dragX < -40;

  return (
    <div className="mx-auto w-full max-w-6xl space-y-4 overflow-x-hidden animate-slide-up">
      <MemeToast message={meme} />
      {/* Top: category + timer + budget (mobile-first) */}
      <div className="space-y-3 lg:hidden">
        <div className="flex items-start justify-between gap-3">
          <div className="min-w-0">
            <p className="font-display text-xs uppercase text-lime-300/80">Round {room.current_round}</p>
            <h2 className="font-display text-2xl uppercase leading-tight">
              {cat?.emoji ?? '💸'} {cat?.name ?? round.selected_category_slug}
            </h2>
            <p className="mt-1 text-sm text-white/55">{cat?.objective ?? 'Complete a five-item draft on $20.'}</p>
          </div>
          <div className="flex shrink-0 flex-col items-end gap-2">
            <MuteButton />
            <div className="rounded-2xl border border-lime-400/30 bg-lime-400/10 px-3 py-2 text-right">
              <p className="text-[10px] uppercase tracking-wide text-white/50">Budget</p>
              <p className="font-display text-2xl text-lime-300">${draft?.budget_remaining ?? 20}</p>
            </div>
          </div>
        </div>
        <CountdownBar endsAt={state?.round.phase_ends_at ?? round.phase_ends_at} label="Draft clock" />
        <DraftSlots slots={slots} compact />
      </div>

      <div className="grid gap-4 lg:grid-cols-[240px_minmax(0,1fr)_260px]">
        {/* Left: draft + budget (desktop) */}
        <aside className="hidden lg:flex flex-col gap-4">
          <div className="glass rounded-3xl p-4">
            <p className="font-display text-xs uppercase text-white/40">Category</p>
            <p className="mt-1 font-display text-xl uppercase">
              {cat?.emoji} {cat?.name ?? round.selected_category_slug}
            </p>
            <p className="mt-2 text-sm text-white/55 leading-relaxed">
              {cat?.objective ?? 'Lock five picks without going broke.'}
            </p>
          </div>
          <div className="glass rounded-3xl p-4">
            <div className="flex items-end justify-between">
              <div>
                <p className="text-[10px] uppercase tracking-wide text-white/45">Remaining</p>
                <p className="font-display text-4xl text-lime-300">${draft?.budget_remaining ?? 20}</p>
              </div>
              <p className="text-sm text-white/45">{draft?.picks_count ?? 0}/5</p>
            </div>
            <div className="mt-3">
              <CountdownBar endsAt={state?.round.phase_ends_at ?? round.phase_ends_at} label="Shared deadline" />
            </div>
          </div>
          <DraftSlots slots={slots} />
        </aside>

        {/* Centre: card */}
        <section className="relative min-w-0">
          {friendly && (
            <div className="mb-3 rounded-2xl border border-danger-500/40 bg-danger-500/10 p-3">
              <p className="font-display text-xs uppercase text-danger-400">{friendly.title}</p>
              <p className="mt-1 text-sm text-white/60">{friendly.hint}</p>
            </div>
          )}

          {done ? (
            <WaitingPanel
              title={draft?.draft_title ?? 'Draft locked'}
              slots={slots}
              opponents={state?.opponents ?? []}
              meId={me.id}
            />
          ) : (
            <>
              <div
                className="relative mx-auto max-w-md touch-pan-y select-none"
                data-testid="draft-card-stack"
                onPointerDown={onPointerDown}
                onPointerMove={onPointerMove}
                onPointerUp={(e) => void onPointerUp(e)}
                onPointerCancel={() => {
                  setDragging(false);
                  setDragX(0);
                  pointerId.current = null;
                }}
              >
                {!reduced && (
                  <>
                    <div
                      aria-hidden
                      className="pointer-events-none absolute inset-x-4 top-3 h-full rounded-[2rem] border border-white/10 bg-white/[0.03]"
                      style={{ transform: 'scale(0.94) translateY(10px)' }}
                    />
                    <div
                      aria-hidden
                      className="pointer-events-none absolute inset-x-2 top-1.5 h-full rounded-[2rem] border border-white/10 bg-white/[0.05]"
                      style={{ transform: 'scale(0.97) translateY(5px)' }}
                    />
                  </>
                )}
                <div
                  className="relative z-10"
                  style={{
                    transform: `translateX(${dragX}px) rotate(${rotate}deg)`,
                    transition: dragging || reduced ? 'none' : 'transform 180ms ease',
                    opacity: pending ? 0.7 : 1,
                  }}
                >
                  {card ? (
                    <DraftCard
                      key={cardKey}
                      card={card}
                      categoryEmoji={cat?.emoji}
                      categoryName={cat?.name}
                      categorySlug={round.selected_category_slug}
                      buyHint={buyHint}
                      skipHint={skipHint}
                      flash={flash}
                      entering={!reduced}
                    />
                  ) : (
                    <div className="glass-strong rounded-[1.75rem] py-16 text-center text-white/50">
                      No card — finishing up…
                    </div>
                  )}

                  {pending && (
                    <div className="absolute inset-0 z-30 flex items-center justify-center rounded-[1.75rem] bg-charcoal-950/50 backdrop-blur-sm">
                      <Loader2 className="h-8 w-8 animate-spin text-lime-300" />
                    </div>
                  )}
                </div>
                <div className="mt-3 flex items-center justify-center gap-3">
                  <p className="text-center text-xs text-white/40">
                    Swipe right to buy · swipe left to skip
                  </p>
                  <span className="hidden lg:inline-flex">
                    <MuteButton />
                  </span>
                </div>
              </div>

              <div className="sticky bottom-3 z-20 mt-4 flex gap-3 pb-[env(safe-area-inset-bottom)] lg:static lg:mt-5 lg:pb-0">
                <button
                  type="button"
                  className="btn-secondary touch-target flex-1 border-danger-400/30 disabled:opacity-40"
                  disabled={pending || !draft?.can_skip}
                  onClick={() => void runSkip()}
                >
                  <SkipForward className="h-4 w-4" /> Skip
                </button>
                <button
                  type="button"
                  className="btn-primary touch-target flex-1 disabled:opacity-40"
                  disabled={pending || !draft?.can_buy}
                  onClick={() => void runBuy()}
                >
                  <Check className="h-4 w-4" /> Buy
                </button>
              </div>
              {draft && !draft.can_buy && draft.buy_block_reason && card && (
                <p className="mt-2 text-center text-xs text-warning-400/90">
                  Buy blocked: {draft.buy_block_reason.replace(/_/g, ' ').toLowerCase()}
                </p>
              )}
            </>
          )}
        </section>

        {/* Right: opponents + reactions */}
        <aside className="space-y-4">
          <div className="glass rounded-3xl p-4">
            <p className="font-display text-xs uppercase text-white/40">Opponent progress</p>
            <ul className="mt-3 space-y-2">
              {(state?.opponents ?? []).map((op) => (
                <li
                  key={op.room_player_id}
                  className="flex items-center justify-between gap-2 rounded-2xl bg-white/[0.03] px-3 py-2"
                >
                  <div className="flex min-w-0 items-center gap-2">
                    <span className="text-lg">{op.avatar}</span>
                    <div className="min-w-0">
                      <p className="truncate text-sm font-semibold">
                        {op.display_name}
                        {op.is_self ? ' (you)' : ''}
                      </p>
                      <p className="text-[11px] text-white/45">
                        {op.draft_status === 'drafting'
                          ? `${op.picks_count}/5 cooking`
                          : op.draft_status === 'timeout_completed'
                            ? 'Timeout fill'
                            : 'Locked in'}
                      </p>
                    </div>
                  </div>
                  <div className="flex items-center gap-2">
                    <div className="flex gap-0.5">
                      {Array.from({ length: 5 }).map((_, i) => (
                        <span
                          key={i}
                          className={`h-2 w-2 rounded-full ${
                            i < op.picks_count ? 'bg-lime-400' : 'bg-white/15'
                          }`}
                        />
                      ))}
                    </div>
                    {op.is_connected ? (
                      <Wifi className="h-3.5 w-3.5 text-lime-300" />
                    ) : (
                      <WifiOff className="h-3.5 w-3.5 text-white/35" />
                    )}
                  </div>
                </li>
              ))}
            </ul>
          </div>

          <div className="glass rounded-3xl p-4">
            <p className="font-display text-xs uppercase text-white/40">Reaction feed</p>
            <div className="mt-2 flex flex-wrap gap-1.5">
              {GAME_REACTIONS.map((r) => (
                <button
                  key={r.id}
                  type="button"
                  className="rounded-xl border border-white/10 bg-white/5 px-2.5 py-1.5 text-sm transition hover:border-lime-400/40 hover:bg-lime-400/10"
                  onClick={() => void react(r.id)}
                  title={r.label}
                >
                  {r.emoji}
                </button>
              ))}
            </div>
            <ul className="mt-3 max-h-48 space-y-2 overflow-y-auto pr-1">
              {(state?.reactions ?? []).map((r) => (
                <li key={r.id} className="text-sm text-white/70">
                  <span className="mr-1">{r.avatar}</span>
                  <span className="font-semibold text-white/90">{r.display_name}</span>
                  <span className="text-white/40"> · </span>
                  {r.message ?? r.reaction_key}
                </li>
              ))}
              {(state?.reactions?.length ?? 0) === 0 && (
                <li className="text-xs text-white/40">No reactions yet. Be unhinged first.</li>
              )}
            </ul>
          </div>
        </aside>
      </div>
    </div>
  );
}

function DraftSlots({
  slots,
  compact,
}: {
  slots: Array<{ item_name: string; price_paid: number } | null>;
  compact?: boolean;
}) {
  return (
    <div className={`grid grid-cols-5 gap-2 ${compact ? '' : ''}`}>
      {slots.map((slot, i) => (
        <div
          key={i}
          className={`flex flex-col items-center justify-center rounded-2xl border border-dashed border-white/15 bg-white/[0.03] ${
            compact ? 'min-h-[3.25rem] px-1 py-2' : 'min-h-[5.5rem] p-2'
          }`}
        >
          {slot ? (
            <>
              <p className={`text-center font-semibold leading-tight ${compact ? 'text-[10px]' : 'text-xs'}`}>
                {slot.item_name}
              </p>
              <p className="mt-1 text-[10px] text-lime-300">
                {slot.price_paid === 0 ? 'FREE' : `$${slot.price_paid}`}
              </p>
            </>
          ) : (
            <span className="text-white/25">{compact ? i + 1 : `Slot ${i + 1}`}</span>
          )}
        </div>
      ))}
    </div>
  );
}

function WaitingPanel({
  title,
  slots,
  opponents,
  meId,
}: {
  title: string;
  slots: Array<{ item_name: string; price_paid: number } | null>;
  opponents: Array<{
    room_player_id: string;
    display_name: string;
    picks_count: number;
    draft_status: string;
    is_self: boolean;
  }>;
  meId: string;
}) {
  const waiting = opponents.filter((o) => o.draft_status === 'drafting' && o.room_player_id !== meId);
  return (
    <div className="glass-strong mx-auto max-w-md rounded-[2rem] p-6 text-center">
      <p className="font-display text-xs uppercase text-lime-300">Draft complete</p>
      <h3 className="mt-2 font-display text-3xl uppercase">{title}</h3>
      <p className="mt-2 text-sm text-white/55">
        {waiting.length
          ? `Waiting on ${waiting.map((w) => w.display_name).join(', ')} — picks stay hidden.`
          : 'Squad locked. Advancing to reveal…'}
      </p>
      <div className="mt-5">
        <DraftSlots slots={slots} />
      </div>
      <div className="mt-4 inline-flex items-center gap-2 text-xs text-white/45">
        <Loader2 className="h-3.5 w-3.5 animate-spin" />
        Cook in silence
      </div>
    </div>
  );
}
