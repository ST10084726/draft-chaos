import { useEffect, useMemo, useState } from 'react';
import { Link } from 'react-router-dom';
import { getSupabase } from '@/lib/supabase';
import {
  IMAGE_REGISTRY,
  canonicalKey,
  franchiseForCategory,
  isUnsafeCatalogImageUrl,
  lookupRegistry,
  resolveCatalogImage,
  type ImageVerificationStatus,
} from '@/data/imageRegistry';
import { ItemImage } from '@/components/ItemImage';

type FilterKey =
  | 'all'
  | 'missing'
  | 'unsafe'
  | 'duplicate'
  | 'unverified'
  | 'approved'
  | 'registry';

type AuditRow = {
  id: string;
  name: string;
  categorySlug: string;
  categoryName: string;
  imageUrl: string | null;
  proposedUrl: string | null;
  canonicalKey: string | null;
  status: ImageVerificationStatus | 'db_ok' | 'unsafe' | 'duplicate' | 'unverified';
  attribution: string | null;
  licence: string | null;
  duplicate: boolean;
};

type CatRow = { id: string; slug: string; name: string };
type ItemRow = {
  id: string;
  name: string;
  category_id: string;
  image_url: string | null;
  image_attribution: string | null;
  image_licence: string | null;
  image_verified: boolean | null;
};

