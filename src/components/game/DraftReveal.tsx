import type { PostDraftState } from '@/lib/gameTypes';
import { ItemImage } from '@/components/ItemImage';
import { CountdownBar } from '@/components/game/CountdownBar';
import { Loader2 } from 'lucide-react';

interface Props {
  state: PostDraftState;
  isHost: boolean;
  busy: boolean;
  onBeginVoting: () => void;
}

export function DraftReveal({ state, isHost, busy, onBeginVoting }: Props) {
  const { category, lineups, round } = state;

  return (
    <div className="mx-auto max-w-3xl space-y-5 animate-slide-up">
      <div className="text-center">
        <p className="font-display text-3xl uppercase text-lime-300 sm:text-4xl">Draft Reveal</p>
        <p className="mt-2 text-sm text-white/60">
          {category ? (
            <>
              <span className="mr-1">{category.emoji}</span>
              {category.name} — {category.objective}
            </>
          ) : (
            'Squad lineups unlocked. Judge quietly… then vote — including your own.'
          )}
        </p>
      </div>

      <CountdownBar endsAt={round?.phase_ends_at} label="Voting starts in" />

      <div className="space-y-4">
        {lineups.map((lineup, index) => (
          <article
            key={lineup.room_player_id}
            className="glass-strong rounded-3xl p-4 sm:p-5 animate-slide-up"
            style={{ animationDelay: `${index * 120}ms` }}
          >
            <div className="flex items-start gap-3">
              <span className="flex h-12 w-12 items-center justify-center rounded-2xl border border-white/10 bg-charcoal-850 text-2xl">
                {lineup.avatar}
              </span>
              <div className="min-w-0 flex-1">
                <div className="flex flex-wrap items-center gap-2">
                  <h3 className="truncate font-display text-lg uppercase">{lineup.display_name}</h3>
                  {lineup.is_self && <span className="chip text-lime-300">You</span>}
                </div>
                <p className="mt-1 text-sm font-semibold text-grape-300">{lineup.draft_title}</p>
                <p className="mt-1 text-xs text-white/50">
                  Spent ${lineup.money_spent} · ${lineup.budget_remaining} left
                </p>
              </div>
            </div>

            <ul className="mt-4 grid grid-cols-1 gap-2 sm:grid-cols-5">
              {lineup.picks.map((pick) => (
                <li
                  key={`${lineup.room_player_id}-${pick.slot_index}`}
                  className="flex items-center gap-2 rounded-2xl border border-white/10 bg-white/[0.03] p-2 sm:flex-col sm:items-stretch sm:text-center"
                >
                  <ItemImage name={pick.item_name} imageUrl={pick.image_url} size="sm" className="sm:mx-auto" />
                  <div className="min-w-0 flex-1">
                    <p className="truncate text-sm font-semibold">{pick.item_name}</p>
                    <p className="text-xs text-lime-300">
                      {pick.price_paid === 0 ? 'FREE' : `$${pick.price_paid}`}
                    </p>
                  </div>
                </li>
              ))}
            </ul>
          </article>
        ))}
      </div>

      <div className="flex flex-col gap-2 sm:flex-row sm:justify-center">
        {isHost ? (
          <button type="button" className="btn-primary" disabled={busy} onClick={onBeginVoting}>
            {busy ? <Loader2 className="h-4 w-4 animate-spin" /> : null}
            Start voting
          </button>
        ) : (
          <p className="text-center text-sm text-white/50">Waiting for host to open voting…</p>
        )}
      </div>
    </div>
  );
}
