/*
 # UPDATE_CATALOG_IMAGES_V2_8.sql
 # Image catalog overhaul: clear group/poster duplicates; AniList individual fills; hard overrides.
 # Safe to re-run. Preserves item IDs/prices/categories. image_verified stays false.
 # Generated: 2026-12-03T12:33:28.876Z
 */

ALTER TABLE category_items
  ADD COLUMN IF NOT EXISTS image_source_url text,
  ADD COLUMN IF NOT EXISTS image_author text,
  ADD COLUMN IF NOT EXISTS image_licence text,
  ADD COLUMN IF NOT EXISTS image_verified boolean NOT NULL DEFAULT false;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = '875ca6ea-f85a-418d-b868-93a7a9c3ddf3'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = '59ffc46d-b3f0-4a3f-a0db-f5334a712715'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = 'fcda2237-a835-4b6e-8440-489544e2a32b'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = 'edfe0a58-7c98-4beb-adf8-1d3dc00ca818'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = '3f82d048-d663-4964-8712-acc4ebb12664'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = '94740595-d4cc-49a7-8563-133f06882f65'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = '51a9eec0-0766-4255-bbda-43082a89ea08'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = '56b25163-2f09-47d8-9f0a-30248ce286bb'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = 'd72b9ba2-51e3-4cbd-b2c4-9cd287e715fa'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = '9e2b65e3-b600-4a25-ba63-447028e50291'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = '0818037f-5e3c-4ccd-8c1d-4a208193806e'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = 'e950f7b9-971d-4dcc-9414-a07339c0e6e9'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = 'd142b3d1-dce0-4828-8399-82234241d485'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = 'b60b8593-bea4-413c-b2b4-a1715beb87b5'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = 'c7cb2fc5-2727-4cbc-9ea1-e65887bedae9'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = 'f561ee0f-a168-4a73-a68d-1fc53b198e63'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = '81801ab7-64b7-413e-8606-7504baf4c52c'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = 'acb37330-3fc8-48b2-a700-c47cab7a27d9'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = '9872f740-f958-4d93-ae32-b8951022f671'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = '101e19e7-5f8f-4e5d-a448-6bdb161ae258'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = '575fcd9a-2bf4-43c9-ae93-702066974882'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = '5a0461a5-c6c0-4b79-bdf6-a7a046eb46ec'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = 'f1e02802-f9d6-4c4d-bb47-265059b5d667'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = 'd6b048af-d843-4eaa-9d82-1331ae0fff80'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = '588ad5b1-b6ba-4b9a-be24-b336941996a8'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = '4d4a50e8-22ad-4121-94be-180d72e7916f'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = '05beb14e-d00a-45bf-b3e0-08415dcaedbd'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = 'db0f31ed-9ab9-4396-9c03-c21f34ace891'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = 'f5e0cc3a-aeee-40f0-8c85-82174797f75a'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = '8ce38b27-6a32-47e2-a733-74183e812b28'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = '5efd9eb1-cc03-4186-96f0-0d11e127bd39'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = '9bc931fa-35b2-4805-9db0-cde04a3fb1f7'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = 'e059fc8a-d367-479f-b84b-5571e7cffac9'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = '05f883ab-748d-4403-9bf9-96dd14fd0764'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = '2f187fe3-4a15-41a8-a24a-3fd3f2e5c5cd'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = '86101c50-a8fb-4b90-b19c-4d020a07dac5'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = 'ee65aff7-d785-4347-8f11-4b97f11fe5e1'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = '8c7e9f53-ac47-4f97-b518-1ea3d5e768c4'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = 'd051b508-f84c-4623-a3a2-fda50f809b49'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = 'b42972df-98b7-4756-8897-1dc540b16485'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = 'ec83cf29-302b-4948-b8ce-da2cf86f6dc3'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = '5ccd405a-0dbd-48a5-be15-1ecd6cf14343'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = '9773665f-851e-4147-b506-6798b3d04681'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = 'b22299ba-815a-420b-b31b-69583a1061ba'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = 'd5b29bde-20f1-4854-959c-613f65246bcb'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = '90f89c1c-b5ce-4889-9a08-eff5ac316ad7'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = '26facf2e-8b3a-494c-80c0-242b77956ade'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = 'f2b36976-76a6-4f5a-9681-72b3ed71cfeb'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = '299be20d-7106-4aa9-88a1-b0fcaf3729f8'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = '73e95478-c3bf-4ac4-b1d2-dc55ae54e071'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = 'b9461848-721c-4e8a-a2f9-a25e24e047ed'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = '83bdf993-7dff-400c-a6fd-3317ed7ef3f0'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = 'bcf23fcf-d571-4399-b86d-64c885f49b5a'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = '75ac7e60-4cbd-4785-a1eb-2807a947eb55'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = '35b773da-d8ff-47bd-a99b-dbc01bfa0179'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = 'd2c5264f-7064-46cd-8eee-0bf4cac92620'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = 'c9014e1d-3f9b-4e75-a669-8a82994c1f00'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = '24806582-fc35-4779-84bc-ac465118b5c8'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = 'a595ca47-af94-4752-9c30-532fa1647078'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = '5a2c3699-3694-48aa-a986-f025ef208375'::uuid;

