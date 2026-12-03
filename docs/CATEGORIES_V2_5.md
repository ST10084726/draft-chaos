# Draft Chaos Categories V2.5

## SQL execution order (Supabase SQL Editor)

1. **`scripts/SETUP_NEW_CATEGORIES_V2_5.sql`** — insert/upsert 5 categories + characters  
2. **`scripts/UPDATE_NEW_CATEGORY_IMAGES_V2_5.sql`** — fill verified Wikimedia image URL candidates  

**Production merge waits until you confirm both scripts are applied.**

## Categories

| Slug | Name | Target items | Group |
| --- | --- | ---: | --- |
| marvel-characters | Marvel Characters | 70 | Comics & Superheroes |
| dc-characters | DC Characters | 65 | Comics & Superheroes |
| marvel-vs-dc-superheroes | Superheroes: Marvel vs DC | 64 | Comics & Superheroes |
| world-of-westeros | The World of Westeros | 68 | Fantasy & Sci-Fi |
| star-wars-characters | Star Wars Characters | 63 | Fantasy & Sci-Fi |

Existing `marvel-villains` is preserved untouched.

## Families

- Star Wars: Darth Vader uses family `anakin-skywalker` (Anakin not double-listed). Darth Sidious uses `palpatine`.
- Westeros: HOTD / AKOTSK Targaryens use distinct family keys from GOT namesakes.

## Prepared image coverage (not yet applied)

| Category | Items | Matched | Coverage |
| --- | ---: | ---: | ---: |
| marvel-characters | 70 | 60 | 86% |
| dc-characters | 65 | 55 | 85% |
| marvel-vs-dc-superheroes | 64 | 63 | 98% |
| world-of-westeros | 68 | 45 | 66% |
| star-wars-characters | 63 | 47 | 75% |
| **Total** | **330** | **270** | **82%** |

All prepared rows keep `image_verified = false` (licence review still required).
Miss list: `docs/IMAGE_UPDATE_V2_5_META.json`.

**Not 100%.** Westeros / Star Wars / some Marvel–DC characters lack clear Commons portraits.

## Git / deploy

- Feature branch: `feature/categories-v2.5`
- Production merge waits on your SQL confirmation.
