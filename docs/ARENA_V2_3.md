# Draft Chaos Arena V2.3

## SQL execution order (apply in Supabase SQL Editor)

1. **`scripts/UPDATE_MISSING_CATEGORY_IMAGES_V2_3.sql`** — fills missing `category_items.image_url` (safe re-run; preserves existing URLs).

No gameplay RPC migration is required for V2.3 UI (Arena rules remain V2.2).

**Production merge of image-dependent claims waits until you confirm this SQL is applied.**

## 1. Root cause of missing images (e.g. Declan Rice)

- Live DB after V2.2: **443 / 1194** items had `image_url`; **751** still `NULL`.
- Declan Rice (`premier-league-players`) had **`image_url = null`** — not a UI bug.
- V2.2 enrichment missed some Wikipedia-available entities (rate limits / incomplete pass).
- Dice placeholders appear when `image_url` is null or the remote URL fails (`ItemImage` fallback).

## 2–4. Coverage

| State | With URL | Notes |
| --- | ---: | --- |
| Live before V2.3 SQL | **443 / 1194 (~37%)** | Audited |
| Prepared this SQL (not applied) | **+489** → projected **932 / 1194 (~78%)** | Declan Rice included |
| Still unmatched after prepare | **262** | Mostly memes / slang / thin Commons |
| Verified licences | **0** | `image_verified` stays false |

Per-category + miss list: `docs/IMAGE_UPDATE_V2_3_META.json`. Re-run `npm run images:audit` after you apply the SQL.

## 5–7. Arena UI

- Prominent budget meter with progress bar + Healthy/Tight/Critical labels.
- Vertical squad rows with larger thumbnails.
- Image-first Live Pick card + circular countdown (server deadline).
- Bid/Pass only; Gift remains disabled.
- Compact toasts; single sound control in Navbar; Leave in menu.
- Wider Arena shell (~27/46/27 for 2P).

## 8. Tests

- typecheck / lint / unit / build
- New: `tests/arenaV23.test.mjs`

## 9. Git / preview

- Branch: **`feature/arena-v2.3`** @ `531f1e8`
- Preview: https://project-2s1jr2ybr-syuren187-4330.vercel.app (Vercel auth may apply)
- Production: **not updated** — apply image SQL first, then confirm here

## 10. Manual checklist (after SQL)

Premier League Live Pick shows Declan Rice photo when drawn · consecutive picks swap art · budgets animate · You're winning · Pass · Auto Pick · mobile strip · Solo / results images