-- override Rimuru Tempest|anime-characters
UPDATE category_items SET
  image_url = 'https://s4.anilist.co/file/anilistcdn/character/large/b123962-eL9yGV0NLMF7.png',
  image_source_url = 'https://anilist.co/character/123962',
  image_author = NULL,
  image_licence = 'AniList CDN (review)',
  image_attribution = 'AniList: Rimuru Tempest',
  image_verified = false
WHERE id = 'd7fba5b0-ada3-4c75-b795-9b997ac19485'::uuid;

-- override Captain America|marvel-characters
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/a/a0/Captain_America_Cosplayer_at_the_2006_Comic-Con_International.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Captain_America_Cosplayer_at_the_2006_Comic-Con_International.jpg',
  image_author = NULL,
  image_licence = 'CC BY 2.0',
  image_attribution = 'Wikimedia Commons: Captain America Cosplayer (CC BY 2.0)',
  image_verified = false
WHERE id = '427770bb-f14e-41a3-9fc5-39f1816350b2'::uuid;

-- override Captain America|marvel-vs-dc-superheroes
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/a/a0/Captain_America_Cosplayer_at_the_2006_Comic-Con_International.jpg',
  image_source_url = 'https://commons.wikimedia.org/wiki/File:Captain_America_Cosplayer_at_the_2006_Comic-Con_International.jpg',
  image_author = NULL,
  image_licence = 'CC BY 2.0',
  image_attribution = 'Wikimedia Commons: Captain America Cosplayer (CC BY 2.0)',
  image_verified = false
WHERE id = 'fe9b9de0-b572-458e-8575-8a3a653d7813'::uuid;

-- override Batgirl|dc-characters
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/6c/Barbara_Gordon.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Barbara_Gordon',
  image_author = NULL,
  image_licence = 'Fair use comic art (review)',
  image_attribution = 'Wikipedia: Barbara Gordon',
  image_verified = false
WHERE id = '6e8cdda0-3455-4e12-abc0-84552f26d337'::uuid;

-- override Batgirl|marvel-vs-dc-superheroes
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/en/6/6c/Barbara_Gordon.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Barbara_Gordon',
  image_author = NULL,
  image_licence = 'Fair use comic art (review)',
  image_attribution = 'Wikipedia: Barbara Gordon',
  image_verified = false
WHERE id = '18ee930c-b899-4648-a9c3-d4a1f0fdb125'::uuid;

