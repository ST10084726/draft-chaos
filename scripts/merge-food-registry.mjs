import { readFileSync, writeFileSync } from 'node:fs';

function slugify(name) {
  return name
    .toLowerCase()
    .replace(/['’']/g, '')
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-|-$/g, '');
}

const src = readFileSync('src/data/foodImageRegistry.ts', 'utf8');
const nameToId = {
  'Soft Serve Cone': '5ef1716f-63d0-45ba-a5cc-1611b38ff3ac',
  'Loaded Fries': '3777625c-3957-4029-8978-bbfe29e892f5',
  'Fish & Chips': '2a1f6b9c-7e5b-4ad0-8ee2-55d1f750cbf5',
  'Zinger Burger': '73e95478-c3bf-4ac4-b1d2-dc55ae54e071',
  'KFC Bucket': '299be20d-7106-4aa9-88a1-b0fcaf3729f8',
  McChicken: '566c5e2c-eb19-49f6-bbf5-cef5d742eb8a',
  Cheeseburger: '63811b6f-c473-47d6-9058-e71e0c5e5af7',
  Churros: '0647bef5-400b-43ee-af50-ba3e5d235f93',
  'Falafel Wrap': '5c2ca03f-a90a-4c09-bf7c-da93bd439d77',
  'Pizza Slice': 'f44858dc-d657-4433-9d72-29aaa48e5675',
  Ribs: '83390ca7-2478-450b-bc27-fd000a36a3d5',
  Sliders: '42fa7517-1d6d-4cd8-8eed-768c1cc3fcfd',
  'Ice Cream Tub': 'c421acaa-5955-407f-b83a-a43525087e42',
  'BBQ Chips': 'dccd345b-85f5-45c3-94aa-32ea64b114f1',
  'Beef Jerky': '0785bace-5424-4948-99b5-cf4f8a8344c6',
  Brownies: '99a1fa65-4dfa-4e95-b3c9-b9b111f7717f',
  'Nachos with Cheese': 'e4daf9d8-41b7-4533-8b10-e492b1632f44',
  Oreos: 'f204075c-5ba1-482c-a5a0-68d87067e3da',
  'Instant Noodles': '8ee51795-e42b-4090-9375-382de1f82a22',
  'Trail Mix': 'cb075945-ef79-48da-afef-a21c85571de9',
  Skittles: '8a42339b-e8d2-48aa-a135-9f754d245cc8',
  Doritos: '4231a101-c2cb-4e63-93d3-f68a4936cbb5',
  Cheetos: 'f7ed4866-0e6e-41b1-913c-67357575d45c',
  Pringles: 'a6a58de5-07e1-405c-9845-7433ca153aea',
  'Lays Chips': '918a646f-dff1-4986-9843-85f0c1cf62db',
  Twix: '42914294-3c01-430c-bda3-c838f6a303c4',
  'Rice Cakes': 'c0c4e896-05c9-4990-ab65-2803c37321b2',
  Quesadilla: '2fc1a384-26be-4783-99cc-eed3974aedf2',
  'Braai Broodjies': '729d5096-aa43-4d7d-a3af-a5cccba70231',
  'Braai T-Bone Steak': '5e50080e-33f9-4470-ad05-1fc7c7e1b188',
  'Gatsby Sandwich': '304ac204-4bab-4a9e-bce6-70999a7863df',
  'Durban Curry': '35dac7f2-f02b-4836-b9fa-2248c1983ff1',
  'Curry & Rice': 'df063ad8-42a6-473a-a8c3-41976a31831d',
  'Kota (Quarter)': '460fffc7-407f-44e4-831d-ad0fa44ae0e5',
  'Pickled Fish': '0d77080a-f13a-4b86-878a-bf27e0a12183',
  Fizzer: '495d50fd-6ebd-446f-a648-468cbdf030dd',
  'Walkie Talkies': '2110f61d-dc16-459c-879b-28fd66eb894d',
  Smiley: '42b8bb17-3d92-4df9-af35-30b8c3dff3d5',
  'Waterblommetjie Bredie': '28852a55-6f5f-4a13-85db-0b15bb486238',
  'Simba Chips': 'dc5fe2d8-c623-4e0c-a03f-899500dac0cd',
  'Ouma Rusks': '1c2e78b8-0287-47ad-ae23-85a74c1a3d9f',
};

const entryChunks = src.split(/\[\s*foodKey\('/).slice(1);
const seen = new Map();
for (const chunk of entryChunks) {
  const nameMatch = chunk.match(/displayName:\s*'((?:\\'|[^'])*)'/);
  const urlMatch = chunk.match(/imageUrl:\s*(?:\n\s*)?'((?:\\'|[^'])*)'/);
  if (!nameMatch || !urlMatch) continue;
  seen.set(nameMatch[1].replace(/\\'/g, "'"), urlMatch[1]);
}

let sql = `/*
 # UPDATE_FOOD_IMAGES_V3_1.sql
 # Food category image corrections (fast-food, snacks, south-african-food).
 # Safe to re-run. Preserves item IDs / prices. Does not overwrite identical URLs.
*/

`;

for (const [name, url] of seen) {
  const id = nameToId[name];
  if (!id) {
    console.warn('NO_ID', name);
    continue;
  }
  const esc = url.replace(/'/g, "''");
  const nameEsc = name.replace(/'/g, "''");
  sql += `UPDATE category_items SET
  image_url = '${esc}',
  image_source_url = coalesce(image_source_url, '${esc}'),
  image_licence = 'Commons / fair-use review',
  image_attribution = 'Food fill V3.1: ${nameEsc}',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1,
  canonical_entity_key = 'food:${slugify(name)}'
WHERE id = '${id}'::uuid
  AND name = '${nameEsc}'
  AND coalesce(image_url, '') IS DISTINCT FROM '${esc}';

`;
}

sql += `-- Clear remaining known wrong-entity food fingerprints
UPDATE category_items SET
  image_url = NULL,
  image_attribution = 'CLEARED_V3_1: wrong-entity food fingerprint',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1
WHERE image_url IS NOT NULL
  AND (
    image_url LIKE '%Irresistiblebliss%'
    OR image_url LIKE '%Blackpink%Ice_Cream%'
    OR image_url LIKE '%Duncan_Curry%'
    OR image_url LIKE '%Fitzgerald%'
    OR image_url LIKE '%Kota_Kinabalu%'
    OR image_url LIKE '%Dave_Abbruzzese%'
    OR image_url LIKE '%Smiley.svg%'
    OR image_url LIKE '%Walkie_Talkies.jpg%'
    OR image_url LIKE '%Aponogeton_distachyos%'
    OR image_url LIKE '%RiceLakeSunset%'
    OR image_url LIKE '%Chicken_BBQ.jpg%'
  );
`;

writeFileSync('scripts/UPDATE_FOOD_IMAGES_V3_1.sql', sql);
console.log('entries', seen.size, 'sql updates', [...seen.keys()].filter((k) => nameToId[k]).length);
