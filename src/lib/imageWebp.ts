/** Target catalog asset: 3:4 portrait WebP for Supabase Storage. */
const OUT_W = 600;
const OUT_H = 800;
const WEBP_QUALITY = 0.82;

export async function optimizeImageToWebpBlob(source: Blob | File): Promise<Blob> {
  const bitmap = await createImageBitmap(source);
  const canvas = document.createElement('canvas');
  canvas.width = OUT_W;
  canvas.height = OUT_H;
  const ctx = canvas.getContext('2d');
  if (!ctx) throw new Error('Canvas not available');

  const scale = Math.max(OUT_W / bitmap.width, OUT_H / bitmap.height);
  const sw = bitmap.width * scale;
  const sh = bitmap.height * scale;
  const sx = (OUT_W - sw) / 2;
  const sy = (OUT_H - sh) / 2;
  ctx.fillStyle = '#0C0D10';
  ctx.fillRect(0, 0, OUT_W, OUT_H);
  ctx.drawImage(bitmap, sx, sy, sw, sh);
  bitmap.close();

  const blob = await new Promise<Blob>((resolve, reject) => {
    canvas.toBlob(
      (b) => (b ? resolve(b) : reject(new Error('WebP encode failed'))),
      'image/webp',
      WEBP_QUALITY,
    );
  });
  return blob;
}

export async function blobFromFile(file: File): Promise<Blob> {
  return file;
}