-- anilist anime-characters Whis
UPDATE category_items SET
  image_url = 'https://s4.anilist.co/file/anilistcdn/character/large/b76346-BNh2DE5Rh2IW.jpg',
  image_source_url = 'https://anilist.co/character/76346',
  image_author = NULL,
  image_licence = 'AniList CDN (review)',
  image_attribution = 'AniList: Whis',
  image_verified = false
WHERE id = '4dbcf2ce-033f-432c-a4c6-481325dcdc30'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = 'b7c67bdb-b4a4-4976-9a8c-309e19c9cd3e'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = 'c73e3bc9-696c-4db2-9b4a-d2b917d1d3bc'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = 'e9adc4da-4750-431d-a5b5-f8b6eea94eab'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = 'ab8d1b84-977d-470c-bb01-7c12f8f6d054'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = '015ff420-0294-4bcd-a9ef-f494647a2259'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = '45e79655-c13d-40ae-bbf6-210c52030ccb'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = 'caf8c9d3-33e5-4185-b24a-35d0beb87603'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = '865b850c-aa33-431c-938c-514b1fd6f9ba'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = 'e7386d15-77a8-49de-9cfd-17c5038eea7d'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = '62a7c9b4-88cf-4a2f-b2ca-dd7bf510e323'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = '126ec71e-6fb5-4160-bba5-5824d045b914'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = 'eb187a45-96d8-4330-a69e-158c493b5015'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = 'c2480d55-e54c-4900-845a-6e93c25a8f3d'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = '2a6f9c40-76a4-4689-90d5-3ddf1c648c7c'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = '1e56ab81-07de-48b9-a62e-c6af2b8cbf48'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = '3cf85325-ae0b-4750-8805-385eb1c16ec4'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = '103dbaa2-b59d-4414-83da-322141879e55'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = '6bf95e4c-b5ed-4642-8740-76437d3ef970'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = '8244211e-7917-4c29-a7ca-4eed8dbed549'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = '4d9879c3-b32e-4f77-8949-1c59ebbd6546'::uuid;

-- clear bad/group/duplicate
UPDATE category_items SET
  image_url = NULL,
  image_source_url = NULL,
  image_author = NULL,
  image_licence = NULL,
  image_attribution = 'CLEARED_V2_8: group/poster/duplicate artwork removed pending individual image',
  image_verified = false
WHERE id = '918b4dc5-34ad-4978-b7b8-e24a52c7f6b0'::uuid;

-- override Anos Voldigoad|anime-characters
UPDATE category_items SET
  image_url = 'https://s4.anilist.co/file/anilistcdn/character/large/b138595-Z6j0gP9s7avX.png',
  image_source_url = 'https://anilist.co/character/138595',
  image_author = NULL,
  image_licence = 'AniList CDN (review)',
  image_attribution = 'AniList: Anos Voldigoad',
  image_verified = false
WHERE id = '2f9f9c08-0f65-42b2-b3d8-4c5c06a3c7ab'::uuid;

-- override Levi Ackerman|anime-characters
UPDATE category_items SET
  image_url = 'https://s4.anilist.co/file/anilistcdn/character/large/b45627-CR68RyZmddGG.png',
  image_source_url = 'https://anilist.co/character/45627',
  image_author = NULL,
  image_licence = 'AniList CDN (review)',
  image_attribution = 'AniList: Levi',
  image_verified = false
WHERE id = '70ac033b-0efb-45bb-8139-7203d1fa307d'::uuid;

-- override Jiren|anime-characters
UPDATE category_items SET
  image_url = 'https://s4.anilist.co/file/anilistcdn/character/large/b126257-nGjgbsnxZkUB.png',
  image_source_url = 'https://anilist.co/character/126257',
  image_author = NULL,
  image_licence = 'AniList CDN (review)',
  image_attribution = 'AniList: Jiren',
  image_verified = false
WHERE id = '8479c844-19c8-4053-92ab-7e0f4d6179c3'::uuid;

