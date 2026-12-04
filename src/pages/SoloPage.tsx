import { useEffect, useMemo, useRef, useState, type PointerEvent as ReactPointerEvent } from 'react';
import { Link } from 'react-router-dom';
import { Check, Home, Loader2, RotateCcw, Share2, Shuffle, SkipForward, Dices } from 'lucide-react';
import { PassShields } from '@/components/game/PassShields';
import { PROTECTED_PASSES_START } from '@/lib/protectedPasses';
import { CATEGORY_GROUPS, CATEGORY_LIBRARY, categoryMatchesQuery, type CategoryDef } from '@/data/categories';
import { DraftCard } from '@/components/game/DraftCard';
import { CountdownBar } from '@/components/game/CountdownBar';
import { MemeToast } from '@/components/game/MemeToast';
import { AchievementBadges } from '@/components/game/AchievementBadges';
import { MuteButton } from '@/components/MuteButton';
import { SoloWheel } from '@/components/solo/SoloWheel';
import { decideSwipeAction } from '@/lib/draftGestures';
import { useReducedMotion } from '@/lib/useReducedMotion';
import { memeAfterBuy, memeAfterSkip } from '@/lib/memeReactions';
import { playSfx, unlockAudio } from '@/lib/sfx';
import { saveMuted } from '@/lib/mute';
import {
  DEFAULT_SOLO_PREFS,
  loadSoloPrefs,
  saveSoloPrefs,
  type SoloPrefs,
} from '@/lib/soloPrefs';
import {
  categoryBySlug,
  randomCategory,
  soloAutofill,
  soloBuy,
  soloCanBuy,
  soloCanSkip,
  soloCurrentCard,
  soloSkip,
  buildSoloDeckFromPlayable,
  startSoloDraft,
  type SoloDraftState,
  SOLO_BUDGET,
  SOLO_PROTECTED_PASSES,
} from '@/lib/soloDraft';
import { fetchCategoryImageMap } from '@/lib/catalogImages';
import { fetchCategoryPlayableDeck } from '@/lib/catalogPlayableApi';
import { soloDraftAchievements, soloFeedbackLine } from '@/lib/soloAchievements';
import { shareSoloDraft } from '@/lib/shareSoloDraft';

type Phase = 'setup' | 'wheel' | 'draft' | 'results';

