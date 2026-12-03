/** Probe AniList character images for Draft Chaos V2.8 */
const names = process.argv.slice(2);
const list = names.length
  ? names
  : ['Anos Voldigoad', 'Levi Ackerman', 'Jiren', 'Rimuru Tempest'];

async function anilist(name) {
  const query = `
    query ($s: String) {
      Character(search: $s) {
        id
        name { full }
        image { large medium }
        media(sort: POPULARITY_DESC, type: ANIME, perPage: 1) {
          nodes { title { romaji english } }
        }
      }
    }`;
  const res = await fetch('https://graphql.anilist.co', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', Accept: 'application/json' },
    body: JSON.stringify({ query, variables: { s: name } }),
  });
  if (!res.ok) throw new Error(`AniList ${res.status}`);
  const j = await res.json();
  return j.data?.Character ?? null;
}

for (const n of list) {
  try {
    const c = await anilist(n);
    console.log(
      JSON.stringify({
        query: n,
        id: c?.id ?? null,
        name: c?.name?.full ?? null,
        img: c?.image?.large ?? c?.image?.medium ?? null,
        media: c?.media?.nodes?.[0]?.title?.english || c?.media?.nodes?.[0]?.title?.romaji || null,
      }),
    );
  } catch (e) {
    console.log(JSON.stringify({ query: n, error: String(e.message || e) }));
  }
  await new Promise((r) => setTimeout(r, 500));
}
