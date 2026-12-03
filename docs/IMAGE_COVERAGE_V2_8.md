# Image coverage report — V2.8

Generated from production audit + SQL generator meta. **Do not treat availability as identity verification.**

## Audit snapshot (pre-SQL apply)

| Metric | Count |
| --- | ---: |
| Active categories scanned | 34 |
| Active items | 1524 |
| Missing image_url | 325 |
| Suspicious (poster/group/wiki cast/etc.) | 538 |
| Duplicate URL groups | 14 |
| Flagged for review | 875 |

Largest duplicate groups:

- `Tekken_Characters.jpg` — 17 Tekken fighters (Lee Chaolan + Jun Kazama included)
- `Dragon_Ball_Cast.PNG` — 11 DBZ characters

## SQL package (`UPDATE_CATALOG_IMAGES_V2_8.sql`)

| Action | Count |
| --- | ---: |
| Cleared group/poster/duplicate URLs | 87 |
| Hard overrides (priority identities) | 9 |
| AniList individual fills | 23 |
| Total UPDATE statements | 113 |

Priority hard overrides:

- Anos Voldigoad, Levi Ackerman, Jiren, Rimuru Tempest (AniList portraits)
- Captain America ×2 categories (Commons cosplay CC BY 2.0 — replaces Civil War poster)
- Batgirl ×2 categories (Barbara Gordon wiki art — replaces Batgirls variant)
- Christian / Christian Cage (WWE)

Cleared without replacement (manual_review / licence blockers):

- All Tekken fighters on `Tekken_Characters.jpg` (including Lee + Jun)
- Remaining cast/poster fingerprints without authorised individual art
- Khal Drogo / Baela Targaryen (still unresolved under free Commons constraints)

## Client registry coverage

`src/data/imageRegistry.ts` supplies provisional fills for priority names even before SQL apply, and rejects unsafe URL snippets at render time.

## Coverage types

| Layer | Meaning | Status |
| --- | --- | --- |
| Availability | Non-null URL after clear+fill + registry | Partial — improves after SQL; Tekken/Westeros gaps remain |
| Identity verification | Human visual review via `/dev/image-audit` | Provisional — not claimed complete |
| Usage-rights | Licence metadata reviewed for redistribution | AniList/Commons marked **review**; not all approved |

## Remaining blockers

1. Tekken / many game characters lack authorised individual Commons renders.
2. Westeros / Star Wars character art often fair-use or licensed — not auto-assigned.
3. AniList CDN redistribution needs licence confirmation before claiming approved.
4. Full 1524-item visual verification still required in the local gallery.

## Local gallery

Dev only: [http://127.0.0.1:5173/dev/image-audit](http://127.0.0.1:5173/dev/image-audit)

Not registered in production builds (`import.meta.env.DEV` gate).
