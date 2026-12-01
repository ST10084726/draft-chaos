import { useMemo, useState } from 'react';
import { Loader2, Search, Sparkles } from 'lucide-react';
import { CATEGORY_GROUPS, CATEGORY_LIBRARY } from '@/data/categories';
import type { GameRound, Room } from '@/lib/gameTypes';

interface Props {
  room: Room;
  round: GameRound;
  isHost: boolean;
  busy: boolean;
  onPick: (slug: string) => Promise<void>;
  onWheel: () => Promise<void>;
}

const ACCENTS: Record<string, string> = {
  lime: 'border-lime-400/35 hover:border-lime-400/70',
  grape: 'border-grape-400/35 hover:border-grape-400/70',
  punch: 'border-punch-400/35 hover:border-punch-400/70',
};

export function HostCategoryStart({ room, isHost, busy, onPick, onWheel }: Props) {
  const [query, setQuery] = useState('');
  const [group, setGroup] = useState('All');

  const used = new Set(room.used_category_slugs ?? []);

  const filtered = useMemo(() => {
    const q = query.trim().toLowerCase();
    return CATEGORY_LIBRARY.filter((c) => {
      if (group !== 'All' && c.group !== group) return false;
      if (!q) return true;
      return c.name.toLowerCase().includes(q) || c.slug.includes(q);
    });
  }, [query, group]);

  if (!isHost) {
    return (
      <div className="glass rounded-3xl p-8 text-center">
        <Loader2 className="mx-auto h-7 w-7 animate-spin text-lime-300" />
        <p className="mt-4 font-display text-lg uppercase">Host is picking the category</p>
        <p className="mt-2 text-sm text-white/55">Choose Category or Spin the Wheel — hang tight.</p>
      </div>
    );
  }

  return (
    <div className="space-y-5">
      <div className="text-center">
        <p className="text-[10px] font-display uppercase tracking-[0.25em] text-white/40">Round start</p>
        <h2 className="mt-2 font-display text-3xl uppercase">Choose Category</h2>
        <p className="mx-auto mt-2 max-w-md text-sm text-white/55">
          Lock a category for the live auction, or spin the wheel for chaos.
        </p>
      </div>

      <div className="flex flex-col gap-3 sm:flex-row sm:items-center">
        <div className="relative flex-1">
          <Search className="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-white/35" />
          <input
            value={query}
            onChange={(e) => setQuery(e.target.value)}
            placeholder="Search categories"
            className="w-full rounded-2xl border border-white/10 bg-white/[0.04] py-3 pl-10 pr-4 text-sm outline-none focus:border-lime-400/50"
          />
        </div>
        <button
          type="button"
          className="btn-primary shrink-0"
          disabled={busy}
          onClick={() => void onWheel()}
        >
          <Sparkles className="h-4 w-4" />
          Spin Wheel
        </button>
      </div>

      <div className="flex flex-wrap gap-2">
        {['All', ...CATEGORY_GROUPS].map((g) => (
          <button
            key={g}
            type="button"
            onClick={() => setGroup(g)}
            className={`rounded-full border px-3 py-1 text-xs font-semibold ${
              group === g ? 'border-lime-400/50 bg-lime-400/15 text-lime-200' : 'border-white/10 text-white/50'
            }`}
          >
            {g}
          </button>
        ))}
      </div>

      <div className="grid gap-2 sm:grid-cols-2">
        {filtered.map((cat) => {
          const disabled = used.has(cat.slug) && room.no_repeat_categories;
          return (
            <button
              key={cat.slug}
              type="button"
              disabled={busy || disabled}
              onClick={() => void onPick(cat.slug)}
              className={`rounded-2xl border bg-white/[0.03] px-4 py-3 text-left transition ${
                ACCENTS[cat.accent] ?? ACCENTS.lime
              } disabled:cursor-not-allowed disabled:opacity-40`}
            >
              <p className="font-display text-sm uppercase">
                {cat.emoji} {cat.name}
              </p>
              <p className="mt-1 line-clamp-1 text-xs text-white/45">{cat.objective}</p>
              {disabled && <p className="mt-1 text-[10px] uppercase text-warning-400">Already used</p>}
            </button>
          );
        })}
      </div>
    </div>
  );
}
