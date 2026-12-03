# Draft Chaos Arena V2.4

## SQL (apply in Supabase SQL Editor)

1. **`scripts/SETUP_ARENA_V2_4.sql`**

**Production merge waits until you confirm this script is applied.**

## 1. Root cause — Return to Lobby → Start Game error

`return_to_lobby` only set `rooms.status = 'lobby'` and left prior `rounds` rows intact.

`start_live_auction` always inserted `rounds.round_number = 1`.

That violates `UNIQUE (room_id, round_number)`, which surfaced as the generic “Something chaotic happened…” message (`23505` / duplicate key).

## 2. Lifecycle fix

- `return_to_lobby`: cancel stray open auctions, clear ready flags, clear `used_category_slugs`, force `auction_seconds = 30`, keep membership/code/history.
- `start_live_auction`: insert `round_number = max(existing)+1`, reset budgets/squads via a fresh round + `start_auction_round`, force 30s settings.
- Historical rounds / picks / bids / votes are preserved on Return to Lobby.
- `play_again` (Run It Back) still wipes session history intentionally, now also defaults to 30s.

## 3–5. Timer

- Default Live Pick window: **30 seconds**.
- Every accepted bid sets `ends_at = now() + auction_duration_seconds` (full reset, not +30 on previous).
- Pass / reject / refresh do not reset the timer.
- Immediate resolution rules (no competitors, pass-all, last squad) unchanged.

## 6. Tests / git / preview

- typecheck / lint / build pass; **69** unit tests pass
- `ready_for_arena_v24: false` until SQL applied
- Branch: **`feature/arena-v2.4`** @ `b441966`
- Rollback tag: `rollback-pre-arena-v24`
- Preview: https://project-8y19tssol-syuren187-4330.vercel.app
- Production: **not updated** — waiting on your SQL confirmation
