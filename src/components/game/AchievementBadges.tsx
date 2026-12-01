import type { Achievement } from '@/lib/achievements';

export function AchievementBadges({
  achievements,
  title = 'Aura unlocked',
}: {
  achievements: Achievement[];
  title?: string;
}) {
  if (!achievements.length) return null;
  return (
    <section className="glass rounded-3xl p-4">
      <h3 className="font-display text-xs uppercase text-white/50">{title}</h3>
      <ul className="mt-3 flex flex-wrap gap-2">
        {achievements.map((a) => (
          <li
            key={a.id}
            className="inline-flex max-w-full items-center gap-2 rounded-2xl border border-grape-400/30 bg-grape-500/10 px-3 py-2"
            title={a.description}
          >
            <span className="text-lg" aria-hidden>
              {a.emoji}
            </span>
            <span className="min-w-0">
              <span className="block truncate text-xs font-display uppercase text-grape-200">{a.title}</span>
              <span className="block truncate text-[10px] text-white/45">{a.description}</span>
            </span>
          </li>
        ))}
      </ul>
    </section>
  );
}
