async function anilist(s) {
  const query = `query ($s: String) { Character(search: $s) { id name { full } image { large } } }`;
  const res = await fetch('https://graphql.anilist.co', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ query, variables: { s } }),
  });
  const j = await res.json();
  const c = j.data?.Character;
  console.log(JSON.stringify({ search: s, id: c?.id, name: c?.name?.full, image: c?.image?.large }));
}

for (const s of ['Mei Terumi', 'Kaguya Ootsutsuki', 'Fifth Mizukage']) {
  await anilist(s);
  await new Promise((r) => setTimeout(r, 400));
}
