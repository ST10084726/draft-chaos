# Draft Chaos — Multiplayer Stability Implementation Report (V3.17–V3.20)

## 1. Confirmed root causes

| Phase | Bug | Root cause |
|-------|-----|------------|
| 1 | Bid stuck on SUBMITTING… | No client RPC timeout; `place_auction_bid` held `FOR UPDATE` while peers blocked on `get_auction_state`. Loading state never cleared on hang. |
| 2 | Start without ready | Lobby UI ignored `is_ready`; `start_live_auction` no longer enforced `PLAYERS_NOT_READY`. |
| 3 | Game starts while clients unload | Host `start_live_auction` immediately created rounds/auctions with no prepare/ack/countdown. |
| 4 | Disconnect drops players from auction | `auction_incomplete_players` excluded disconnected seats → early close, group-skip burn, solo auto-fill. No pause / deadline freeze. |
| 5 | Recap PNG initials | Canvas export rejects non-CORS CDNs; fallback called `resolveGameImageDisplay` which re-returned the same external URL → letter placeholders. |
| 6 | Empty space under squads | Portrait used `minH` without growing cards into leftover canvas height. |
| 7 | Dream Cast missing publicly | Present in Image Admin (DB) but absent from hardcoded `PLAYABLE_CATEGORY_LIBRARY`; possible `is_active`/group metadata drift. |

## 2. Files modified (high signal)

- Bid: `src/lib/rpcTimeout.ts`, `src/lib/auctionApi.ts`, `src/hooks/useAuctionState.ts`, `scripts/SETUP_MP_BID_RELIABILITY_V317.sql`
- Ready: `src/pages/LobbyPage.tsx`, `scripts/SETUP_LOBBY_READY_V317.sql`
- Handshake: `src/components/game/GameStartHandshake.tsx`, `src/lib/roomsApi.ts`, `src/lib/gameTypes.ts`, `scripts/SETUP_GAME_START_HANDSHAKE_V318.sql`
- Disconnect: `src/components/game/AuctionBoard.tsx`, `scripts/SETUP_DISCONNECT_PAUSE_V319.sql`
- Recap: `src/lib/recapImagePrep.ts`, `src/lib/draftRecap.ts`, `src/lib/recapLayout.ts`
- Dream Cast: `src/data/categories.ts`, `scripts/SETUP_DREAM_CAST_PUBLIC_V320.sql`
- Tests: `tests/mpStabilityV317.test.mjs`, `tests/draftRecapV312.test.mjs`, `tests/rpcTimeout.test.mjs`

Mirrored under `Database/Scripts/` and `supabase/migrations/` (manual apply only).

## 3. Database migrations required (manual)

Apply in order in Supabase SQL Editor:

1. `scripts/SETUP_MP_BID_RELIABILITY_V317.sql`
2. `scripts/SETUP_LOBBY_READY_V317.sql`
3. `scripts/SETUP_GAME_START_HANDSHAKE_V318.sql`
4. `scripts/SETUP_DISCONNECT_PAUSE_V319.sql`
5. `scripts/SETUP_DREAM_CAST_PUBLIC_V320.sql`

Do **not** auto-run against production from CI.

## 4. SQL scripts for manual execution

Same paths as above. Dream Cast script activates metadata only — no duplicate category, no asset copying, no item deletes.

## 5. Ready-up and game-start behaviour

- Players join Not Ready; host must ready; Start disabled until all connected seats are ready and min players met.
- Disconnected lobby seats block start (host must remove).
- Host Start → `begin_game_prepare` → status `preparing`, unique `start_attempt_id`, locked roster.
- Clients load + `ack_game_prepare`; `advance_game_prepare` → 3s countdown → `commit_live_auction_start`.
- Failure/timeout/disconnect during prepare → lobby + fail banner + clear failed ready. No auctions, decks, or group skips until commit.

## 6. Disconnection handling behaviour

**Policy (documented in V3.19 SQL header):**

- Soft disconnect: `is_connected=false` + `grace_until` (18s). During grace, player stays eligible (no auto-pass / skip shrink).
- Hard-connected &lt; 2 → pause open auction; freeze remaining ms; resume with server deadline when ≥2 reconnect.
- Connected = 0 → stay paused (`EVERYONE_DISCONNECTED`).
- After grace: disconnected excluded; if ≥2 connected remain, continue. Leading bids preserved.
- Mid-game reconnect does not require lobby Ready.

## 7. Dream Cast visibility fix

- Frontend: added `dream-cast` to `CATEGORY_LIBRARY` (Celebrities group).
- DB: `SETUP_DREAM_CAST_PUBLIC_V320.sql` sets `is_active=true`, aligns group/name/emoji, reactivates non-rejected items.

## 8. Before-and-after recap PNG

- **Before:** External approved URLs visible in `<img>` gameplay; canvas export painted grey + initials for every non-Supabase URL.
- **After:** Export prefers Storage/CORS-safe URLs; on failure loads **SVG data URI** (never reuses blocked CDN). Individual failures no longer blank the whole batch.
- **Still required for photographic parity:** mirror approved assets to Supabase Storage (existing migrate tooling). No unrestricted image proxy added.
- Visual PNG fixtures were not regenerated in this environment (no live browser export run).

## 9. Multiplayer performance measurements

Not measured against a live 2/3/5/8 player room in this pass (no production instrumentation session). Client bid/pass now use ~8–10s RPC timeouts + reconcile; DB sets `statement_timeout=8s` / `lock_timeout=3s` on bid/pass/finalize. Operator should capture p50/p95 after deploying V3.17+.

## 10. Automated test results

`npm run test:unit` — **209 passed / 0 failed** (includes `mpStabilityV317`, recap, ranking, rpcTimeout).

Playwright full matrix (2–8 player live rooms, visual PNG pixel checks) **not executed** here — requires deployed SQL + multi-browser session.

## 11. Remaining blockers

1. Manual SQL apply on Supabase (V317–V320).
2. Live bid latency measurement at 2/3/5/8 players.
3. Storage mirroring of approved external images for photographic recap export.
4. Full Playwright e2e + visual PNG verification after deploy.
5. Deferred policy: host “force continue” UI; voiding disconnected leading bids (currently keep).

## 12. Deployment instructions

1. Deploy frontend build (includes lobby ready, handshake UI, pause banner, recap/layout, Dream Cast library entry).
2. Manually run SQL scripts 1→5 in Supabase.
3. Smoke: 3-player lobby ready → Preparing Battle → countdown → auction; intentional disconnect → pause; recap Save Image; select Dream Cast.
4. Do not auto-migrate or auto-deploy from this agent session.
