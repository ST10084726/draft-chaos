import { Link } from 'react-router-dom';

export function HomePage() {
  return (
    <div className="mx-auto flex min-h-[calc(100dvh-4rem)] max-w-lg flex-col justify-center px-4 py-10 animate-slide-up">
      <div className="text-center">
        <p className="font-display text-[clamp(2.5rem,9vw,3.75rem)] uppercase leading-none tracking-tight">
          Draft Chaos
        </p>
        <p className="mt-3 font-display text-lg uppercase tracking-wide text-lime-300">
          Pick. Bid. Dominate.
        </p>
        <p className="mx-auto mt-4 max-w-sm text-sm text-white/55">
          Invite friends. One shared auction. Five picks. $20.
        </p>
      </div>

      <div className="mt-10 flex flex-col gap-3">
        <Link to="/create" className="btn-primary w-full">
          Create Game
        </Link>
        <Link to="/join" className="btn-secondary w-full">
          Join Game
        </Link>
        <Link to="/solo" className="btn-secondary w-full">
          Play Solo
        </Link>
      </div>

      <details className="mt-10 border-t border-white/10 pt-4 text-left">
        <summary className="cursor-pointer font-display text-xs uppercase tracking-wide text-white/45">
          How to Play
        </summary>
        <ol className="mt-3 list-decimal space-y-2 pl-5 text-sm text-white/55">
          <li>Create a room and share the code.</li>
          <li>Host picks Random, Choose, or Wheel — then Start.</li>
          <li>Bid or Pass on one shared item at a time.</li>
          <li>Vote for the best lineup.</li>
        </ol>
      </details>
    </div>
  );
}
