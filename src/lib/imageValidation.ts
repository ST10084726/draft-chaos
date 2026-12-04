export type ImageValidationResult = {
  ok: boolean;
  errors: string[];
  warnings: string[];
  width: number | null;
  height: number | null;
  mime: string | null;
  bytes: number | null;
  previewUrl: string | null;
};

const MIN_W = 200;
const MIN_H = 200;
const MAX_BYTES = 6 * 1024 * 1024;

export async function validateImageUrl(url: string): Promise<ImageValidationResult> {
  const errors: string[] = [];
  const warnings: string[] = [];
  if (!url.trim()) {
    return { ok: false, errors: ['URL is empty'], warnings: [], width: null, height: null, mime: null, bytes: null, previewUrl: null };
  }
  try {
    const res = await fetch(url, { mode: 'cors', credentials: 'omit' });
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
    else {
      if (dims.width < MIN_W || dims.height < MIN_H) {
        errors.push(`Resolution too low (${dims.width}×${dims.height}; minimum ${MIN_W}×${MIN_H})`);
      }
      const aspect = dims.width / dims.height;
      if (aspect > 2.5 || aspect < 0.35) warnings.push('Unusual aspect ratio for a portrait catalog item');
    }

    const previewUrl = URL.createObjectURL(blob);
    return {
      ok: errors.length === 0,
      errors,
      warnings,
      width: dims?.width ?? null,
      height: dims?.height ?? null,
      mime,
      bytes: blob.size,
      previewUrl,
    };
  } catch (e) {
    const msg = e instanceof Error ? e.message : String(e);
    if (/failed to fetch|cors/i.test(msg)) {
      errors.push('Browser blocked cross-origin fetch — try uploading the file or use storage ingest');
    } else {
      errors.push(msg);
    }
    return { ok: false, errors, warnings, width: null, height: null, mime: null, bytes: null, previewUrl: null };
  }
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