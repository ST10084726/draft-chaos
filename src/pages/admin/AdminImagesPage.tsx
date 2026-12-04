import { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import { AdminReviewModal } from '@/components/admin/AdminReviewModal';
import {
  bulkApproveItemImages,
  clearStoredImageAdminToken,
  fetchCategoryReviewProgress,
  fetchImageAdminAuthMode,
  fetchImageCatalogPage,
  fetchImageCatalogSummary,
  countImageReviewQueue,
  fetchImageReviewQueueAll,
  resolveImageAdminCredential,
  setStoredImageAdminToken,
  type CategoryReviewProgress,
  type ImageCatalogRow,
  type ImageCatalogSummary,
} from '@/lib/imageAdminApi';
import { resolveGameImageUrl } from '@/lib/imageService';
import { createReviewDraftStore } from '@/lib/reviewDraft';
import type { BulkApproveRow } from '@/lib/imageAdminApi';

const PAGE_SIZE = 36;
const buildAdminEnabled = import.meta.env.VITE_IMAGE_ADMIN_ENABLED === 'true';

export function AdminImagesPage() {
  if (!buildAdminEnabled && !import.meta.env.DEV) {
    return (
      <div className="mx-auto max-w-lg px-4 py-20 text-center text-white">
        <h1 className="font-display text-2xl text-[#B9F52C]">Image manager</h1>
        <p className="mt-4 text-sm text-white/60">
          Set <code className="text-white/80">VITE_IMAGE_ADMIN_ENABLED=true</code> on Vercel and redeploy.
        </p>
      </div>
    );
  }
  return <AdminImagesDashboard />;
}

function AdminImagesDashboard() {
  const [token, setToken] = useState(() => resolveImageAdminCredential());
  const [authed, setAuthed] = useState(false);
  const [authError, setAuthError] = useState<string | null>(null);
  const [tokenRequired, setTokenRequired] = useState<boolean | null>(null);
  const [summary, setSummary] = useState<ImageCatalogSummary | null>(null);
  const [progress, setProgress] = useState<CategoryReviewProgress[]>([]);
  const [rows, setRows] = useState<ImageCatalogRow[]>([]);
  const [categorySlug, setCategorySlug] = useState('');
  const [search, setSearch] = useState('');
  const [page, setPage] = useState(0);
  const [busyId, setBusyId] = useState<string | null>(null);
  const [reviewQueue, setReviewQueue] = useState<ImageCatalogRow[] | null>(null);
  const [reviewIndex, setReviewIndex] = useState(0);
  const [selectedIds, setSelectedIds] = useState<Set<string>>(new Set());
  const [stagedUrls, setStagedUrls] = useState<Record<string, string>>({});
  const [queueTotal, setQueueTotal] = useState(0);
  const draftStore = useRef(createReviewDraftStore()).current;

  const credential = useCallback(
    () => resolveImageAdminCredential() || token.trim(),
    [token],
  );

  const load = useCallback(async () => {
    const cred = credential();
    const s = await fetchImageCatalogSummary(cred);
    setSummary(s);
    setProgress(await fetchCategoryReviewProgress(cred));
    const list = await fetchImageCatalogPage(cred, {
      categorySlug: categorySlug || undefined,
      search: search || undefined,
      limit: PAGE_SIZE,
      offset: page * PAGE_SIZE,
    });
    setRows(list);
    setAuthed(true);
    setAuthError(null);
  }, [credential, categorySlug, search, page]);

  useEffect(() => {
    let cancelled = false;
    (async () => {
      try {
        const mode = await fetchImageAdminAuthMode();
        if (cancelled) return;
        setTokenRequired(mode.require_token);
        if (!mode.require_token || credential()) await load();
      } catch (e) {
        if (!cancelled) setAuthError(e instanceof Error ? e.message : String(e));
      }
    })();
    return () => {
      cancelled = true;
    };
  }, []); // eslint-disable-line react-hooks/exhaustive-deps

  const categories = useMemo(() => {
    const map = new Map<string, string>();
    for (const r of rows) map.set(r.category_slug, r.category_name);
    for (const p of progress) map.set(p.category_slug, p.category_name);
    return [...map.entries()].sort((a, b) => a[1].localeCompare(b[1]));
  }, [rows, progress]);

  const activeProgress = useMemo(() => {
    if (!categorySlug) {
      const t = progress.reduce(
        (acc, p) => ({
          approved: acc.approved + Number(p.approved),
          total: acc.total + Number(p.total_active),
        }),
        { approved: 0, total: 0 },
      );
      return t;
    }
    const p = progress.find((x) => x.category_slug === categorySlug);
    return { approved: Number(p?.approved ?? 0), total: Number(p?.total_active ?? 0) };
  }, [progress, categorySlug]);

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

  async function startReviewQueue() {
    const cred = credential();
    const total = await countImageReviewQueue(cred, {
      categorySlug: categorySlug || undefined,
      status: 'pending',
    }).catch(() => 0);
    const q = await fetchImageReviewQueueAll(cred, {
      categorySlug: categorySlug || undefined,
      status: 'pending',
    });
    if (!q.length) return;
    setQueueTotal(total || q.length);
    setReviewQueue(q);
    setReviewIndex(0);
  }

  function patchReviewItem(itemId: string, patch: Partial<ImageCatalogRow>) {
    setReviewQueue((q) => (q ? q.map((r) => (r.item_id === itemId ? { ...r, ...patch } : r)) : q));
    setRows((list) => list.map((r) => (r.item_id === itemId ? { ...r, ...patch } : r)));
  }

  async function refreshAfterPersist() {
    const cred = credential();
    setSummary(await fetchImageCatalogSummary(cred));
    setProgress(await fetchCategoryReviewProgress(cred));
  }

  async function bulkApproveStaged() {
    const cred = credential();
    const payload: BulkApproveRow[] = [...selectedIds]
      .map((id) => {
        const url = stagedUrls[id];
        if (!url) return null;
        return { item_id: id, image_url: url, attribution: 'Bulk image manager approval' };
      })
      .filter(Boolean) as BulkApproveRow[];
    if (!payload.length) return;
    setBusyId('bulk');
    try {
      await bulkApproveItemImages(cred, payload);
      setSelectedIds(new Set());
      setStagedUrls({});
      await load();
    } finally {
      setBusyId(null);
    }
  }

  if (!authed) {
    return (
      <AdminLoginPanel
        token={token}
        setToken={setToken}
        tokenRequired={tokenRequired}
        authError={authError}
        onLogin={onLogin}
        onOpen={() => void load()}
      />
    );
  }

  const pct =
    activeProgress.total > 0 ? Math.round((activeProgress.approved / activeProgress.total) * 100) : 0;

  return (
    <div className="min-h-screen bg-[#0C0D10] px-4 py-8 text-white">
      <header className="mx-auto flex max-w-7xl flex-wrap items-end justify-between gap-4">
        <div>
          <h1 className="font-display text-3xl text-[#B9F52C]">Image manager</h1>
          <p className="text-sm text-white/50">Fast review: find, upload, validate, store — no redeploy for DB approvals.</p>
        </div>
        <button type="button" className="text-xs text-white/40 underline" onClick={() => { clearStoredImageAdminToken(); setAuthed(false); }}>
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
            ] as const
          ).map(([label, value]) => (
            <div key={label} className="rounded-xl border border-white/10 bg-[#17191E] px-3 py-2">
              <div className="text-[10px] uppercase text-white/40">{label}</div>
              <div className="font-display text-xl">{value}</div>
            </div>
          ))}
        </div>
      ) : null}

      <div className="mx-auto mt-4 max-w-7xl rounded-xl border border-white/10 bg-[#17191E] px-4 py-3">
        <div className="flex flex-wrap items-center justify-between gap-2 text-sm">
          <span>
            Review progress{categorySlug ? ` · ${categories.find(([s]) => s === categorySlug)?.[1]}` : ' (all)'}
          </span>
          <span className="text-[#B9F52C]">
            {activeProgress.approved}/{activeProgress.total} ({pct}%)
          </span>
        </div>
        <div className="mt-2 h-2 overflow-hidden rounded-full bg-[#0C0D10]">
          <div className="h-full bg-[#B9F52C] transition-all" style={{ width: `${pct}%` }} />
        </div>
      </div>

      <div className="mx-auto mt-6 flex max-w-7xl flex-wrap gap-3">
        <select
          className="rounded-lg border border-white/10 bg-[#17191E] px-3 py-2 text-sm"
          value={categorySlug}
          onChange={(e) => {
            setCategorySlug(e.target.value);
            setPage(0);
          }}
        >
          <option value="">All categories</option>
          {categories.map(([slug, name]) => (
            <option key={slug} value={slug}>
              {name}
            </option>
          ))}
        </select>
        <input
          className="min-w-[12rem] flex-1 rounded-lg border border-white/10 bg-[#17191E] px-3 py-2 text-sm"
          placeholder="Search items…"
          value={search}
          onChange={(e) => {
            setSearch(e.target.value);
            setPage(0);
          }}
        />
        <button type="button" className="rounded-lg bg-[#B9F52C] px-4 py-2 text-sm font-bold text-[#0C0D10]" onClick={() => void startReviewQueue()}>
          Review pending
        </button>
        <button type="button" className="rounded-lg bg-white/10 px-4 py-2 text-sm" onClick={() => void load()}>
          Refresh
        </button>
        <button
          type="button"
          disabled={!selectedIds.size || busyId === 'bulk'}
          className="rounded-lg border border-[#B9F52C]/50 px-4 py-2 text-sm disabled:opacity-30"
          onClick={() => void bulkApproveStaged()}
        >
          Bulk approve ({selectedIds.size})
        </button>
      </div>

      <div className="mx-auto mt-6 grid max-w-7xl grid-cols-2 gap-3 sm:grid-cols-3 md:grid-cols-4 lg:grid-cols-6">
        {rows.map((row) => {
          const src = resolveGameImageUrl({
            name: row.item_name,
            imageUrl: row.image_url,
            categorySlug: row.category_slug,
            imageVerified: row.image_verified,
            imageReviewStatus: row.image_review_status,
          });
          const checked = selectedIds.has(row.item_id);
          return (
            <div key={row.item_id} className="relative">
              <input
                type="checkbox"
                className="absolute left-2 top-2 z-10"
                checked={checked}
                onChange={(e) => {
                  const next = new Set(selectedIds);
                  if (e.target.checked) next.add(row.item_id);
                  else next.delete(row.item_id);
                  setSelectedIds(next);
                  if (stagedUrls[row.item_id] || row.image_url) {
                    setStagedUrls((s) => ({ ...s, [row.item_id]: s[row.item_id] ?? row.image_url ?? '' }));
                  }
                }}
              />
              <button
                type="button"
                disabled={busyId === row.item_id}
                onClick={async () => {
                  const cred = credential();
                  const total = await countImageReviewQueue(cred, {
                    categorySlug: categorySlug || undefined,
                    status: 'pending',
                  }).catch(() => 0);
                  const q = await fetchImageReviewQueueAll(cred, {
                    categorySlug: categorySlug || undefined,
                    status: 'pending',
                  });
                  const idx = q.findIndex((x) => x.item_id === row.item_id);
                  setQueueTotal(total || q.length);
                  setReviewQueue(q.length ? q : [row]);
                  setReviewIndex(idx >= 0 ? idx : 0);
                }}
                className="w-full overflow-hidden rounded-xl border border-white/10 bg-[#17191E] text-left hover:border-[#B9F52C]/40"
              >
                <div className="relative aspect-[3/4] bg-[#0C0D10]">
                  {src ? (
                    <img src={src} alt="" className="h-full w-full object-cover object-top" loading="lazy" referrerPolicy="no-referrer" />
                  ) : (
                    <div className="flex h-full items-center justify-center text-xs text-white/30">No image</div>
                  )}
                  <span className="absolute right-1 top-1 rounded bg-black/70 px-1 text-[9px] uppercase">{row.image_review_status}</span>
                </div>
                <div className="p-2">
                  <div className="truncate text-xs font-semibold">{row.item_name}</div>
                  <div className="truncate text-[10px] text-white/40">{row.category_name}</div>
                </div>
              </button>
            </div>
          );
        })}
      </div>

      <div className="mx-auto mt-6 flex max-w-7xl justify-between">
        <button type="button" disabled={page === 0} className="rounded-lg border border-white/10 px-4 py-2 text-sm disabled:opacity-30" onClick={() => setPage((p) => Math.max(0, p - 1))}>
          Previous
        </button>
        <span className="text-sm text-white/50">Page {page + 1}</span>
        <button type="button" disabled={rows.length < PAGE_SIZE} className="rounded-lg border border-white/10 px-4 py-2 text-sm disabled:opacity-30" onClick={() => setPage((p) => p + 1)}>
          Next
        </button>
      </div>

      {reviewQueue ? (
        <AdminReviewModal
          queue={reviewQueue}
          queueTotal={queueTotal || reviewQueue.length}
          index={reviewIndex}
          token={credential()}
          busy={Boolean(busyId)}
          draftStore={draftStore}
          onClose={() => setReviewQueue(null)}
          onIndexChange={setReviewIndex}
          onPatchItem={patchReviewItem}
          onAfterPersist={refreshAfterPersist}
          onStageReplacement={(id, url) => setStagedUrls((s) => ({ ...s, [id]: url }))}
        />
      ) : null}
    </div>
  );
}

function AdminLoginPanel(props: {
  token: string;
  setToken: (v: string) => void;
  tokenRequired: boolean | null;
  authError: string | null;
  onLogin: (e: React.FormEvent) => void;
  onOpen: () => void;
}) {
  return (
    <div className="mx-auto max-w-md px-4 py-16">
      <h1 className="font-display text-2xl text-[#B9F52C]">Image manager</h1>
      {props.tokenRequired === false ? (
        <button type="button" className="mt-8 w-full rounded-xl bg-[#B9F52C] px-4 py-3 text-sm font-bold text-[#0C0D10]" onClick={props.onOpen}>
          Open dashboard
        </button>
      ) : (
        <form onSubmit={props.onLogin} className="mt-8 space-y-4">
          <input
            type="password"
            className="w-full rounded-xl border border-white/10 bg-[#17191E] px-4 py-3 text-sm"
            value={props.token}
            onChange={(e) => props.setToken(e.target.value)}
          />
          {props.authError ? <p className="text-sm text-pink-400">{props.authError}</p> : null}
          <button type="submit" className="w-full rounded-xl bg-[#B9F52C] px-4 py-3 text-sm font-bold text-[#0C0D10]">
            Unlock
          </button>
        </form>
      )}
    </div>
  );
}