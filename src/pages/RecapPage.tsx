import { useEffect, useState } from 'react';
import { Link, useParams } from 'react-router-dom';
import { ItemImage } from '@/components/ItemImage';
import { formatAcquisitionPrice, sumActualSpending } from '@/lib/acquisitionPrice';
import { fetchGameRecapShare } from '@/lib/recapApi';
import type { RecapPayload } from '@/lib/draftRecap';

export function RecapPage() {
  const { token } = useParams<{ token: string }>();
  const [payload, setPayload] = useState<RecapPayload | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    let cancelled = false;
    (async () => {
      if (!token) {
        setError('Missing recap link');
        setLoading(false);
        return;
      }
      try {
        const data = await fetchGameRecapShare(token);
        if (!cancelled) setPayload(data.payload);
      } catch (e) {
        if (!cancelled) setError(e instanceof Error ? e.message : 'Recap unavailable');
      } finally {
        if (!cancelled) setLoading(false);
      }
    })();
    return () => {
      cancelled = true;
    };
  }, [token]);

  if (loading) {
    return <p className="p-8 text-center text-white/50">Loading draft recap…</p>;
  }
  if (error || !payload) {
    return (
      <div className="mx-auto max-w-lg px-4 py-16 text-center">
        <p className="font-display text-2xl text-lime-300">Recap not found</p>
        <p className="mt-2 text-sm text-white/50">{error ?? 'This link may have expired.'}</p>
        <Link to="/" className="btn-secondary mt-6 inline-flex">
          Home
        </Link>
      </div>
    );
  }

  return (
    <div className="mx-auto max-w-6xl px-4 py-8">
      <p className="text-xs uppercase tracking-wide text-white/40">Read-only results · Draft Chaos</p>
      <h1 className="font-display text-4xl uppercase text-lime-300">The Chaos Recap</h1>
      <p className="mt-1 text-lg text-white/80">{payload.category_name}</p>
      {payload.is_draw ? (
        <p className="mt-2 text-grape-300">DRAW · JOINT WINNERS</p>
      ) : payload.winner_names?.length ? (
        <p className="mt-2 text-amber-300">Winner: {payload.winner_names.join(' · ')}</p>
      ) : null}
      {payload.result_caption ? (
        <p className="mt-1 text-xs uppercase tracking-wide text-lime-300/80">{payload.result_caption}</p>
      ) : null}

      <div className="mt-6 grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
        {payload.squads.map((squad) => {
          const spent = sumActualSpending(squad.picks);
          return (
            <article
              key={squad.room_player_id}
              className={`rounded-2xl border p-4 ${
                squad.is_winner ? 'border-amber-400/50 bg-amber-400/10' : 'border-white/10 bg-white/[0.03]'
              }`}
            >
              <p className="font-semibold">
                {squad.avatar} {squad.display_name}
              </p>
              <p className="text-xs text-lime-300">
                Spent ${spent} · ${squad.budget_remaining ?? 20 - spent} left
              </p>
              <ul className="mt-3 grid grid-cols-5 gap-1.5">
                {squad.picks.map((pick, i) => (
                  <li key={`${pick.item_name}-${i}`} className="text-center">
                    <ItemImage
                      name={pick.item_name}
                      imageUrl={pick.image_url}
                      categorySlug={payload.category_slug}
                      size="sm"
                      className="mx-auto"
                    />
                    <p className="mt-1 line-clamp-2 text-[9px] text-white/65">{pick.item_name}</p>
                    <p className="text-[9px] text-lime-300">
                      {formatAcquisitionPrice(
                        pick.price_paid,
                        pick.allocation_kind ?? (pick.is_auto_filled ? 'free_autofill' : 'purchased'),
                      )}
                    </p>
                  </li>
                ))}
              </ul>
            </article>
          );
        })}
      </div>

      <p className="mt-8 text-center text-xs text-white/35">
        Sharing this page does not grant room access or bidding rights.
      </p>
      <div className="mt-4 text-center">
        <Link to="/" className="btn-secondary">
          Play Draft Chaos
        </Link>
      </div>
    </div>
  );
}
