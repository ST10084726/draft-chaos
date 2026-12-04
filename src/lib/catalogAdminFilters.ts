export type CatalogStatusFilter = 'all' | 'approved' | 'pending' | 'missing' | 'rejected' | 'disabled';

export type CatalogListFilters = {
  categoryId?: string | null;
  categorySlug?: string | null;
  search?: string;
  status?: CatalogStatusFilter;
  limit?: number;
  offset?: number;
};

export const CATALOG_PAGE_SIZES = [30, 60, 90] as const;
export const DEFAULT_CATALOG_PAGE_SIZE = 30;

/** Status to use when building a review navigation queue from grid filters. */
export function reviewQueueStatus(status: CatalogStatusFilter): string {
  if (status === 'all' || status === 'disabled') return 'pending';
  return status;
}

export function hasActiveCatalogFilters(filters: CatalogListFilters): boolean {
  return Boolean(
    filters.categoryId ||
      filters.categorySlug ||
      (filters.search && filters.search.trim()) ||
      (filters.status && filters.status !== 'all'),
  );
}

export function catalogFilterKey(filters: CatalogListFilters): string {
  return JSON.stringify({
    categoryId: filters.categoryId ?? null,
    categorySlug: filters.categorySlug ?? null,
    search: (filters.search ?? '').trim(),
    status: filters.status ?? 'all',
    limit: filters.limit ?? DEFAULT_CATALOG_PAGE_SIZE,
    offset: filters.offset ?? 0,
  });
}

export function totalPages(totalCount: number, pageSize: number): number {
  if (totalCount <= 0 || pageSize <= 0) return 1;
  return Math.ceil(totalCount / pageSize);
}

export function clampPageIndex(page: number, totalCount: number, pageSize: number): number {
  const max = Math.max(0, totalPages(totalCount, pageSize) - 1);
  return Math.min(Math.max(0, page), max);
}

export function pageRangeLabel(page: number, pageSize: number, totalCount: number): string {
  if (totalCount === 0) return 'Showing 0 of 0 items';
  const fmt = (n: number) => n.toLocaleString('en-US');
  const start = page * pageSize + 1;
  const end = Math.min(totalCount, (page + 1) * pageSize);
  return `Showing ${fmt(start)}–${fmt(end)} of ${fmt(totalCount)} items`;
}

/** Page numbers to show (1-based), capped for UI. */
export function visiblePageNumbers(currentPage: number, totalPageCount: number, maxSlots = 7): number[] {
  if (totalPageCount <= 1) return [1];
  const slots = Math.min(maxSlots, totalPageCount);
  let start = Math.max(1, currentPage + 1 - Math.floor(slots / 2));
  let end = start + slots - 1;
  if (end > totalPageCount) {
    end = totalPageCount;
    start = Math.max(1, end - slots + 1);
  }
  const pages: number[] = [];
  for (let p = start; p <= end; p += 1) pages.push(p);
  return pages;
}