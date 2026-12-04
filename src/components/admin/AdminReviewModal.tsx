import { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import {
  approveItemImage,
  rejectItemImage,
  setItemExcluded,
  undoItemImage,
  type ImageCatalogRow,
} from '@/lib/imageAdminApi';
import { searchImageCandidates, type ImageCandidate } from '@/lib/imageCandidateSearch';
import { resolveGameImageUrl } from '@/lib/imageService';
import { ingestUrlToStorage, uploadCatalogWebp } from '@/lib/imageStorageUpload';
import { revokeValidationPreview, validateImageFile, validateImageUrl, type ImageValidationResult } from '@/lib/imageValidation';
import { optimizeImageToWebpBlob } from '@/lib/imageWebp';

type Props = {
  queue: ImageCatalogRow[];
  index: number;
  token: string;
  busy: boolean;
  onClose: () => void;
  onIndexChange: (index: number) => void;
  onRefresh: () => Promise<void>;
  onApproved: () => void;
  onStageReplacement?: (itemId: string, url: string) => void;
};

export function AdminReviewModal(props: Props) {
  const row = props.queue[props.index];
  const [replaceUrl, setReplaceUrl] = useState('');
  const [replacementFile, setReplacementFile] = useState<File | null>(null);
  const [validation, setValidation] = useState<ImageValidationResult | null>(null);
  const [validating, setValidating] = useState(false);
  const [candidates, setCandidates] = useState<ImageCandidate[]>([]);
  const [searching, setSearching] = useState(false);
  const [showFind, setShowFind] = useState(false);
  const [dragOver, setDragOver] = useState(false);
  const [actionError, setActionError] = useState<string | null>(null);
  const [ingestStorage, setIngestStorage] = useState(true);
  const fileInputRef = useRef<HTMLInputElement>(null);

  const currentUrl = useMemo(
    () =>
      resolveGameImageUrl({
        name: row.item_name,
        imageUrl: row.image_url,
        categorySlug: row.category_slug,
        imageVerified: row.image_verified,
        imageReviewStatus: row.image_review_status,
      }),
    [row],
  );

  const replacementPreview = validation?.previewUrl ?? (replaceUrl.trim() || null);

  const resetReplacement = useCallback(() => {
    revokeValidationPreview(validation);
    setValidation(null);
    setReplaceUrl('');
    setReplacementFile(null);
    setActionError(null);
  }, [validation]);

  useEffect(() => {
    resetReplacement();
  }, [row.item_id, resetReplacement]);

  useEffect(() => {
    const trimmed = replaceUrl.trim();
    if (!trimmed || replacementFile) return;
    const timer = window.setTimeout(() => {
      void (async () => {
        setValidating(true);
        revokeValidationPreview(validation);
        const result = await validateImageUrl(trimmed);
        setValidation(result);
        if (result.ok) props.onStageReplacement?.(row.item_id, trimmed);
        setValidating(false);
      })();
    }, 450);
    return () => window.clearTimeout(timer);
  }, [replaceUrl, replacementFile, validation]);

  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      if (e.target instanceof HTMLInputElement || e.target instanceof HTMLTextAreaElement) {
        if (e.key === 'Escape') props.onClose();
        return;
      }
      if (e.key === 'ArrowLeft') props.onIndexChange(Math.max(0, props.index - 1));
      if (e.key === 'ArrowRight') props.onIndexChange(Math.min(props.queue.length - 1, props.index + 1));
      if (e.key === 'a' || e.key === 'A') void approve(false);
      if (e.key === 's' || e.key === 'S') void approve(true);
      if (e.key === 'u' || e.key === 'U') void undo();
      if (e.key === 'Escape') props.onClose();
    };
    window.addEventListener('keydown', onKey);
    return () => window.removeEventListener('keydown', onKey);
  }); // eslint-disable-line react-hooks/exhaustive-deps

  async function applyFile(file: File) {
    setReplacementFile(file);
    setReplaceUrl('');
    revokeValidationPreview(validation);
    setValidating(true);
    const result = await validateImageFile(file);
    setValidation(result);
    setValidating(false);
  }

  async function runFind() {
    setSearching(true);
    setShowFind(true);
    try {
      const list = await searchImageCandidates(row.item_name, row.category_slug, row.category_name);
      setCandidates(list);
    } finally {
      setSearching(false);
    }
  }

  async function approve(saveAndNext: boolean) {
    setActionError(null);
    try {
      let finalUrl = replaceUrl.trim();
      let storagePath: string | null = null;
      let sourceUrl: string | null = finalUrl || null;

      if (replacementFile && validation?.ok) {
        const webp = await optimizeImageToWebpBlob(replacementFile);
        finalUrl = await uploadCatalogWebp(row.item_id, props.token, webp);
        storagePath = finalUrl.split('/object/public/game-images/')[1]?.split('?')[0] ?? null;
        sourceUrl = 'admin:upload';
      } else if (validation?.ok && finalUrl) {
        if (ingestStorage && !finalUrl.includes('/storage/v1/object/public/game-images/')) {
          try {
            const ingested = await ingestUrlToStorage(row.item_id, props.token, finalUrl, optimizeImageToWebpBlob);
            finalUrl = ingested.publicUrl;
            storagePath = ingested.objectPath;
          } catch {
            /* keep external URL if mirror blocked */
          }
        }
      } else {
        setActionError(validation?.errors.join(' ') ?? 'Pick a valid replacement first');
        return;
      }

      await approveItemImage(props.token, row.item_id, finalUrl, {
        sourceUrl: sourceUrl ?? undefined,
        attribution: 'Image manager v2',
        licence: 'Admin reviewed',
        storagePath,
      });
      await props.onRefresh();
      props.onApproved();
      resetReplacement();
      if (saveAndNext && props.index < props.queue.length - 1) {
        props.onIndexChange(props.index + 1);
      }
    } catch (e) {
      setActionError(e instanceof Error ? e.message : String(e));
    }
  }

  async function undo() {
    setActionError(null);
    try {
      await undoItemImage(props.token, row.item_id);
      await props.onRefresh();
    } catch (e) {
      setActionError(e instanceof Error ? e.message : String(e));
    }
  }

  if (!row) return null;

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/85 p-2 sm:p-4">
      <div className="flex max-h-[96vh] w-full max-w-5xl flex-col overflow-hidden rounded-2xl border border-white/10 bg-[#12141A]">
        <header className="flex flex-wrap items-center justify-between gap-2 border-b border-white/10 px-4 py-3">
          <div>
            <h2 className="font-display text-lg">{row.item_name}</h2>
            <p className="text-xs text-white/50">
              {row.category_name} · {row.image_review_status} · {props.index + 1}/{props.queue.length}
            </p>
          </div>
          <div className="flex gap-2 text-xs text-white/40">
            <span>←/→ nav</span>
            <span>A approve</span>
            <span>S save+next</span>
            <span>U undo</span>
          </div>
        </header>

        <div className="flex-1 overflow-y-auto p-4">
          <div className="grid gap-4 lg:grid-cols-2">
            <div>
              <p className="mb-2 text-xs uppercase text-white/40">Current</p>
              {currentUrl ? (
                <img src={currentUrl} alt="" className="aspect-[3/4] w-full rounded-xl border border-white/10 object-cover" referrerPolicy="no-referrer" />
              ) : (
                <div className="flex aspect-[3/4] items-center justify-center rounded-xl border border-dashed border-white/20 text-sm text-white/40">Missing</div>
              )}
            </div>
            <div>
              <p className="mb-2 text-xs uppercase text-white/40">Replacement preview</p>
              <div
                className={`relative aspect-[3/4] w-full rounded-xl border ${dragOver ? 'border-[#B9F52C]' : 'border-white/10'} bg-[#0C0D10]`}
                onDragOver={(e) => {
                  e.preventDefault();
                  setDragOver(true);
                }}
                onDragLeave={() => setDragOver(false)}
                onDrop={(e) => {
                  e.preventDefault();
                  setDragOver(false);
                  const f = e.dataTransfer.files?.[0];
                  if (f) void applyFile(f);
                }}
                onPaste={(e) => {
                  const item = [...(e.clipboardData?.items ?? [])].find((i) => i.type.startsWith('image/'));
                  const f = item?.getAsFile();
                  if (f) void applyFile(f);
                }}
                tabIndex={0}
              >
                {replacementPreview ? (
                  <img src={replacementPreview} alt="" className="h-full w-full rounded-xl object-cover" />
                ) : (
                  <div className="flex h-full flex-col items-center justify-center gap-2 px-4 text-center text-xs text-white/40">
                    <p>Drop, paste, or upload an image</p>
                    <button type="button" className="rounded-lg bg-white/10 px-3 py-1" onClick={() => fileInputRef.current?.click()}>
                      Choose file
                    </button>
                  </div>
                )}
                <input
                  ref={fileInputRef}
                  type="file"
                  accept="image/*"
                  className="hidden"
                  onChange={(e) => {
                    const f = e.target.files?.[0];
                    if (f) void applyFile(f);
                  }}
                />
              </div>
              <label className="mt-2 flex items-center gap-2 text-xs text-white/50">
                <input type="checkbox" checked={ingestStorage} onChange={(e) => setIngestStorage(e.target.checked)} />
                Mirror external URLs to Supabase Storage (WebP) when possible
              </label>
            </div>
          </div>

          <div className="mt-4 space-y-2">
            <label className="text-xs uppercase text-white/40">Replace URL</label>
            <input
              className="w-full rounded-lg border border-white/10 bg-[#0C0D10] px-3 py-2 text-sm"
              value={replaceUrl}
              onChange={(e) => {
                setReplacementFile(null);
                setReplaceUrl(e.target.value);
              }}
              placeholder="https://..."
            />
          </div>

          {validating ? <p className="mt-2 text-xs text-white/50">Validating…</p> : null}
          {validation && !validation.ok ? (
            <ul className="mt-2 list-inside list-disc text-xs text-pink-300">
              {validation.errors.map((err) => (
                <li key={err}>{err}</li>
              ))}
            </ul>
          ) : null}
          {validation?.ok ? (
            <p className="mt-2 text-xs text-[#B9F52C]">
              OK · {validation.width}×{validation.height}
              {validation.mime ? ` · ${validation.mime}` : ''}
            </p>
          ) : null}
          {validation?.warnings.length ? (
            <ul className="mt-1 list-inside list-disc text-xs text-amber-200/80">
              {validation.warnings.map((w) => (
                <li key={w}>{w}</li>
              ))}
            </ul>
          ) : null}
          {actionError ? <p className="mt-2 text-xs text-pink-400">{actionError}</p> : null}

          <div className="mt-4 flex flex-wrap gap-2">
            <button type="button" className="rounded-lg bg-white/10 px-3 py-2 text-xs" onClick={() => void runFind()} disabled={searching}>
              {searching ? 'Searching…' : 'Find images'}
            </button>
            <button type="button" className="rounded-lg bg-[#B9F52C] px-3 py-2 text-xs font-bold text-[#0C0D10]" disabled={props.busy || !validation?.ok} onClick={() => void approve(false)}>
              Approve
            </button>
            <button type="button" className="rounded-lg bg-[#B9F52C]/80 px-3 py-2 text-xs font-bold text-[#0C0D10]" disabled={props.busy || !validation?.ok} onClick={() => void approve(true)}>
              Save &amp; next
            </button>
            <button type="button" className="rounded-lg border border-white/20 px-3 py-2 text-xs" onClick={() => void undo()}>
              Undo replacement
            </button>
            <button
              type="button"
              className="rounded-lg border border-pink-500/40 px-3 py-2 text-xs text-pink-300"
              onClick={() => void rejectItemImage(props.token, row.item_id, 'Rejected in review')}
            >
              Reject
            </button>
            <button
              type="button"
              className="rounded-lg border border-white/20 px-3 py-2 text-xs"
              onClick={() => void setItemExcluded(props.token, row.item_id, row.is_active)}
            >
              {row.is_active ? 'Disable' : 'Enable'}
            </button>
          </div>

          {showFind ? (
            <div className="mt-4">
              <p className="mb-2 text-xs uppercase text-white/40">Candidates</p>
              <div className="grid max-h-48 grid-cols-3 gap-2 overflow-y-auto sm:grid-cols-4">
                {candidates.map((c) => (
                  <button
                    key={c.url}
                    type="button"
                    className="overflow-hidden rounded-lg border border-white/10 text-left"
                    onClick={() => {
                      setReplacementFile(null);
                      setReplaceUrl(c.url);
                    }}
                  >
                    <img src={c.thumbUrl} alt="" className="aspect-[3/4] w-full object-cover" referrerPolicy="no-referrer" />
                    <span className="block truncate p-1 text-[9px] text-white/50">{c.source}</span>
                  </button>
                ))}
              </div>
            </div>
          ) : null}
        </div>

        <footer className="flex items-center justify-between border-t border-white/10 px-4 py-3">
          <button type="button" className="text-sm text-white/50" disabled={props.index === 0} onClick={() => props.onIndexChange(props.index - 1)}>
            ← Previous
          </button>
          <button type="button" className="text-sm text-white/50 underline" onClick={props.onClose}>
            Close
          </button>
          <button
            type="button"
            className="text-sm text-white/50"
            disabled={props.index >= props.queue.length - 1}
            onClick={() => props.onIndexChange(props.index + 1)}
          >
            Next →
          </button>
        </footer>
      </div>
    </div>
  );
}