# Draft Chaos V2.9 — Free Pick + Draft Recap

## Root cause

1. **Solo / client autofill** charged catalog card prices during automatic squad completion (`soloAutofill` / `autoFillPicks`).
2. **Server autofill** (`auto_fill_player_draft`) preferred paid catalog fills when budget allowed.
3. **Display gaps** showed `$N` instead of `FREE` in several results/voting surfaces even when `price_paid = 0`.
4. Live auction force-allocate already passed `$0` in V2.7, but was not hardened against future callers passing starting/current price; V2.9 clamps all non-`purchased` kinds to `$0`.

## Authoritative rule

Remaining budget = starting budget − Σ(actual acquisition prices).  
Free allocations (`free_pass`, `free_timeout`, `free_autofill`, legacy `forced`/`gifted`) always have acquisition price **0**. Starting auction price is never the acquisition price.

## SQL to apply

`scripts/SETUP_FREE_PICK_AND_RECAP_V2_9.sql`

1. Open Supabase SQL Editor.
2. Paste and run the full script.
3. Confirm here — do not merge/deploy production until applied.

Probe after apply: `npm run backend:check` → `ready_for_free_pick_v29: true`.

Historical anomalies: `select public.audit_free_pick_price_anomalies();` (read-only; no auto rewrite).

## Recap

- **Save Recap / Share Recap / Save My Squad / Copy Results Link** on final results.
- Formats: landscape 1920×1080, square 1080×1080, story 1080×1920.
- Read-only link: `/recap/:token` via `game_recap_shares` (no room/bid access).

## Git / preview (waiting on SQL)

- Branch: `feature/free-pick-recap-v2.9` @ `9cc73bb`
- Rollback tag: `rollback-pre-free-pick-v29`
- Preview: https://project-m89st0l13-syuren187-4330.vercel.app
- Do not merge/deploy production until `SETUP_FREE_PICK_AND_RECAP_V2_9.sql` is applied.

## Rollback

Git tag: `rollback-pre-free-pick-v29`
