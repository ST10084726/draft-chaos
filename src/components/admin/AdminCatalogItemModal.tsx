import { useEffect, useMemo, useRef, useState } from 'react';
import { AdminCategoryCombobox, type CategoryOption } from '@/components/admin/AdminCategoryCombobox';
import {
  approveItemImage,
  createCatalogItem,
  updateCatalogItem,
  type CatalogItemWritePayload,
  type ImageCatalogRow,
} from '@/lib/imageAdminApi';
import { searchImageCandidates, type ImageCandidate } from '@/lib/imageCandidateSearch';
import { ingestUrlToStorage, uploadCatalogWebp } from '@/lib/imageStorageUpload';
import {
  revokeValidationPreview,
  validateImageFile,
  validateImageUrl,
  type ImageValidationResult,
} from '@/lib/imageValidation';
import { imageReferrerPolicy } from '@/lib/imageService';
import { optimizeImageToWebpBlob } from '@/lib/imageWebp';
import {
  defaultCatalogItemForm,
  memeTagForPrice,
  validateCatalogItemForm,
  type CatalogItemFormValues,
} from '@/lib/catalogItemForm';

type Props = {
  mode: 'add' | 'edit';
  token: string;
  categoryOptions: CategoryOption[];
  initial?: Partial<CatalogItemFormValues>;
  editItemId?: string;
  editRow?: ImageCatalogRow | null;
  onClose: () => void;
  onSaved: (message: string) => void;
  onSaveAndAnother?: () => void;
};

export function catalogRowToForm(row: ImageCatalogRow): CatalogItemFormValues {
  return defaultCatalogItemForm({
    name: row.item_name,
    categoryId: row.category_id ?? '',
    categorySlug: row.category_slug,
    sourceFranchise: row.source_franchise ?? '',
    description: row.description ?? '',
    price: row.price ?? 5,
    imageUrl: row.image_url ?? '',
    imageAttribution: row.image_attribution ?? '',
    imageSourceUrl: row.image_source_url ?? '',
    isActive: row.is_active,
    approveImage: row.image_review_status === 'approved',
  });
}

