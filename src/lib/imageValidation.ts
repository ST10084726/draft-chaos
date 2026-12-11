import { imageReferrerPolicy } from '@/lib/imageService';

export type ImageValidationResult = {
  ok: boolean;
  errors: string[];
  warnings: string[];
  width: number | null;
  height: number | null;
  mime: string | null;
  bytes: number | null;
  previewUrl: string | null;
  /** Display-only preview works but fetch/CORS may be blocked */
  displayOnly?: boolean;
};

const MIN_W = 200;
const MIN_H = 200;
const MAX_BYTES = 6 * 1024 * 1024;

function probeImageElement(url: string, timeoutMs = 12000): Promise<{ width: number; height: number } | null> {
  return new Promise((resolve) => {
    const img = new Image();
    const timer = window.setTimeout(() => {
      img.src = '';
      resolve(null);
    }, timeoutMs);
    img.onload = () => {
      clearTimeout(timer);
      resolve({ width: img.naturalWidth, height: img.naturalHeight });
    };
    img.onerror = () => {
      clearTimeout(timer);
      resolve(null);
    };
    img.referrerPolicy = imageReferrerPolicy(url);
    img.src = url;
  });
}

function probeBlobDimensions(blob: Blob): Promise<{ width: number; height: number } | null> {
  return new Promise((resolve) => {
    const url = URL.createObjectURL(blob);
    const img = new Image();
    img.onload = () => {
      URL.revokeObjectURL(url);
      resolve({ width: img.naturalWidth, height: img.naturalHeight });
    };
    img.onerror = () => {
      URL.revokeObjectURL(url);
      resolve(null);
    };
    img.src = url;
  });
}

export function revokeValidationPreview(result: ImageValidationResult | null): void {
  if (result?.previewUrl?.startsWith('blob:')) {
    URL.revokeObjectURL(result.previewUrl);
  }
}

export async function validateImageUrl(url: string): Promise<ImageValidationResult> {
  const trimmed = url.trim();
  if (!trimmed) {
    return {
      ok: false,
      errors: ['URL is empty'],
      warnings: [],
      width: null,
      height: null,
      mime: null,
      bytes: null,
      previewUrl: null,
    };
  }

  const errors: string[] = [];
  const warnings: string[] = [];

  try {
    const res = await fetch(trimmed, { mode: 'cors', credentials: 'omit' });
    if (!res.ok) errors.push(`Could not load image (HTTP ${res.status})`);
    const ct = (res.headers.get('content-type') ?? '').toLowerCase();
    if (ct.includes('text/html')) errors.push('URL returned HTML, not an image');
    const blob = await res.blob();
    if (blob.size > MAX_BYTES) errors.push('Image file is too large (max 6 MB)');
    if (blob.size < 512) warnings.push('Image file is very small');
    const mime = blob.type || ct || null;
    if (mime && !mime.startsWith('image/')) errors.push(`Unsupported content type: ${mime}`);
    const dims = await probeBlobDimensions(blob);
    if (!dims) errors.push('Could not decode image dimensions');
    else if (dims.width < MIN_W || dims.height < MIN_H) {
      errors.push(`Resolution too low (${dims.width}×${dims.height}; minimum ${MIN_W}×${MIN_H})`);
    }
    return {
      ok: errors.length === 0,
      errors,
      warnings,
      width: dims?.width ?? null,
      height: dims?.height ?? null,
      mime,
      bytes: blob.size,
      previewUrl: URL.createObjectURL(blob),
      displayOnly: false,
    };
  } catch (e) {
    const msg = e instanceof Error ? e.message : String(e);
    if (!/failed to fetch|cors|network/i.test(msg)) {
      return {
        ok: false,
        errors: [msg],
        warnings,
        width: null,
        height: null,
        mime: null,
        bytes: null,
        previewUrl: null,
      };
    }
  }

  const dims = await probeImageElement(trimmed);
  if (!dims) {
    return {
      ok: false,
      errors: ['Image could not be displayed in the browser'],
      warnings: ['Cross-origin fetch blocked — preview uses hotlink mode'],
      width: null,
      height: null,
      mime: null,
      bytes: null,
      previewUrl: trimmed,
      displayOnly: true,
    };
  }
  if (dims.width < MIN_W || dims.height < MIN_H) {
    return {
      ok: false,
      errors: [`Resolution too low (${dims.width}×${dims.height})`],
      warnings: ['Cross-origin fetch blocked'],
      width: dims.width,
      height: dims.height,
      mime: null,
      bytes: null,
      previewUrl: trimmed,
      displayOnly: true,
    };
  }
  return {
    ok: true,
    errors: [],
    warnings: ['Cross-origin fetch blocked — approve will save this URL; mirror-to-storage may need upload'],
    width: dims.width,
    height: dims.height,
    mime: null,
    bytes: null,
    previewUrl: trimmed,
    displayOnly: true,
  };
}

export async function validateImageFile(file: File): Promise<ImageValidationResult> {
  const errors: string[] = [];
  const warnings: string[] = [];
  if (!file.type.startsWith('image/')) errors.push('Not an image file');
  if (file.size > MAX_BYTES) errors.push('File too large (max 6 MB)');
  const dims = await probeBlobDimensions(file);
  if (!dims) errors.push('Could not decode image');
  else if (dims.width < MIN_W || dims.height < MIN_H) {
    errors.push(`Resolution too low (${dims.width}×${dims.height})`);
  }
  return {
    ok: errors.length === 0,
    errors,
    warnings,
    width: dims?.width ?? null,
    height: dims?.height ?? null,
    mime: file.type,
    bytes: file.size,
    previewUrl: URL.createObjectURL(file),
  };
}

export async function validateCurrentCatalogUrl(url: string | null | undefined): Promise<ImageValidationResult | null> {
  if (!url?.trim()) return null;
  return validateImageUrl(url.trim());
}