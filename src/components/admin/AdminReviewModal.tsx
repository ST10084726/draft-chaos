import { useEffect, useMemo, useRef, useState, type RefObject } from 'react';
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
import {
  revokeValidationPreview,
  validateCurrentCatalogUrl,
  validateImageFile,
  validateImageUrl,
  type ImageValidationResult,
} from '@/lib/imageValidation';
import { optimizeImageToWebpBlob } from '@/lib/imageWebp';
import type { ReviewDraftStore } from '@/lib/reviewDraft';

type SaveState = 'idle' | 'validating' | 'saving' | 'success' | 'error';

type Props = {
  queue: ImageCatalogRow[];
  queueTotal: number;
  index: number;
  token: string;
  busy: boolean;
  draftStore: ReviewDraftStore;
  onClose: () => void;
  onIndexChange: (index: number) => void;
  onPatchItem: (itemId: string, patch: Partial<ImageCatalogRow>) => void;
  onAfterPersist: () => Promise<void>;
  onStageReplacement?: (itemId: string, url: string) => void;
  /** Remove approved/rejected item from filtered queue; Save & Next keeps index on next row. */
  onQueueItemCompleted?: (itemId: string, saveAndNext: boolean) => void;
};

export function AdminReviewModal(props: Props) {
  const { draftStore, onStageReplacement } = props;
  const row = props.queue[props.index];
  const itemId = row?.item_id;

  const [replaceUrl, setReplaceUrl] = useState('');
  const [replacementFile, setReplacementFile] = useState<File | null>(null);
  const [validation, setValidation] = useState<ImageValidationResult | null>(null);
  const [validating, setValidating] = useState(false);
  const [candidates, setCandidates] = useState<ImageCandidate[]>([]);
  const [selectedCandidateUrl, setSelectedCandidateUrl] = useState<string | null>(null);
  const [searching, setSearching] = useState(false);
  const [showFind, setShowFind] = useState(false);
  const [dragOver, setDragOver] = useState(false);
  const [actionError, setActionError] = useState<string | null>(null);
  const [saveState, setSaveState] = useState<SaveState>('idle');
  const [successMsg, setSuccessMsg] = useState<string | null>(null);
  const [ingestStorage, setIngestStorage] = useState(true);
  const validationRef = useRef<ImageValidationResult | null>(null);
  const fileInputRef = useRef<HTMLInputElement>(null);
  const savingRef = useRef(false);

  const currentUrl = useMemo(
    () =>
      row
        ? resolveGameImageUrl({
            name: row.item_name,
            imageUrl: row.image_url,
            categorySlug: row.category_slug,
            imageVerified: row.image_verified,
            imageReviewStatus: row.image_review_status,
          })
        : null,
    [row],
  );

  const previewUrl: string | null =
    validation?.previewUrl ??
    (replaceUrl.trim() ? replaceUrl.trim() : null) ??
    (replacementFile ? (validation?.previewUrl ?? null) : null);

  useEffect(() => {
    validationRef.current = validation;
  }, [validation]);

  useEffect(() => {
    if (!itemId) return;
    const draft = draftStore.get(itemId);
    setReplaceUrl(draft.replaceUrl);
    setReplacementFile(null);
    setSelectedCandidateUrl(draft.candidateUrl);
    revokeValidationPreview(validationRef.current);
    setValidation(null);
    setActionError(null);
    setSuccessMsg(null);
    setSaveState('idle');
  }, [itemId, draftStore]);

  useEffect(() => {
    if (!itemId) return;
    draftStore.setUrl(itemId, replaceUrl);
  }, [replaceUrl, itemId, draftStore]);

  useEffect(() => {
    const trimmed = replaceUrl.trim();
    if (!trimmed || replacementFile) return;
    const timer = window.setTimeout(() => {
      void (async () => {
        setValidating(true);
        revokeValidationPreview(validationRef.current);
        const result = await validateImageUrl(trimmed);
        setValidation(result);
        if (result.ok) onStageReplacement?.(itemId!, trimmed);
        setValidating(false);
      })();
    }, 500);
    return () => window.clearTimeout(timer);
  }, [replaceUrl, replacementFile, itemId, onStageReplacement]);

  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      const tag = (e.target as HTMLElement)?.tagName;
      const typing = tag === 'INPUT' || tag === 'TEXTAREA' || (e.target as HTMLElement)?.isContentEditable;
      if (typing) return;
      if (e.key === 'ArrowLeft') tryNavigate(props.index - 1);
      if (e.key === 'ArrowRight') tryNavigate(props.index + 1);
      if (e.key === 'a' || e.key === 'A') void approve(false);
      if (e.key === 's' || e.key === 'S') void approve(true);
      if (e.key === 'u' || e.key === 'U') void undo();
      if (e.key === 'Escape') props.onClose();
    };
    window.addEventListener('keydown', onKey);
    return () => window.removeEventListener('keydown', onKey);
  });

  function tryNavigate(next: number) {
    if (next < 0 || next >= props.queue.length) return;
    if (itemId && props.draftStore.isDirty(itemId)) {
      const ok = window.confirm('Discard unsaved replacement URL for this item?');
      if (!ok) return;
      props.draftStore.clear(itemId);
    }
    props.onIndexChange(next);
  }

  async function applyFile(file: File) {
    setReplacementFile(file);
    setReplaceUrl('');
    revokeValidationPreview(validationRef.current);
    setValidating(true);
    const result = await validateImageFile(file);
    setValidation(result);
    setValidating(false);
  }

  async function runFind() {
    setSearching(true);
    setShowFind(true);
    setActionError(null);
    try {
      const list = await searchImageCandidates(row.item_name, row.category_slug, row.category_name);
      setCandidates(list);
      if (!list.length) {
        setActionError('No suitable candidates found — try upload or paste a direct image URL.');
      }
    } catch (e) {
      setActionError(e instanceof Error ? e.message : String(e));
    } finally {
      setSearching(false);
    }
  }

  function selectCandidate(c: ImageCandidate) {
    setReplacementFile(null);
    setSelectedCandidateUrl(c.url);
    props.draftStore.setCandidate(itemId!, c.url);
    setReplaceUrl(c.url);
  }

  async function resolveApprovalTarget(): Promise<{
    finalUrl: string;
    storagePath: string | null;
    sourceUrl: string | undefined;
    validation: ImageValidationResult;
  } | null> {
    if (replacementFile) {
      const v = validation ?? (await validateImageFile(replacementFile));
      if (!v.ok) return null;
      const webp = await optimizeImageToWebpBlob(replacementFile);
      const finalUrl = await uploadCatalogWebp(row.item_id, props.token, webp);
      const storagePath = finalUrl.split('/object/public/game-images/')[1]?.split('?')[0] ?? null;
      return { finalUrl, storagePath, sourceUrl: 'admin:upload', validation: v };
    }

    const trimmed = replaceUrl.trim();
    if (trimmed) {
      const v = validation ?? (await validateImageUrl(trimmed));
      if (!v.ok) return null;
      let finalUrl = trimmed;
      let storagePath: string | null = null;
      if (ingestStorage && !v.displayOnly && !finalUrl.includes('/storage/v1/object/public/game-images/')) {
        try {
          const ingested = await ingestUrlToStorage(row.item_id, props.token, finalUrl, optimizeImageToWebpBlob);
          finalUrl = ingested.publicUrl;
          storagePath = ingested.objectPath;
        } catch {
          /* keep external URL */
        }
      }
      return { finalUrl, storagePath, sourceUrl: trimmed, validation: v };
    }

    if (row.image_url?.trim()) {
      const v = (await validateCurrentCatalogUrl(row.image_url)) ?? {
        ok: true,
        errors: [],
        warnings: ['Approving current catalog URL without re-upload'],
        width: null,
        height: null,
        mime: null,
        bytes: null,
        previewUrl: row.image_url,
      };
      if (!v.ok) return null;
      return {
        finalUrl: row.image_url.trim(),
        storagePath: null,
        sourceUrl: row.image_url,
        validation: v,
      };
    }

    return null;
  }

  async function approve(saveAndNext: boolean) {
    if (savingRef.current) return;
    setActionError(null);
    setSuccessMsg(null);
    setSaveState('validating');
    savingRef.current = true;
    try {
      const resolved = await resolveApprovalTarget();
      if (!resolved) {
        setSaveState('error');
        setActionError(
          validation?.errors.join(' ') ?? 'Enter a replacement URL, upload an image, or approve the current image.',
        );
        return;
      }
      setSaveState('saving');
      const result = await approveItemImage(props.token, row.item_id, resolved.finalUrl, {
        sourceUrl: resolved.sourceUrl,
        attribution: 'Image manager review',
        licence: 'Admin reviewed',
        storagePath: resolved.storagePath,
      });
      props.onPatchItem(row.item_id, {
        image_url: result.image_url,
        image_review_status: 'approved',
        image_verified: true,
      });
      props.draftStore.clear(row.item_id);
      setReplaceUrl('');
      setReplacementFile(null);
      revokeValidationPreview(validationRef.current);
      setValidation(null);
      await props.onAfterPersist();
      setSaveState('success');
      setSuccessMsg('Image approved and saved.');
      if (props.onQueueItemCompleted) {
        props.onQueueItemCompleted(row.item_id, saveAndNext);
      } else if (saveAndNext && props.index < props.queue.length - 1) {
        props.onIndexChange(props.index + 1);
      }
    } catch (e) {
      setSaveState('error');
      const msg = e instanceof Error ? e.message : String(e);
      setActionError(`Image could not be saved — ${msg}`);
    } finally {
      savingRef.current = false;
    }
  }

  async function undo() {
    setActionError(null);
    setSuccessMsg(null);
    setSaveState('saving');
    try {
      const result = await undoItemImage(props.token, row.item_id);
      props.onPatchItem(row.item_id, {
        image_url: result.restored_image_url,
        image_review_status: 'pending',
        image_verified: false,
      });
      await props.onAfterPersist();
      setSaveState('success');
      setSuccessMsg('Restored previous persisted image.');
    } catch (e) {
      setSaveState('error');
      setActionError(e instanceof Error ? e.message : String(e));
    }
  }

  async function rejectItem() {
    setActionError(null);
    try {
      await rejectItemImage(props.token, row.item_id, 'Rejected in image manager');
      props.onPatchItem(row.item_id, { image_review_status: 'rejected', image_verified: false });
      await props.onAfterPersist();
      setSuccessMsg('Marked as rejected (item still active).');
    } catch (e) {
      setActionError(e instanceof Error ? e.message : String(e));
    }
  }

  async function toggleDisabled() {
    if (row.is_active && !window.confirm(`Disable "${row.item_name}" from future drafts?`)) return;
    setActionError(null);
    try {
      await setItemExcluded(props.token, row.item_id, row.is_active);
      props.onPatchItem(row.item_id, { is_active: !row.is_active });
      await props.onAfterPersist();
    } catch (e) {
      setActionError(e instanceof Error ? e.message : String(e));
    }
  }

  if (!row) return null;

  const canApprove =
    !savingRef.current &&
    !props.busy &&
    (validation?.ok || Boolean(replaceUrl.trim()) || Boolean(replacementFile) || Boolean(row.image_url));

  return (
    <div className="fixed inset-0 z-50 flex items-end justify-center bg-black/90 p-0 sm:items-center sm:p-4">
      <ReviewModalShell
        row={row}
        index={props.index}
        queueLen={props.queue.length}
        queueTotal={props.queueTotal}
        currentUrl={currentUrl}
        previewUrl={previewUrl}
        replaceUrl={replaceUrl}
        setReplaceUrl={(v) => {
          setReplacementFile(null);
          setReplaceUrl(v);
        }}
        dragOver={dragOver}
        setDragOver={setDragOver}
        applyFile={applyFile}
        fileInputRef={fileInputRef}
        ingestStorage={ingestStorage}
        setIngestStorage={setIngestStorage}
        validating={validating}
        validation={validation}
        saveState={saveState}
        successMsg={successMsg}
        actionError={actionError}
        showFind={showFind}
        searching={searching}
        runFind={runFind}
        candidates={candidates}
        selectedCandidateUrl={selectedCandidateUrl}
        selectCandidate={selectCandidate}
        canApprove={canApprove}
        onApprove={() => void approve(false)}
        onSaveNext={() => void approve(true)}
        onUndo={() => void undo()}
        onReject={() => void rejectItem()}
        onToggleDisabled={() => void toggleDisabled()}
        onPrev={() => tryNavigate(props.index - 1)}
        onNext={() => tryNavigate(props.index + 1)}
        onClose={props.onClose}
        prevDisabled={props.index === 0}
        nextDisabled={props.index >= props.queue.length - 1}
        rowActive={row.is_active}
      />
    </div>
  );
}

