import { useEffect, useId, useMemo, useRef, useState } from 'react';

export type CategoryOption = {
  categoryId: string;
  categorySlug: string;
  categoryName: string;
  itemCount: number;
};

type Props = {
  options: CategoryOption[];
  selectedId: string | null;
  onChange: (next: { categoryId: string | null; categorySlug: string | null }) => void;
};

export function AdminCategoryCombobox({ options, selectedId, onChange }: Props) {
  const [open, setOpen] = useState(false);
  const [query, setQuery] = useState('');
  const [highlight, setHighlight] = useState(0);
  const rootRef = useRef<HTMLDivElement>(null);
  const listId = useId();

  const selected = useMemo(
    () => options.find((o) => o.categoryId === selectedId) ?? null,
    [options, selectedId],
  );

  const filtered = useMemo(() => {
    const q = query.trim().toLowerCase();
    if (!q) return options;
    return options.filter(
      (o) => o.categoryName.toLowerCase().includes(q) || o.categorySlug.toLowerCase().includes(q),
    );
  }, [options, query]);

  useEffect(() => {
    setHighlight(0);
  }, [query, open]);

  useEffect(() => {
    const onDoc = (e: MouseEvent) => {
      if (!rootRef.current?.contains(e.target as Node)) setOpen(false);
    };
    document.addEventListener('mousedown', onDoc);
    return () => document.removeEventListener('mousedown', onDoc);
  }, []);

  function pick(opt: CategoryOption | null) {
    if (!opt) onChange({ categoryId: null, categorySlug: null });
    else onChange({ categoryId: opt.categoryId, categorySlug: opt.categorySlug });
    setOpen(false);
    setQuery('');
  }

  return (
    <div ref={rootRef} className="relative min-w-[14rem]">
      <button
        type="button"
        aria-haspopup="listbox"
        aria-expanded={open}
        className="flex w-full items-center justify-between gap-2 rounded-lg border border-white/10 bg-[#17191E] px-3 py-2 text-left text-sm"
        onClick={() => setOpen((v) => !v)}
      >
        <span className="truncate">{selected ? selected.categoryName : 'All categories'}</span>
        <span className="text-white/40">▾</span>
      </button>
      {selected ? (
        <button
          type="button"
          className="absolute -right-1 -top-1 rounded-full bg-[#0C0D10] px-1.5 text-[10px] text-[#B9F52C] ring-1 ring-[#B9F52C]/40"
          onClick={() => pick(null)}
          aria-label="Clear category"
        >
          ×
        </button>
      ) : null}

      {open ? (
        <div className="absolute z-30 mt-1 w-full min-w-[16rem] overflow-hidden rounded-xl border border-white/10 bg-[#12141A] shadow-xl">
          <input
            className="w-full border-b border-white/10 bg-[#0C0D10] px-3 py-2 text-sm outline-none focus:ring-1 focus:ring-[#B9F52C]/50"
            placeholder="Search categories…"
            value={query}
            onChange={(e) => setQuery(e.target.value)}
            onKeyDown={(e) => {
              if (e.key === 'ArrowDown') {
                e.preventDefault();
                setHighlight((h) => Math.min(h + 1, filtered.length));
              } else if (e.key === 'ArrowUp') {
                e.preventDefault();
                setHighlight((h) => Math.max(h - 1, 0));
              } else if (e.key === 'Enter') {
                e.preventDefault();
                if (highlight === 0) pick(null);
                else pick(filtered[highlight - 1] ?? null);
              } else if (e.key === 'Escape') {
                setOpen(false);
              }
            }}
            autoFocus
          />
          <ul
            id={listId}
            role="listbox"
            className="admin-modal-scroll max-h-64 overflow-y-auto py-1"
          >
            <li role="option" aria-selected={!selectedId}>
              <button
                type="button"
                className={`flex w-full items-center justify-between px-3 py-2 text-left text-sm ${
                  !selectedId ? 'bg-[#B9F52C]/15 text-[#B9F52C]' : 'hover:bg-white/5'
                }`}
                onMouseEnter={() => setHighlight(0)}
                onClick={() => pick(null)}
              >
                <span>All categories</span>
              </button>
            </li>
            {filtered.map((opt, i) => {
              const active = opt.categoryId === selectedId;
              const hi = i + 1 === highlight;
              return (
                <li key={opt.categoryId} role="option" aria-selected={active}>
                  <button
                    type="button"
                    className={`flex w-full items-center justify-between gap-2 px-3 py-2 text-left text-sm ${
                      active ? 'bg-[#B9F52C]/15 text-[#B9F52C]' : hi ? 'bg-white/10' : 'hover:bg-white/5'
                    }`}
                    onMouseEnter={() => setHighlight(i + 1)}
                    onClick={() => pick(opt)}
                  >
                    <span className="truncate">{opt.categoryName}</span>
                    <span className="shrink-0 text-[10px] text-white/40">{opt.itemCount}</span>
                  </button>
                </li>
              );
            })}
          </ul>
        </div>
      ) : null}
    </div>
  );
}