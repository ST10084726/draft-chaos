import { Link } from 'react-router-dom';
import { ArrowLeft } from 'lucide-react';

interface PlaceholderProps {
  title: string;
  emoji: string;
  blurb: string;
}

export function PlaceholderPage({ title, emoji, blurb }: PlaceholderProps) {
  return (
    <div className="mx-auto max-w-2xl px-4 py-24 text-center animate-slide-up">
      <Link to="/" className="inline-flex items-center gap-2 text-sm text-white/50 hover:text-lime-300 transition-colors">
        <ArrowLeft className="h-4 w-4" /> Back home
      </Link>
      <div className="mt-10 text-6xl animate-float-slow inline-block">{emoji}</div>
      <h1 className="mt-4 font-display text-3xl uppercase">{title}</h1>
      <p className="mt-3 text-white/60">{blurb}</p>
      <div className="mt-6 inline-flex items-center gap-2 rounded-full bg-lime-400/10 px-4 py-1.5 text-xs font-semibold text-lime-300">
        <span className="h-2 w-2 rounded-full bg-lime-400 animate-pulse" />
        Coming in the next build phase
      </div>
    </div>
  );
}
