import { franchiseForCategory } from '@/data/imageRegistry';

export type ImageCandidate = {
  url: string;
  thumbUrl: string;
  title: string;
  source: string;
  width?: number;
  height?: number;
};

function buildContextQuery(itemName: string, categorySlug: string, categoryName: string): string {
  const franchise = franchiseForCategory(categorySlug);
  const slug = categorySlug.toLowerCase();
  if (franchise === 'anime' || slug.includes('anime') || slug.includes('waifu')) {
    return `${itemName} anime character`;
  }
  if (slug.includes('dragon-ball')) return `${itemName} Dragon Ball character`;
  if (franchise === 'marvel' || franchise === 'dc') return `${itemName} ${franchise} comics character`;
  if (franchise === 'wwe') return `${itemName} WWE wrestler`;
  if (franchise === 'tekken') return `${itemName} Tekken character`;
  if (franchise === 'star-wars') return `${itemName} Star Wars character`;
  if (franchise === 'westeros') return `${itemName} Game of Thrones character`;
  if (franchise === 'food' || slug.includes('food') || slug.includes('snack')) {
    return `${itemName} food`;
  }
  if (slug.includes('car')) return `${itemName} car`;
  if (slug.includes('celebr')) return `${itemName} celebrity portrait`;
  return `${itemName} ${categoryName}`;
}

export async function searchImageCandidates(
  itemName: string,
  categorySlug: string,
  categoryName: string,
): Promise<ImageCandidate[]> {
  const q = buildContextQuery(itemName, categorySlug, categoryName);
  const commons = await searchWikimediaCommons(q);
  const anime =
    categorySlug.includes('anime') || franchiseForCategory(categorySlug) === 'anime'
      ? await searchAniListCharacters(itemName)
      : [];
  const merged = [...anime, ...commons];
  const seen = new Set<string>();
  return merged.filter((c) => {
    if (seen.has(c.url)) return false;
    seen.add(c.url);
    return true;
  });
}

async function searchWikimediaCommons(query: string): Promise<ImageCandidate[]> {
  const params = new URLSearchParams({
    action: 'query',
    format: 'json',
    origin: '*',
    generator: 'search',
    gsrsearch: `filetype:bitmap|drawing ${query}`,
    gsrnamespace: '6',
    gsrlimit: '12',
    prop: 'imageinfo',
    iiprop: 'url|size|mime|extmetadata',
    iiurlwidth: '320',
  });
  const res = await fetch(`https://commons.wikimedia.org/w/api.php?${params}`);
  if (!res.ok) return [];
  const data = (await res.json()) as {
    query?: { pages?: Record<string, { title?: string; imageinfo?: Array<{ url?: string; thumburl?: string; width?: number; height?: number }> }> };
  };
  const pages = data.query?.pages ?? {};
  const out: ImageCandidate[] = [];
  for (const page of Object.values(pages)) {
    const info = page.imageinfo?.[0];
    const url = info?.url;
    if (!url || !/^https?:/i.test(url)) continue;
    if (/\.svg$/i.test(url)) continue;
    out.push({
      url,
      thumbUrl: info.thumburl ?? url,
      title: page.title?.replace(/^File:/, '') ?? query,
      source: 'Wikimedia Commons',
      width: info.width,
      height: info.height,
    });
  }
  return out;
}

async function searchAniListCharacters(name: string): Promise<ImageCandidate[]> {
  const body = {
    query: `query ($search: String) { Page(page: 1, perPage: 6) { characters(search: $search) { nodes { name { full } image { large } siteUrl } } } }`,
    variables: { search: name },
  };
  const res = await fetch('https://graphql.anilist.co', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', Accept: 'application/json' },
    body: JSON.stringify(body),
  });
  if (!res.ok) return [];
  const data = (await res.json()) as {
    data?: { Page?: { characters?: { nodes?: Array<{ name?: { full?: string }; image?: { large?: string }; siteUrl?: string }> } } };
  };
  const nodes = data.data?.Page?.characters?.nodes ?? [];
  return nodes
    .filter((n) => n.image?.large)
    .map((n) => ({
      url: n.image!.large!,
      thumbUrl: n.image!.large!,
      title: n.name?.full ?? name,
      source: 'AniList',
    }));
}