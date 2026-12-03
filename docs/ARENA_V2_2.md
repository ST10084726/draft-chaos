# Draft Chaos Arena V2.2

## SQL execution order (you apply in Supabase SQL Editor)

1. **`scripts/SETUP_ARENA_V2_2.sql`** — gameplay RPCs  
   (self-bid reject, auto-fill last incomplete squad, disable give, squad payloads with images)
2. **`scripts/UPDATE_CATEGORY_IMAGES_V2_2.sql`** — prepared catalog image URL updates (~443 candidates)

**Production merge waits until you confirm step 1 (and ideally step 2).**

Then reply here so we can run `backend:check`, merge to `main`, and redeploy.

## 1. Root cause of missing images

- Live DB: **0 / 1194** items had `image_url` (audit 2026-12-03).
- Enrichment scripts existed but **were never applied** to Supabase.
- UI bug: `ItemImage` could keep **stale `src`** when the Live Pick changed (fixed with `useEffect` + `key`).

## 2. Image coverage

| State | With URL | Notes |
| --- | ---: | --- |
| Live DB (before apply) | **0 / 1194 (0%)** | Confirmed by `npm run images:audit` |
| Prepared SQL (not applied) | **443 / 1194 (~37%)** | Wikimedia/Wikipedia Commons candidates |
| Verified licences | **0** | All prepared rows keep `image_verified = false` |

Meta: `docs/IMAGE_UPDATE_V2_2_META.json`

## 3. Remaining image / licensing concerns

- Anime / DBZ / Marvel / Disney / cartoons often miss clear Commons art → many unmatched.
- Prepared football / celebrity / singer matches need **manual licence review** before marking verified.
- Do not scrape DraftFor20 or Google Images dumps.

## 4. Self-bidding fix

Backend `place_auction_bid` raises **`ALREADY_LEADING`** if `highest_bidder_id = caller`.  
UI shows **You're winning** and hides Bid while leading.

## 5. Automatic squad completion

If only **one** incomplete squad remains, `open_next_auction` **skips** competitive lots and Auto-Picks remaining slots at **$0**, then advances to reveal/results.  
If a binding bid exists and no other eligible competitors remain, the bid settles **once** then proceeds.

## 6. Gift removed

- UI: Bid + Pass only.
- Client `giveAuction` throws.
- Backend `give_auction` raises **`GIVE_DISABLED`** (RPC still exists for history compatibility).

## 7. Arena redesign

- Wide layout: 2P = you | Live Pick | opponent; 3–8 = Live Pick + squad grid.
- All room members see every squad (images, balance, FREE Auto Picks).
- Leave in compact menu; terminology updated (Arena, Squad, Live Pick, etc.).

## 8. Test results (local)

- typecheck / lint / build: pass  
- unit tests: **56** pass  
- `backend:check`: **`v22: false`** until SQL applied (`ready_for_arena_v22: false`)

## 9. Git / preview

- Branches: **`feature/v2.2-arena`** (tracking) and **`feature/arena-v2.2`** @ `ca4ff95`
- Vercel preview: https://project-l6jy5vnd5-syuren187-4330.vercel.app (Deployment Protection may require Vercel login)
- Production (`main` / draft-chaos.vercel.app): **not updated** — waiting on your SQL confirmation

## 10. Manual checklist (after SQL)

Create room → 2 players → Start → shared clock → cannot self-bid → Pass-all Auto Pick → one player finishes early → other auto-fills → Final Showdown vote → Run It Back · confirm Live Pick images after image SQL