export function SoloPage() {
  const reduced = useReducedMotion();
  const [prefs, setPrefs] = useState<SoloPrefs>(() =>
    typeof window === 'undefined' ? DEFAULT_SOLO_PREFS : loadSoloPrefs(),
  );
  const [phase, setPhase] = useState<Phase>('setup');
  const [group, setGroup] = useState<string>('All');
  const [query, setQuery] = useState('');
  const [selectedSlug, setSelectedSlug] = useState<string | null>(null);
  const [draft, setDraft] = useState<SoloDraftState | null>(null);
  const [endsAt, setEndsAt] = useState<string | null>(null);
  const [meme, setMeme] = useState<string | null>(null);
  const [flash, setFlash] = useState<'buy' | 'skip' | null>(null);
  const [dragX, setDragX] = useState(0);
  const [dragging, setDragging] = useState(false);
  const [sharing, setSharing] = useState(false);
  const [shareNote, setShareNote] = useState<string | null>(null);
  const [wheelCats, setWheelCats] = useState<CategoryDef[]>(() => shufflePreview(CATEGORY_LIBRARY));
  const pointerId = useRef<number | null>(null);
  const startX = useRef(0);
  const skipStreak = useRef(0);

  const category = selectedSlug ? categoryBySlug(selectedSlug) : null;
  const card = draft ? soloCurrentCard(draft) : null;
  const buyCheck = draft ? soloCanBuy(draft) : { ok: false };
  const skipCheck = draft ? soloCanSkip(draft) : { ok: false };
  const achievements = useMemo(() => (draft?.completed ? soloDraftAchievements(draft) : []), [draft]);
  const feedback = draft?.completed ? soloFeedbackLine(draft) : '';

  const filtered = useMemo(() => {
    return CATEGORY_LIBRARY.filter((c) => {
      if (group !== 'All' && c.group !== group) return false;
      return categoryMatchesQuery(c, query);
    });
  }, [group, query]);

  useEffect(() => {
    saveSoloPrefs(prefs);
    saveMuted(!prefs.soundEnabled);
  }, [prefs]);

  useEffect(() => {
    if (phase !== 'draft' || !draft || !endsAt || draft.completed) return;
    const ms = new Date(endsAt).getTime() - Date.now();
    const id = window.setTimeout(() => {
      setDraft((prev) => (prev && !prev.completed ? soloAutofill(prev, true) : prev));
      playSfx('complete');
      setPhase('results');
    }, Math.max(0, ms) + 40);
    return () => clearTimeout(id);
  }, [phase, endsAt, draft?.completed, draft]);

  useEffect(() => {
    if (draft?.completed && phase === 'draft') {
      setPhase('results');
      playSfx('complete');
    }
  }, [draft?.completed, phase]);

  const updatePrefs = (patch: Partial<SoloPrefs>) => setPrefs((p) => ({ ...p, ...patch }));

  const beginDraft = (cat: CategoryDef) => {
    unlockAudio();
    playSfx('click');
    setSelectedSlug(cat.slug);
    skipStreak.current = 0;
    setPhase('draft');
    setEndsAt(
      prefs.timerEnabled
        ? new Date(Date.now() + prefs.timerSeconds * 1000).toISOString()
        : null,
    );
    void (async () => {
      const seed = `${cat.slug}-${Date.now()}`;
      try {
        const dbDeck = await fetchCategoryPlayableDeck(cat.slug);
        if (dbDeck) {
          setDraft({
            ...startSoloDraft(cat.slug),
            categorySlug: cat.slug,
            deck: buildSoloDeckFromPlayable(dbDeck, seed),
          });
          return;
        }
      } catch {
        /* fall back to bundled category */
      }
      const next = startSoloDraft(cat.slug);
      setDraft(next);
      try {
        const imageMap = await fetchCategoryImageMap(cat.slug);
        setDraft((prev) => {
          if (!prev || prev.categorySlug !== cat.slug || prev.index > 0 || prev.picks.length > 0) {
            return prev;
          }
          return {
            ...prev,
            deck: prev.deck.map((card) => ({
              ...card,
              image_url: imageMap.get(card.name) ?? card.image_url ?? null,
            })),
          };
        });
      } catch {
        /* keep registry/neutral fallbacks via ItemImage */
      }
    })();
  };

  const startFromMethod = () => {
    unlockAudio();
    playSfx('click');
    if (prefs.categoryMethod === 'random') {
      beginDraft(randomCategory());
      return;
    }
    if (prefs.categoryMethod === 'wheel') {
      setSelectedSlug(null);
      setWheelCats(shufflePreview(CATEGORY_LIBRARY));
      setPhase('wheel');
      return;
    }
    if (selectedSlug) {
      const cat = categoryBySlug(selectedSlug);
      if (cat) beginDraft(cat);
    }
  };

  const runBuy = () => {
    if (!draft || draft.completed || !buyCheck.ok || !card) return;
    unlockAudio();
    playSfx('buy');
    setFlash('buy');
    skipStreak.current = 0;
    const price = card.price;
    setDraft((prev) => {
      if (!prev) return prev;
      const next = soloBuy(prev);
      setMeme(
        memeAfterBuy({
          price,
          budgetAfter: next.budget,
          picksAfter: next.picks.length,
          skipStreak: 0,
          spentTotal: SOLO_BUDGET - next.budget,
        }),
      );
      return next;
    });
    window.setTimeout(() => setFlash(null), reduced ? 0 : 280);
  };

  const runSkip = () => {
    if (!draft || draft.completed || !skipCheck.ok) return;
    unlockAudio();
    playSfx('skip');
    setFlash('skip');
    skipStreak.current += 1;
    setDraft((prev) => {
      if (!prev) return prev;
      const next = soloSkip(prev);
      setMeme(memeAfterSkip(skipStreak.current, next.budget));
      return next;
    });
    window.setTimeout(() => setFlash(null), reduced ? 0 : 280);
  };

  const onPointerDown = (e: ReactPointerEvent) => {
    if (!card || draft?.completed) return;
    pointerId.current = e.pointerId;
    startX.current = e.clientX;
    setDragging(true);
    (e.currentTarget as HTMLElement).setPointerCapture(e.pointerId);
  };

  const onPointerMove = (e: ReactPointerEvent) => {
    if (!dragging || pointerId.current !== e.pointerId) return;
    setDragX(e.clientX - startX.current);
  };

  const onPointerUp = (e: ReactPointerEvent) => {
    if (pointerId.current !== e.pointerId) return;
    const dx = e.clientX - startX.current;
    setDragging(false);
    setDragX(0);
    pointerId.current = null;
    const decision = decideSwipeAction(dx);
    if (decision === 'buy') runBuy();
    else if (decision === 'skip') runSkip();
  };

  const replaySame = () => {
    if (!category) return;
    beginDraft(category);
  };

  const changeCategory = () => {
    setPhase('setup');
    setDraft(null);
    setEndsAt(null);
    setShareNote(null);
  };

  const onShare = async () => {
    if (!draft || !category) return;
    setSharing(true);
    setShareNote(null);
    playSfx('click');
    try {
      const mode = await shareSoloDraft({
        state: draft,
        category,
        achievements,
        feedback,
      });
      setShareNote(mode === 'shared' ? 'Shared.' : 'Downloaded draft card.');
    } catch {
      setShareNote('Could not share — try again.');
    } finally {
      setSharing(false);
    }
  };

  const rotate = reduced ? 0 : dragX / 18;
  const buyHint = dragX > 40;
  const skipHint = dragX < -40;
  const spent = draft ? SOLO_BUDGET - draft.budget : 0;

  return (
    <div className="mx-auto max-w-3xl px-4 py-8 animate-slide-up">
      <MemeToast message={meme} />

      <div className="flex flex-wrap items-start justify-between gap-3">
        <div>
          <p className="text-[10px] font-display uppercase tracking-[0.25em] text-white/40">Solo Practice</p>
          <h1 className="font-display text-3xl uppercase sm:text-4xl">
            Buy / Skip <span className="text-lime-300">training</span>
          </h1>
          <p className="mt-2 text-sm text-white/55">
            Local buy/skip draft. Same $20 energy — no lobby required.
          </p>
        </div>
        <MuteButton />
      </div>

      {phase === 'setup' && (
        <div className="mt-8 space-y-6">
          <section className="rounded-3xl border border-white/10 bg-white/[0.03] p-4 sm:p-5">
            <h2 className="font-display text-xs uppercase text-white/50">Settings</h2>
            <div className="mt-4 grid gap-4 sm:grid-cols-2">
              <label className="flex items-center justify-between gap-3 rounded-2xl border border-white/10 bg-white/[0.03] px-3 py-3 text-sm">
                <span>Timer</span>
                <input
                  type="checkbox"
                  checked={prefs.timerEnabled}
                  onChange={(e) => updatePrefs({ timerEnabled: e.target.checked })}
                  className="h-5 w-5 accent-lime-400"
                />
              </label>
              <label className="flex flex-col gap-1 text-sm">
                <span className="text-white/50">Timer duration</span>
                <select
                  className="rounded-2xl border border-white/10 bg-charcoal-900 px-3 py-2.5"
                  value={prefs.timerSeconds}
                  disabled={!prefs.timerEnabled}
                  onChange={(e) => updatePrefs({ timerSeconds: Number(e.target.value) as SoloPrefs['timerSeconds'] })}
                >
                  <option value={30}>30s</option>
                  <option value={60}>60s</option>
                  <option value={90}>90s</option>
                  <option value={120}>120s</option>
                </select>
              </label>
              <label className="flex flex-col gap-1 text-sm">
                <span className="text-white/50">Brainrot intensity</span>
                <select
                  className="rounded-2xl border border-white/10 bg-charcoal-900 px-3 py-2.5"
                  value={prefs.brainrot}
                  onChange={(e) => updatePrefs({ brainrot: e.target.value as SoloPrefs['brainrot'] })}
                >
                  <option value="mild">Mild</option>
                  <option value="cooked">Cooked</option>
                  <option value="unhinged">Unhinged</option>
                </select>
              </label>
              <label className="flex items-center justify-between gap-3 rounded-2xl border border-white/10 bg-white/[0.03] px-3 py-3 text-sm">
                <span>Sound effects</span>
                <input
                  type="checkbox"
                  checked={prefs.soundEnabled}
                  onChange={(e) => updatePrefs({ soundEnabled: e.target.checked })}
                  className="h-5 w-5 accent-lime-400"
                />
              </label>
              <label className="flex flex-col gap-1 text-sm sm:col-span-2">
                <span className="text-white/50">Category selection</span>
                <select
                  className="rounded-2xl border border-white/10 bg-charcoal-900 px-3 py-2.5"
                  value={prefs.categoryMethod}
                  onChange={(e) => updatePrefs({ categoryMethod: e.target.value as SoloPrefs['categoryMethod'] })}
                >
                  <option value="pick">Pick a category</option>
                  <option value="random">Random category</option>
                  <option value="wheel">Wheel of Brainrot</option>
                </select>
              </label>
            </div>
          </section>

          {prefs.categoryMethod === 'pick' && (
            <section className="space-y-3">
              <div className="flex flex-wrap gap-2">
                <button
                  type="button"
                  className={`chip ${group === 'All' ? 'border-lime-400/40 text-lime-300' : ''}`}
                  onClick={() => setGroup('All')}
                >
                  All
                </button>
                {CATEGORY_GROUPS.map((g) => (
                  <button
                    key={g}
                    type="button"
                    className={`chip ${group === g ? 'border-lime-400/40 text-lime-300' : ''}`}
                    onClick={() => setGroup(g)}
                  >
                    {g}
                  </button>
                ))}
              </div>
              <input
                type="search"
                placeholder="Search categories"
                value={query}
                onChange={(e) => setQuery(e.target.value)}
                className="w-full rounded-2xl border border-white/10 bg-charcoal-900 px-4 py-3 text-sm"
              />
              <div className="grid max-h-[28rem] grid-cols-1 gap-2 overflow-y-auto sm:grid-cols-2">
                {filtered.map((cat) => (
                  <button
                    key={cat.slug}
                    type="button"
                    onClick={() => {
                      playSfx('click');
                      setSelectedSlug(cat.slug);
                    }}
                    className={`rounded-2xl border p-3 text-left transition ${
                      selectedSlug === cat.slug
                        ? 'border-lime-400/50 bg-lime-400/10'
                        : 'border-white/10 bg-white/[0.03] hover:border-grape-400/30'
                    }`}
                  >
                    <span className="text-xl">{cat.emoji}</span>
                    <p className="mt-1 font-display text-sm uppercase">{cat.name}</p>
                    <p className="mt-1 line-clamp-2 text-xs text-white/45">{cat.objective}</p>
                  </button>
                ))}
              </div>
            </section>
          )}

          <div className="flex flex-col gap-2 sm:flex-row">
            <button
              type="button"
              className="btn-primary touch-target flex-1"
              disabled={prefs.categoryMethod === 'pick' && !selectedSlug}
              onClick={startFromMethod}
            >
              {prefs.categoryMethod === 'wheel' && <Dices className="h-4 w-4" />}
              {prefs.categoryMethod === 'random' && <Shuffle className="h-4 w-4" />}
              Start $20 draft
            </button>
            <Link to="/" className="btn-secondary touch-target flex-1 text-center">
              <Home className="mr-2 inline h-4 w-4" /> Home
            </Link>
          </div>
        </div>
      )}

      {phase === 'wheel' && (
        <div className="mt-8 space-y-5">
          <SoloWheel categories={wheelCats} onLanded={(cat) => beginDraft(cat)} />
          <button type="button" className="btn-secondary touch-target w-full" onClick={changeCategory}>
            Back to setup
          </button>
        </div>
      )}

      {phase === 'draft' && draft && category && (
        <div className="mt-6 space-y-4">
          <div className="flex items-start justify-between gap-3">
            <div className="min-w-0">
              <p className="font-display text-xs uppercase text-white/45">Solo draft</p>
              <h2 className="font-display text-2xl uppercase">
                {category.emoji} {category.name}
              </h2>
              <p className="mt-1 text-sm text-white/55">{category.objective}</p>
            </div>
            <div className="rounded-2xl border border-lime-400/30 bg-lime-400/10 px-3 py-2 text-right">
              <p className="text-[10px] uppercase text-white/50">Budget</p>
              <p className="font-display text-2xl text-lime-300">${draft.budget}</p>
              <PassShields remaining={draft.protectedPasses ?? SOLO_PROTECTED_PASSES} />
              <p className="text-[10px] text-white/40">{draft.picks.length}/5</p>
            </div>
          </div>

          {endsAt && <CountdownBar endsAt={endsAt} label="Practice clock" />}

          <div className="grid grid-cols-5 gap-2">
            {Array.from({ length: 5 }, (_, i) => {
              const pick = draft.picks.find((p) => p.slot_index === i);
              return (
                <div
                  key={i}
                  className="flex min-h-[3.5rem] flex-col items-center justify-center rounded-2xl border border-dashed border-white/15 bg-white/[0.03] px-1 py-2"
                >
                  {pick ? (
                    <>
                      <p className="line-clamp-2 text-center text-[10px] font-semibold">{pick.item_name}</p>
                      <p className="text-[10px] text-lime-300">
                        {pick.price_paid === 0 ? 'FREE' : `$${pick.price_paid}`}
                      </p>
                    </>
                  ) : (
                    <span className="text-white/25">{i + 1}</span>
                  )}
                </div>
              );
            })}
          </div>

          {!draft.completed && (
            <>
              <div
                className="relative mx-auto max-w-md touch-pan-y select-none"
                onPointerDown={onPointerDown}
                onPointerMove={onPointerMove}
                onPointerUp={onPointerUp}
                onPointerCancel={() => {
                  setDragging(false);
                  setDragX(0);
                  pointerId.current = null;
                }}
                style={{
                  transform: `translateX(${dragX}px) rotate(${rotate}deg)`,
                  transition: dragging || reduced ? 'none' : 'transform 180ms ease',
                }}
              >
                {card ? (
                  <DraftCard
                    card={{
                      name: card.name,
                      price: card.price,
                      description: card.description,
                      meme_tag: card.meme_tag,
                      image_url: card.image_url,
                      family: card.family,
                    }}
                    categoryEmoji={category.emoji}
                    categoryName={category.name}
                    categorySlug={category.slug}
                    buyHint={buyHint}
                    skipHint={skipHint}
                    flash={flash}
                    entering={!reduced}
                  />
                ) : (
                  <div className="glass-strong rounded-[1.75rem] py-16 text-center text-white/50">
                    Deck empty — autofilling…
                    <button
                      type="button"
                      className="btn-secondary mt-4"
                      onClick={() => setDraft((d) => (d ? soloAutofill(d, false) : d))}
                    >
                      Finish draft
                    </button>
                  </div>
                )}
              </div>

              <p className="text-center text-xs text-white/40">Swipe right to buy · left to skip</p>

              <div className="sticky bottom-3 z-20 flex gap-3 pb-[env(safe-area-inset-bottom)]">
                <button
                  type="button"
                  className="btn-secondary touch-target flex-1 border-danger-400/30 disabled:opacity-40"
                  disabled={!skipCheck.ok}
                  onClick={runSkip}
                >
                  <SkipForward className="h-4 w-4" /> PASS (
                  {draft.protectedPasses ?? SOLO_PROTECTED_PASSES}/{PROTECTED_PASSES_START})
                </button>
                <button
                  type="button"
                  className="btn-primary touch-target flex-1 disabled:opacity-40"
                  disabled={!buyCheck.ok}
                  onClick={runBuy}
                >
                  <Check className="h-4 w-4" /> Buy
                </button>
              </div>
              {(draft.protectedPasses ?? SOLO_PROTECTED_PASSES) <= 0 && card && (
                <p className="text-center text-xs text-[#FBBF24]">
                  No protection remaining. Passing may force this item into your squad for free.
                </p>
              )}
              {!buyCheck.ok && buyCheck.reason && card && (
                <p className="text-center text-xs text-warning-400/90">
                  Buy blocked: {buyCheck.reason.replace(/_/g, ' ').toLowerCase()}
                </p>
              )}
            </>
          )}
        </div>
      )}

      {phase === 'results' && draft && category && (
        <div className="mt-8 space-y-5">
          <div className="text-center">
            <p className="font-display text-xs uppercase text-grape-300">Draft locked</p>
            <h2 className="mt-2 font-display text-3xl uppercase text-lime-300 sm:text-4xl">
              {draft.draftTitle}
            </h2>
            <p className="mt-2 font-display text-sm uppercase text-punch-300">{feedback}</p>
            <p className="mt-2 text-sm text-white/55">
              {category.emoji} {category.name} · Spent ${spent} · ${draft.budget} left
            </p>
          </div>

          <article className="glass-strong rounded-3xl p-5">
            <h3 className="font-display text-xs uppercase text-white/45">Your five</h3>
            <ul className="mt-3 space-y-2">
              {draft.picks.map((pick) => (
                <li
                  key={pick.key}
                  className="flex items-center justify-between gap-3 rounded-2xl border border-white/10 bg-white/[0.03] px-3 py-2.5"
                >
                  <div className="min-w-0">
                    <p className="truncate font-semibold">{pick.item_name}</p>
                    <p className="text-[11px] text-white/40">
                      {pick.is_auto_filled ? 'Auto-filled' : 'Manual'} · {pick.meme_tag}
                    </p>
                  </div>
                  <span className="font-display text-lime-300">
                    {pick.price_paid === 0 ? 'FREE' : `$${pick.price_paid}`}
                  </span>
                </li>
              ))}
            </ul>
          </article>

          <AchievementBadges achievements={achievements} title="Practice aura" />

          <p className="text-center text-xs text-white/40">
            Achievements are cosmetic vibes — not AI ratings or fake friend votes.
          </p>

          <div className="grid gap-2 sm:grid-cols-2">
            <button type="button" className="btn-secondary touch-target" disabled={sharing} onClick={() => void onShare()}>
              {sharing ? <Loader2 className="h-4 w-4 animate-spin" /> : <Share2 className="h-4 w-4" />}
              Share results
            </button>
            <button type="button" className="btn-primary touch-target" onClick={replaySame}>
              <RotateCcw className="h-4 w-4" /> Play again
            </button>
            <button type="button" className="btn-secondary touch-target" onClick={changeCategory}>
              Change category
            </button>
            <Link to="/" className="btn-secondary touch-target text-center">
              <Home className="mr-2 inline h-4 w-4" /> Return home
            </Link>
          </div>
          {shareNote && <p className="text-center text-xs text-white/50">{shareNote}</p>}
        </div>
      )}
    </div>
  );
}

function shufflePreview(cats: CategoryDef[]): CategoryDef[] {
  const copy = [...cats];
  for (let i = copy.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1));
    [copy[i], copy[j]] = [copy[j], copy[i]];
  }
  return copy.slice(0, 8);
}
