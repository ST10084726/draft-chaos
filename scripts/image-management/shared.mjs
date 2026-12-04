import { createHash } from 'node:crypto';
import { readFileSync, existsSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = dirname(fileURLToPath(import.meta.url));
const root = join(__dirname, '../..');

/** Synced with src/data/imageRegistry.ts UNSAFE_IMAGE_URL_SNIPPETS */
export const UNSAFE_SNIPPETS = [
  'Tekken_Characters.jpg',
  'Dragon_Ball_Cast',
  'Civil_War_poster',
  'Batgirls1variant',
  'That_Time_I_Got_Reincarnated_as_a_Slime_official',
  'official_anime_cover',
  'Kimberly_Kane',
  'Major_Konoha',
  'Cosplay_of_Ainz_Ooal_Gown',
  'Irresistiblebliss',
  'Blackpink_%26_Selena_Gomez_-_Ice_Cream',
  'Duncan_Curry_CDV',
  'Fitzgerald',
  'Kota_Kinabalu',
  'Dave_Abbruzzese',
  'Smiley.svg',
  'Recreational_Walkie_Talkies',
  'Aponogeton_distachyos',
  'RiceLakeSunset',
  'Chicken_BBQ.jpg',
  'Doritos_Logo',
  'Cheetos_logo',
  'Pringles_2021',
  'Lay%27s_2025',
  'Twix_brand_logo',
  'Simba_Chips_logo',
  'Ouma_rusks_logo',
];

export const POSTER_OR_GROUP_HINTS = [
  '_poster',
  '_Cast',
  'Characters.jpg',
  '_logo',
  'brand_logo',
  'album',
  'cover',
  'group',
  'ensemble',
];

const MIN_WIDTH = 200;
const MIN_HEIGHT = 200;
const MIN_BYTES = 1024;

export function isUnsafeUrl(url) {
  if (!url) return false;
  return UNSAFE_SNIPPETS.some((s) => url.includes(s));
}

export function flagsForUrl(url) {
  const flags = [];
  if (!url) {
    flags.push('missing');
    return flags;
  }
  if (isUnsafeUrl(url)) flags.push('unsafe');
  if (POSTER_OR_GROUP_HINTS.some((h) => url.toLowerCase().includes(h.toLowerCase()))) {
    flags.push('suspect_group_or_poster');
  }
  if (url.endsWith('.svg') || url.includes('.svg')) flags.push('vector_or_logo');
  return flags;
}

export function sha256(buf) {
  return createHash('sha256').update(buf).digest('hex');
}

/** Best-effort JPEG/PNG/WebP dimensions without native deps. */
export function probeDimensions(buf) {
  if (buf.length < 24) return null;
  // PNG
  if (buf[0] === 0x89 && buf[1] === 0x50 && buf[2] === 0x4e && buf[3] === 0x47) {
    const w = buf.readUInt32BE(16);
    const h = buf.readUInt32BE(20);
    return { width: w, height: h, format: 'png' };
  }
  // JPEG — scan for SOF0
  if (buf[0] === 0xff && buf[1] === 0xd8) {
    let i = 2;
    while (i < buf.length - 8) {
      if (buf[i] !== 0xff) break;
      const marker = buf[i + 1];
      const len = buf.readUInt16BE(i + 2);
      if (marker === 0xc0 || marker === 0xc2) {
        const h = buf.readUInt16BE(i + 5);
        const w = buf.readUInt16BE(i + 7);
        return { width: w, height: h, format: 'jpeg' };
      }
      i += 2 + len;
    }
  }
  // WebP RIFF
  if (buf.toString('ascii', 0, 4) === 'RIFF' && buf.toString('ascii', 8, 12) === 'WEBP') {
    const chunk = buf.toString('ascii', 12, 16);
    if (chunk === 'VP8 ') {
      const w = buf.readUInt16LE(26) & 0x3fff;
      const h = buf.readUInt16LE(28) & 0x3fff;
      return { width: w, height: h, format: 'webp' };
    }
  }
  return null;
}

export async function fetchImageProbe(url, { timeoutMs = 12000 } = {}) {
  const result = {
    url,
    ok: false,
    httpStatus: null,
    contentType: null,
    bytes: 0,
    width: null,
    height: null,
    format: null,
    sha256: null,
    error: null,
    flags: flagsForUrl(url),
  };
  if (!url || url.startsWith('data:')) {
    result.flags.push('placeholder_or_data');
    return result;
  }
  try {
    const ctrl = new AbortController();
    const timer = setTimeout(() => ctrl.abort(), timeoutMs);
    const res = await fetch(url, {
      signal: ctrl.signal,
      headers: { Accept: 'image/*,*/*;q=0.8' },
      redirect: 'follow',
    });
    clearTimeout(timer);
    result.httpStatus = res.status;
    result.contentType = res.headers.get('content-type');
    if (!res.ok) {
      result.flags.push('http_error');
      result.error = `HTTP ${res.status}`;
      return result;
    }
    const ct = (result.contentType || '').toLowerCase();
    if (ct.includes('text/html') || ct.includes('application/json')) {
      result.flags.push('not_an_image');
      result.error = 'HTML/JSON response';
      return result;
    }
    const ab = await res.arrayBuffer();
    const buf = Buffer.from(ab);
    result.bytes = buf.length;
    if (result.bytes < MIN_BYTES) result.flags.push('too_small_file');
    result.sha256 = sha256(buf);
    const dim = probeDimensions(buf);
    if (!dim) {
      result.flags.push('undecodable');
      result.error = 'Could not decode dimensions';
      return result;
    }
    result.width = dim.width;
    result.height = dim.height;
    result.format = dim.format;
    if (dim.width < MIN_WIDTH || dim.height < MIN_HEIGHT) result.flags.push('low_resolution');
    result.ok = !result.flags.includes('http_error') && !result.flags.includes('not_an_image');
    return result;
  } catch (e) {
    result.flags.push('fetch_failed');
    result.error = e instanceof Error ? e.message : String(e);
    return result;
  }
}

/** Items per player for unique draft (5 picks × players). */
export function minUniqueItemsForPlayers(players) {
  return players * 5;
}

export function loadRegistryNames() {
  try {
    const src = readFileSync(join(root, 'src/data/imageRegistry.ts'), 'utf8');
    const food = existsSync(join(root, 'src/data/foodImageRegistry.ts'))
      ? readFileSync(join(root, 'src/data/foodImageRegistry.ts'), 'utf8')
      : '';
    const combined = src + food;
    const names = new Set();
    for (const m of combined.matchAll(/displayName:\s*'((?:\\'|[^'])*)'/g)) {
      names.add(m[1].replace(/\\'/g, "'"));
    }
    return names;
  } catch {
    return new Set();
  }
}

export function approvalStatus(item) {
  if (item.image_review_status === 'approved') {
    return 'approved';
  }
  if (item.image_verified === true && item.image_url && !isUnsafeUrl(item.image_url)) {
    return 'approved';
  }
  if (item.image_review_status === 'rejected' || item.image_review_status === 'excluded') {
    return 'rejected';
  }
  if (!item.image_url) return 'missing';
  if (isUnsafeUrl(item.image_url)) return 'incorrect';
  return 'pending';
}

export function escapeCsv(v) {
  const s = String(v ?? '');
  if (/[",\n]/.test(s)) return `"${s.replace(/"/g, '""')}"`;
  return s;
}