import { useMemo } from 'react';
import { Link } from 'react-router-dom';
import { HERO_MESSAGES, pickOne } from '@/lib/reactions';
import { CATEGORY_LIBRARY } from '@/data/categories';
import { DraftPreview } from '@/components/DraftPreview';
import { useReducedMotion } from '@/lib/useReducedMotion';

const STEPS = [
  {
    n: '01',
    emoji: '🗳️',
    title: 'Vote the Category',
    body: 'Five categories drop. You and the squad vote on which one you\'re drafting from. Democracy is cooking — barely.',
  },
  {
    n: '02',
    emoji: '💸',
    title: 'Draft With $20',
    body: 'Cards flip one by one. Buy or skip. Five slots, one twenty, zero refunds. Skipped a legend? That\'s on you.',
  },
  {
    n: '03',
    emoji: '🏆',
    title: 'Friends Decide',
    body: 'Lineups get revealed, everyone votes for the best draft. Win the aura, lose the friendship. Win-win.',
  },
];

const FEATURES = [
  { emoji: '🎭', title: 'Anonymous entry', body: 'No sign-ups, no emails. Pick a name, pick a vibe, draft.' },
  { emoji: '🌍', title: 'Play anywhere', body: 'Phone, laptop, your mate\'s cracked tablet. One code, everyone\'s in.' },
  { emoji: '🔥', title: 'Live brainrot', body: 'Reactions flying, aura ratings, meme awards. Chaos included at no extra cost.' },
  { emoji: '🇿🇦', title: 'Local flavour', body: 'PSL legends, kotas, South African snacks. For the culture.' },
];

const ACCENTS = {
  lime: { bg: 'from-lime-400/20 to-transparent', text: 'text-lime-300', border: 'hover:border-lime-400/40' },
  grape: { bg: 'from-grape-500/20 to-transparent', text: 'text-grape-300', border: 'hover:border-grape-400/40' },
  punch: { bg: 'from-punch-500/20 to-transparent', text: 'text-punch-300', border: 'hover:border-punch-400/40' },
} as const;