-- override Christian|wwe-wrestlers
UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/2/2b/Christian_Cage_Photo_Op_Nightmare_Weekend_Chicago_2025.jpg',
  image_source_url = 'https://en.wikipedia.org/wiki/Christian_Cage',
  image_author = NULL,
  image_licence = 'Via Wikipedia / Wikimedia Commons (review)',
  image_attribution = 'Wikipedia: Christian Cage',
  image_verified = false
WHERE id = '003c79a9-be5c-411f-9584-8ed5630bf91a'::uuid;

-- anilist anime-characters Broly
UPDATE category_items SET
  image_url = 'https://s4.anilist.co/file/anilistcdn/character/large/b4945-iE59qIP7TxPu.png',
  image_source_url = 'https://anilist.co/character/4945',
  image_author = NULL,
  image_licence = 'AniList CDN (review)',
  image_attribution = 'AniList: Broly',
  image_verified = false
WHERE id = '877e2520-99c7-4dc8-b226-7fbdda70c0de'::uuid;

-- anilist anime-characters Guts
UPDATE category_items SET
  image_url = 'https://s4.anilist.co/file/anilistcdn/character/large/b422-XTaiTuvRohsV.png',
  image_source_url = 'https://anilist.co/character/422',
  image_author = NULL,
  image_licence = 'AniList CDN (review)',
  image_attribution = 'AniList: Guts',
  image_verified = false
WHERE id = '39692b7c-18d0-4449-a464-783218ca57b2'::uuid;

-- anilist anime-characters Killua Zoldyck
UPDATE category_items SET
  image_url = 'https://s4.anilist.co/file/anilistcdn/character/large/b27-Z5O02kQUydpT.jpg',
  image_source_url = 'https://anilist.co/character/27',
  image_author = NULL,
  image_licence = 'AniList CDN (review)',
  image_attribution = 'AniList: Killua Zoldyck',
  image_verified = false
WHERE id = '696b48cc-3264-48fc-98a9-f915e3eb24cb'::uuid;

-- anilist anime-characters Saitama
UPDATE category_items SET
  image_url = 'https://s4.anilist.co/file/anilistcdn/character/large/b73935-ON5d0mAcrItd.jpg',
  image_source_url = 'https://anilist.co/character/73935',
  image_author = NULL,
  image_licence = 'AniList CDN (review)',
  image_attribution = 'AniList: Saitama',
  image_verified = false
WHERE id = 'cdaca3f7-0919-4cd9-8d3d-11506e5a8f38'::uuid;

-- anilist anime-characters Beerus
UPDATE category_items SET
  image_url = 'https://s4.anilist.co/file/anilistcdn/character/large/b76348-pGWrznfxgPIV.png',
  image_source_url = 'https://anilist.co/character/76348',
  image_author = NULL,
  image_licence = 'AniList CDN (review)',
  image_attribution = 'AniList: Beerus',
  image_verified = false
WHERE id = '1fde73bc-6c6d-4f40-9cd4-2ef41b7603a3'::uuid;

-- anilist anime-characters Edward Elric
UPDATE category_items SET
  image_url = 'https://s4.anilist.co/file/anilistcdn/character/large/b11-TA5Nuk7EDUZG.jpg',
  image_source_url = 'https://anilist.co/character/11',
  image_author = NULL,
  image_licence = 'AniList CDN (review)',
  image_attribution = 'AniList: Edward Elric',
  image_verified = false
WHERE id = 'd1ffcf2e-34c2-4fba-9771-a77df06f3a37'::uuid;

-- anilist anime-characters Gojo Satoru
UPDATE category_items SET
  image_url = 'https://s4.anilist.co/file/anilistcdn/character/large/b127691-9zqh1xpIubn7.png',
  image_source_url = 'https://anilist.co/character/127691',
  image_author = NULL,
  image_licence = 'AniList CDN (review)',
  image_attribution = 'AniList: Satoru Gojou',
  image_verified = false
