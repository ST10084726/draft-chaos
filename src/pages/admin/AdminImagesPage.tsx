import { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import { AdminCatalogItemModal } from '@/components/admin/AdminCatalogItemModal';
import { AdminCategoryCombobox } from '@/components/admin/AdminCategoryCombobox';
import { AdminReviewModal } from '@/components/admin/AdminReviewModal';
import { defaultCatalogItemForm } from '@/lib/catalogItemForm';
import {
  bulkApproveItemImages,
  clearStoredImageAdminToken,
  countImageCatalogAdmin,
  countImageReviewQueue,
  fetchCategoryReviewProgress,
  fetchImageAdminAuthMode,
  fetchImageCatalogPage,
  fetchImageCatalogSummary,
  fetchImageReviewQueueAll,
  resolveImageAdminCredential,
  setStoredImageAdminToken,
  type CategoryReviewProgress,
  type ImageCatalogRow,
  type ImageCatalogSummary,
} from '@/lib/imageAdminApi';
import {
  CATALOG_PAGE_SIZES,
  DEFAULT_CATALOG_PAGE_SIZE,
  catalogFilterKey,
  clampPageIndex,
  hasActiveCatalogFilters,
  pageRangeLabel,
  reviewQueueStatus,
  totalPages,
  visiblePageNumbers,
  type CatalogStatusFilter,
} from '@/lib/catalogAdminFilters';
import { isCatalogCategoryActive } from '@/data/categories';
import { resolveGameImageUrl } from '@/lib/imageService';
import { createReviewDraftStore } from '@/lib/reviewDraft';
import type { BulkApproveRow } from '@/lib/imageAdminApi';

const buildAdminEnabled = import.meta.env.VITE_IMAGE_ADMIN_ENABLED === 'true';

const STATUS_OPTIONS: { value: CatalogStatusFilter; label: string }[] = [
  { value: 'all', label: 'All active' },
  { value: 'approved', label: 'Approved' },
  { value: 'pending', label: 'Pending review' },
  { value: 'missing', label: 'Missing image' },
  { value: 'rejected', label: 'Rejected' },
  { value: 'disabled', label: 'Disabled items' },
];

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
  const [totalCount, setTotalCount] = useState(0);
  const [catalogLoading, setCatalogLoading] = useState(false);
  const [catalogError, setCatalogError] = useState<string | null>(null);
  const [categoryId, setCategoryId] = useState<string | null>(null);
  const [categorySlug, setCategorySlug] = useState<string | null>(null);
  const [searchInput, setSearchInput] = useState('');
  const [searchQuery, setSearchQuery] = useState('');
  const [statusFilter, setStatusFilter] = useState<CatalogStatusFilter>('all');
  const [page, setPage] = useState(0);
  const [pageSize, setPageSize] = useState(DEFAULT_CATALOG_PAGE_SIZE);
  const [busyId, setBusyId] = useState<string | null>(null);
  const [reviewQueue, setReviewQueue] = useState<ImageCatalogRow[] | null>(null);
  const [reviewIndex, setReviewIndex] = useState(0);
  const [selectedIds, setSelectedIds] = useState<Set<string>>(new Set());
  const [stagedUrls, setStagedUrls] = useState<Record<string, string>>({});
  const [queueTotal, setQueueTotal] = useState(0);
  const [catalogModal, setCatalogModal] = useState<null | { mode: 'add' | 'edit'; row?: ImageCatalogRow }>(
    null,
  );
  const [flashMessage, setFlashMessage] = useState<string | null>(null);
  const draftStore = useRef(createReviewDraftStore()).current;
  const catalogLoadSeq = useRef(0);

  const credential = useCallback(
    () => resolveImageAdminCredential() || token.trim(),
    [token],
  );

  const listFilters = useMemo(
    () => ({
      categoryId,
      categorySlug,
      search: searchQuery,
      status: statusFilter,
      limit: pageSize,
      offset: page * pageSize,
    }),
    [categoryId, categorySlug, searchQuery, statusFilter, page, pageSize],
  );

  const filterKey = useMemo(() => catalogFilterKey(listFilters), [listFilters]);

  const categoryOptions = useMemo(
    () =>
      progress
        .filter((p) => isCatalogCategoryActive(p.category_slug))
        .map((p) => ({
          categoryId: p.category_id,
          categorySlug: p.category_slug,
          categoryName: p.category_name,
          itemCount: Number(p.total_active),
        })),
    [progress],
  );

  useEffect(() => {
    if (categorySlug && !isCatalogCategoryActive(categorySlug)) {
      setCategoryId(null);
      setCategorySlug(null);
    }
  }, [categorySlug, progress]);

  const loadMeta = useCallback(async () => {
    const cred = credential();
    setSummary(await fetchImageCatalogSummary(cred));
    setProgress(await fetchCategoryReviewProgress(cred));
  }, [credential]);

  const loadCatalog = useCallback(async () => {
    const seq = ++catalogLoadSeq.current;
    setCatalogLoading(true);
    setCatalogError(null);
    try {
      const cred = credential();
      const [list, total] = await Promise.all([
        fetchImageCatalogPage(cred, listFilters),
        countImageCatalogAdmin(cred, listFilters),
      ]);
      if (seq !== catalogLoadSeq.current) return;
      const safePage = clampPageIndex(page, total, pageSize);
      if (safePage !== page) {
        setPage(safePage);
        return;
      }
      setRows(list);
      setTotalCount(total);
      setAuthed(true);
      setAuthError(null);
    } catch (err) {
      if (seq !== catalogLoadSeq.current) return;
      setCatalogError(err instanceof Error ? err.message : String(err));
    } finally {
      if (seq === catalogLoadSeq.current) setCatalogLoading(false);
    }
  }, [credential, listFilters, page, pageSize]);

  useEffect(() => {
    const timer = window.setTimeout(() => setSearchQuery(searchInput.trim()), 300);
    return () => window.clearTimeout(timer);
  }, [searchInput]);

  useEffect(() => {
    setPage(0);
    setSelectedIds(new Set());
  }, [categoryId, categorySlug, searchQuery, statusFilter, pageSize]);

  useEffect(() => {
    let cancelled = false;
    (async () => {
      try {
        const mode = await fetchImageAdminAuthMode();
        if (cancelled) return;
        setTokenRequired(mode.require_token);
        if (!mode.require_token || credential()) {
          await loadMeta();
          if (!mode.require_token) setAuthed(true);
        }
      } catch (e) {
        if (!cancelled) setAuthError(e instanceof Error ? e.message : String(e));
      }
    })();
    return () => {
      cancelled = true;
    };
  }, []); // eslint-disable-line react-hooks/exhaustive-deps

  useEffect(() => {
    if (!authed && tokenRequired !== false && !credential()) return;
    if (tokenRequired === null) return;
    void loadCatalog();
  }, [authed, tokenRequired, filterKey, loadCatalog, credential]);

  const activeProgress = useMemo(() => {
    if (!categoryId) {
      return progress.reduce(
        (acc, p) => ({
          approved: acc.approved + Number(p.approved),
          pending: acc.pending + Number(p.pending),
          missing: acc.missing + Number(p.missing),
          rejected: acc.rejected + Number(p.rejected),
          total: acc.total + Number(p.total_active),
        }),
        { approved: 0, pending: 0, missing: 0, rejected: 0, total: 0 },
      );
    }
    const p = progress.find((x) => x.category_id === categoryId);
    return {
      approved: Number(p?.approved ?? 0),
      pending: Number(p?.pending ?? 0),
      missing: Number(p?.missing ?? 0),
      rejected: Number(p?.rejected ?? 0),
      total: Number(p?.total_active ?? 0),
    };
  }, [progress, categoryId]);

  const reviewFilters = useMemo(
    () => ({
      categoryId,
      categorySlug,
      search: searchQuery,
      status: reviewQueueStatus(statusFilter),
    }),
    [categoryId, categorySlug, searchQuery, statusFilter],
  );

  async function openReviewQueue(focusItemId?: string) {
    const cred = credential();
    const total = await countImageReviewQueue(cred, reviewFilters).catch(() => 0);
    const q = await fetchImageReviewQueueAll(cred, reviewFilters);
    const list = q.length ? q : focusItemId ? rows.filter((r) => r.item_id === focusItemId) : [];
    if (!list.length) return;
    setQueueTotal(total || list.length);
    setReviewQueue(list);
    const idx = focusItemId ? list.findIndex((x) => x.item_id === focusItemId) : 0;
    setReviewIndex(idx >= 0 ? idx : 0);
  }

  function patchReviewItem(itemId: string, patch: Partial<ImageCatalogRow>) {
    setReviewQueue((q) => (q ? q.map((r) => (r.item_id === itemId ? { ...r, ...patch } : r)) : q));
    setRows((list) => list.map((r) => (r.item_id === itemId ? { ...r, ...patch } : r)));
  }

  async function refreshAfterPersist() {
    await loadMeta();
    await loadCatalog();
  }

  function handleQueueItemCompleted(itemId: string, saveAndNext: boolean) {
    setReviewQueue((prev) => {
      if (!prev) return null;
      const removedIdx = prev.findIndex((r) => r.item_id === itemId);
      const next = prev.filter((r) => r.item_id !== itemId);
      if (!next.length) {
        setReviewIndex(0);
        return null;
      }
      if (saveAndNext && removedIdx >= 0) {
        setReviewIndex(Math.min(removedIdx, next.length - 1));
      }
      return next;
    });
  }

  function clearFilters() {
    setCategoryId(null);
    setCategorySlug(null);
    setSearchInput('');
    setSearchQuery('');
    setStatusFilter('all');
    setPage(0);
    setSelectedIds(new Set());
  }

  async function onLogin(e: React.FormEvent) {
    e.preventDefault();
    setAuthError(null);
    try {
      setStoredImageAdminToken(token.trim());
      setAuthed(true);
      await loadMeta();
      await loadCatalog();
    } catch (err) {
      clearStoredImageAdminToken();
      setAuthed(false);
      setAuthError(err instanceof Error ? err.message : String(err));
    }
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
      await refreshAfterPersist();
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
        onOpen={async () => {
          setAuthed(true);
          await loadMeta();
          await loadCatalog();
        }}
      />
    );
  }

  const pct =
    activeProgress.total > 0 ? Math.round((activeProgress.approved / activeProgress.total) * 100) : 0;
  const pageCount = totalPages(totalCount, pageSize);
  const filtersActive = hasActiveCatalogFilters({
    categoryId,
    categorySlug,
    search: searchQuery,
    status: statusFilter,
  });

  return (
    <div className="min-h-screen bg-[#0C0D10] px-4 py-8 text-white">
      <header className="mx-auto flex max-w-7xl flex-wrap items-end justify-between gap-4">
        <div>
          <h1 className="font-display text-3xl text-[#B9F52C]">Catalog manager</h1>
          <p className="text-sm text-white/50">Review images, add items, and edit the live Supabase catalog — no redeploy for DB changes.</p>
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
        <div className="mx-auto mt-6 max-w-7xl">
          <p className="mb-2 text-[10px] uppercase tracking-wide text-white/40">Global catalog (all categories)</p>
          <div className="grid grid-cols-2 gap-3 sm:grid-cols-3 lg:grid-cols-6">
            {(
              [
                ['Categories', summary.categories],
                ['Active items', summary.items_active],
                ['Approved', summary.approved],
                ['Pending', summary.pending],
                ['Missing URL', summary.missing],
                ['Rejected', summary.rejected],
              ] as const
            ).map(([label, value]) => (
              <div key={label} className="rounded-xl border border-white/10 bg-[#17191E] px-3 py-2">
                <div className="text-[10px] uppercase text-white/40">{label}</div>
                <div className="font-display text-xl">{value}</div>
              </div>
            ))}
          </div>
          <p className="mt-2 text-[10px] text-white/35">
            Missing URL counts items with no image link; many also appear as pending review — totals are not mutually exclusive.
          </p>
        </div>
      ) : null}

      <div className="mx-auto mt-4 max-w-7xl rounded-xl border border-white/10 bg-[#17191E] px-4 py-3">
        <div className="flex flex-wrap items-center justify-between gap-2 text-sm">
          <span>
            Category progress
            {categoryId
              ? ` · ${categoryOptions.find((c) => c.categoryId === categoryId)?.categoryName ?? ''}`
              : ' (all)'}
          </span>
          <span className="text-[#B9F52C]">
            {activeProgress.approved}/{activeProgress.total} approved ({pct}%)
          </span>
        </div>
        <div className="mt-2 h-2 overflow-hidden rounded-full bg-[#0C0D10]">
          <div className="h-full bg-[#B9F52C] transition-all" style={{ width: `${pct}%` }} />
        </div>
        {categoryId ? (
          <p className="mt-2 text-xs text-white/45">
            In category: {activeProgress.pending} pending · {activeProgress.missing} missing URL ·{' '}
            {activeProgress.rejected} rejected
          </p>
        ) : null}
      </div>

      {flashMessage ? (
        <p className="mx-auto mt-4 max-w-7xl rounded-lg border border-[#B9F52C]/40 bg-[#B9F52C]/10 px-4 py-2 text-sm text-[#B9F52C]">
          {flashMessage}
        </p>
      ) : null}

      <div className="mx-auto mt-6 flex max-w-7xl flex-wrap items-end gap-3">
        <button
          type="button"
          className="rounded-lg bg-[#B9F52C] px-4 py-2 text-sm font-bold text-[#0C0D10]"
          onClick={() =>
            setCatalogModal({
              mode: 'add',
            })
          }
        >
          + Add item
        </button>
        <AdminCategoryCombobox
          options={categoryOptions}
          selectedId={categoryId}
          onChange={({ categoryId: id, categorySlug: slug }) => {
            setCategoryId(id);
            setCategorySlug(slug);
          }}
        />
        <select
          className="rounded-lg border border-white/10 bg-[#17191E] px-3 py-2 text-sm"
          value={statusFilter}
          onChange={(e) => setStatusFilter(e.target.value as CatalogStatusFilter)}
        >
          {STATUS_OPTIONS.map((o) => (
            <option key={o.value} value={o.value}>
              {o.label}
            </option>
          ))}
        </select>
        <input
          className="min-w-[12rem] flex-1 rounded-lg border border-white/10 bg-[#17191E] px-3 py-2 text-sm"
          placeholder="Search items…"
          value={searchInput}
          onChange={(e) => setSearchInput(e.target.value)}
        />
        <select
          className="rounded-lg border border-white/10 bg-[#17191E] px-3 py-2 text-sm"
          value={pageSize}
          onChange={(e) => setPageSize(Number(e.target.value))}
          aria-label="Page size"
        >
          {CATALOG_PAGE_SIZES.map((n) => (
            <option key={n} value={n}>
              {n} / page
            </option>
          ))}
        </select>
        {filtersActive ? (
          <button type="button" className="rounded-lg border border-white/15 px-3 py-2 text-sm" onClick={clearFilters}>
            Clear filters
          </button>
        ) : null}
        <button
          type="button"
          className="rounded-lg bg-[#B9F52C] px-4 py-2 text-sm font-bold text-[#0C0D10]"
          onClick={() => void openReviewQueue()}
        >
          Review queue
        </button>
        <button type="button" className="rounded-lg bg-white/10 px-4 py-2 text-sm" onClick={() => void refreshAfterPersist()}>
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

      {catalogError ? <p className="mx-auto mt-4 max-w-7xl text-sm text-pink-400">{catalogError}</p> : null}

      <CatalogGrid
        rows={rows}
        loading={catalogLoading}
        selectedIds={selectedIds}
        stagedUrls={stagedUrls}
        busyId={busyId}
        setSelectedIds={setSelectedIds}
        setStagedUrls={setStagedUrls}
        onOpenItem={(id) => void openReviewQueue(id)}
        onEditItem={(row) => setCatalogModal({ mode: 'edit', row })}
      />

      <div className="mx-auto mt-6 flex max-w-7xl flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <p className="text-sm text-white/55">
          {pageRangeLabel(page, pageSize, totalCount)}
          {catalogLoading ? <span className="ml-2 text-[#B9F52C]">Loading…</span> : null}
        </p>
        <CatalogPagination
          page={page}
          pageCount={pageCount}
          totalCount={totalCount}
          pageSize={pageSize}
          onPage={setPage}
        />
      </div>

      {catalogModal ? (
        <AdminCatalogItemModal
          mode={catalogModal.mode}
          token={credential()}
          categoryOptions={categoryOptions}
          editItemId={catalogModal.row?.item_id}
          editRow={catalogModal.row}
          initial={defaultCatalogItemForm({
            categoryId: categoryId ?? '',
            categorySlug: categorySlug ?? '',
          })}
          onClose={() => setCatalogModal(null)}
          onSaved={(msg) => {
            setFlashMessage(msg);
            void refreshAfterPersist();
          }}
          onSaveAndAnother={() => {
            setFlashMessage('Ready for another item.');
          }}
        />
      ) : null}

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
          onQueueItemCompleted={handleQueueItemCompleted}
        />
      ) : null}
    </div>
  );
}