function ReviewModalShell(p: {
  row: ImageCatalogRow;
  index: number;
  queueLen: number;
  queueTotal: number;
  currentUrl: string | null;
  previewUrl: string | null;
  replaceUrl: string;
  setReplaceUrl: (v: string) => void;
  dragOver: boolean;
  setDragOver: (v: boolean) => void;
  applyFile: (f: File) => void;
  fileInputRef: RefObject<HTMLInputElement>;
  ingestStorage: boolean;
  setIngestStorage: (v: boolean) => void;
  validating: boolean;
  validation: ImageValidationResult | null;
  saveState: SaveState;
  successMsg: string | null;
  actionError: string | null;
  showFind: boolean;
  searching: boolean;
  runFind: () => void;
  candidates: ImageCandidate[];
  selectedCandidateUrl: string | null;
  selectCandidate: (c: ImageCandidate) => void;
  canApprove: boolean;
  onApprove: () => void;
  onSaveNext: () => void;
  onUndo: () => void;
  onReject: () => void;
  onToggleDisabled: () => void;
  onPrev: () => void;
  onNext: () => void;
  onClose: () => void;
  prevDisabled: boolean;
  nextDisabled: boolean;
  rowActive: boolean;
}) {
  return (
    <div className="admin-modal flex max-h-[100dvh] w-full max-w-6xl flex-col overflow-hidden rounded-t-2xl border border-white/10 bg-[#12141A] sm:max-h-[94vh] sm:rounded-2xl">
      <header className="sticky top-0 z-10 flex items-center justify-between gap-3 border-b border-white/10 bg-[#12141A]/95 px-4 py-3 backdrop-blur-sm">
        <div className="min-w-0">
          <h2 className="truncate font-display text-lg text-[#F5F5F5]">{p.row.item_name}</h2>
          <p className="truncate text-xs text-white/50">
            {p.row.category_name} · {p.row.image_review_status} · {p.index + 1}/{p.queueLen}
            {p.queueTotal > p.queueLen ? ` (${p.queueTotal} total)` : ''}
          </p>
        </div>
        <button type="button" className="shrink-0 text-xs text-white/40 underline" onClick={p.onClose}>
          Close
        </button>
      </header>

      <div className="admin-modal-scroll flex-1 overflow-y-auto px-4 py-4">
        <div className="grid gap-4 md:grid-cols-2">
          <figure className="m-0">
            <figcaption className="mb-2 text-xs uppercase tracking-wide text-white/40">Current</figcaption>
            <div className="mx-auto max-h-[min(52vh,420px)] w-full max-w-[280px] overflow-hidden rounded-xl border border-white/10 bg-[#0C0D10]">
              {p.currentUrl ? (
                <img src={p.currentUrl} alt="" className="h-full max-h-[min(52vh,420px)] w-full object-cover object-top" referrerPolicy="no-referrer" />
              ) : (
                <div className="flex aspect-[3/4] items-center justify-center text-sm text-white/40">Missing</div>
              )}
            </div>
          </figure>
          <figure className="m-0">
            <figcaption className="mb-2 text-xs uppercase tracking-wide text-white/40">Replacement</figcaption>
            <ReviewDropZone preview={p.previewUrl} dragOver={p.dragOver} setDragOver={p.setDragOver} applyFile={p.applyFile} fileInputRef={p.fileInputRef} />
          </figure>
        </div>

        <div className="mt-4">
          <label className="text-xs uppercase text-white/40">Replace URL</label>
          <input
            className="mt-1 w-full rounded-lg border border-white/10 bg-[#0C0D10] px-3 py-2.5 text-sm"
            value={p.replaceUrl}
            onChange={(e) => p.setReplaceUrl(e.target.value)}
            placeholder="https://… or use Find / upload"
            spellCheck={false}
          />
          <label className="mt-2 flex items-center gap-2 text-xs text-white/50">
            <input type="checkbox" checked={p.ingestStorage} onChange={(e) => p.setIngestStorage(e.target.checked)} />
            Mirror to Supabase Storage when CORS allows
          </label>
        </div>

        <ReviewValidationStatus validating={p.validating} validation={p.validation} saveState={p.saveState} successMsg={p.successMsg} actionError={p.actionError} />

        <div className="mt-3 flex flex-wrap gap-2">
          <button type="button" className="rounded-lg bg-white/10 px-3 py-2 text-xs" onClick={p.runFind} disabled={p.searching}>
            {p.searching ? 'Searching…' : 'Find images'}
          </button>
        </div>

        {p.showFind ? (
          <div className="mt-3">
            <p className="mb-2 text-xs uppercase text-white/40">Candidates</p>
            <div className="flex gap-2 overflow-x-auto pb-2">
              {p.candidates.map((c) => (
                <button
                  key={c.url}
                  type="button"
                  onClick={() => p.selectCandidate(c)}
                  className={`w-24 shrink-0 overflow-hidden rounded-lg border text-left transition ${
                    p.selectedCandidateUrl === c.url ? 'border-[#B9F52C] ring-1 ring-[#B9F52C]/50' : 'border-white/10'
                  }`}
                >
                  <img src={c.thumbUrl} alt="" className="aspect-[3/4] w-full object-cover" referrerPolicy="no-referrer" />
                  <span className="block truncate px-1 py-0.5 text-[9px] text-white/50">{c.source}</span>
                  {c.width && c.height ? (
                    <span className="block px-1 text-[8px] text-white/30">
                      {c.width}×{c.height}
                    </span>
                  ) : null}
                </button>
              ))}
            </div>
          </div>
        ) : null}

        <ReviewSecondaryActions onReject={p.onReject} onUndo={p.onUndo} onToggleDisabled={p.onToggleDisabled} rowActive={p.rowActive} />
      </div>

      <footer className="sticky bottom-0 z-10 flex flex-wrap items-center justify-between gap-2 border-t border-white/10 bg-[#12141A]/95 px-4 py-3 backdrop-blur-sm">
        <button type="button" className="text-sm text-white/50 disabled:opacity-30" disabled={p.prevDisabled} onClick={p.onPrev}>
          ← Previous
        </button>
        <div className="flex flex-wrap justify-center gap-2">
          <button
            type="button"
            className="rounded-lg bg-[#B9F52C] px-4 py-2 text-sm font-bold text-[#0C0D10] disabled:opacity-40"
            disabled={!p.canApprove}
            onClick={p.onApprove}
          >
            Approve
          </button>
          <button
            type="button"
            className="rounded-lg bg-[#B9F52C]/85 px-4 py-2 text-sm font-bold text-[#0C0D10] disabled:opacity-40"
            disabled={!p.canApprove}
            onClick={p.onSaveNext}
          >
            Save &amp; next
          </button>
        </div>
        <button type="button" className="text-sm text-white/50 disabled:opacity-30" disabled={p.nextDisabled} onClick={p.onNext}>
          Next →
        </button>
      </footer>
    </div>
  );
}