export function HomePage() {
  const reduced = useReducedMotion();
  const message = useMemo(() => pickOne(HERO_MESSAGES), []);
  const categoryCount = CATEGORY_LIBRARY.length;
  const itemCount = useMemo(
    () => CATEGORY_LIBRARY.reduce((sum, cat) => sum + cat.items.length, 0),
    [],
  );

  return (
    <div className="animate-slide-up">
      {/* Hero */}
      <section className="relative mx-auto max-w-6xl overflow-hidden px-4 pt-14 pb-16 sm:pt-20 text-center">
        <div className={`pointer-events-none absolute top-10 left-1/2 -translate-x-1/2 h-72 w-[min(42rem,100%)] rounded-full bg-grape-500/15 blur-3xl ${reduced ? '' : 'animate-float-slower'}`} />

        <div className="relative inline-flex items-center gap-2 rounded-full glass px-4 py-1.5 text-xs font-semibold text-white/70 mb-6">
          <span className="h-2 w-2 rounded-full bg-lime-400 animate-pulse" />
          Free to play · No sign-up · 2–10 players
        </div>

        <h1 className="relative font-display uppercase leading-[0.95] text-[clamp(2.6rem,9vw,6.5rem)]">
          <span className="block text-white">$20. Five Picks.</span>
          <span className="block animated-gradient bg-clip-text text-transparent animate-gradient-shift">
            Zero Brain Cells.
          </span>
        </h1>

        <p className="relative mx-auto mt-6 max-w-2xl text-lg sm:text-xl text-white/60 leading-relaxed">
          Draft your dream lineup, question your life choices and let your friends decide who cooked.
        </p>

        <div className="relative mt-6 flex items-center justify-center min-h-8">
          <p key={message} className="animate-pop-in font-display text-sm sm:text-base uppercase tracking-wide text-punch-300">
            {message}
          </p>
        </div>

        <div className="relative mt-8 flex flex-col sm:flex-row items-center justify-center gap-3">
          <Link to="/solo" className="btn-primary w-full sm:w-auto text-base animate-pulse-glow">
            🧠 Play Solo
          </Link>
          <Link to="/create" className="btn-secondary w-full sm:w-auto text-base">
            🎮 Create a Room
          </Link>
          <Link to="/join" className="btn-secondary w-full sm:w-auto text-base">
            🚪 Join a Room
          </Link>
        </div>
        <div className="relative mt-3">
          <Link to="/how-to-play" className="text-sm font-semibold text-white/50 underline-offset-4 hover:text-lime-300 hover:underline">
            How to Play
          </Link>
        </div>

        {/* Draft preview */}
        <div className="relative mt-14">
          <div className="mb-4 flex items-center justify-center gap-3">
            <span className="h-px w-10 bg-gradient-to-r from-transparent to-lime-400/60" />
            <span className="font-display text-xs uppercase tracking-[0.25em] text-white/50">Try it live</span>
            <span className="h-px w-10 bg-gradient-to-l from-transparent to-lime-400/60" />
          </div>
          <DraftPreview />
        </div>
      </section>

      {/* How it works */}
      <section className="mx-auto max-w-6xl px-4 py-16">
        <h2 className="text-center font-display text-3xl sm:text-4xl uppercase">
          How it <span className="text-lime-300">works</span>
        </h2>
        <div className="mt-10 grid gap-4 md:grid-cols-3">
          {STEPS.map((step) => (
            <div key={step.n} className="glass rounded-3xl p-6 transition-all duration-300 hover:-translate-y-1 hover:border-lime-400/30">
              <div className="flex items-center justify-between">
                <span className="text-3xl">{step.emoji}</span>
                <span className="font-display text-4xl text-white/10">{step.n}</span>
              </div>
              <h3 className="mt-4 font-display text-lg uppercase text-lime-300">{step.title}</h3>
              <p className="mt-2 text-sm text-white/60 leading-relaxed">{step.body}</p>
            </div>
          ))}
        </div>
      </section>

      {/* Categories */}
      <section className="mx-auto max-w-6xl px-4 py-16">
        <div className="flex flex-col sm:flex-row sm:items-end justify-between gap-3">
          <div>
            <h2 className="font-display text-3xl sm:text-4xl uppercase">
              Pick your <span className="text-grape-300">poison</span>
            </h2>
            <p className="mt-2 text-white/60">Football, anime, brainrot, kotas. Something for every group chat.</p>
          </div>
          <span className="chip">{categoryCount} categories · {itemCount.toLocaleString()} items</span>
        </div>
        <div className="mt-8 grid grid-cols-2 gap-3 sm:grid-cols-3 lg:grid-cols-4">
          {CATEGORY_LIBRARY.slice(0, 12).map((cat) => {
            const accent = ACCENTS[cat.accent];
            return (
              <Link
                key={cat.slug}
                to="/create"
                className={`glass rounded-2xl p-4 transition-all duration-300 hover:-translate-y-1 hover:shadow-lg ${accent.border} group`}
              >
                <div className={`flex h-11 w-11 items-center justify-center rounded-xl bg-gradient-to-br ${accent.bg} text-2xl transition-transform duration-300 group-hover:scale-110 ${reduced ? '' : 'group-hover:rotate-6'}`}>
                  {cat.emoji}
                </div>
                <h3 className={`mt-3 font-display text-sm uppercase leading-tight ${accent.text}`}>{cat.name}</h3>
                <p className="mt-1.5 text-xs text-white/45 leading-relaxed line-clamp-2">{cat.description}</p>
              </Link>
            );
          })}
        </div>
      </section>

      {/* Why section */}
      <section className="mx-auto max-w-6xl px-4 py-16">
        <div className="grid gap-3 sm:grid-cols-2">
          {FEATURES.map((f) => (
            <div key={f.title} className="glass rounded-2xl p-5 flex gap-4 items-start transition-all duration-300 hover:border-grape-400/30">
              <span className="text-2xl">{f.emoji}</span>
              <div>
                <h3 className="font-display text-sm uppercase">{f.title}</h3>
                <p className="mt-1 text-sm text-white/55">{f.body}</p>
              </div>
            </div>
          ))}
        </div>
      </section>

      {/* CTA */}
      <section className="mx-auto max-w-6xl px-4 pb-24">
        <div className="relative overflow-hidden rounded-3xl animated-gradient animate-gradient-shift p-[1px]">
          <div className="rounded-3xl bg-charcoal-900/95 px-6 py-14 text-center backdrop-blur-xl">
            <h2 className="font-display text-3xl sm:text-5xl uppercase leading-tight">
              Your group chat<br />needs this energy
            </h2>
            <p className="mx-auto mt-4 max-w-lg text-white/60">
              One room code. Five picks each. A lifetime of &quot;remember when Sipho drafted a cone&quot;.
            </p>
            <Link to="/create" className="btn-primary mt-8 text-base">
              🎮 Create a Room
            </Link>
          </div>
        </div>
      </section>
    </div>
  );
}
