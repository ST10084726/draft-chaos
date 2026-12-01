import { useEffect, useRef, useState } from 'react';
import { ItemImage } from '@/components/ItemImage';
import { useReducedMotion } from '@/lib/useReducedMotion';

interface PreviewItem {
  name: string;
  emoji: string;
  price: number;
  desc: string;
  label: string;
}

const PREVIEW_ITEMS: PreviewItem[] = [
  { name: 'Erling Haaland', emoji: '🤖', price: 10, desc: 'A goal machine programmed in Norway.', label: 'GENUINE CHEAT CODE' },
  { name: 'Bukayo Saka', emoji: '⭐', price: 8, desc: "Sunderland's worst nightmare. Arsenal's golden boy.", label: "ENGLAND'S OWN" },
  { name: 'Cole Palmer', emoji: '🥶', price: 7, desc: 'Cold Palmer. That is the tweet.', label: 'COLD BLOODED' },
  { name: 'Peter Crouch', emoji: '🦒', price: 3, desc: '6\'7" of pure Barclays poetry.', label: 'NOSTALGIA PICK' },
  { name: 'Jamie Vardy', emoji: '🦊', price: 5, desc: 'Fox in the box. Still cooking.', label: 'CLUTCH MERCHANT' },
  { name: 'Andi Weimann', emoji: '🧤', price: 2, desc: 'Championship energy on a Premier League budget.', label: 'SOLID VALUE' },
  { name: 'A Cone', emoji: '🔶', price: 1, desc: 'It has never lost a duel. Ever.', label: 'GENUINE VALUE' },
  { name: 'Water Bottle', emoji: '💧', price: 1, desc: 'Hydration is undefeated.', label: 'BUDGET BALLIN' },
  { name: 'Training Bib', emoji: '🦺', price: 1, desc: 'Looks the part in every photograph.', label: 'THIEF' },
  { name: 'Half-Time Orange', emoji: '🍊', price: 1, desc: 'Vitamin C and main-character energy.', label: 'BARGAIN' },
];

const SLOT_COUNT = 5;
const STARTING_BUDGET = 20;

