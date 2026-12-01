import { useEffect, useMemo, useRef } from 'react';
import { CATEGORY_LIBRARY } from '@/data/categories';
import type { GameRound, Room } from '@/lib/gameTypes';
import { CountdownBar } from '@/components/game/CountdownBar';
import { playSfx } from '@/lib/sfx';

interface Props {
  room: Room;
  round: GameRound;
  isHost: boolean;
  busy: boolean;
  onBeginDraft: () => Promise<void>;
}

export function CategoryReveal({ room, round, isHost, busy, onBeginDraft }: Props) {
  const cat = useMemo(
    () => CATEGORY_LIBRARY.find((c) => c.slug === round.selected_category_slug),
    [round.selected_category_slug],
  );
  const beganForReveal = useRef<string | null>(null);
  const beginRef = useRef(onBeginDraft);
  beginRef.current = onBeginDraft;

  useEffect(() => {
    playSfx('reveal');
  }, [round.selected_category_slug]);

  useEffect(() => {
    if (!isHost || !round.reveal_ends_at) return;
    if (beganForReveal.current === round.reveal_ends_at) return;
    const endsAt = round.reveal_ends_at;
    const ms = new Date(endsAt).getTime() - Date.now();
    const id = window.setTimeout(() => {
      if (beganForReveal.current === endsAt) return;
      beganForReveal.current = endsAt;
      void beginRef.current();
    }, Math.max(500, ms + 50));
    return () => clearTimeout(id);
  }, [isHost, round.reveal_ends_at]);

  return (
    <div className="mx-auto max-w-2xl space-y-6 text-center animate-pop-in">
      <p className="text-xs font-display uppercase tracking-[0.25em] text-white/40">Category locked</p>
      <div className="text-6xl">{cat?.emoji ?? '🎲'}</div>
      <h2 className="font-display text-4xl uppercase text-lime-300">{cat?.name ?? round.selected_category_slug}</h2>
      {round.was_mystery_slice && (
        <p className="font-display text-sm uppercase text-punch-300">Mystery Slice betrayal complete</p>
      )}
      <p className="text-white/60">{cat?.objective ?? 'Draft your five picks.'}</p>
      <div className="grid grid-cols-2 gap-3 text-sm">
        <div className="glass rounded-2xl p-4">
          <p className="text-white/45">Budget</p>
          <p className="mt-1 font-display text-2xl text-lime-300">$20</p>
        </div>
        <div className="glass rounded-2xl p-4">
          <p className="text-white/45">Picks</p>
          <p className="mt-1 font-display text-2xl text-grape-300">5</p>
        </div>
      </div>
      <CountdownBar endsAt={round.reveal_ends_at} label="Drafting begins in" />
      <p className="text-xs text-white/35">Round {room.current_round} · Get ready to cook</p>
      {isHost && (
        <button type="button" className="btn-secondary" disabled={busy} onClick={() => void onBeginDraft()}>
          Skip countdown
        </button>
      )}
    </div>
  );
}
