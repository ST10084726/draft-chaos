import { useEffect, useMemo, useState } from 'react';
import type { PostDraftState } from '@/lib/gameTypes';
import { ItemImage } from '@/components/ItemImage';
import { CountdownBar } from '@/components/game/CountdownBar';
import { Check, Loader2 } from 'lucide-react';
import { VOTING_MESSAGES, pickOne } from '@/lib/reactions';
import { playSfx } from '@/lib/sfx';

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
  const [selectedId, setSelectedId] = useState<string | null>(voting.my_vote_target_id);
  const [confirmFlash, setConfirmFlash] = useState(false);

  useEffect(() => {
    setSelectedId(voting.my_vote_target_id);
  }, [voting.my_vote_target_id]);

  const playerCount = lineups.length;
  const gridClass =
    playerCount <= 2
      ? 'grid-cols-1 sm:grid-cols-2'
      : playerCount <= 4
        ? 'grid-cols-1 sm:grid-cols-2'
        : 'grid-cols-1 sm:grid-cols-2 xl:grid-cols-3';

  const submitted = Boolean(voting.my_vote_target_id);
  const selectionDirty = selectedId != null && selectedId !== voting.my_vote_target_id;
  const canConfirm = Boolean(selectedId) && (!submitted || selectionDirty) && !busy;

  // Single source of truth: configured window from server phase timestamps.
  const voteWindowSec = useMemo(() => {
    const ends = voting.phase_ends_at ? new Date(voting.phase_ends_at).getTime() : NaN;
    const started = state.round?.phase_started_at
      ? new Date(state.round.phase_started_at).getTime()
      : NaN;
    if (Number.isFinite(ends) && Number.isFinite(started) && ends > started) {
      return Math.max(1, Math.round((ends - started) / 1000));
    }
    return 30;
  }, [voting.phase_ends_at, state.round?.phase_started_at]);

  const confirm = () => {
    if (!selectedId || !canConfirm) return;
    playSfx('click');
    setConfirmFlash(true);
    onVote(selectedId);
    window.setTimeout(() => setConfirmFlash(false), 900);
  };

  return (
    <div className="mx-auto max-w-6xl space-y-4 animate-slide-up">
      <div className="text-center">
        <p className="font-display text-3xl uppercase tracking-wide text-[#B9F52C] sm:text-4xl">
          Final Showdown
        </p>
        <p className="mt-2 text-sm text-white/60">{vibe}</p>
        <p className="mt-1 text-xs text-white/40">
          {voteWindowSec}s window · countdown below · one vote · self-vote allowed · totals stay secret
          {category ? ` · ${category.emoji} ${category.name}` : ''}
        </p>
      </div>

      <CountdownBar endsAt={voting.phase_ends_at} label="Voting ends in" />

      <div className="rounded-2xl border border-white/10 bg-[#141414] px-4 py-3 text-center text-sm text-white/70">
        <span className="font-display text-[#B9F52C] tabular-nums">
          {voting.votes_cast}/{voting.eligible_voters}
        </span>{' '}
        players have voted
        {submitted ? (
          <span className="text-white/50"> · vote submitted — you can change it before close</span>
        ) : (
          <span className="text-white/50"> · pick a squad, then confirm</span>
        )}
      </div>

      <div className={`grid gap-3 ${gridClass}`}>
        {lineups.map((lineup) => {
          const selected = selectedId === lineup.room_player_id;
          const isMine = lineup.is_self;
          const spent = lineup.money_spent ?? lineup.picks.reduce((s, p) => s + p.price_paid, 0);
          const remaining = lineup.budget_remaining ?? Math.max(0, 20 - spent);
          return (
            <button
              key={lineup.room_player_id}
              type="button"
              disabled={busy}
              onClick={() => {
                playSfx('click');
                setSelectedId(lineup.room_player_id);
              }}
              className={`rounded-2xl border p-3 text-left transition ${
                selected
                  ? 'border-[#B9F52C]/70 bg-[#B9F52C]/10 ring-1 ring-[#B9F52C]/40'
                  : 'border-white/10 bg-[#171717] hover:border-white/25'
              }`}
            >
              <div className="flex items-center gap-2">
                <span className="flex h-10 w-10 items-center justify-center rounded-xl border border-white/10 bg-[#101010] text-xl">
                  {lineup.avatar}
                </span>
                <div className="min-w-0 flex-1">
                  <p className="truncate font-display text-sm uppercase text-white">
                    {lineup.display_name}
                    {isMine ? <span className="ml-1 text-[10px] text-[#B9F52C]">· you</span> : null}
                  </p>
                  <p className="truncate text-[11px] text-white/45">{lineup.draft_title}</p>
                </div>
                {selected ? (
                  <span className="inline-flex items-center gap-1 rounded-full border border-[#B9F52C]/40 px-2 py-0.5 text-[10px] text-[#B9F52C]">
                    <Check className="h-3 w-3" /> Selected
                  </span>
                ) : null}
              </div>

              <div className="mt-2 grid grid-cols-5 gap-1.5">
                {lineup.picks.map((pick) => (
                  <div
                    key={pick.slot_index}
                    className="flex flex-col items-center gap-0.5 rounded-lg border border-white/10 bg-[#0f0f0f] p-1"
                  >
                    <ItemImage
                      name={pick.item_name}
                      imageUrl={pick.image_url}
                      imageVerified={pick.image_verified}
                      imageReviewStatus={pick.image_review_status}
                      categorySlug={category?.slug}
                      size="sm"
                    />
                    <p className="line-clamp-2 w-full text-center text-[9px] leading-tight text-white/65">
                      {pick.item_name}
                    </p>
                    <p className="text-[9px] text-[#B9F52C]">
                      {pick.price_paid === 0 ? 'FREE' : `$${pick.price_paid}`}
                    </p>
                  </div>
                ))}
              </div>

              <div className="mt-2 flex justify-between text-[10px] text-white/45">
                <span>Spent ${spent}</span>
                <span>${remaining} left</span>
              </div>
            </button>
          );
        })}
      </div>

      <div className="sticky bottom-3 z-10 space-y-2 rounded-2xl border border-white/10 bg-[#121212]/95 p-3 backdrop-blur">
        {submitted && !selectionDirty ? (
          <p className="text-center text-sm text-[#B9F52C]">
            {confirmFlash ? 'Vote submitted' : 'Vote submitted — waiting for other players'}
          </p>
        ) : null}
        <button
          type="button"
          className="btn-primary w-full"
          disabled={!canConfirm}
          onClick={confirm}
        >
          {busy ? <Loader2 className="h-4 w-4 animate-spin" /> : null}
          {submitted && selectionDirty ? 'Change Vote' : 'Confirm Vote'}
        </button>
        {isHost ? (
          <button type="button" className="btn-secondary w-full" disabled={busy} onClick={onFinalize}>
            Close voting early
          </button>
        ) : null}
      </div>
    </div>
  );
}
