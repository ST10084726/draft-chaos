import { Link } from 'react-router-dom';
import { ArrowLeft, Vote, CreditCard, Trophy, HandMetal, Timer, Ban } from 'lucide-react';

const RULES = [
  { icon: Vote, title: 'Vote a category', body: 'Before each round, five categories drop. Everyone votes, the winner is what you draft from.' },
  { icon: CreditCard, title: 'You get $20', body: 'Virtual money only — no real payments, ever. Spend it across exactly five draft slots.' },
  { icon: HandMetal, title: 'Bid or Pass', body: 'One shared Live Pick. Bid to raise the price, or Pass. Leading bids cannot self-raise. Accepted bids reset the 30s clock.' },
  { icon: Timer, title: 'Two group skips', body: 'Each draft round has 2 shared skips for the table. If everyone passes on an item with no bid, the group skips it and uses one skip. You can always Pass on an item individually — that never uses a group skip. After both skips are gone, unanimous passes force a free allocation.' },
  { icon: Ban, title: 'Budget rules', body: 'You can\'t overspend or double-buy. You may spend your entire remaining balance — leftover cash is optional, not required.' },
  { icon: Trophy, title: 'The squad votes', body: 'Lineups are revealed, then everyone gets 30 seconds to vote for the best draft — including their own. Most votes wins. Money spent means nothing.' },
];

const SCORING = [
  { place: '1st', points: 100, cls: 'text-lime-300' },
  { place: '2nd', points: 60, cls: 'text-grape-300' },
  { place: '3rd', points: 30, cls: 'text-punch-300' },
  { place: 'Everyone else', points: 10, cls: 'text-white/60' },
];

export function HowToPlayPage() {
  return (
    <div className="mx-auto max-w-4xl px-4 py-12 animate-slide-up">
      <Link to="/" className="inline-flex items-center gap-2 text-sm text-white/50 hover:text-lime-300 transition-colors">
        <ArrowLeft className="h-4 w-4" /> Back home
      </Link>

      <h1 className="mt-6 font-display text-4xl sm:text-5xl uppercase leading-tight">
        How to <span className="text-lime-300">play</span>
      </h1>
      <p className="mt-3 text-lg text-white/60">
        Five picks. Twenty bucks. One room code. Here&apos;s everything you need to embarrass your friends.
      </p>

      <div className="mt-10 grid gap-3 sm:grid-cols-2">
        {RULES.map((r) => (
          <div key={r.title} className="glass rounded-2xl p-5 transition-all duration-300 hover:-translate-y-1 hover:border-lime-400/30">
            <r.icon className="h-6 w-6 text-lime-300" />
            <h2 className="mt-3 font-display text-sm uppercase">{r.title}</h2>
            <p className="mt-1.5 text-sm text-white/60 leading-relaxed">{r.body}</p>
          </div>
        ))}
      </div>

      <h2 className="mt-14 font-display text-2xl uppercase">Session scoring</h2>
      <div className="mt-5 space-y-2">
        {SCORING.map((s) => (
          <div key={s.place} className="glass flex items-center justify-between rounded-2xl px-5 py-4">
            <span className={`font-display uppercase text-sm ${s.cls}`}>{s.place}</span>
            <span className="font-display text-xl">{s.points} pts</span>
          </div>
        ))}
      </div>
      <p className="mt-3 text-sm text-white/45">
        Tied votes? Equal places, equal points. Play 3+ rounds and the session champion is crowned with a trophy and unbearable smugness.
      </p>

      <div className="mt-14 glass rounded-3xl p-6 border-lime-400/20">
        <h2 className="font-display text-lg uppercase text-lime-300">Pro tips</h2>
        <ul className="mt-3 space-y-2 text-sm text-white/65">
          <li>💸 $1 filler picks exist for a reason. Save the big notes for your anchor signing.</li>
          <li>🧠 The lobby doesn&apos;t see your picks until the reveal. Cook in silence.</li>
          <li>🤝 If your draft gets voted worst, own it. The meme awards are worth more than points.</li>
        </ul>
      </div>

      <div className="mt-10 text-center">
        <Link to="/create" className="btn-primary">🎮 Create a Room</Link>
      </div>
    </div>
  );
}
