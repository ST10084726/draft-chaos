async function wikiThumb(title) {
  const url = new URL('https://en.wikipedia.org/api/rest_v1/page/summary/' + encodeURIComponent(title));
  const res = await fetch(url, { headers: { Accept: 'application/json' } });
  if (!res.ok) return { title, status: res.status };
  const j = await res.json();
  return {
    title,
    page: j.content_urls?.desktop?.page,
    thumb: j.thumbnail?.source ?? null,
    original: j.originalimage?.source ?? null,
    description: j.description,
  };
}

for (const t of [
  'Princess Leia',
  'Leia Organa',
  'General Grievous',
  'BB-8',
  'Ken Kaneki',
  'Kaguya Ōtsutsuki',
]) {
  console.log(JSON.stringify(await wikiThumb(t)));
}
