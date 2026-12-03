/** Probe Wikimedia for food photography candidates. */
const queries = [
  'Soft serve ice cream cone',
  'Ice cream cone soft serve',
  'Loaded fries',
  'Cheese fries',
  'Fish and chips',
  'Fried chicken bucket',
  'Chicken burger',
  'McChicken sandwich',
  'Cheeseburger',
  'Churros',
  'Falafel wrap',
  'Pizza slice',
  'Barbecue ribs',
  'Slider burgers',
  'Beef jerky',
  'Chocolate brownie',
  'Granola bar',
  'Gummy worms',
  'Instant noodles bowl',
  'Kit Kat chocolate',
  'Nachos cheese',
  'Oreo cookies',
  'Rice Krispies treats',
  'Trail mix',
  'Skittles candy',
  'Potato chips',
  'Cheetos puffs',
  'Pringles chips',
  'Doritos tortilla chips',
  'Rice cakes food',
  'Boerewors braai',
  'T-bone steak grilled',
  'Gatsby sandwich Cape Town',
  'Bunny chow',
  'Samoosa',
  'Pap and chakalaka',
  'Braai broodjie',
];

async function search(q) {
  const url = new URL('https://commons.wikimedia.org/w/api.php');
  url.searchParams.set('action', 'query');
  url.searchParams.set('generator', 'search');
  url.searchParams.set('gsrsearch', `filetype:bitmap ${q}`);
  url.searchParams.set('gsrlimit', '5');
  url.searchParams.set('prop', 'imageinfo');
  url.searchParams.set('iiprop', 'url|size|mime|extmetadata');
  url.searchParams.set('iiurlwidth', '800');
  url.searchParams.set('format', 'json');
  url.searchParams.set('origin', '*');
  const res = await fetch(url);
  const j = await res.json();
  const pages = Object.values(j.query?.pages ?? {});
  return pages.map((p) => {
    const info = p.imageinfo?.[0];
    return {
      title: p.title,
      thumb: info?.thumburl,
      url: info?.url,
      width: info?.width,
      licence: info?.extmetadata?.LicenseShortName?.value,
    };
  });
}

for (const q of queries) {
  try {
    const hits = await search(q);
    console.log('\n##', q);
    for (const h of hits.slice(0, 3)) {
      console.log('-', h.title, '|', h.licence, '|', (h.thumb || h.url || '').slice(0, 100));
    }
  } catch (e) {
    console.log('ERR', q, e.message);
  }
  await new Promise((r) => setTimeout(r, 350));
}