function CatalogGrid(props: {
  rows: ImageCatalogRow[];
  loading: boolean;
  selectedIds: Set<string>;
  stagedUrls: Record<string, string>;
  busyId: string | null;
  setSelectedIds: React.Dispatch<React.SetStateAction<Set<string>>>;
  setStagedUrls: React.Dispatch<React.SetStateAction<Record<string, string>>>;
  onOpenItem: (itemId: string) => void;
  onEditItem: (row: ImageCatalogRow) => void;
}) {
  if (!props.loading && props.rows.length === 0) {
    return (
      <p className="mx-auto mt-8 max-w-7xl text-center text-sm text-white/45">No items match these filters.</p>
    );
  }
  return (
    <div className="mx-auto mt-6 grid max-w-7xl grid-cols-2 gap-3 sm:grid-cols-3 md:grid-cols-4 lg:grid-cols-6">
      {props.rows.map((row) => {
        const src = resolveGameImageUrl({
          name: row.item_name,
          imageUrl: row.image_url,
          categorySlug: row.category_slug,
          imageVerified: row.image_verified,
          imageReviewStatus: row.image_review_status,
        });
        const checked = props.selectedIds.has(row.item_id);
        return (
          <div key={row.item_id} className="relative">
              <button
                type="button"
                className="absolute right-2 top-2 z-10 rounded bg-black/70 px-2 py-0.5 text-[9px] uppercase text-white/80 hover:text-[#B9F52C]"
                onClick={(e) => {
                  e.stopPropagation();
                  props.onEditItem(row);
                }}
              >
                Edit
              </button>
              <input
                type="checkbox"
                className="absolute left-2 top-2 z-10"
              checked={checked}
              onChange={(e) => {
                props.setSelectedIds((prev) => {
                  const next = new Set(prev);
                  if (e.target.checked) next.add(row.item_id);
                  else next.delete(row.item_id);
                  return next;
                });
                if (props.stagedUrls[row.item_id] || row.image_url) {
                  props.setStagedUrls((s) => ({
                    ...s,
                    [row.item_id]: s[row.item_id] ?? row.image_url ?? '',
                  }));
                }
              }}
            />
            <button
              type="button"
              disabled={props.busyId === row.item_id}
              onClick={() => props.onOpenItem(row.item_id)}
              className="w-full overflow-hidden rounded-xl border border-white/10 bg-[#17191E] text-left hover:border-[#B9F52C]/40"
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
                  <div className="flex h-full items-center justify-center text-xs text-white/30">No image</div>
                )}
                <span className="absolute right-1 top-1 rounded bg-black/70 px-1 text-[9px] uppercase">
                  {row.is_active ? row.image_review_status : 'disabled'}
                </span>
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
  );
}

function CatalogPagination(props: {
  page: number;
  pageCount: number;
  totalCount: number;
  pageSize: number;
  onPage: (page: number) => void;
}) {
  const pages = visiblePageNumbers(props.page, props.pageCount);
  return (
    <div className="flex flex-wrap items-center justify-center gap-1">
      <button
        type="button"
        disabled={props.page === 0 || props.totalCount === 0}
        className="rounded-lg border border-white/10 px-3 py-2 text-sm disabled:opacity-30"
        onClick={() => props.onPage(Math.max(0, props.page - 1))}
      >
        Previous
      </button>
      {pages.map((p) => {
        const zero = p - 1;
        const active = zero === props.page;
        return (
          <button
            key={p}
            type="button"
            disabled={props.totalCount === 0}
            className={`min-w-[2.25rem] rounded-lg px-2 py-2 text-sm ${
              active ? 'bg-[#B9F52C] font-bold text-[#0C0D10]' : 'border border-white/10'
            }`}
            onClick={() => props.onPage(zero)}
          >
            {p}
          </button>
        );
      })}
      <button
        type="button"
        disabled={props.page >= props.pageCount - 1 || props.totalCount === 0}
        className="rounded-lg border border-white/10 px-3 py-2 text-sm disabled:opacity-30"
        onClick={() => props.onPage(props.page + 1)}
      >
        Next
      </button>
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
        <button
          type="button"
          className="mt-8 w-full rounded-xl bg-[#B9F52C] px-4 py-3 text-sm font-bold text-[#0C0D10]"
          onClick={props.onOpen}
        >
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