export function ImageAuditPage() {
  const [rows, setRows] = useState<AuditRow[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [filter, setFilter] = useState<FilterKey>('all');
  const [category, setCategory] = useState<string>('all');
  const [query, setQuery] = useState('');

  useEffect(() => {
    let cancelled = false;
    (async () => {
      setLoading(true);
      setError(null);
      try {
        const sb = getSupabase();
        await sb.auth.signInAnonymously();
        const { data: cats, error: cErr } = await sb
          .from('categories')
          .select('id,slug,name')
          .eq('is_active', true)
          .order('name');
        if (cErr) throw cErr;

        const allItems: ItemRow[] = [];
        for (const cat of (cats ?? []) as CatRow[]) {
          const { data: items, error: iErr } = await sb
            .from('category_items')
            .select('id,name,category_id,image_url,image_attribution,image_licence,image_verified')
            .eq('category_id', cat.id)
            .eq('is_active', true)
            .order('name');
          if (iErr) throw iErr;
          allItems.push(...((items ?? []) as ItemRow[]));
        }

        const byUrl = new Map<string, string[]>();
        for (const item of allItems) {
          const u = item.image_url?.trim();
          if (!u) continue;
          const list = byUrl.get(u) ?? [];
          list.push(item.id);
          byUrl.set(u, list);
        }

        const catById = new Map((cats as CatRow[]).map((c) => [c.id, c]));
        const next: AuditRow[] = allItems.map((item) => {
          const cat = catById.get(item.category_id)!;
          const entry = lookupRegistry(cat.slug, item.name);
          const unsafe = isUnsafeCatalogImageUrl(item.image_url);
          const proposed = resolveCatalogImage({
            categorySlug: cat.slug,
            name: item.name,
            imageUrl: item.image_url,
            preferRegistry: true,
          });
          const dup =
            Boolean(item.image_url) && (byUrl.get(item.image_url!.trim())?.length ?? 0) > 1 && !entry;
          let status: AuditRow['status'] = 'db_ok';
          if (entry?.status) status = entry.status;
          else if (!item.image_url) status = 'missing';
          else if (unsafe) status = 'unsafe';
          else if (dup) status = 'duplicate';
          else if (item.image_verified) status = 'approved';
          else status = 'unverified';

          return {
            id: item.id,
            name: item.name,
            categorySlug: cat.slug,
            categoryName: cat.name,
            imageUrl: item.image_url,
            proposedUrl: proposed,
            canonicalKey: entry?.key ?? canonicalKey(franchiseForCategory(cat.slug), item.name),
            status,
            attribution: entry?.attribution ?? item.image_attribution,
            licence: entry?.licence ?? item.image_licence,
            duplicate: dup,
          };
        });

        if (!cancelled) setRows(next);
      } catch (e) {
        if (!cancelled) setError(e instanceof Error ? e.message : 'Failed to load catalog');
      } finally {
        if (!cancelled) setLoading(false);
      }
    })();
    return () => {
      cancelled = true;
    };
  }, []);

  const categories = useMemo(() => {
    const set = new Map<string, string>();
    for (const r of rows) set.set(r.categorySlug, r.categoryName);
    return [...set.entries()].sort((a, b) => a[1].localeCompare(b[1]));
  }, [rows]);

  const filtered = useMemo(() => {
    return rows.filter((r) => {
      if (category !== 'all' && r.categorySlug !== category) return false;
      if (query && !r.name.toLowerCase().includes(query.toLowerCase())) return false;
      switch (filter) {
        case 'missing':
          return !r.proposedUrl;
        case 'unsafe':
          return r.status === 'unsafe' || isUnsafeCatalogImageUrl(r.imageUrl);
        case 'duplicate':
          return r.duplicate;
        case 'unverified':
          return r.status === 'unverified' || r.status === 'provisional' || r.status === 'manual_review';
        case 'approved':
          return r.status === 'approved';
        case 'registry':
          return Boolean(lookupRegistry(r.categorySlug, r.name));
        default:
          return true;
      }
    });
  }, [rows, filter, category, query]);

  const coverage = useMemo(() => {
    const total = rows.length;
    const withProposed = rows.filter((r) => r.proposedUrl).length;
    const missing = rows.filter((r) => !r.proposedUrl).length;
    const unsafe = rows.filter((r) => isUnsafeCatalogImageUrl(r.imageUrl)).length;
    const duplicates = rows.filter((r) => r.duplicate).length;
    const registry = Object.keys(IMAGE_REGISTRY).length;
    const byCat = new Map<string, { total: number; withImage: number }>();
    for (const r of rows) {
      const cur = byCat.get(r.categorySlug) ?? { total: 0, withImage: 0 };
      cur.total += 1;
      if (r.proposedUrl) cur.withImage += 1;
      byCat.set(r.categorySlug, cur);
    }
    return {
      total,
      withProposed,
      missing,
      unsafe,
      duplicates,
      registry,
      availabilityPct: total ? Math.round((withProposed / total) * 1000) / 10 : 0,
      byCat: [...byCat.entries()].map(([slug, v]) => ({
        slug,
        ...v,
        pct: v.total ? Math.round((v.withImage / v.total) * 1000) / 10 : 0,
      })),
    };
  }, [rows]);

  return (
    <div className="mx-auto max-w-[96rem] px-4 py-8 text-[#F5F5F5]">
      <div className="flex flex-wrap items-end justify-between gap-3">
        <div>
          <p className="text-xs uppercase tracking-wide text-[#A1A1AA]">Dev only · not shipped to production</p>
          <h1 className="font-display text-3xl uppercase text-[#B9F52C]">Image audit gallery</h1>
          <p className="mt-1 max-w-2xl text-sm text-[#A1A1AA]">
            Visual review of current vs proposed catalog images. Statuses are provisional until manually
            inspected — do not treat availability as identity verification.
          </p>
        </div>
        <Link to="/" className="btn-secondary text-sm">
          Home
        </Link>
      </div>

      <section className="mt-6 grid gap-3 rounded-2xl border border-[#303238] bg-[#17191E] p-4 sm:grid-cols-2 lg:grid-cols-4">
        <Stat label="Active items" value={String(coverage.total)} />
        <Stat label="Availability coverage" value={`${coverage.availabilityPct}%`} />
        <Stat label="Missing / unresolved" value={String(coverage.missing)} />
        <Stat
          label="Unsafe / duplicate"
          value={`${coverage.unsafe} / ${coverage.duplicates}`}
        />
        <Stat label="Registry entities" value={String(coverage.registry)} />
        <Stat label="Showing" value={String(filtered.length)} />
      </section>

      <div className="mt-4 flex flex-wrap gap-2">
        {(
          [
            ['all', 'All'],
            ['missing', 'Missing'],
            ['unsafe', 'Group / poster'],
            ['duplicate', 'Duplicates'],
            ['unverified', 'Unverified'],
            ['approved', 'Approved'],
            ['registry', 'Registry'],
          ] as const
        ).map(([key, label]) => (
          <button
            key={key}
            type="button"
            className={`rounded-lg border px-3 py-1.5 text-xs ${
              filter === key
                ? 'border-[#B9F52C] bg-[#B9F52C]/15 text-[#B9F52C]'
                : 'border-[#303238] text-[#A1A1AA]'
            }`}
            onClick={() => setFilter(key)}
          >
            {label}
          </button>
        ))}
        <select
          className="rounded-lg border border-[#303238] bg-[#0C0D10] px-2 py-1.5 text-xs"
          value={category}
          onChange={(e) => setCategory(e.target.value)}
        >
          <option value="all">All categories</option>
          {categories.map(([slug, name]) => (
            <option key={slug} value={slug}>
              {name}
            </option>
          ))}
        </select>
        <input
          className="min-w-[12rem] flex-1 rounded-lg border border-[#303238] bg-[#0C0D10] px-3 py-1.5 text-xs"
          placeholder="Filter by name…"
          value={query}
          onChange={(e) => setQuery(e.target.value)}
        />
      </div>

      {loading && <p className="mt-8 text-sm text-[#A1A1AA]">Loading production catalog…</p>}
      {error && <p className="mt-8 text-sm text-red-400">{error}</p>}

      {!loading && !error && (
        <div className="mt-6 grid grid-cols-2 gap-3 sm:grid-cols-3 md:grid-cols-4 lg:grid-cols-6 xl:grid-cols-8">
          {filtered.map((row) => (
            <article
              key={row.id}
              className="rounded-xl border border-[#303238] bg-[#12141A] p-2"
              title={`${row.canonicalKey}\n${row.attribution ?? ''}`}
            >
              <div className="grid grid-cols-2 gap-1">
                <div>
                  <p className="mb-1 text-[9px] uppercase text-[#A1A1AA]">Current</p>
                  <ItemImage
                    itemId={`${row.id}-cur`}
                    name={row.name}
                    imageUrl={row.imageUrl}
                    categorySlug={null}
                    size="md"
                    className="!h-16 !w-full"
                    rounded="lg"
                  />
                </div>
                <div>
                  <p className="mb-1 text-[9px] uppercase text-[#A1A1AA]">Proposed</p>
                  <ItemImage
                    itemId={`${row.id}-prop`}
                    name={row.name}
                    imageUrl={row.proposedUrl}
                    categorySlug={row.categorySlug}
                    size="md"
                    className="!h-16 !w-full"
                    rounded="lg"
                  />
                </div>
              </div>
              <p className="mt-2 truncate text-xs font-semibold" title={row.name}>
                {row.name}
              </p>
              <p className="truncate text-[10px] text-[#A1A1AA]">{row.categoryName}</p>
              <p className="mt-1 truncate text-[9px] text-[#B9F52C]/80">{row.status}</p>
              {row.duplicate && (
                <p className="text-[9px] text-amber-400">Duplicate URL across entities</p>
              )}
            </article>
          ))}
        </div>
      )}

      <section className="mt-10">
        <h2 className="font-display text-xl uppercase text-white/80">Category coverage</h2>
        <p className="mt-1 text-xs text-[#A1A1AA]">
          Availability only — identity verification requires visual review.
        </p>
        <div className="mt-3 overflow-x-auto">
          <table className="w-full min-w-[36rem] text-left text-xs">
            <thead className="text-[#A1A1AA]">
              <tr>
                <th className="py-1 pr-3">Category</th>
                <th className="py-1 pr-3">Items</th>
                <th className="py-1 pr-3">With image</th>
                <th className="py-1">Availability %</th>
              </tr>
            </thead>
            <tbody>
              {coverage.byCat
                .sort((a, b) => a.pct - b.pct)
                .map((c) => (
                  <tr key={c.slug} className="border-t border-[#303238]">
                    <td className="py-1.5 pr-3">{c.slug}</td>
                    <td className="py-1.5 pr-3">{c.total}</td>
                    <td className="py-1.5 pr-3">{c.withImage}</td>
                    <td className="py-1.5">{c.pct}%</td>
                  </tr>
                ))}
            </tbody>
          </table>
        </div>
      </section>
    </div>
  );
}

function Stat({ label, value }: { label: string; value: string }) {
  return (
    <div>
      <p className="text-[10px] uppercase tracking-wide text-[#A1A1AA]">{label}</p>
      <p className="font-display text-2xl text-[#B9F52C]">{value}</p>
    </div>
  );
}
