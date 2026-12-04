import { useCallback, useEffect, useMemo, useState } from 'react';
import {
  approveItemImage,
  clearStoredImageAdminToken,
  fetchImageAdminAuthMode,
  fetchImageCatalogPage,
  fetchImageCatalogSummary,
  rejectItemImage,
  resolveImageAdminCredential,
  setStoredImageAdminToken,
  setItemExcluded,
  type ImageCatalogRow,
  type ImageCatalogSummary,
} from '@/lib/imageAdminApi';
import { resolveGameImageUrl } from '@/lib/imageService';

const PAGE_SIZE = 36;
const buildAdminEnabled = import.meta.env.VITE_IMAGE_ADMIN_ENABLED === 'true';

export function AdminImagesPage() {
  if (!buildAdminEnabled && !import.meta.env.DEV) {
    return (
      <div className="mx-auto max-w-lg px-4 py-20 text-center text-white">
        <h1 className="font-display text-2xl text-[#B9F52C]">Image manager</h1>
        <p className="mt-4 text-sm text-white/60">
          This deployment was built without{' '}
          <code className="text-white/80">VITE_IMAGE_ADMIN_ENABLED=true</code>. In the{' '}
          <strong className="text-white/80">draft-chaos</strong> Vercel project, add that variable
          for Production, then trigger a new deploy (env vars apply at build time).
        </p>
      </div>
    );
  }
  const [token, setToken] = useState(() => resolveImageAdminCredential());
  const [authed, setAuthed] = useState(false);
  const [authError, setAuthError] = useState<string | null>(null);
  const [tokenRequired, setTokenRequired] = useState<boolean | null>(null);
  const [summary, setSummary] = useState<ImageCatalogSummary | null>(null);
  const [rows, setRows] = useState<ImageCatalogRow[]>([]);
  const [categorySlug, setCategorySlug] = useState('');
  const [search, setSearch] = useState('');
  const [page, setPage] = useState(0);
  const [busyId, setBusyId] = useState<string | null>(null);
  const [selected, setSelected] = useState<ImageCatalogRow | null>(null);
  const [replaceUrl, setReplaceUrl] = useState('');

  const load = useCallback(async () => {
    const credential = resolveImageAdminCredential() || token.trim();
    const s = await fetchImageCatalogSummary(credential);
    setSummary(s);
    const list = await fetchImageCatalogPage(credential, {
      categorySlug: categorySlug || undefined,
      search: search || undefined,
      limit: PAGE_SIZE,
      offset: page * PAGE_SIZE,
    });
    setRows(list);
    setAuthed(true);
    setAuthError(null);
  }, [token, categorySlug, search, page]);

  useEffect(() => {
    let cancelled = false;
    (async () => {
      try {
        const mode = await fetchImageAdminAuthMode();
        if (cancelled) return;
        setTokenRequired(mode.require_token);
        const credential = resolveImageAdminCredential();
        if (!mode.require_token || credential) {
          await load();
        }
      } catch (e) {
        if (!cancelled) {
          setAuthError(e instanceof Error ? e.message : String(e));
        }
      }
    })();
    return () => {
      cancelled = true;
    };
  }, []); // eslint-disable-line react-hooks/exhaustive-deps

  const categories = useMemo(() => {
    const map = new Map<string, string>();
    for (const r of rows) map.set(r.category_slug, r.category_name);
    return [...map.entries()].sort((a, b) => a[1].localeCompare(b[1]));
  }, [rows]);

  async function onLogin(e: React.FormEvent) {
    e.preventDefault();
    setAuthError(null);
    try {
      setStoredImageAdminToken(token.trim());
      await load();
    } catch (err) {
      clearStoredImageAdminToken();
      setAuthed(false);
      setAuthError(err instanceof Error ? err.message : String(err));
    }
  }

  async function runAction(itemId: string, fn: () => Promise<void>) {
    setBusyId(itemId);
    try {
      await fn();
      await load();
    } finally {
      setBusyId(null);
    }
  }

  if (!authed) {
    return (
      <div className="mx-auto max-w-md px-4 py-16">
        <h1 className="font-display text-2xl text-[#B9F52C]">Image manager</h1>
        <p className="mt-2 text-sm text-white/60">
          {tokenRequired === false ? (
            <>
              No admin token is configured. After you apply{' '}
              <code className="text-white/80">SETUP_IMAGE_MANAGEMENT.sql</code>, reload this page to
              open the dashboard (access is still limited to{' '}
              <code className="text-white/80">VITE_IMAGE_ADMIN_ENABLED</code>).
            </>
          ) : (
            <>
              Enter the admin token (only if{' '}
              <code className="text-white/80">require_admin_token</code> is enabled in Supabase).
            </>
          )}
        </p>
        {tokenRequired === false ? (
          <button
            type="button"
            className="mt-8 w-full rounded-xl bg-[#B9F52C] px-4 py-3 text-sm font-bold text-[#0C0D10]"
            onClick={() => void load()}
          >
            Open dashboard
          </button>
        ) : (
          <form onSubmit={onLogin} className="mt-8 space-y-4">
            <input
              type="password"
              autoComplete="off"
              className="w-full rounded-xl border border-white/10 bg-[#17191E] px-4 py-3 text-sm"
              placeholder="Admin token (optional if not required)"
              value={token}
              onChange={(e) => setToken(e.target.value)}
            />
            {authError ? <p className="text-sm text-pink-400">{authError}</p> : null}
            <button
              type="submit"
              className="w-full rounded-xl bg-[#B9F52C] px-4 py-3 text-sm font-bold text-[#0C0D10]"
            >
              Unlock dashboard
            </button>
          </form>
        )}
        {tokenRequired === false && authError ? (
          <p className="mt-4 text-sm text-pink-400">{authError}</p>
        ) : null}
      </div>
    );
  }

  return (
    <div className="min-h-screen bg-[#0C0D10] px-4 py-8 text-white">
      <header className="mx-auto flex max-w-7xl flex-wrap items-end justify-between gap-4">
        <div>
          <h1 className="font-display text-3xl text-[#B9F52C]">Image manager</h1>
          <p className="text-sm text-white/50">Review, approve, and replace catalog images without playing games.</p>
        </div>
        <button
          type="button"
          className="text-xs text-white/40 underline"
          onClick={() => {
            clearStoredImageAdminToken();
            setAuthed(false);
          }}
        >
          Sign out
        </button>
      </header>

      {summary ? (
        <div className="mx-auto mt-6 grid max-w-7xl grid-cols-2 gap-3 sm:grid-cols-4 lg:grid-cols-8">
          {(
            [
              ['Categories', summary.categories],
              ['Items', summary.items_active],
              ['Approved', summary.approved],
              ['Missing', summary.missing],
              ['Pending', summary.pending],
              ['Rejected', summary.rejected],
              ['Enforcement', summary.enforcement_enabled ? 'ON' : 'off'],
            ] as const
          ).map(([label, value]) => (
            <div key={label} className="rounded-xl border border-white/10 bg-[#17191E] px-3 py-2">
              <div className="text-[10px] uppercase tracking-wide text-white/40">{label}</div>
              <div className="font-display text-xl text-[#F5F5F5]">{value}</div>
            </div>
          ))}
        </div>
      ) : null}

      <CatalogFilters
        categorySlug={categorySlug}
        categories={categories}
        search={search}
        onCategoryChange={(v: string) => {
          setCategorySlug(v);
          setPage(0);
        }}
        onSearchChange={(v: string) => {
          setSearch(v);
          setPage(0);
        }}
        onRefresh={() => void load()}
      />

      <CatalogGrid rows={rows} busyId={busyId} onSelect={setSelected} />

      <div className="mx-auto mt-6 flex max-w-7xl justify-between">
        <button
          type="button"
          disabled={page === 0}
          className="rounded-lg border border-white/10 px-4 py-2 text-sm disabled:opacity-30"
          onClick={() => setPage((p) => Math.max(0, p - 1))}
        >
          Previous
        </button>
        <span className="text-sm text-white/50">Page {page + 1}</span>
        <button
          type="button"
          disabled={rows.length < PAGE_SIZE}
          className="rounded-lg border border-white/10 px-4 py-2 text-sm disabled:opacity-30"
          onClick={() => setPage((p) => p + 1)}
        >
          Next
        </button>
      </div>

      {selected ? (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/80 p-4">
          <div className="max-h-[90vh] w-full max-w-3xl overflow-y-auto rounded-2xl border border-white/10 bg-[#12141A] p-6">
            <h2 className="font-display text-xl">{selected.item_name}</h2>
            <p className="text-sm text-white/50">
              {selected.category_name} · {selected.image_review_status}
            </p>
            <div className="mt-4 grid gap-4 sm:grid-cols-2">
              <div>
                <p className="mb-2 text-xs uppercase text-white/40">Current</p>
                <img
                  src={
                    resolveGameImageUrl({
                      name: selected.item_name,
                      imageUrl: selected.image_url,
                      categorySlug: selected.category_slug,
                    }) ?? undefined
                  }
                  alt=""
                  className="aspect-[3/4] w-full rounded-xl border border-white/10 object-cover"
                  referrerPolicy="no-referrer"
                />
              </div>
              <div>
                <p className="mb-2 text-xs uppercase text-white/40">Replace URL</p>
                <input
                  className="w-full rounded-lg border border-white/10 bg-[#0C0D10] px-3 py-2 text-sm"
                  value={replaceUrl}
                  onChange={(e) => setReplaceUrl(e.target.value)}
                  placeholder="https://..."
                />
                <CatalogActions
                  selected={selected}
                  busyId={busyId}
                  replaceUrl={replaceUrl}
                  token={resolveImageAdminCredential() || token}
                  runAction={runAction}
                  approveItemImage={approveItemImage}
                  rejectItemImage={rejectItemImage}
                  setItemExcluded={setItemExcluded}
                />
              </div>
            </div>
            <button
              type="button"
              className="mt-4 text-sm text-white/50 underline"
              onClick={() => setSelected(null)}
            >
              Close
            </button>
          </div>
        </div>
      ) : null}
    </div>
  );
}