export function DraftPreview() {
  const reduced = useReducedMotion();
  const [cardIndex, setCardIndex] = useState(0);
  const [slots, setSlots] = useState<(PreviewItem | null)[]>(Array(SLOT_COUNT).fill(null));
  const [budget, setBudget] = useState(STARTING_BUDGET);
  const [bought, setBought] = useState<string[]>([]);
  const [flying, setFlying] = useState(false);
  const [finished, setFinished] = useState(false);
  const timers = useRef<number[]>([]);
  const slotsRef = useRef(slots);
  const cardIndexRef = useRef(cardIndex);

  useEffect(() => {
    slotsRef.current = slots;
  }, [slots]);

  useEffect(() => {
    cardIndexRef.current = cardIndex;
  }, [cardIndex]);

  useEffect(() => () => timers.current.forEach(clearTimeout), []);

  const card = PREVIEW_ITEMS[cardIndex];
  const filledCount = slots.filter(Boolean).length;
  const remainingSlots = SLOT_COUNT - filledCount;
  const minNeededAfterBuy = Math.max(0, remainingSlots - 1);
  const canBuy =
    !finished &&
    !flying &&
    !!card &&
    !bought.includes(card.name) &&
    remainingSlots > 0 &&
    budget >= card.price &&
    budget - card.price >= minNeededAfterBuy;

  const advance = (nextSlots: (PreviewItem | null)[]) => {
    if (nextSlots.every(Boolean)) {
      setFinished(true);
      return;
    }
    const nextIndex = cardIndexRef.current + 1;
    if (nextIndex >= PREVIEW_ITEMS.length) {
      setFinished(true);
      return;
    }
    setCardIndex(nextIndex);
  };

  const buy = () => {
    if (!canBuy || !card) return;
    setFlying(true);
    const nextBudget = budget - card.price;
    const nextBought = [...bought, card.name];
    const nextSlots = [...slots];
    const emptyIndex = nextSlots.findIndex((v) => v === null);
    if (emptyIndex >= 0) nextSlots[emptyIndex] = card;

    setBudget(nextBudget);
    setBought(nextBought);
    setSlots(nextSlots);

    timers.current.push(
      window.setTimeout(() => {
        setFlying(false);
        advance(nextSlots);
      }, 450),
    );
  };

  const skip = () => {
    if (finished || flying) return;
    advance(slotsRef.current);
  };

  const reset = () => {
    timers.current.forEach(clearTimeout);
    timers.current = [];
    setCardIndex(0);
    setSlots(Array(SLOT_COUNT).fill(null));
    setBudget(STARTING_BUDGET);
    setBought([]);
    setFinished(false);
    setFlying(false);
  };

  return (
    <div className="glass-strong rounded-3xl p-5 sm:p-8 relative overflow-hidden">
      <div className="pointer-events-none absolute -top-24 -right-24 h-64 w-64 rounded-full bg-grape-500/20 blur-3xl" />
      <div className="pointer-events-none absolute -bottom-24 -left-24 h-64 w-64 rounded-full bg-punch-500/20 blur-3xl" />

      <div className="relative grid gap-6 lg:grid-cols-[1fr_1.2fr] items-center">
        <div>
          <div className="flex items-center justify-between mb-4">
            <span className="font-display text-xs uppercase tracking-wider text-white/50">Your Lineup</span>
            <span className="rounded-full bg-lime-400/15 px-3 py-1 font-display text-sm text-lime-300">
              ${budget} <span className="text-white/40 text-xs">left</span>
            </span>
          </div>
          <div className="space-y-2">
            {slots.map((s, i) => (
              <div
                key={i}
                className={`flex items-center gap-3 rounded-2xl border px-4 py-3 transition-all duration-300 ${
                  s
                    ? 'border-lime-400/40 bg-lime-400/10 animate-pop-in'
                    : 'border-dashed border-white/15 bg-white/[0.02]'
                }`}
              >
                {s ? (
                  <ItemImage name={s.name} emoji={s.emoji} size="sm" />
                ) : (
                  <span className="text-xl">❔</span>
                )}
                <div className="flex-1 min-w-0">
                  {s ? (
                    <span className="text-sm font-semibold truncate">{s.name}</span>
                  ) : (
                    <span className="text-sm text-white/30">Empty slot {i + 1}</span>
                  )}
                </div>
                {s && <span className="font-display text-sm text-lime-300">${s.price}</span>}
              </div>
            ))}
          </div>
        </div>

        <div className="flex flex-col items-center">
          {finished ? (
            <div className="text-center py-8 animate-pop-in">
              <div className="text-5xl mb-3">🎉</div>
              <p className="font-display text-xl uppercase text-lime-300">Draft complete!</p>
              <p className="mt-1 text-sm text-white/60">
                Spent ${STARTING_BUDGET - budget}. {filledCount}/{SLOT_COUNT} picks locked in.
              </p>
              <button onClick={reset} className="btn-secondary mt-5 text-xs">
                Run it back
              </button>
            </div>
          ) : (
            <>
              <div
                className={`w-full max-w-xs rounded-3xl border-2 border-white/10 bg-gradient-to-br from-charcoal-800 to-charcoal-900 p-5 transition-all duration-300 ${
                  flying ? (reduced ? 'opacity-0' : 'opacity-0 translate-y-8 scale-90') : 'animate-pop-in'
                }`}
              >
                <div className="flex items-center justify-between mb-3">
                  <span className="rounded-full bg-punch-500/20 px-2.5 py-1 text-[10px] font-display uppercase tracking-wider text-punch-300">
                    {card.label}
                  </span>
                  <span className="font-display text-2xl text-lime-300">${card.price}</span>
                </div>
                <div className="flex justify-center py-4">
                  <ItemImage name={card.name} emoji={card.emoji} size="lg" />
                </div>
                <h4 className="font-display text-center text-lg">{card.name}</h4>
                <p className="mt-1 text-center text-xs text-white/50">{card.desc}</p>
              </div>

              <div className="mt-5 flex gap-3 w-full max-w-xs">
                <button
                  onClick={skip}
                  disabled={flying}
                  className="btn-secondary flex-1 !px-8 !py-3 text-xs hover:!border-danger-500/60 disabled:opacity-40 disabled:pointer-events-none"
                >
                  Skip
                </button>
                <button
                  onClick={buy}
                  disabled={!canBuy}
                  className="btn-primary flex-1 !px-8 !py-3 text-xs disabled:opacity-40 disabled:pointer-events-none"
                >
                  Buy ${card.price}
                </button>
              </div>
              <div className="mt-3 flex gap-1.5 flex-wrap justify-center max-w-xs">
                {PREVIEW_ITEMS.map((_, i) => (
                  <span
                    key={i}
                    className={`h-1.5 rounded-full transition-all ${i === cardIndex ? 'w-6 bg-lime-400' : 'w-1.5 bg-white/20'}`}
                  />
                ))}
              </div>
            </>
          )}
        </div>
      </div>
    </div>
  );
}