export function AdminCatalogItemModal(props: Props) {
  const [form, setForm] = useState<CatalogItemFormValues>(() =>
    defaultCatalogItemForm(props.initial),
  );
  const [replacementFile, setReplacementFile] = useState<File | null>(null);
  const [validation, setValidation] = useState<ImageValidationResult | null>(null);
  const [validating, setValidating] = useState(false);
  const [candidates, setCandidates] = useState<ImageCandidate[]>([]);
  const [searching, setSearching] = useState(false);
  const [showFind, setShowFind] = useState(false);
  const [dragOver, setDragOver] = useState(false);
  const [saveState, setSaveState] = useState<'idle' | 'saving' | 'success' | 'error'>('idle');
  const [error, setError] = useState<string | null>(null);
  const [ingestStorage, setIngestStorage] = useState(false);
  const savingRef = useRef(false);
  const validationRef = useRef<ImageValidationResult | null>(null);

  const previewUrl = useMemo(
    (): string | null =>
      validation?.previewUrl ?? (form.imageUrl.trim() ? form.imageUrl.trim() : null),
    [validation, form.imageUrl],
  );

  useEffect(() => {
    validationRef.current = validation;
  }, [validation]);

  useEffect(() => {
    if (props.editRow && props.mode === 'edit') {
      setForm(catalogRowToForm(props.editRow));
    }
  }, [props.editRow, props.mode]);

  useEffect(() => {
    const trimmed = form.imageUrl.trim();
    if (!trimmed || replacementFile) return;
    const timer = window.setTimeout(() => {
      void (async () => {
        setValidating(true);
        revokeValidationPreview(validationRef.current);
        setValidation(await validateImageUrl(trimmed));
        setValidating(false);
      })();
    }, 450);
    return () => window.clearTimeout(timer);
  }, [form.imageUrl, replacementFile]);

  function patch(partial: Partial<CatalogItemFormValues>) {
    setForm((prev) => ({ ...prev, ...partial }));
  }

  async function applyFile(file: File) {
    setReplacementFile(file);
    revokeValidationPreview(validationRef.current);
    const result = await validateImageFile(file);
    setValidation(result);
    if (result.ok && result.previewUrl) {
      patch({ imageUrl: result.previewUrl, approveImage: false });
    }
  }

  async function runFind() {
    if (!form.name.trim()) {
      setError('Enter an item name before Find Images.');
      return;
    }
    setSearching(true);
    setShowFind(true);
    setError(null);
    try {
      const slug = form.categorySlug || 'childhood-crushes';
      const catName =
        props.categoryOptions.find((o) => o.categorySlug === slug)?.categoryName ?? 'Catalog';
      const list = await searchImageCandidates(form.name.trim(), slug, catName);
      setCandidates(list.slice(0, 12));
    } finally {
      setSearching(false);
    }
  }

  function buildPayload(approveImage: boolean): CatalogItemWritePayload {
    return {
      categoryId: form.categoryId,
      name: form.name.trim(),
      price: form.price,
      description: form.description,
      sourceFranchise: form.sourceFranchise,
      memeTag: memeTagForPrice(form.price),
      isActive: form.isActive,
      imageUrl: form.imageUrl.trim(),
      imageSourceUrl: form.imageSourceUrl,
      imageAttribution: form.imageAttribution,
      approveImage,
    };
  }

  async function resolveFinalImage(itemId: string, approveImage: boolean): Promise<void> {
    if (replacementFile && validation?.ok) {
      const webp = await optimizeImageToWebpBlob(replacementFile);
      const publicUrl = await uploadCatalogWebp(itemId, props.token, webp);
      await approveItemImage(props.token, itemId, publicUrl, {
        attribution: form.imageAttribution || 'Catalog manager upload',
        licence: 'Admin uploaded',
        storagePath: publicUrl,
      });
      return;
    }
    const url = form.imageUrl.trim();
    if (!url) return;
    if (ingestStorage && approveImage) {
      const { publicUrl, objectPath } = await ingestUrlToStorage(
        itemId,
        props.token,
        url,
        optimizeImageToWebpBlob,
      );
      await approveItemImage(props.token, itemId, publicUrl, {
        sourceUrl: url,
        attribution: form.imageAttribution || 'Catalog manager',
        storagePath: objectPath,
      });
      return;
    }
    if (approveImage) {
      await approveItemImage(props.token, itemId, url, {
        sourceUrl: form.imageSourceUrl || url,
        attribution: form.imageAttribution || 'Catalog manager approval',
      });
    }
  }

  async function persist(andAnother: boolean) {
    if (savingRef.current) return;
    const errs = validateCatalogItemForm(form, props.mode === 'add' ? 'create' : 'edit');
    const needsImageOk = form.approveImage || Boolean(replacementFile);
    if (needsImageOk && !validation?.ok && !replacementFile) {
      errs.push('Image validation failed — fix URL/upload or save without approving.');
    }
    if (errs.length) {
      setError(errs.join(' '));
      setSaveState('error');
      return;
    }
    setError(null);
    setSaveState('saving');
    savingRef.current = true;
    try {
      const approveImage = form.approveImage && Boolean(validation?.ok || replacementFile);
      let itemId = props.editItemId;
      const basePayload = buildPayload(false);
      if (replacementFile) basePayload.imageUrl = '';
      if (props.mode === 'add') {
        const created = await createCatalogItem(props.token, basePayload);
        itemId = created.item_id;
      } else if (itemId) {
        await updateCatalogItem(props.token, itemId, basePayload);
      }
      if (!itemId) throw new Error('Missing item id.');
      if (replacementFile || (approveImage && form.imageUrl.trim())) {
        await resolveFinalImage(itemId, approveImage);
      }
      if (form.isActive) {
        await updateCatalogItem(props.token, itemId, {
          ...buildPayload(approveImage),
          isActive: true,
          approveImage: false,
        });
      }
      setSaveState('success');
      props.onSaved(props.mode === 'add' ? `Added “${form.name.trim()}” to the catalog.` : 'Item updated.');
      if (andAnother && props.onSaveAndAnother) {
        setForm(defaultCatalogItemForm(props.initial));
        setReplacementFile(null);
        setValidation(null);
        setSaveState('idle');
        props.onSaveAndAnother();
      } else {
        props.onClose();
      }
    } catch (e) {
      setSaveState('error');
      setError(formatCatalogError(e));
    } finally {
      savingRef.current = false;
    }
  }

  return (
    <div className="fixed inset-0 z-[60] flex items-end justify-center bg-black/90 p-0 sm:items-center sm:p-4">
      <div className="admin-modal flex max-h-[100dvh] w-full max-w-3xl flex-col overflow-hidden rounded-t-2xl border border-white/10 bg-[#12141A] sm:max-h-[92vh] sm:rounded-2xl">
        <header className="sticky top-0 z-10 border-b border-white/10 bg-[#12141A]/95 px-4 py-3 backdrop-blur-sm">
          <h2 className="font-display text-lg text-[#B9F52C]">
            {props.mode === 'add' ? 'Add catalog item' : 'Edit catalog item'}
          </h2>
        </header>
        <div className="admin-modal-scroll flex-1 space-y-4 overflow-y-auto px-4 py-4">
          <div className="grid gap-3 sm:grid-cols-2">
            <label className="block sm:col-span-2">
              <span className="text-xs uppercase text-white/40">Item name *</span>
              <input
                className="mt-1 w-full rounded-lg border border-white/10 bg-[#0C0D10] px-3 py-2 text-sm"
                value={form.name}
                onChange={(e) => patch({ name: e.target.value })}
              />
            </label>
            <div>
              <span className="text-xs uppercase text-white/40">Category *</span>
              <div className="mt-1">
                <AdminCategoryCombobox
                  options={props.categoryOptions}
                  selectedId={form.categoryId || null}
                  onChange={({ categoryId, categorySlug }) =>
                    patch({
                      categoryId: categoryId ?? '',
                      categorySlug: categorySlug ?? '',
                    })
                  }
                />
              </div>
            </div>
            <label className="block">
              <span className="text-xs uppercase text-white/40">Base price ($1–$10) *</span>
              <input
                type="number"
                min={1}
                max={10}
                className="mt-1 w-full rounded-lg border border-white/10 bg-[#0C0D10] px-3 py-2 text-sm"
                value={form.price}
                onChange={(e) => patch({ price: Number(e.target.value) })}
              />
            </label>
            <label className="block sm:col-span-2">
              <span className="text-xs uppercase text-white/40">Franchise / show / game</span>
              <input
                className="mt-1 w-full rounded-lg border border-white/10 bg-[#0C0D10] px-3 py-2 text-sm"
                value={form.sourceFranchise}
                onChange={(e) => patch({ sourceFranchise: e.target.value })}
              />
            </label>
            <label className="block sm:col-span-2">
              <span className="text-xs uppercase text-white/40">Description</span>
              <textarea
                rows={2}
                className="mt-1 w-full rounded-lg border border-white/10 bg-[#0C0D10] px-3 py-2 text-sm"
                value={form.description}
                onChange={(e) => patch({ description: e.target.value })}
              />
            </label>
          </div>

          <div className="grid gap-4 md:grid-cols-2">
            <CatalogImageDrop
              preview={previewUrl}
              dragOver={dragOver}
              setDragOver={setDragOver}
              applyFile={applyFile}
            />
            <div>
              <label className="text-xs uppercase text-white/40">Image URL</label>
              <input
                className="mt-1 w-full rounded-lg border border-white/10 bg-[#0C0D10] px-3 py-2 text-sm"
                value={form.imageUrl}
                onChange={(e) => {
                  setReplacementFile(null);
                  patch({ imageUrl: e.target.value, approveImage: false });
                }}
                spellCheck={false}
              />
              <label className="mt-2 block text-xs uppercase text-white/40">Attribution</label>
              <input
                className="mt-1 w-full rounded-lg border border-white/10 bg-[#0C0D10] px-3 py-2 text-sm"
                value={form.imageAttribution}
                onChange={(e) => patch({ imageAttribution: e.target.value })}
              />
              <label className="mt-2 block text-xs uppercase text-white/40">Source page URL</label>
              <input
                className="mt-1 w-full rounded-lg border border-white/10 bg-[#0C0D10] px-3 py-2 text-sm"
                value={form.imageSourceUrl}
                onChange={(e) => patch({ imageSourceUrl: e.target.value })}
              />
              <label className="mt-3 flex items-center gap-2 text-xs text-white/55">
                <input
                  type="checkbox"
                  checked={form.approveImage}
                  onChange={(e) => patch({ approveImage: e.target.checked })}
                />
                Approve image on save
              </label>
              <label className="mt-2 flex items-center gap-2 text-xs text-white/55">
                <input type="checkbox" checked={form.isActive} onChange={(e) => patch({ isActive: e.target.checked })} />
                Active in future games
              </label>
              <label className="mt-2 flex items-center gap-2 text-xs text-white/55">
                <input type="checkbox" checked={ingestStorage} onChange={(e) => setIngestStorage(e.target.checked)} />
                Mirror approved URL to storage when CORS allows
              </label>
            </div>
          </div>

          <CatalogValidationStatus validating={validating} validation={validation} />

          <CatalogFindRow searching={searching} runFind={runFind} />
          {showFind ? (
            <div className="flex gap-2 overflow-x-auto pb-2">
              {candidates.map((c) => (
                <button
                  key={c.url}
                  type="button"
                  className="w-20 shrink-0 overflow-hidden rounded-lg border border-white/10"
                  onClick={() => {
                    patch({ imageUrl: c.url, imageSourceUrl: c.sourcePageUrl ?? c.url, approveImage: false });
                    setReplacementFile(null);
                  }}
                >
                  <img src={c.thumbUrl} alt="" className="aspect-[3/4] w-full object-cover" referrerPolicy={imageReferrerPolicy(c.thumbUrl)} />
                </button>
              ))}
            </div>
          ) : null}

          {error ? <p className="text-sm text-pink-400">{error}</p> : null}
          {saveState === 'saving' ? <p className="text-sm text-white/50">Saving…</p> : null}
        </div>
        <footer className="sticky bottom-0 flex flex-wrap gap-2 border-t border-white/10 bg-[#12141A]/95 px-4 py-3">
          <button type="button" className="rounded-lg border border-white/15 px-4 py-2 text-sm" onClick={props.onClose}>
            Cancel
          </button>
          <button
            type="button"
            className="rounded-lg bg-[#B9F52C] px-4 py-2 text-sm font-bold text-[#0C0D10] disabled:opacity-40"
            disabled={saveState === 'saving'}
            onClick={() => void persist(false)}
          >
            {props.mode === 'add' ? 'Add to catalog' : 'Save changes'}
          </button>
          {props.mode === 'add' ? (
            <button
              type="button"
              className="rounded-lg bg-[#B9F52C]/80 px-4 py-2 text-sm font-bold text-[#0C0D10] disabled:opacity-40"
              disabled={saveState === 'saving'}
              onClick={() => void persist(true)}
            >
              Save &amp; add another
            </button>
          ) : null}
        </footer>
      </div>
    </div>
  );
}