WHERE id = '7a507e14-9967-428e-b9e4-11e31206854d'::uuid;

-- anilist anime-characters Goku
UPDATE category_items SET
  image_url = 'https://s4.anilist.co/file/anilistcdn/character/large/246-wsRRr6z1kii8.png',
  image_source_url = 'https://anilist.co/character/246',
  image_author = NULL,
  image_licence = 'AniList CDN (review)',
  image_attribution = 'AniList: Gokuu Son',
  image_verified = false
WHERE id = '0f0b6841-9a9e-409d-823c-363f862cdc04'::uuid;

-- anilist anime-characters Gon Freecss
UPDATE category_items SET
  image_url = 'https://s4.anilist.co/file/anilistcdn/character/large/b30-lyFExKyDhefc.jpg',
  image_source_url = 'https://anilist.co/character/30',
  image_author = NULL,
  image_licence = 'AniList CDN (review)',
  image_attribution = 'AniList: Gon Freecss',
  image_verified = false
WHERE id = '2380dcdc-7297-4e98-9154-9a09bbbccd62'::uuid;

-- anilist anime-characters Ichigo Kurosaki
UPDATE category_items SET
  image_url = 'https://s4.anilist.co/file/anilistcdn/character/large/b5-a7bkJgjhhigE.png',
  image_source_url = 'https://anilist.co/character/5',
  image_author = NULL,
  image_licence = 'AniList CDN (review)',
  image_attribution = 'AniList: Ichigo Kurosaki',
  image_verified = false
WHERE id = '804fbf6b-94b5-40c2-89b9-b28fffac37ad'::uuid;

-- anilist anime-characters Itachi Uchiha
UPDATE category_items SET
  image_url = 'https://s4.anilist.co/file/anilistcdn/character/large/b14-9Kb1E5oel1ke.png',
  image_source_url = 'https://anilist.co/character/14',
  image_author = NULL,
  image_licence = 'AniList CDN (review)',
  image_attribution = 'AniList: Itachi Uchiha',
  image_verified = false
WHERE id = '17fcb3d7-20b7-4fc5-8464-9d2d56d82a2d'::uuid;

-- anilist anime-characters Light Yagami
UPDATE category_items SET
  image_url = 'https://s4.anilist.co/file/anilistcdn/character/large/b80-26EhwSsSqQ50.png',
  image_source_url = 'https://anilist.co/character/80',
  image_author = NULL,
  image_licence = 'AniList CDN (review)',
  image_attribution = 'AniList: Light Yagami',
  image_verified = false
WHERE id = 'a91a44f5-acfb-4ccd-a9ce-85f5a4cdbb0d'::uuid;

-- anilist anime-characters Luffy
UPDATE category_items SET
  image_url = 'https://s4.anilist.co/file/anilistcdn/character/large/b40-MNypXsxSRb1R.png',
  image_source_url = 'https://anilist.co/character/40',
  image_author = NULL,
  image_licence = 'AniList CDN (review)',
  image_attribution = 'AniList: Luffy Monkey',
  image_verified = false
WHERE id = '92871990-2eb5-4868-bc3f-aa206693c801'::uuid;

-- anilist anime-characters Madara Uchiha
UPDATE category_items SET
  image_url = 'https://s4.anilist.co/file/anilistcdn/character/large/b53901-HnRKSoHMG5Vg.png',
  image_source_url = 'https://anilist.co/character/53901',
  image_author = NULL,
  image_licence = 'AniList CDN (review)',
  image_attribution = 'AniList: Madara Uchiha',
  image_verified = false
WHERE id = 'd7b1f793-d2b9-4556-9a7d-8994fb9eb6eb'::uuid;

-- anilist anime-characters Naruto Uzumaki
UPDATE category_items SET
  image_url = 'https://s4.anilist.co/file/anilistcdn/character/large/b17-phjcWCkRuIhu.png',
  image_source_url = 'https://anilist.co/character/17',
  image_author = NULL,
  image_licence = 'AniList CDN (review)',
  image_attribution = 'AniList: Naruto Uzumaki',
  image_verified = false
