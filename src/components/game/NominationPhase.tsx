import { useMemo, useState } from 'react';
import { CATEGORY_GROUPS, CATEGORY_LIBRARY } from '@/data/categories';
import type { CategoryNomination, Room, RoomPlayer } from '@/lib/gameTypes';
import { CountdownBar } from '@/components/game/CountdownBar';
import { Search } from 'lucide-react';

interface Props {
  room: Room;
  players: RoomPlayer[];
  me: RoomPlayer;
  nominations: CategoryNomination[];
  endsAt: string | null;
  isHost: boolean;
  busy: boolean;
  onNominate: (slug: string) => Promise<void>;
  onClose: () => Promise<void>;
}

const ACCENTS: Record<string, string> = {
  lime: 'from-lime-400/25 to-transparent border-lime-400/30',
  grape: 'from-grape-500/25 to-transparent border-grape-400/30',
  punch: 'from-punch-500/25 to-transparent border-punch-400/30',
};

export function NominationPhase({
  room,
  players,
  me,
  nominations,
  endsAt,
  isHost,
  busy,
  onNominate,
  onClose,
}: Props) {
  const [query, setQuery] = useState('');
  const [group, setGroup] = useState<string>('All');

  const myNom = nominations.find((n) => n.room_player_id === me.id)?.category_slug;

  const counts = useMemo(() => {
    const map = new Map<string, number>();
    for (const n of nominations) {
      map.set(n.category_slug, (map.get(n.category_slug) ?? 0) + 1);
    }
    return map;
  }, [nominations]);

  const nominatorsBySlug = useMemo(() => {
    const map = new Map<string, RoomPlayer[]>();
    for (const n of nominations) {
      const player = players.find((p) => p.id === n.room_player_id);
      if (!player) continue;
      const list = map.get(n.category_slug) ?? [];
      list.push(player);
      map.set(n.category_slug, list);
    }
    return map;
  }, [nominations, players]);

  const categories = useMemo(() => {
    const used = new Set(room.used_category_slugs ?? []);
    return CATEGORY_LIBRARY.filter((c) => {
      if (room.no_repeat_categories !== false && used.has(c.slug)) return false;
      if (group !== 'All' && c.group !== group) return false;
      if (!query.trim()) return true;
      const q = query.toLowerCase();
      return c.name.toLowerCase().includes(q) || c.group.toLowerCase().includes(q) || c.description.toLowerCase().includes(q);
    });
  }, [group, query, room.no_repeat_categories, room.used_category_slugs]);

  return (
    <div className="space-y-5 animate-slide-up">
      <div className="flex flex-col gap-3 sm:flex-row sm:items-end sm:justify-between">
        <div>
          <p className="text-xs font-display uppercase tracking-[0.2em] text-white/40">Round {room.current_round}</p>
          <h2 className="mt-1 font-display text-3xl uppercase">
            Nominate a <span className="text-lime-300">category</span>
          </h2>
          <p className="mt-2 text-sm text-white/55">One pick each. Change it before the timer dies.</p>
        </div>
        <CountdownBar endsAt={endsAt} label="Nominations close in" />
      </div>

      <div className="flex flex-col gap-3 sm:flex-row">
        <label className="relative flex-1">
          <Search className="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-white/35" />
          <input
            value={query}
            onChange={(e) => setQuery(e.target.value)}
            placeholder="Search categories"
            className="w-full rounded-2xl border border-white/10 bg-charcoal-900 py-3 pl-10 pr-4 outline-none focus:border-lime-400"
          />
        </label>
        <select
          value={group}
          onChange={(e) => setGroup(e.target.value)}
          className="rounded-2xl border border-white/10 bg-charcoal-900 px-4 py-3 outline-none focus:border-lime-400"
        >
          <option value="All">All groups</option>
          {CATEGORY_GROUPS.map((g) => (
            <option key={g} value={g}>{g}</option>
          ))}
        </select>
      </div>

      <div className="grid grid-cols-2 gap-3 sm:grid-cols-3 lg:grid-cols-4">
        {categories.map((cat) => {
          const count = counts.get(cat.slug) ?? 0;
          const selected = myNom === cat.slug;
          const people = nominatorsBySlug.get(cat.slug) ?? [];
          return (
            <button
              key={cat.slug}
              type="button"
              disabled={busy}
              onClick={() => void onNominate(cat.slug)}
              className={`text-left rounded-2xl border p-4 transition-all hover:-translate-y-0.5 ${
                selected ? 'border-lime-400 bg-lime-400/15 shadow-[0_0_24px_rgba(184,240,42,0.25)]' : `bg-gradient-to-br ${ACCENTS[cat.accent]} bg-white/[0.03]`
              }`}
            >
              <div className="flex items-start justify-between gap-2">
                <span className="text-3xl">{cat.emoji}</span>
                <span className="rounded-full bg-charcoal-950/60 px-2 py-0.5 text-[10px] font-display text-lime-300">{count}</span>
              </div>
              <h3 className="mt-3 font-display text-sm uppercase leading-tight">{cat.name}</h3>
              <p className="mt-1 line-clamp-2 text-xs text-white/45">{cat.description}</p>
              {people.length > 0 && (
                <div className="mt-3 flex -space-x-2">
                  {people.slice(0, 4).map((p) => (
                    <span key={p.id} title={p.display_name} className="flex h-7 w-7 items-center justify-center rounded-full border border-charcoal-950 bg-charcoal-850 text-sm">
                      {p.avatar}
                    </span>
                  ))}
                </div>
              )}
            </button>
          );
        })}
      </div>

      {isHost && (
        <button type="button" className="btn-secondary" disabled={busy} onClick={() => void onClose()}>
          Close nominations early
        </button>
      )}
    </div>
  );
}