function formatCatalogError(e: unknown): string {
  const msg = e instanceof Error ? e.message : String(e);
  if (/DUPLICATE_ITEM_IN_CATEGORY/i.test(msg)) return 'An item with this name already exists in that category.';
  if (/VALIDATION_PRICE_RANGE/i.test(msg)) return 'Price must be between $1 and $10.';
  if (/VALIDATION_NAME_REQUIRED/i.test(msg)) return 'Item name is required.';
  return `Could not save — ${msg}`;
}

function CatalogImageDrop(props: {
  preview: string | null;
  dragOver: boolean;
  setDragOver: (v: boolean) => void;
  applyFile: (f: File) => void;
}) {
  return (
    <div
      className={`max-h-52 overflow-hidden rounded-xl border ${props.dragOver ? 'border-[#B9F52C]' : 'border-white/10'} bg-[#0C0D10]`}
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
        const f = [...(e.clipboardData?.items ?? [])].find((i) => i.type.startsWith('image/'))?.getAsFile();
        if (f) props.applyFile(f);
      }}
      tabIndex={0}
    >
      {props.preview ? (
        <img src={props.preview} alt="" className="max-h-52 w-full object-cover object-top" referrerPolicy={imageReferrerPolicy(props.preview)} />
      ) : (
        <div className="flex aspect-[3/4] items-center justify-center px-3 text-center text-xs text-white/40">
          Drop, paste, or upload an image
        </div>
      )}
      <label className="block border-t border-white/5 p-2 text-center text-xs text-[#B9F52C]">
        <input
          type="file"
          accept="image/*"
          className="hidden"
          onChange={(e) => {
            const f = e.target.files?.[0];
            if (f) props.applyFile(f);
          }}
        />
        <span className="cursor-pointer">Upload image</span>
      </label>
    </div>
  );
}

function CatalogValidationStatus(props: { validating: boolean; validation: ImageValidationResult | null }) {
  return (
    <div className="text-xs text-white/50">
      {props.validating ? <p>Validating image…</p> : null}
      {props.validation?.ok ? (
        <p className="text-[#B9F52C]">
          Image OK · {props.validation.width}×{props.validation.height}
        </p>
      ) : null}
      {props.validation && !props.validation.ok
        ? props.validation.errors.map((err) => (
            <p key={err} className="text-pink-300">
              {err}
            </p>
          ))
        : null}
    </div>
  );
}

function CatalogFindRow(props: { searching: boolean; runFind: () => void }) {
  return (
    <button type="button" className="rounded-lg bg-white/10 px-3 py-2 text-xs" onClick={props.runFind} disabled={props.searching}>
      {props.searching ? 'Searching…' : 'Find images'}
    </button>
  );
}