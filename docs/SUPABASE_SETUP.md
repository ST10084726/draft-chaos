# Supabase Setup — Milestone 2 (Multiplayer Rooms)

Do **not** auto-apply migrations from the app. Apply SQL manually after review.

## 1. Project env (local)

1. Copy `.env.example` → `.env` (already present if you used Bolt export).
2. Confirm only these client vars exist:
   - `VITE_SUPABASE_URL`
   - `VITE_SUPABASE_ANON_KEY`
3. **Never** put `SUPABASE_SERVICE_ROLE_KEY` in any `VITE_*` variable.

## 2. Enable Anonymous Auth

1. Open Supabase Dashboard → **Authentication** → **Providers**.
2. Enable **Anonymous Sign-Ins**.
3. Save.

Without this, `signInAnonymously()` fails and Create/Join cannot mint a secure `auth.uid()`.

## 3. Apply Milestone 1 catalog (if tables are empty)

If `categories` / `category_items` are empty:

1. Confirm schema migration `supabase/migrations/20261127095528_create_category_catalog.sql` is applied.
2. Run `npm run seed:generate`.
3. Seed items (categories may already exist from migrations while `category_items` stays empty):
   - **Recommended:** SQL Editor → run `scripts/SETUP_SEED_AND_REALTIME.sql`, then locally `npm run seed:push`.
   - Alternative: `scripts/seed_part2.sql` (items only) or every file in `scripts/seed_items/` (29 small files).
   - Avoid pasting full `scripts/seed.sql` in one go — Free-tier SQL Editor often times out after categories and leaves **0 items**.
4. Confirm with `npm run backend:check` — expect `summary.items` ≈ 1194 and `playable_categories` = 29.

## 4. Apply Milestone 2 multiplayer migration

1. Open Supabase Dashboard → **SQL Editor**.
2. Paste the full contents of:

   `supabase/migrations/20261127120000_create_multiplayer_rooms.sql`

3. Run it.
4. Confirm tables exist: `rooms`, `room_players`.
5. Confirm RPCs exist: `create_room`, `join_room`, `leave_room`, `set_ready`, `update_room_settings`, `remove_player`, `heartbeat`, `mark_disconnected`, `transfer_host_if_needed`, `start_game`, `get_room_lobby`.

## 5. Enable Realtime

The migration attempts to add `rooms` and `room_players` to `supabase_realtime`.

Verify:

1. Dashboard → **Database** → **Publications** → `supabase_realtime`
2. Ensure `rooms` and `room_players` are listed.
3. If not, add them manually.

## 6. Apply Milestone 3 (category selection + wheel)

1. SQL Editor → run:

   `supabase/migrations/20261127133000_category_selection_and_wheel.sql`

2. Confirm new tables: `rounds`, `category_nominations`, `category_votes`.
3. Confirm RPCs: `get_round_state`, `nominate_category`, `close_nominations`, `spin_wheel`, `finalize_wheel_reveal`, `cast_category_vote`, `finalize_category_votes`, `begin_drafting`.
4. Add `rounds`, `category_nominations`, `category_votes` to `supabase_realtime` if not already.

## 6b. Backend readiness probe

After env vars are set:

```bash
npm run backend:check
```

Exit code `0` means Anonymous Auth + M2–M4 RPCs + seeded `category_items` are ready for a live two-player draft. Exit `2` prints the next SQL/Auth steps.

## 7. Apply Milestone 4 ($20 draft)

1. SQL Editor → run:

   `supabase/migrations/20261127140000_draft_gameplay.sql`

2. Confirm tables: `player_round_states`, `draft_picks`, `room_reactions`.
3. Confirm RPCs: `begin_drafting` (now deals shared decks), `get_draft_state`, `draft_action`, `finalize_draft_timeouts`, `try_advance_draft_to_reveal`, `post_draft_reaction`.
4. Add `player_round_states`, `draft_picks`, `room_reactions` to `supabase_realtime` if not already.
5. **Catalog required:** `begin_drafting` raises `NO_CATEGORY_ITEMS` if the selected category has fewer than 12 active `category_items`. Run `npm run seed:generate` then paste `scripts/seed.sql` (or part1 + part2).

### Free-tier timeout limitation

Supabase Free does not provide a reliable always-on job runner for unattended draft finalisation. Draft Chaos therefore:

- Stores one shared `rounds.phase_ends_at` deadline for every player.
- Has every connected client schedule `finalize_draft_timeouts(round_id)` when that deadline passes (host and guests; idempotent).
- Auto-fills remaining slots server-side with feasible affordable cards (never over $20 / 5 picks).
- On reconnect/refresh, `get_draft_state` + another `finalize_draft_timeouts` call recovers any unfinished drafts after expiry.

If every browser is closed at expiry, finalisation waits until any member reconnects and the recovery RPC runs. That is an intentional free-tier trade-off, not client-trusted autofill.

## 8. Smoke test

1. `npm run dev` → http://127.0.0.1:5173/
2. Open `/create`, submit defaults → should land on `/room/XXXXXX`.
3. Open a private/incognito window → `/join` with the code → both lobbies update live.
4. Toggle Ready on both → host Start Game → room `status` becomes `nominating`.
5. Nominate categories → after 20s (or host closes) wheel builds → host spins → same winner on both clients → 3s reveal → **DraftBoard** with $20 budget, Buy/Skip, opponent progress.
6. Both players complete five picks (or let the timer expire) → room advances to `reveal` (Milestone 5 UI next).

## 9. Troubleshooting

| Symptom | Fix |
|---|---|
| “Anonymous sign-ins are disabled” | Enable Anonymous provider |
| RPC not found | Re-run the matching milestone SQL migration |
| Lobby never updates | Check Realtime publication + RLS membership |
| Join says room doesn’t exist | Confirm migration applied; code is 6 alphanumeric chars |
| Create works, second browser can’t read lobby | Ensure second browser joined via `join_room` (membership required for SELECT) |
| `NO_CATEGORY_ITEMS` / Catalog not seeded | Run seed SQL so each category has playable items |
| Buy/Skip stuck with FEASIBILITY_BLOCK | Skip or buy the other option — server refuses moves that brick a 5-pick finish |
| Draft never ends after timer | Any player refresh triggers idempotent `finalize_draft_timeouts` |
