import { resolveCatalogImage } from '@/data/imageRegistry';

/** Deterministic accent palette for emoji/gradient fallbacks (no external image host required). */
const FALLBACK_PALETTES = [
  ['#1C1C27', '#B8F02A'],
  ['#1C1C27', '#9333FF'],
  ['#1C1C27', '#FF2D8A'],
  ['#16161F', '#D0FB5C'],
  ['#16161F', '#AC66FF'],
  ['#101016', '#FF559F'],
  ['#1C1C27', '#4ADE80'],
  ['#1C1C27', '#FBBF24'],
] as const;

export function hashName(name: string): number {
  let h = 2166136261;
  for (let i = 0; i < name.length; i++) {
    h ^= name.charCodeAt(i);
    h = Math.imul(h, 16777619);
  }
  return h >>> 0;
}

export function fallbackPalette(name: string): readonly [string, string] {
  return FALLBACK_PALETTES[hashName(name) % FALLBACK_PALETTES.length];
}

/** SVG data-URI avatar used when `imageUrl` is missing or fails to load. */
export function fallbackImageDataUri(name: string, emoji = '◆'): string {
  const [bg, accent] = fallbackPalette(name);
  const initial = (name.trim()[0] || '?').toUpperCase();
  const label = emoji.replace(/[<>&"']/g, '');
  const svg = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128" role="img" aria-label="${escapeXml(name)}">
  <defs>
    <linearGradient id="g" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="${bg}"/>
      <stop offset="100%" stop-color="${accent}" stop-opacity="0.55"/>
    </linearGradient>
  </defs>
  <rect width="128" height="128" rx="28" fill="url(#g)"/>
  <circle cx="96" cy="28" r="18" fill="${accent}" fill-opacity="0.35"/>
  <text x="64" y="58" text-anchor="middle" font-size="34">${label}</text>
  <text x="64" y="98" text-anchor="middle" font-family="system-ui,sans-serif" font-size="28" font-weight="700" fill="#F7FFE6">${escapeXml(initial)}</text>
</svg>`;
  return `data:image/svg+xml;charset=utf-8,${encodeURIComponent(svg)}`;
}

function escapeXml(value: string): string {
  return value
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&apos;');
}

export function resolveItemImage(options: {
  name: string;
  imageUrl?: string | null;
  emoji?: string;
  categorySlug?: string | null;
  preferRegistry?: boolean;
}): string {
  const catalog = resolveCatalogImage({
    categorySlug: options.categorySlug,
    name: options.name,
    imageUrl: options.imageUrl,
    preferRegistry: options.preferRegistry ?? true,
  });
  if (catalog && catalog.trim().length > 0) {
    return catalog.trim();
  }
  return fallbackImageDataUri(options.name, options.emoji ?? '🎲');
}