WHERE id = '7f6efba4-1e3c-42e1-b41f-276d295ea7d2'::uuid;

-- anilist anime-characters Rengoku
UPDATE category_items SET
  image_url = 'https://s4.anilist.co/file/anilistcdn/character/large/b129133-VlTPowwt68rJ.png',
  image_source_url = 'https://anilist.co/character/129133',
  image_author = NULL,
  image_licence = 'AniList CDN (review)',
  image_attribution = 'AniList: Kyoujurou Rengoku',
  image_verified = false
WHERE id = 'e73cb9d7-205c-461c-b198-0e802b675b51'::uuid;

-- anilist anime-characters Sasuke Uchiha
UPDATE category_items SET
  image_url = 'https://s4.anilist.co/file/anilistcdn/character/large/b13-SISLEw1oAD7a.png',
  image_source_url = 'https://anilist.co/character/13',
  image_author = NULL,
  image_licence = 'AniList CDN (review)',
  image_attribution = 'AniList: Sasuke Uchiha',
  image_verified = false
WHERE id = '825d2c8d-bf93-4cd3-a6c5-1b824a0788b0'::uuid;

-- anilist anime-characters Vegeta
UPDATE category_items SET
  image_url = 'https://s4.anilist.co/file/anilistcdn/character/large/b913-NIFkKazWM8VO.png',
  image_source_url = 'https://anilist.co/character/913',
  image_author = NULL,
  image_licence = 'AniList CDN (review)',
  image_attribution = 'AniList: Vegeta',
  image_verified = false
WHERE id = '671a0e02-3533-49e8-bcce-81d7e2bf4215'::uuid;

-- anilist anime-characters Yusuke Urameshi
UPDATE category_items SET
  image_url = 'https://s4.anilist.co/file/anilistcdn/character/large/b729-V6GlADOEZv3x.png',
  image_source_url = 'https://anilist.co/character/729',
  image_author = NULL,
  image_licence = 'AniList CDN (review)',
  image_attribution = 'AniList: Yuusuke Urameshi',
  image_verified = false
WHERE id = 'b0e4f85f-877d-432c-ae5c-027597354012'::uuid;

-- anilist waifus Android 21
UPDATE category_items SET
  image_url = 'https://s4.anilist.co/file/anilistcdn/character/large/b160068-wNRDCBN0lVKQ.png',
  image_source_url = 'https://anilist.co/character/160068',
  image_author = NULL,
  image_licence = 'AniList CDN (review)',
  image_attribution = 'AniList: Android 21',
  image_verified = false
WHERE id = '0be17986-b508-41be-9a49-5e08a2a94d34'::uuid;

-- anilist waifus Konan
UPDATE category_items SET
  image_url = 'https://s4.anilist.co/file/anilistcdn/character/large/3179-YVD5zJSYrnPg.jpg',
  image_source_url = 'https://anilist.co/character/3179',
  image_author = NULL,
  image_licence = 'AniList CDN (review)',
  image_attribution = 'AniList: Konan',
  image_verified = false
WHERE id = '698e6916-cd95-4c47-a460-fe29c48e138d'::uuid;

-- anilist waifus Lucy Heartfilia
UPDATE category_items SET
  image_url = 'https://s4.anilist.co/file/anilistcdn/character/large/b5186-izgXf2S86K9u.png',
  image_source_url = 'https://anilist.co/character/5186',
  image_author = NULL,
  image_licence = 'AniList CDN (review)',
  image_attribution = 'AniList: Lucy Heartfilia',
  image_verified = false
WHERE id = '08ef619b-f9c5-481d-ba03-60d042569e02'::uuid;

-- stats {"cleared":87,"anilist":23,"overrides":9,"skipped":73}