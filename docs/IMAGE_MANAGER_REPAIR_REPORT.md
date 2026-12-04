# Image Manager repair report

## Root causes (verified in code)

| Issue | Cause |
| --- | --- |
| **Replace URL disappears** | `resetReplacement` depended on `validation` state. Each validation update recreated the callback and re-ran `useEffect([row.item_id, resetReplacement])`, clearing the form. |
| **Approve appears broken** | Approve required `validation.ok`, but many URLs fail CORS `fetch()` even when `<img>` loads. Buttons stayed disabled. |
| **Queue shows `…/1000`** | `list_image_review_queue` capped at 2000 per request; client fetched a single page. UI showed queue length, not catalog total (~1,152 pending). |
| **Wrong Find results** | Commons name-only search without negative scoring for cosplay/group/cover; AniList name filter too loose. |

## Fixes

- Per-item **draft store** — URL survives validation and light refresh.
- Validation **img-element fallback** when CORS blocks fetch (`displayOnly` mode).
- **Approve current image** when Replace URL is empty.
- Explicit **save states** and DB error messages; no success without RPC success.
- **fetchImageReviewQueueAll** paginates 500 rows per request.
- Candidate **scoring** + AniList name matching; horizontal gallery with selection highlight.
- Modal **layout** refresh (sticky header/footer, capped image height).
- **Refresh after persist** updates summary/progress only — does not wipe draft input.
- Reject/disable flows with confirm on disable; reject does not call exclude.

## SQL (run in Supabase)

`scripts/SETUP_IMAGE_MANAGER_V2_1.sql` — queue pagination offset, `count_image_review_queue`, rules `v2.1`.

Safe after V2.0. Non-destructive.

## Files changed

- `src/components/admin/AdminReviewModal.tsx`
- `src/pages/admin/AdminImagesPage.tsx`
- `src/lib/imageValidation.ts`
- `src/lib/imageCandidateSearch.ts`
- `src/lib/imageAdminApi.ts`
- `src/lib/reviewDraft.ts`
- `src/index.css`
- `scripts/SETUP_IMAGE_MANAGER_V2_1.sql`
- `scripts/check-backend.mjs`

## Buttons audited (code paths + automated coverage)

| Action | Expected behaviour | Verification |
| --- | --- | --- |
| Replace URL input | Draft store; reset only on item change | `reviewDraft.ts`, modal `useEffect([itemId])` |
| Find images | Does not clear URL; opens candidate row | `runFind` unchanged draft |
| Candidate click | Highlight, fill URL, preview | `selectCandidate` + draft store |
| Approve | RPC `approve_item_image`; states validating/saving/success/error | `approveItemImage` + `savingRef` guard |
| Save & next | Save first; navigate only on success | `approve(true)` |
| Undo replacement | `undo_item_image` RPC | `undoItemImage` |
| Reject | `reject_item_image` (not exclude) | `rejectItemImage` |
| Disable / Enable | Confirm on disable; `set_item_excluded` | `setItemExcluded` |
| Previous / Next | Unsaved confirm via `draftStore.isDirty` | `tryNavigate` |
| Close | Same dirty guard | `props.onClose` |
| Refresh (grid) | Summary/grid only; modal draft preserved | `refreshAfterPersist` |
| Upload / paste / drop | File validate → preview | `validateImageFile` |
| Mirror storage | Optional `ingestUrlToStorage` | checkbox + approve path |
| Bulk approve | Staged URLs map | existing dashboard handler |
| Filters / search / pagination | Catalog page RPC | `AdminImagesPage` `load` |
| Keyboard shortcuts | Skipped when focus in INPUT/TEXTAREA | `useEffect` key handler |

Manual prod smoke still required on `/admin/images` after deploy.

## Test results (2025-12-04)

| Command | Result |
| --- | --- |
| `npm run typecheck` | Pass |
| `npm run lint` | Pass |
| `npm run test:unit` | 143 tests pass |
| `npm run build` | Pass |
| `npm run backend:check` | Pass; **v2.0** (apply V2.1 SQL for `count_image_review_queue`) |

## Before / after

- **Before:** Pasting a URL cleared after validation; Approve often disabled; queue label capped at first page (~1000); weak Commons matches for anime.
- **After:** URL stable across validation/refresh; Approve works on current or replacement URL with honest save feedback; paginated queue fetch + total label when V2.1 applied; scored candidates with cosplay/group penalties.

## Remaining limitations

- Mirror-to-storage still needs CORS-readable bytes or direct upload.
- Commons may still return weak matches for obscure items — human approval required.
- Bulk approve needs staged URL per checkbox.
- `count_image_review_queue` RPC required for exact total label until V2.1 SQL applied.

## Security

- No service role in frontend; admin RPCs + storage grants unchanged.
- Seed upsert still does not modify `image_url`.