import { Link } from 'react-router-dom';
import { useReducedMotion } from '@/lib/useReducedMotion';

const STEPS = [
  {
    n: '01',
    title: 'Pick a category',
    body: 'Host locks a category or spins the wheel. Then the floor opens.',
  },
  {
    n: '02',
    title: 'Bid live',
    body: 'One shared auction. $20 budget, five slots, +$1 bids, 10-second clocks.',
  },
  {
    n: '03',
    title: 'Vote the winner',
    body: 'Lineups reveal. Friends vote. Aura rankings settle the room.',
  },
];

export function HomePage() {
  const reduced = useReducedMotion();

  return (
    <div className="animate-slide-up">
      <section className="relative mx-auto max-w-5xl overflow-hidden px-4 pb-20 pt-16 text-center sm:pt-24">
        <div
          className={`pointer-events-none absolute left-1/2 top-8 h-80 w-[min(36rem,100%)] -translate-x-1/2 rounded-full bg-[radial-gradient(circle,_rgba(184,240,42,0.12),_transparent_70%)] ${
            reduced ? '' : 'animate-float-slower'
          }`}
        />
        <div
          className="pointer-events-none absolute inset-0 opacity-[0.035]"
          style={{
            backgroundImage:
              'linear-gradient(rgba(255,255,255,.5) 1px, transparent 1px), linear-gradient(90deg, rgba(255,255,255,.5) 1px, transparent 1px)',
            backgroundSize: '48px 48px',
          }}
        />

        <p className="relative font-display text-[clamp(2.8rem,10vw,5.5rem)] uppercase leading-[0.9] tracking-tight text-white">
          Draft Chaos
        </p>
        <h1 className="relative mt-4 font-display text-[clamp(1.4rem,4vw,2.2rem)] uppercase tracking-wide text-lime-300">
          Pick. Bid. Dominate.
        </h1>
        <p className="relative mx-auto mt-5 max-w-lg text-base text-white/60 sm:text-lg">
          Shared live auctions with friends. Five picks, twenty bucks, zero mercy.
        </p>

        <div className="relative mt-10 flex flex-col items-center justify-center gap-3 sm:flex-row">
          <Link to="/create" className="btn-primary w-full sm:w-auto">
            Create Room
          </Link>
          <Link to="/join" className="btn-secondary w-full sm:w-auto">
            Join Room
          </Link>
          <Link to="/solo" className="btn-secondary w-full sm:w-auto">
            Solo Practice
          </Link>
        </div>
      </section>

      <section className="mx-auto max-w-5xl px-4 pb-24">
        <h2 className="text-center font-display text-2xl uppercase text-white/90">How to play</h2>
        <div className="mt-8 grid gap-6 md:grid-cols-3">
          {STEPS.map((step) => (
            <div key={step.n} className="border-t border-white/15 pt-4 text-left">
              <p className="font-display text-xs uppercase tracking-[0.2em] text-lime-300/80">{step.n}</p>
              <h3 className="mt-2 font-display text-lg uppercase">{step.title}</h3>
              <p className="mt-2 text-sm leading-relaxed text-white/55">{step.body}</p>
            </div>
          ))}
        </div>
        <p className="mt-10 text-center text-sm text-white/40">
          <Link to="/how-to-play" className="underline-offset-4 hover:text-lime-300 hover:underline">
            Full rules
          </Link>
        </p>
      </section>
    </div>
  );
}