function ReviewDropZone(props: {
  preview: string | null;
  dragOver: boolean;
  setDragOver: (v: boolean) => void;
  applyFile: (f: File) => void;
  fileInputRef: RefObject<HTMLInputElement>;
}) {
  return (
    <div
      className={`mx-auto max-h-[min(52vh,420px)] w-full max-w-[280px] overflow-hidden rounded-xl border ${
        props.dragOver ? 'border-[#B9F52C]' : 'border-white/10'
      } bg-[#0C0D10]`}
      onDragOver={(e) => {
        e.preventDefault();
        props.setDragOver(true);
      }}
      onDragLeave={() => props.setDragOver(false)}
      onDrop={(e) => {
        e.preventDefault();
        props.setDragOver(false);
        const f = e.dataTransfer.files?.[0];
        if (f) props.applyFile(f);
      }}
      onPaste={(e) => {
        const item = [...(e.clipboardData?.items ?? [])].find((i) => i.type.startsWith('image/'));
        const f = item?.getAsFile();
        if (f) props.applyFile(f);
      }}
      tabIndex={0}
    >
      {props.preview ? (
        <img src={props.preview} alt="" className="h-full max-h-[min(52vh,420px)] w-full object-cover object-top" referrerPolicy="no-referrer" />
      ) : (
        <div className="flex aspect-[3/4] flex-col items-center justify-center gap-2 px-3 text-center text-xs text-white/40">
          <p>Drop, paste (Ctrl+V), or upload</p>
          <button type="button" className="rounded-lg bg-white/10 px-3 py-1" onClick={() => props.fileInputRef.current?.click()}>
            Upload image
          </button>
        </div>
      )}
      <input
        ref={props.fileInputRef}
        type="file"
        accept="image/*"
        className="hidden"
        onChange={(e) => {
          const f = e.target.files?.[0];
          if (f) props.applyFile(f);
        }}
      />
    </div>
  );
}

