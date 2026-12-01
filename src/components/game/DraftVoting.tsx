import type { PostDraftState } from '@/lib/gameTypes';
import { ItemImage } from '@/components/ItemImage';
import { CountdownBar } from '@/components/game/CountdownBar';
import { Loader2 } from 'lucide-react';
import { VOTING_MESSAGES, pickOne } from '@/lib/reactions';
import { useMemo } from 'react';

interface Props {
  state: PostDraftState;
  isHost: boolean;
  busy: boolean;
  onVote: (targetId: string) => void;
  onFinalize: () => void;
}

export function DraftVoting({ state, isHost, busy, onVote, onFinalize }: Props) {
  const vibe = useMemo(() => pickOne(VOTING_MESSAGES), []);
  const { lineups, voting, category } = state;
  const others = lineups.filter((l) => !l.is_self);

  return (
    <div className="mx-auto max-w-3xl space-y-5 animate-slide-up">
      <div className="text-center">
        <p className="font-display text-3xl uppercase text-grape-300 sm:text-4xl">Best Draft Vote</p>
        <p className="mt-2 text-sm text-white/60">{vibe}</p>
        <p className="mt-1 text-xs text-white/40">
          One vote. No self-votes. Totals stay hidden until the clock dies.
          {category ? ` · ${category.emoji} ${category.name}` : ''}
        </p>
      </div>

      <CountdownBar endsAt={voting.phase_ends_at} label="Voting ends in" />

      <div className="glass rounded-2xl px-4 py-3 text-center text-sm text-white/70">
        <span className="font-display text-lime-300 tabular-nums">
          {voting.votes_cast}/{voting.eligible_voters}
        </span>{' '}
        players have voted
        {voting.my_vote_target_id ? ' · your vote is locked (changeable)' : ' · you have not voted'}
      </div>

      <div className="space-y-3">
        {others.map((lineup) => {
          const selected = voting.my_vote_target_id === lineup.room_player_id;
          return (
            <button
              key={lineup.room_player_id}
              type="button"
              disabled={busy}
              onClick={() => onVote(lineup.room_player_id)}
              className={`w-full rounded-3xl border p-4 text-left transition ${
                selected
                  ? 'border-lime-400/60 bg-lime-400/10 shadow-[0_0_24px_rgba(184,240,42,0.2)]'
                  : 'border-white/10 bg-white/[0.03] hover:border-grape-400/40'
              }`}
            >
              <div className="flex items-center gap-3">
                <span className="flex h-11 w-11 items-center justify-center rounded-xl border border-white/10 bg-charcoal-850 text-2xl">
                  {lineup.avatar}
                </span>
                <div className="min-w-0 flex-1">
                  <p className="font-display uppercase">{lineup.display_name}</p>
                  <p className="text-xs text-grape-300">{lineup.draft_title}</p>
                </div>
                <span className={`chip ${selected ? 'text-lime-300' : ''}`}>
                  {selected ? 'Your vote' : 'Vote'}
                </span>
              </div>
              <div className="mt-3 flex gap-2 overflow-x-auto pb-1">
                {lineup.picks.map((pick) => (
                  <div
                    key={pick.slot_index}
                    className="flex min-w-[88px] flex-col items-center gap-1 rounded-xl border border-white/10 bg-charcoal-900/60 p-2"
                  >
                    <ItemImage name={pick.item_name} imageUrl={pick.image_url} size="sm" />
                    <p className="line-clamp-2 text-center text-[10px] text-white/70">{pick.item_name}</p>
                    <p className="text-[10px] text-lime-300">${pick.price_paid}</p>
                  </div>
                ))}
              </div>
            </button>
          );
        })}
      </div>

      {isHost && (
        <button type="button" className="btn-secondary w-full" disabled={busy} onClick={onFinalize}>
          {busy ? <Loader2 className="h-4 w-4 animate-spin" /> : null}
          Close voting early
        </button>
      )}
    </div>
  );
}
