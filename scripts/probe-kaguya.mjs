async function anilist(search) {
  const query = `query ($s: String) { Character(search: $s) { id name { full } image { large } } }`;
  const res = await fetch('https://graphql.anilist.co', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ query, variables: { s: search } }),
  });
  if (!res.ok) return { search, status: res.status };
  const j = await res.json();
  const c = j.data?.Character;
  return { search, id: c?.id, name: c?.name?.full, image: c?.image?.large };
}

for (const s of ['Kaguya', 'Otsutsuki Kaguya', 'Kaguya Ootsutsuki', 'Princess Kaguya']) {
  console.log(JSON.stringify(await anilist(s)));
  await new Promise((r) => setTimeout(r, 350));
}