function CatalogFilters(props: {
  categorySlug: string;
  categories: [string, string][];
  search: string;
  onCategoryChange: (v: string) => void;
  onSearchChange: (v: string) => void;
  onRefresh: () => void;
}) {
  return (
    <div className="mx-auto mt-8 flex max-w-7xl flex-wrap gap-3">
      <select
        className="rounded-lg border border-white/10 bg-[#17191E] px-3 py-2 text-sm"
        value={props.categorySlug}
        onChange={(e) => props.onCategoryChange(e.target.value)}
      >
        <option value="">All categories</option>
        {props.categories.map(([slug, name]) => (
          <option key={slug} value={slug}>
            {name}
          </option>
        ))}
      </select>
      <input
        className="min-w-[12rem] flex-1 rounded-lg border border-white/10 bg-[#17191E] px-3 py-2 text-sm"
        placeholder="Search items…"
        value={props.search}
        onChange={(e) => props.onSearchChange(e.target.value)}
      />
      <button
        type="button"
        className="rounded-lg bg-white/10 px-4 py-2 text-sm"
        onClick={props.onRefresh}
      >
        Refresh
      </button>
    </div>
  );
}

function CatalogGrid(props: {
  rows: ImageCatalogRow[];
  busyId: string | null;
  onSelect: (r: ImageCatalogRow) => void;
}) {
  return (
    <div className="mx-auto mt-6 grid max-w-7xl grid-cols-2 gap-3 sm:grid-cols-3 md:grid-cols-4 lg:grid-cols-6">
      {props.rows.map((row) => {
        const src = resolveGameImageUrl({
          name: row.item_name,
          imageUrl: row.image_url,
          categorySlug: row.category_slug,
          itemId: row.item_id,
        });
        const status = row.image_review_status;
        return (
          <button
            key={row.item_id}
            type="button"
            disabled={props.busyId === row.item_id}
            onClick={() => props.onSelect(row)}
            className="group overflow-hidden rounded-xl border border-white/10 bg-[#17191E] text-left transition hover:border-[#B9F52C]/40"
          >
            <div className="relative aspect-[3/4] bg-[#0C0D10]">
              {src ? (
                <img
                  src={src}
                  alt=""
                  className="h-full w-full object-cover object-top"
                  loading="lazy"
                  referrerPolicy="no-referrer"
                />
              ) : (
                <CatalogEmptyThumb />
              )}
              <span
                className={`absolute left-1 top-1 rounded px-1.5 py-0.5 text-[9px] uppercase ${
                  status === 'approved'
                    ? 'bg-[#B9F52C]/90 text-[#0C0D10]'
                    : status === 'rejected'
                      ? 'bg-pink-500/90'
                      : 'bg-black/70 text-white/80'
                }`}
              >
                {status}
              </span>
            </div>
            <CatalogTileTitle row={row} />
          </button>
        );
      })}
    </div>
  );
}

