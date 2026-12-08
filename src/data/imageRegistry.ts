/**
 * Canonical image registry for Draft Chaos V2.8.
 * Keys: `${franchise}:${slugified-name}` or category-scoped when needed.
 * Client uses this as a verified override layer when DB URLs are missing/cleared.
 */

export type ImageVerificationStatus =
  | 'approved'
  | 'provisional'
  | 'cleared_incorrect'
  | 'missing'
  | 'manual_review';

export interface CanonicalImageEntry {
  key: string;
  displayName: string;
  aliases?: string[];
  entityType: 'character' | 'person' | 'vehicle' | 'show' | 'other';
  franchise: string;
  categories: string[];
  imageUrl: string | null;
  sourceUrl?: string | null;
  attribution?: string | null;
  licence?: string | null;
  status: ImageVerificationStatus;
  verifiedAt?: string;
  notes?: string;
}

function slugify(name: string): string {
  return name
    .toLowerCase()
    .replace(/['’]/g, '')
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-|-$/g, '');
}

export function canonicalKey(franchise: string, displayName: string): string {
  return `${franchise}:${slugify(displayName)}`;
}

/** Priority verified / provisional fills used as client fallbacks. */
export const IMAGE_REGISTRY: Record<string, CanonicalImageEntry> = {
  [canonicalKey('anime', 'Anos Voldigoad')]: {
    key: canonicalKey('anime', 'Anos Voldigoad'),
    displayName: 'Anos Voldigoad',
    entityType: 'character',
    franchise: 'anime',
    categories: ['anime-characters'],
    imageUrl: 'https://s4.anilist.co/file/anilistcdn/character/large/b138595-Z6j0gP9s7avX.png',
    sourceUrl: 'https://anilist.co/character/138595',
    attribution: 'AniList: Anos Voldigoad',
    licence: 'AniList CDN (review)',
    status: 'provisional',
    verifiedAt: '2026-12-03',
  },
  [canonicalKey('anime', 'Levi Ackerman')]: {
    key: canonicalKey('anime', 'Levi Ackerman'),
    displayName: 'Levi Ackerman',
    aliases: ['Levi'],
    entityType: 'character',
    franchise: 'anime',
    categories: ['anime-characters'],
    imageUrl: 'https://s4.anilist.co/file/anilistcdn/character/large/b45627-CR68RyZmddGG.png',
    sourceUrl: 'https://anilist.co/character/45627',
    attribution: 'AniList: Levi',
    licence: 'AniList CDN (review)',
    status: 'provisional',
    verifiedAt: '2026-12-03',
  },
  [canonicalKey('anime', 'Jiren')]: {
    key: canonicalKey('anime', 'Jiren'),
    displayName: 'Jiren',
    entityType: 'character',
    franchise: 'anime',
    categories: ['anime-characters', 'dragon-ball-z-characters'],
    imageUrl: 'https://s4.anilist.co/file/anilistcdn/character/large/b126257-nGjgbsnxZkUB.png',
    sourceUrl: 'https://anilist.co/character/126257',
    attribution: 'AniList: Jiren',
    licence: 'AniList CDN (review)',
    status: 'provisional',
    verifiedAt: '2026-12-03',
  },
  [canonicalKey('anime', 'Rimuru Tempest')]: {
    key: canonicalKey('anime', 'Rimuru Tempest'),
    displayName: 'Rimuru Tempest',
    entityType: 'character',
    franchise: 'anime',
    categories: ['anime-characters'],
    imageUrl: 'https://s4.anilist.co/file/anilistcdn/character/large/b123962-eL9yGV0NLMF7.png',
    sourceUrl: 'https://anilist.co/character/123962',
    attribution: 'AniList: Rimuru Tempest',
    licence: 'AniList CDN (review)',
    status: 'provisional',
    verifiedAt: '2026-12-03',
    notes: 'Replaces anime series cover / group artwork',
  },
  [canonicalKey('marvel', 'Captain America')]: {
    key: canonicalKey('marvel', 'Captain America'),
    displayName: 'Captain America',
    aliases: ['Steve Rogers'],
    entityType: 'character',
    franchise: 'marvel',
    categories: ['marvel-characters', 'marvel-vs-dc-superheroes'],
    imageUrl:
      'https://upload.wikimedia.org/wikipedia/commons/a/a0/Captain_America_Cosplayer_at_the_2006_Comic-Con_International.jpg',
    sourceUrl:
      'https://commons.wikimedia.org/wiki/File:Captain_America_Cosplayer_at_the_2006_Comic-Con_International.jpg',
    attribution: 'Wikimedia Commons: Captain America Cosplayer (CC BY 2.0)',
    licence: 'CC BY 2.0',
    status: 'provisional',
    verifiedAt: '2026-12-03',
    notes: 'Individual costume portrait — replaces Civil War movie poster',
  },
  [canonicalKey('dc', 'Batgirl')]: {
    key: canonicalKey('dc', 'Batgirl'),
    displayName: 'Batgirl',
    aliases: ['Barbara Gordon'],
    entityType: 'character',
    franchise: 'dc',
    categories: ['dc-characters', 'marvel-vs-dc-superheroes'],
    imageUrl: 'https://upload.wikimedia.org/wikipedia/en/6/6c/Barbara_Gordon.jpg',
    sourceUrl: 'https://en.wikipedia.org/wiki/Barbara_Gordon',
    attribution: 'Wikipedia: Barbara Gordon',
    licence: 'Fair use comic art (review)',
    status: 'provisional',
    verifiedAt: '2026-12-03',
    notes: 'Individual Barbara Gordon artwork — replaces Batgirls variant cover',
  },
  [canonicalKey('wwe', 'Christian')]: {
    key: canonicalKey('wwe', 'Christian'),
    displayName: 'Christian',
    aliases: ['Christian Cage'],
    entityType: 'person',
    franchise: 'wwe',
    categories: ['wwe-wrestlers'],
    imageUrl:
      'https://upload.wikimedia.org/wikipedia/commons/2/2b/Christian_Cage_Photo_Op_Nightmare_Weekend_Chicago_2025.jpg',
    sourceUrl: 'https://en.wikipedia.org/wiki/Christian_Cage',
    attribution: 'Wikipedia: Christian Cage',
    licence: 'Via Wikipedia / Wikimedia Commons (review)',
    status: 'approved',
    verifiedAt: '2026-12-03',
  },
  [canonicalKey('tekken', 'Lee Chaolan')]: {
    key: canonicalKey('tekken', 'Lee Chaolan'),
    displayName: 'Lee Chaolan',
    entityType: 'character',
    franchise: 'tekken',
    categories: ['tekken-characters'],
    imageUrl: null,
    status: 'manual_review',
    verifiedAt: '2026-12-03',
    notes: 'Cleared Tekken_Characters.jpg group promo — no authorised individual render yet',
  },
  [canonicalKey('tekken', 'Jun Kazama')]: {
    key: canonicalKey('tekken', 'Jun Kazama'),
    displayName: 'Jun Kazama',
    entityType: 'character',
    franchise: 'tekken',
    categories: ['tekken-characters'],
    imageUrl: null,
    status: 'manual_review',
    verifiedAt: '2026-12-03',
    notes: 'Cleared Tekken_Characters.jpg group promo — must not share Lee Chaolan artwork',
  },
  [canonicalKey('westeros', 'Khal Drogo')]: {
    key: canonicalKey('westeros', 'Khal Drogo'),
    displayName: 'Khal Drogo',
    entityType: 'character',
    franchise: 'westeros',
    categories: ['world-of-westeros'],
    imageUrl: null,
    status: 'cleared_incorrect',
    verifiedAt: '2026-12-03',
    notes: 'Previously mismatched to Khaldoon Al Mubarak — awaiting licensed character image',
  },
  [canonicalKey('westeros', 'Baela Targaryen')]: {
    key: canonicalKey('westeros', 'Baela Targaryen'),
    displayName: 'Baela Targaryen',
    entityType: 'character',
    franchise: 'westeros',
    categories: ['world-of-westeros'],
    imageUrl: null,
    status: 'missing',
    verifiedAt: '2026-12-03',
    notes: 'No authorised character image located under free Commons constraints',
  },
  // Catalog display name is "Kaneki" — bare Wikipedia matched Kimberly Kane (wrong person).
  [canonicalKey('anime', 'Kaneki')]: {
    key: canonicalKey('anime', 'Kaneki'),
    displayName: 'Kaneki',
    aliases: ['Ken Kaneki'],
    entityType: 'character',
    franchise: 'anime',
    categories: ['anime-characters'],
    imageUrl: 'https://s4.anilist.co/file/anilistcdn/character/large/b87275-mb13EWZBdbh3.png',
    sourceUrl: 'https://anilist.co/character/87275',
    attribution: 'AniList: Ken Kaneki',
    licence: 'AniList CDN (review)',
    status: 'provisional',
    verifiedAt: '2026-12-03',
    notes: 'Replaces Kimberly Kane Wikipedia mismatch',
  },
  [canonicalKey('anime', 'Ainz Ooal Gown')]: {
    key: canonicalKey('anime', 'Ainz Ooal Gown'),
    displayName: 'Ainz Ooal Gown',
    aliases: ['Momonga'],
    entityType: 'character',
    franchise: 'anime',
    categories: ['anime-characters'],
    imageUrl: 'https://s4.anilist.co/file/anilistcdn/character/large/b89103-ZsnA0r77GHsR.png',
    sourceUrl: 'https://anilist.co/character/89103',
    attribution: 'AniList: Momonga / Ainz Ooal Gown',
    licence: 'AniList CDN (review)',
    status: 'provisional',
    verifiedAt: '2026-12-03',
    notes: 'Replaces cosplay Commons photo',
  },
  [canonicalKey('anime', 'Kaguya Otsutsuki')]: {
    key: canonicalKey('anime', 'Kaguya Otsutsuki'),
    displayName: 'Kaguya Otsutsuki',
    aliases: ['Kaguya Ootsutsuki'],
    entityType: 'character',
    franchise: 'anime',
    categories: ['anime-characters'],
    imageUrl: 'https://s4.anilist.co/file/anilistcdn/character/large/b126069-CYxn8C4AHwiD.png',
    sourceUrl: 'https://anilist.co/character/126069',
    attribution: 'AniList: Kaguya Ootsutsuki',
    licence: 'AniList CDN (review)',
    status: 'provisional',
    verifiedAt: '2026-12-03',
    notes: 'Replaces Major Konoha group artwork',
  },
  [canonicalKey('anime', 'Mei Terumi')]: {
    key: canonicalKey('anime', 'Mei Terumi'),
    displayName: 'Mei Terumi',
    aliases: ['Fifth Mizukage'],
    entityType: 'character',
    franchise: 'anime',
    categories: ['waifus', 'anime-characters'],
    imageUrl: 'https://s4.anilist.co/file/anilistcdn/character/large/b23478-U7n8YUe2gFDW.png',
    sourceUrl: 'https://anilist.co/character/23478',
    attribution: 'AniList: Mei Terumi',
    licence: 'AniList CDN (review)',
    status: 'provisional',
    verifiedAt: '2026-12-03',
    notes: 'Replaces Major Konoha group artwork shared with Kaguya',
  },
  [canonicalKey('star-wars', 'Princess Leia')]: {
    key: canonicalKey('star-wars', 'Princess Leia'),
    displayName: 'Princess Leia',
    aliases: ['Leia Organa'],
    entityType: 'character',
    franchise: 'star-wars',
    categories: ['star-wars-characters'],
    imageUrl: 'https://upload.wikimedia.org/wikipedia/en/1/1b/Princess_Leia%27s_characteristic_hairstyle.jpg',
    sourceUrl: 'https://en.wikipedia.org/wiki/Princess_Leia',
    attribution: 'Wikipedia: Princess Leia',
    licence: 'Fair use character art (review)',
    status: 'provisional',
    verifiedAt: '2026-12-03',
  },
  [canonicalKey('star-wars', 'General Grievous')]: {
    key: canonicalKey('star-wars', 'General Grievous'),
    displayName: 'General Grievous',
    entityType: 'character',
    franchise: 'star-wars',
    categories: ['star-wars-characters'],
    imageUrl: 'https://upload.wikimedia.org/wikipedia/en/5/54/General_Grievous.png',
    sourceUrl: 'https://en.wikipedia.org/wiki/General_Grievous',
    attribution: 'Wikipedia: General Grievous',
    licence: 'Fair use character art (review)',
    status: 'provisional',
    verifiedAt: '2026-12-03',
  },
  [canonicalKey('star-wars', 'BB-8')]: {
    key: canonicalKey('star-wars', 'BB-8'),
    displayName: 'BB-8',
    aliases: ['BB8'],
    entityType: 'character',
    franchise: 'star-wars',
    categories: ['star-wars-characters'],
    imageUrl: 'https://upload.wikimedia.org/wikipedia/en/3/39/BB-8%2C_Star_Wars_The_Force_Awakens.jpg',
    sourceUrl: 'https://en.wikipedia.org/wiki/BB-8',
    attribution: 'Wikipedia: BB-8',
    licence: 'Fair use character art (review)',
    status: 'provisional',
    verifiedAt: '2026-12-03',
  },
};

/** Known unsafe / rejected asset fingerprints from prior audits. */
export const UNSAFE_IMAGE_URL_SNIPPETS = [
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
] as const;

export function isUnsafeCatalogImageUrl(url: string | null | undefined): boolean {
  if (!url) return false;
  return UNSAFE_IMAGE_URL_SNIPPETS.some((s) => url.includes(s));
}

const FRANCHISE_BY_SLUG: Record<string, string> = {
  'anime-characters': 'anime',
  waifus: 'anime',
  'dragon-ball-z-characters': 'anime',
  'marvel-characters': 'marvel',
  'marvel-villains': 'marvel',
  'marvel-vs-dc-superheroes': 'marvel',
  'dc-characters': 'dc',
  'wwe-wrestlers': 'wwe',
  'tekken-characters': 'tekken',
  'world-of-westeros': 'westeros',
  'star-wars-characters': 'star-wars',
  'fast-food': 'food',
  snacks: 'food',
  'south-african-food': 'food',
};

import { FOOD_IMAGE_REGISTRY } from '@/data/foodImageRegistry';
Object.assign(IMAGE_REGISTRY, FOOD_IMAGE_REGISTRY);

export function franchiseForCategory(slug: string): string {
  return FRANCHISE_BY_SLUG[slug] ?? slug;
}

export function lookupRegistry(categorySlug: string, itemName: string): CanonicalImageEntry | null {
  const franchise = franchiseForCategory(categorySlug);
  const direct = IMAGE_REGISTRY[canonicalKey(franchise, itemName)];
  if (direct) return direct;
  // Cross-franchise alias scan
  for (const entry of Object.values(IMAGE_REGISTRY)) {
    if (entry.displayName === itemName) return entry;
    if (entry.aliases?.includes(itemName)) return entry;
    if (entry.categories.includes(categorySlug) && entry.displayName === itemName) return entry;
  }
  return null;
}

/**
 * Prefer approved/provisional registry image when DB URL is empty/unsafe or caller requests override.
 * Does not silently replace a different verified DB URL unless preferRegistry is true.
 * Unsafe group/poster URLs are treated as missing so registry fills or neutral fallbacks apply.
 */
function isRejectedReviewStatus(status: string | null | undefined): boolean {
  return status === 'rejected' || status === 'excluded';
}

/** Whether category_items.image_url may be shown in gameplay (legacy + approval rules). */
export function canUseCategoryItemImageUrl(options: {
  imageUrl?: string | null;
  imageVerified?: boolean | null;
  imageReviewStatus?: string | null;
  imageApproved?: boolean;
}): boolean {
  const raw = options.imageUrl?.trim() || null;
  if (!raw || isUnsafeCatalogImageUrl(raw)) return false;
  if (isRejectedReviewStatus(options.imageReviewStatus ?? null)) return false;
  if (
    options.imageApproved === true ||
    options.imageVerified === true ||
    options.imageReviewStatus === 'approved'
  ) {
    return true;
  }
  if (/\/storage\/v1\/object\/(?:public|sign)\//i.test(raw)) return true;
  // Gameplay payloads before V3.15 often omitted review metadata but still carried approved URLs.
  if (options.imageReviewStatus == null && options.imageVerified == null) return true;
  return false;
}

export function resolveCatalogImage(options: {
  categorySlug?: string | null;
  name: string;
  imageUrl?: string | null;
  preferRegistry?: boolean;
  /** When true, DB URL wins over client registry (admin-approved / verified catalog). */
  imageApproved?: boolean;
  imageVerified?: boolean | null;
  imageReviewStatus?: string | null;
}): string | null {
  const raw = options.imageUrl?.trim() || null;
  const db = raw && !isUnsafeCatalogImageUrl(raw) ? raw : null;

  const entry = options.categorySlug
    ? lookupRegistry(options.categorySlug, options.name)
    : lookupRegistry('', options.name);

  if (
    db &&
    canUseCategoryItemImageUrl({
      imageUrl: raw,
      imageVerified: options.imageVerified,
      imageReviewStatus: options.imageReviewStatus,
      imageApproved: options.imageApproved,
    })
  ) {
    return db;
  }

  if (options.preferRegistry && entry?.imageUrl) return entry.imageUrl;
  if (!db && entry?.imageUrl) return entry.imageUrl;
  return null;
}