function ReviewValidationStatus(props: {
  validating: boolean;
  validation: ImageValidationResult | null;
  saveState: SaveState;
  successMsg: string | null;
  actionError: string | null;
}) {
  return (
    <div className="mt-3 min-h-[2.5rem] text-xs">
      {props.saveState === 'validating' || props.validating ? <p className="text-white/50">Validating image…</p> : null}
      {props.saveState === 'saving' ? <p className="text-white/50">Saving image…</p> : null}
      {props.successMsg ? <p className="text-[#B9F52C]">{props.successMsg}</p> : null}
      {props.validation && !props.validation.ok
        ? props.validation.errors.map((err) => (
            <p key={err} className="text-pink-300">
              {err}
            </p>
          ))
        : null}
      {props.validation?.ok ? (
        <p className="text-[#B9F52C]">
          OK · {props.validation.width}×{props.validation.height}
          {props.validation.displayOnly ? ' · preview only (CORS)' : ''}
        </p>
      ) : null}
      {props.actionError ? <p className="text-pink-400">{props.actionError}</p> : null}
    </div>
  );
}

function ReviewSecondaryActions(props: {
  onReject: () => void;
  onUndo: () => void;
  onToggleDisabled: () => void;
  rowActive: boolean;
}) {
  return (
    <div className="mt-6 border-t border-white/5 pt-4">
      <p className="mb-2 text-[10px] uppercase text-white/30">Secondary actions</p>
      <div className="flex flex-wrap gap-2">
        <button type="button" className="rounded-lg border border-white/15 px-3 py-1.5 text-xs" onClick={props.onUndo}>
          Undo replacement
        </button>
        <button type="button" className="rounded-lg border border-pink-500/40 px-3 py-1.5 text-xs text-pink-300" onClick={props.onReject}>
          Reject image
        </button>
        <button type="button" className="rounded-lg border border-white/15 px-3 py-1.5 text-xs text-white/70" onClick={props.onToggleDisabled}>
          {props.rowActive ? 'Disable item' : 'Enable item'}
        </button>
      </div>
    </div>
  );
}