function CatalogEmptyThumb() {
  return <div className="flex h-full items-center justify-center text-xs text-white/30">No image</div>;
}

function CatalogTileTitle({ row }: { row: ImageCatalogRow }) {
  return (
    <div className="p-2">
      <div className="truncate text-xs font-semibold">{row.item_name}</div>
      <div className="truncate text-[10px] text-white/40">{row.category_name}</div>
    </div>
  );
}

function CatalogActions(props: {
  selected: ImageCatalogRow;
  busyId: string | null;
  replaceUrl: string;
  token: string;
  runAction: (id: string, fn: () => Promise<void>) => Promise<void>;
  approveItemImage: typeof approveItemImage;
  rejectItemImage: typeof rejectItemImage;
  setItemExcluded: typeof setItemExcluded;
}) {
  const { selected, token, replaceUrl, runAction } = props;
  const url = replaceUrl.trim() || selected.image_url || '';
  return (
    <div className="mt-4 flex flex-wrap gap-2">
      <button
        type="button"
        className="rounded-lg bg-[#B9F52C] px-3 py-2 text-xs font-bold text-[#0C0D10]"
        disabled={!url || props.busyId === selected.item_id}
        onClick={() =>
          void runAction(selected.item_id, () =>
            props.approveItemImage(token.trim(), selected.item_id, url, {
              attribution: 'Human admin approval',
            }),
          )
        }
      >
        Approve
      </button>
      <button
        type="button"
        className="rounded-lg border border-pink-500/50 px-3 py-2 text-xs text-pink-300"
        onClick={() =>
          void runAction(selected.item_id, () =>
            props.rejectItemImage(token.trim(), selected.item_id, 'Incorrect or low quality'),
          )
        }
      >
        Reject
      </button>
      <button
        type="button"
        className="rounded-lg border border-white/20 px-3 py-2 text-xs"
        onClick={() =>
          void runAction(selected.item_id, () =>
            props.setItemExcluded(token.trim(), selected.item_id, !selected.is_active),
          )
        }
      >
        {selected.is_active ? 'Disable item' : 'Re-enable item'}
      </button>
    </div>
  );
}