import { franchiseForCategory } from '@/data/imageRegistry';

export type ImageCandidate = {
  url: string;
  thumbUrl: string;
  title: string;
  source: string;
  sourcePageUrl?: string;
  width?: number;
  height?: number;
  score: number;
};

const BAD_TITLE = [
  /cosplay/i,
  /manga/i,
  /cover/i,
  /poster/i,
  /group/i,
  /cast/i,
  /banner/i,
  /logo/i,
  /fanart/i,
  /convention/i,
  /wallpaper/i,
  /screenshot/i,
];

function buildContextQuery(itemName: string, categorySlug: string, categoryName: string): string {
  const franchise = franchiseForCategory(categorySlug);
  const slug = categorySlug.toLowerCase();
  if (franchise === 'anime' || slug.includes('anime') || slug.includes('waifu')) {
    return `"${itemName}" anime character portrait`;
  }
  if (slug.includes('dragon-ball')) return `"${itemName}" Dragon Ball anime character`;
  if (franchise === 'marvel' || franchise === 'dc') return `"${itemName}" ${franchise} comics character portrait`;
  if (franchise === 'wwe') return `"${itemName}" WWE professional wrestler`;
  if (franchise === 'tekken') return `"${itemName}" Tekken game character`;
  if (franchise === 'star-wars') return `"${itemName}" Star Wars character`;
  if (franchise === 'westeros') return `"${itemName}" character portrait`;
  if (franchise === 'food' || slug.includes('food') || slug.includes('snack')) {
    return `"${itemName}" food dish photo`;
  }
  if (slug.includes('car')) return `"${itemName}" automobile`;
  if (slug.includes('celebr')) return `"${itemName}" portrait photograph`;
  if (slug.includes('football') || slug.includes('soccer')) return `"${itemName}" footballer portrait`;
  return `"${itemName}" ${categoryName}`;
}

function scoreCandidate(
  itemName: string,
  c: Omit<ImageCandidate, 'score'>,
  categorySlug: string,
): number {
  let score = 0;
  const title = `${c.title} ${c.url}`.toLowerCase();
  const name = itemName.toLowerCase();
  if (title.includes(name)) score += 40;
  if (c.source === 'AniList') score += 35;
  if (BAD_TITLE.some((rx) => rx.test(title))) score -= 50;
  if (/wikimedia|commons/i.test(c.source)) score += 5;
  if (c.width && c.height) {
    const aspect = c.width / c.height;
    if (aspect > 0.55 && aspect < 1.2) score += 12;
    if (c.width >= 400 && c.height >= 400) score += 8;
    if (c.width > 1200) score += 4;
  }
  if (franchiseForCategory(categorySlug) === 'food' && /advert|packaging|logo/i.test(title)) score -= 30;
  return score;
}

export async function searchImageCandidates(
  itemName: string,
  categorySlug: string,
  categoryName: string,
): Promise<ImageCandidate[]> {
  const franchise = franchiseForCategory(categorySlug);
  const slug = categorySlug.toLowerCase();
  const isAnime =
    franchise === 'anime' || slug.includes('anime') || slug.includes('waifu') || slug.includes('dragon-ball');

  const anilist = isAnime ? await searchAniListCharacters(itemName) : [];
  const commons = await searchWikimediaCommons(buildContextQuery(itemName, categorySlug, categoryName));

  const raw = [...anilist, ...commons].map((c) => ({
    ...c,
    score: scoreCandidate(itemName, c, categorySlug),
  }));

  const seen = new Set<string>();
  return raw
    .filter((c) => {
      if (c.score < 0) return false;
      if (seen.has(c.url)) return false;
      seen.add(c.url);
      return true;
    })
    .sort((a, b) => b.score - a.score)
    .slice(0, 16);
}

async function searchWikimediaCommons(query: string): Promise<Omit<ImageCandidate, 'score'>[]> {
  const params = new URLSearchParams({
    action: 'query',
    format: 'json',
    origin: '*',
    generator: 'search',
    gsrsearch: query,
    gsrnamespace: '6',
    gsrlimit: '20',
    prop: 'imageinfo',
    iiprop: 'url|size|mime',
    iiurlwidth: '320',
  });
  const res = await fetch(`https://commons.wikimedia.org/w/api.php?${params}`);
  if (!res.ok) return [];
  const data = (await res.json()) as {
    query?: {
      pages?: Record<
        string,
        { title?: string; imageinfo?: Array<{ url?: string; thumburl?: string; width?: number; height?: number; descriptionurl?: string }> }
      >;
    };
  };
  const pages = data.query?.pages ?? {};
  const out: Omit<ImageCandidate, 'score'>[] = [];
  for (const page of Object.values(pages)) {
    const info = page.imageinfo?.[0];
    const url = info?.url;
    if (!url || /\.svg$/i.test(url)) continue;
    out.push({
      url,
      thumbUrl: info.thumburl ?? url,
      title: page.title?.replace(/^File:/, '') ?? query,
      source: 'Wikimedia Commons',
      sourcePageUrl: info.descriptionurl,
      width: info.width,
      height: info.height,
    });
  }
  return out;
}

async function searchAniListCharacters(name: string): Promise<Omit<ImageCandidate, 'score'>[]> {
  const body = {
    query: `query ($search: String) {
      Page(page: 1, perPage: 10) {
        characters(search: $search, sort: SEARCH_MATCH) {
          nodes {
            name { full alternative userPreferred }
            image { large medium }
            siteUrl
          }
        }
      }
    }`,
    variables: { search: name },
  };
  const res = await fetch('https://graphql.anilist.co', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', Accept: 'application/json' },
    body: JSON.stringify(body),
  });
  if (!res.ok) return [];
  const data = (await res.json()) as {
    data?: {
      Page?: {
        characters?: {
          nodes?: Array<{
            name?: { full?: string; alternative?: string[]; userPreferred?: string };
            image?: { large?: string; medium?: string };
            siteUrl?: string;
          }>;
        };
      };
    };
  };
  const nodes = data.data?.Page?.characters?.nodes ?? [];
  const wanted = name.toLowerCase();
  return nodes
    .filter((n) => {
      const full = n.name?.full?.toLowerCase() ?? '';
      const alts = n.name?.alternative?.map((a) => a.toLowerCase()) ?? [];
      return full.includes(wanted) || wanted.includes(full) || alts.some((a) => a.includes(wanted) || wanted.includes(a));
    })
    .filter((n) => n.image?.large || n.image?.medium)
    .map((n) => ({
      url: n.image!.large ?? n.image!.medium!,
      thumbUrl: n.image!.medium ?? n.image!.large!,
      title: n.name?.full ?? name,
      source: 'AniList',
      sourcePageUrl: n.siteUrl ?? undefined,
    }));
}