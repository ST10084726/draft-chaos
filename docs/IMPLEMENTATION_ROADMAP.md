# Draft Chaos — Implementation Roadmap & Technical Audit

**Last audited:** 2026-11-27  
**Workspace:** Bolt.new migration (`vite-react-typescript-starter` / Draft Chaos)  
**Target:** Production-ready, free-to-play, real-time multiplayer $20 draft party game (`2–10` players, anonymous access, server-authoritative Supabase backend).

### Milestone status
- **Milestone 1 (Foundation):** ✅ Completed in codebase (UI fixes, catalog cleanup, balanced pricing, image fallbacks, seed scripts, Supabase client scaffold, npm audit clean).  
  **Blocker before live multiplayer data:** remote `categories` / `category_items` remain **unseeded (0 rows)** by design — seed SQL is prepared/validated locally and must be applied manually after review (no unverified remote migration was run).
- **Milestone 2 (Rooms / Lobby):** ✅ Implemented in codebase (`/create`, `/join`, `/join/:code`, `/room/:code`, anonymous auth provider, realtime lobby hook, host controls, heartbeat + host migration RPCs).  
  **Blocker for live verification:** apply `supabase/migrations/20261127120000_create_multiplayer_rooms.sql` manually and enable Anonymous Auth + Realtime (see `docs/SUPABASE_SETUP.md`). Remote migrations were **not** auto-applied.
- **Milestone 3 (Nominations / Wheel / Category Vote):** ✅ Implemented in codebase (nomination UI, Wheel of Brainrot, Democracy/Fair/Absolute modes, Mystery Slice, group vote + host pick, server-authoritative spin, reveal countdown, drafting hand-off).  
  **Blocker for live verification:** apply `supabase/migrations/20261127133000_category_selection_and_wheel.sql` manually.
- **Milestone 4 ($20 Draft):** ✅ Implemented in codebase (shared decks, feasibility-guarded buy/skip RPCs, DraftBoard swipe UI, opponent progress without leaking picks, meme reactions, timeout auto-fill + idempotent recovery, reveal hand-off).  
  **Blockers for live two-player verification:** apply `supabase/migrations/20261127140000_draft_gameplay.sql`, ensure `category_items` seeded, Anonymous Auth + Realtime on `player_round_states` / `draft_picks` / `room_reactions`. Free-tier has no unattended cron — clients call `finalize_draft_timeouts` after `phase_ends_at` (documented in `docs/SUPABASE_SETUP.md`).

---

## 1. Current State Snapshot

- **Frontend Stack:** React `18.3.1`, TypeScript `5.6.3`, Vite `7.3.7`, React Router `7.18.7`, Tailwind CSS `3.4.17` (`Archivo Black` + `Space Grotesk`), `lucide-react` `0.446.0`.
- **Backend / BaaS:** `@supabase/supabase-js` installed; `src/lib/supabase.ts` + `.env.example` added. Local `.env` has URL + anon key only (service role never used client-side).
- **Database State:** Catalog schema migration is applied; **catalog seed is prepared locally** (`npm run seed:generate` / `scripts/seed*.sql`) but **not yet applied** to the remote project (tables still empty until manual seed).
- **Local Verification (post Milestone 1):**
  - `npm run typecheck`: **Passes**
  - `npm run lint`: **Passes**
  - `npm run build`: **Passes**
  - `npm run catalog:validate`: **Passes** (29 categories, 1,194 items, every `min5 <= $5`)
  - `npm audit`: **0 vulnerabilities**
  - `npm run dev`: **Runs locally** on `http://127.0.0.1:5173/`

---

## 2. Completed Functionality

### Design System & Shell
- Custom dark neon glassmorphic visual identity in `tailwind.config.js` and `src/index.css` (`charcoal-950..500`, `lime`, `grape`, `punch`, `glass`, `glass-strong`, `btn-primary`, `btn-secondary`, animated gradients, `prefers-reduced-motion` CSS fallback).
- Responsive top navigation shell (`src/components/Navbar.tsx`) with brand icon, desktop links, and mobile toggle menu.
- Continuous message ticker (`src/components/MessageTicker.tsx`) powered by deterministic hero strings.
- Reduced-motion media query hook (`src/lib/useReducedMotion.ts`).

### Informational Pages
- Landing page (`src/pages/HomePage.tsx`) featuring hero section, CTA links, interactive `DraftPreview` demo, 3-step "How it works" explanation, 12-card category teaser grid, feature highlights, and bottom CTA.
- Rules & scoring page (`src/pages/HowToPlayPage.tsx`) documenting the $20 budget, 5-slot cap, Buy/Skip flow, timeout auto-fill rule, and session scoring (`100 / 60 / 30 / 10` pts).

### Catalog Schema & Seed Generator (Local / Unseeded)
- Supabase catalog migration (`supabase/migrations/20261127095528_create_category_catalog.sql`) defining `categories`, `category_items`, `family` exclusion field, `image_url`, `image_attribution`, `memes` JSONB, indexes, and public read-only RLS.
- Local category definitions in `src/data/categories.ts` (`28` categories, `1,164` item names, `ITEM_FAMILIES` for 8 DBZ variants) and deterministic SQL seed script (`scripts/generate-seed.mjs` -> `scripts/seed.sql`, `seed_part1.sql`, `seed_part2.sql`).

---

## 3. Partially Implemented Functionality

| Feature | Current State | What Is Missing |
|---|---|---|
| **Modern, responsive gaming interface** | Desktop landing & How-to-Play pages styled cleanly. | Mobile hero horizontal overflow (`570px` vs `375px`), active mobile nav highlighting, `MessageTicker` reduced-motion/wrap glitches, and all gameplay UI screens (lobby, wheel, draft room, reveal, voting, leaderboard). |
| **Category library (28 of 29+)** | 28 categories defined locally in `src/data/categories.ts`. | Database is unseeded (`0` rows); `Italian Brainrot` missing as a standalone category; pricing math breaks `$20` 5-pick feasibility in multiple categories; `0` item images (`image_url` is `NULL`); data typos/duplicates/nonsense entries exist. |
| **$20 Budget & Buy/Skip & 5 Slots** | Implemented as a client-only demo in `src/components/DraftPreview.tsx` with 5 hardcoded football cards. | Real multiplayer draft board reading DB items, enforcing `$20` budget + `5` slots + `family` uniqueness + timeout auto-fill via server-authoritative RPCs. |
| **Sequential card reveals** | Basic client-side step-through in `DraftPreview.tsx`. | Shuffled/dealt category deck per room/round, synchronized reveal pace/timer, and card artwork/blurbs. |
| **Meme reactions** | Deterministic reaction copy (`HERO_MESSAGES`, `VOTING_MESSAGES`, `BAD_BUY_REACTIONS`, `GOOD_BUY_REACTIONS`, `LOW_MONEY_REACTIONS`, `GAME_REACTIONS`, `DRAFT_TITLES`) in `src/lib/reactions.ts`. | Live in-game reaction triggers, floating/toast reaction feed synced over Realtime, and dynamic post-draft award badges. |
| **Anonymous identity / Join flow** | `src/lib/types.ts` defines `PlayerIdentity` (`localStorage`) and `src/components/JoinModal.tsx` renders a 6-char code modal; both are **unused/unmounted**. | Supabase Anonymous Auth (`signInAnonymously()`), player profile persistence, and actual `/create` + `/join` workflows (`PlaceholderPage` currently renders). |

---

## 4. Missing Functionality

### Core Multiplayer & Auth
- Supabase client initialization (`src/lib/supabase.ts`) and environment validation.
- Anonymous player authentication via Supabase Auth (`auth.uid()` mapped to player profile/avatar/color).
- Room creation (`/create`): host nickname/avatar, round count, turn/draft timer, wheel mode, brainrot intensity, category pool preferences, and unique 6-character invite code generation.
- Room joining (`/join` and `/join/:code` deep links): room validation, capacity check (`2–10` players), spectator/late-join handling, duplicate name handling, and auto-reconnection on refresh.
- Real-time lobby & game state synchronization (Supabase Realtime `postgres_changes` + `presence` + `broadcast`), including host migration if the host disconnects and kick/ready controls.

### Signature Wheel & Category Selection Flow
- **Group Category Nominations & Voting:** Players nominate/pick from categories and vote on finalists before spinning/drafting.
- **Wheel of Brainrot:** Interactive animated wheel with sound-optional/reduced-motion-safe physics and server-determined spin landing angle/target:
  - **Fair Chaos** mode (equal weight / balanced representation of nominated categories)
  - **Democracy Chaos** mode (slice size / probability weighted by group votes)
  - **Absolute Brainrot** mode (chaotic weights, modifier twists, brainrot bias)
- **Mystery Slice:** Dedicated `?` slice on the wheel that reveals a surprise/hidden category (or chaotic twist) only after the wheel stops.
- **Brainrot Intensity Settings:** Host setting (e.g., `Mild` / `Normal` / `Unhinged`) controlling reaction copy frequency, wheel twist probability, and visual chaos without runtime AI calls.

### Draft, Reveal, Voting & Replay Loop
- **Full Draft Room:** Server-dealt card deck (excluding duplicates and `family` conflicts), real-time countdown timer, Buy/Skip RPCs, minimum remaining-budget guard, and automatic cheapest-affordable auto-fill on timeout.
- **Draft Reveal Stage:** Sequential or spotlight reveal of every player's 5 picks, money spent, and deterministic `DRAFT_TITLES` / reaction tags.
- **Group Voting for Best Draft:** Players vote on the best lineup (cannot vote for self), live vote tallying, tie handling, and round points allocation (`100 / 60 / 30 / 10` pts).
- **Session Leaderboards & Podium:** Multi-round cumulative scoreboard, tie-breakers, and end-of-session champion crown.
- **Shareable Results:** Clean shareable summary card / copy-to-clipboard text / URL snapshot (`/results/:roomCode` or generated canvas/SVG image) with no external paid APIs.
- **Replay Functionality:** Host-triggered "Play Again / Next Session" keeping the squad in the same room or cloning room settings cleanly.

### Category Browser & Catalog Maintenance
- Dedicated Category Browser (noted in `.bolt/memory.md` and `HomePage` teaser) allowing players to explore all categories by group, search items, preview prices, and nominate favorites.

---

## 5. Bugs & Data Quality Issues Requiring Attention

### Critical Code & UI Bugs
1. **Lint Failure (`src/pages/HomePage.tsx:44`):** `setMessage` is declared but unused, causing `npm run lint` to exit with code `1`.
2. **Mobile Horizontal Overflow (`src/pages/HomePage.tsx:50`):** The hero glow `div` combines `left-1/2 -translate-x-1/2` with `animate-float-slower`. The CSS keyframe `transform` overrides Tailwind's `--tw-translate-x: -50%`, pushing the `42rem` element off the right edge of mobile screens (`570px` scrollWidth on a `375px` viewport) because `<section>` lacks `overflow-hidden`.
3. **Unused / Stale Routes & Components:** `src/components/JoinModal.tsx` and `src/lib/types.ts` are dead code; `/create` and `/join` show `PlaceholderPage`.
4. **`MessageTicker` Animation & Accessibility (`src/components/MessageTicker.tsx`):**
   - Uses stepped `200px * (offset % 8)` inline transforms, causing a visible snap-back rewind when `offset % 8` resets to `0`.
   - Ignores `useReducedMotion()`.
5. **Navbar Mobile Active State (`src/components/Navbar.tsx:52-60`):** Mobile drawer omits active route styling (`pathname === l.to`) present on desktop.
6. **`DraftPreview` Bugs (`src/components/DraftPreview.tsx`):**
   - Only 5 total items exist in `PREVIEW_ITEMS`; skipping even 1 item still ends the demo ("Draft complete!") with fewer than 5 slots filled.
   - `advance()` runs inside a `450ms` `setTimeout` closing over pre-buy `slots`, causing `slots.every(Boolean)` to misread on the 5th purchase.
   - `Skip` button is not disabled during the `450ms` flying animation, allowing rapid double-advances.
7. **Inaccurate Marketing Stats & Brand Residuals:**
   - `HomePage.tsx:125` displays `"40+ categories · 1,200+ items"` whereas the catalog currently contains **28 categories** and **1,164 items**.
   - `index.html` retains Bolt.new default `og:image` / `twitter:image` URLs (`https://bolt.new/static/og_default.png`) and lacks a custom favicon.
8. **Duplicate SQL Header Comment:** `scripts/seed_part1.sql` lines 1–48 duplicate the header block twice.

### Critical Catalog, Pricing & Gameplay Math Bugs
9. **Empty Live Database:** `categories` and `category_items` tables in Supabase both have **0 rows**.
10. **Zero `$1` Items & Broken Word-Count Pricing (`scripts/generate-seed.mjs`):**
    - `priceFor(name)` computes `base = canonicalWords <= 1 ? 6 + (h % 5) : canonicalWords === 2 ? 4 + (h % 5) : 2 + (h % 4)`.
    - **Result:** `0` out of `1,164` items cost `$1` (contradicting `HowToPlayPage` *"💸 $1 filler picks exist for a reason"* and `DraftPreview` `$1` reserve math).
    - **Mathematically Unplayable Categories (cheapest 5 picks exceed `$20`):**
      - `south-african-slang`: cheapest 5 sum = **`$28`** (impossible)
      - `disney-characters`: cheapest 5 sum = **`$23`** (impossible)
      - `greatest-footballers`: cheapest 5 sum = **`$21`** (impossible)
      - `psl-legends`: cheapest 5 sum = **`$21`** (impossible)
      - `female-celebrities` & `waifus`: cheapest 5 sum = **`$20`** (zero margin for skipping or buying any `$5+` item)
      - `anime-characters`, `dragon-ball-z-characters`, `video-game-characters`, `wwe-wrestlers`: cheapest 5 sum = **`$19`** (nearly unplayable)
    - **Inverted Star Pricing:** Word count makes `Yajirobe = $10`, `Dodoria = $9`, `Piccolo = $10` while `Lionel Messi = $5`, `Cristiano Ronaldo = $5`, `Super Saiyan Goku = $3`, `Kevin De Bruyne = $2`.
11. **Incomplete `ITEM_FAMILIES` Enforcement (`src/data/categories.ts:701-710`):**
    - Base DBZ characters (`Goku`, `Gohan`, `Vegeta`, `Cell`, `Majin Buu`, `Frieza`) have `family = NULL`, while only their transformed cards have `family` set. A player could draft both `Goku` and `Super Saiyan Goku`! Base forms must share the same `family` key (and similar logic should be reviewed for `Fictional Villains`, `Cartoon Characters`, `Tekken` e.g. `Jin`/`Devil Jin`, etc.).
12. **Missing Required Category (`Italian Brainrot`):**
    - Required explicitly in Phase 3, currently missing from `CATEGORY_LIBRARY` (only exists as a single item inside `tiktok-brainrot`).
13. **Specific Item Copy, Hallucination & Duplicate Issues:**
    - `disney-characters` description typo: `"from brassierre debates to the feels."`
    - `marvel-villains`: `'Ronin (Rinaldo)'` (nonsensical/hallucinated), `'Echo (Marvel)'` (hero/antihero), `'Phoenix Force'` (entity).
    - `disney-shows`: `'Bunny Love (Hannah Montana ep.)'` is a single episode title, not a show.
    - `cartoon-characters`: `'Blossom (Time Squad)'` is inaccurate (Blossom is PPG; Time Squad features Otto/Tuddrussel/Larry 3000).
    - `fictional-villains`: `'Aku Aku (evil twin)'` should be `'Uka Uka'`; `'Sauron\'s Witch-king'` -> `'Witch-king of Angmar'`.
    - `gta-women`: `'Barbara Schternvell'` (misspelling of `Barbara Schternvart`), `'Chef Woman (Bail Bonds)'` placeholder label.
    - `video-game-characters`: `'Ella "Ellie" Williams'` (incorrect first name; canonical name is `Ellie Williams`).
    - `childhood-crushes`: Duplicate variants (`'Sabrina Spellman'` + `'Sabrina (adult)'`, `'Dimitri'` + `'Dimitri (Anastasia)'`), odd phrasing (`'Shang\'s best man (Yao)'`, `'Shrek (human)'`), and teen high-school characters (`Saved by the Bell`, `Clueless`, `Ferris Bueller`) should be audited to keep the pool cleanly appropriate.
    - `south-african-food`: Duplicates (`'Melktert'` & `'Milk Tart'`, `'Rusks'` & `'Ouma Rusks'`, `'Biltong'` & `'Biltong & Cheese Roll'`, `'Vetkoek'` & `'Vetkoek & Mince'`).
    - `south-african-slang`: `'Pofadder'` (snake/town) and `'Babble'` vs `'Babbelas'`.
    - `tiktok-brainrot`: `'Balltze Tiktoker'`, `'Talisman TikTok'`, `'Aesthetic'`; overlaps with `internet-memes`.
    - `dream-garage`: `'Frankenstein Ferrari F40'` (fabricated name).
14. **Missing Card Artwork & Item Descriptions:**
    - `0 / 1,164` items have `image_url` or `image_attribution`.
    - `scripts/generate-seed.mjs` uses identical templated descriptions (`"Draft-board X energy, straight from the Y agenda."`) across all 1,164 items.

---

## 6. Database Requirements

### A. Catalog Fixes & Seeding (`categories` + `category_items`)
1. Clean and expand `CATEGORY_LIBRARY` (including adding **`Italian Brainrot`**, fixing typos/duplicates/bad items, adding `family` tags on base forms as well as transformations, and setting explicit curated tier prices `$1–$10` instead of word-count hashing).
2. Guarantee per-category price balance (minimum `>= 6` items priced `$1–$2` and `min5 <= $10` in **every** category so a 5-pick $20 draft is always completable regardless of deal order).
3. Populate legal, free-tier `image_url` + `image_attribution` (e.g., Wikimedia Commons / open-licensed assets / curated local SVG badges for abstract categories like Slang or Superpowers) and genuine 1-line blurbs.
4. Execute the updated idempotent seed SQL against Supabase and verify `categories` and `category_items` row counts.

### B. Multiplayer Schema Additions (New Migrations)
1. **`rooms`**
   - `id` (uuid PK), `code` (text unique, 6-char uppercase), `host_user_id` (uuid not null), `status` (`lobby | nominating | wheel | drafting | reveal | voting | round_results | finished`), `current_round` (int), `total_rounds` (int, default 3), `wheel_mode` (`fair_chaos | democracy_chaos | absolute_brainrot`), `brainrot_intensity` (`mild | normal | unhinged`), `draft_timer_seconds` (int, default 60), `max_players` (int, default 10), `settings` (jsonb), `created_at`, `updated_at`, `expires_at`.
2. **`room_players`**
   - `id` (uuid PK), `room_id` (uuid FK -> rooms cascade), `user_id` (uuid not null), `display_name` (text), `avatar` (text), `color_theme` (text), `is_host` (bool), `is_ready` (bool), `is_connected` (bool), `score` (int default 0), `joined_at`, `last_seen_at`; unique `(room_id, user_id)`.
3. **`rounds`**
   - `id` (uuid PK), `room_id` (uuid FK -> rooms cascade), `round_number` (int), `status` (`nominating | wheel | drafting | reveal | voting | complete`), `selected_category_id` (uuid FK -> categories), `was_mystery_slice` (bool), `wheel_payload` (jsonb — slices, weights, target index, seed), `phase_started_at`, `phase_ends_at`, `reveal_player_index` (int), unique `(room_id, round_number)`.
4. **`category_nominations`**
   - `id` (uuid PK), `round_id` (uuid FK), `room_player_id` (uuid FK), `category_id` (uuid FK), `created_at`; unique `(round_id, room_player_id, category_id)`.
5. **`category_votes`**
   - `id` (uuid PK), `round_id` (uuid FK), `room_player_id` (uuid FK), `category_id` (uuid FK), `created_at`; unique `(round_id, room_player_id)`.
6. **`player_round_states` & `draft_picks`**
   - `player_round_states`: `id`, `round_id`, `room_player_id`, `budget_remaining` (int default 20, check 0..20), `deck_item_ids` (uuid[] — server-dealt shuffled card queue), `current_card_index` (int default 0), `picks_count` (int default 0, check 0..5), `draft_title` (text), `completed_at`, unique `(round_id, room_player_id)`.
   - `draft_picks`: `id`, `round_id`, `room_player_id`, `category_item_id` (uuid FK), `slot_index` (int 0..4), `price_paid` (int), `is_auto_filled` (bool default false), `created_at`; unique `(round_id, room_player_id, slot_index)` and `(round_id, room_player_id, category_item_id)`.
7. **`draft_votes`**
   - `id` (uuid PK), `round_id` (uuid FK), `voter_player_id` (uuid FK), `target_player_id` (uuid FK, check `voter_player_id <> target_player_id`), `created_at`; unique `(round_id, voter_player_id)`.
8. **`room_reactions`** (optional persisted feed or Realtime broadcast + capped history)
   - `id`, `room_id`, `round_id`, `room_player_id`, `reaction_key`, `target_player_id`, `created_at`.

### C. Indexes & Realtime
- Indexes on `rooms(code)`, `rooms(expires_at)`, `room_players(room_id, user_id)`, `rounds(room_id, round_number)`, `draft_picks(round_id, room_player_id)`.
- Enable `supabase_realtime` publication on `rooms`, `room_players`, `rounds`, `category_nominations`, `category_votes`, `player_round_states`, `draft_picks`, `draft_votes`.

---

## 7. Security Requirements

1. **Anonymous Authentication (`auth.uid()`):**
   - Enable Anonymous Sign-In in Supabase Auth.
   - Sign users in automatically via `supabase.auth.signInAnonymously()` before creating or joining a room so every player has a cryptographically verified `auth.uid()` without email/password friction.
2. **Strict Row-Level Security (RLS):**
   - `categories` & `category_items`: `SELECT` restricted to `is_active = true` for `anon, authenticated`; zero public `INSERT/UPDATE/DELETE`.
   - `rooms` & `room_players`: Readable only by members of that room (or minimal safe lookup RPC by exact `code` so room lists aren't enumerable!).
   - `player_round_states.deck_item_ids` & `draft_picks`: **Hide players' picks from other players during the `drafting` phase** (enforce via RLS `round.status IN ('reveal', 'voting', 'complete') OR room_player.user_id = auth.uid()`), preventing network-tab peeking ("Cook in silence" rule)!
   - Direct client `INSERT/UPDATE/DELETE` locked down on authoritative state tables (`rounds`, `player_round_states`, `draft_picks`, `room_players.score`).
3. **Server-Authoritative Postgres RPCs (`SECURITY DEFINER` with `SET search_path = public`):**
   - `create_room(...)` -> generates collision-safe 6-char code, inserts room + host `room_players` row.
   - `join_room(p_code, p_name, p_avatar, p_color)` -> checks room status/capacity, prevents duplicate join or handles reconnect cleanly.
   - `submit_nomination` / `cast_category_vote` -> enforces phase, membership, and 1-vote-per-round.
   - `spin_wheel(p_round_id)` -> host-only, computes weighted random slice + Mystery Slice reveal server-side (`pgcrypto` / `gen_random_uuid` entropy), locks outcome in `rounds`, and deals shuffled valid decks (`min5 <= $20` guaranteed!) to every `player_round_states`.
   - `draft_action(p_round_id, p_action: 'buy' | 'skip')` -> locks row (`FOR UPDATE`), checks timer, budget >= price, `budget - price >= (remaining_slots - 1) * min_cheapest_available`, no duplicate `family`, decrements budget, increments `picks_count` / `current_card_index`, and finishes draft cleanly.
   - `finalize_draft_timeouts(p_round_id)` -> auto-fills remaining slots with affordable valid picks when timer expires.
   - `cast_draft_vote(p_round_id, p_target_player_id)` -> forbids self-voting (`voter <> target`), 1 vote per player, and computes scores (`100/60/30/10` with tie support) atomically once all votes are in or timer expires.
4. **Input Validation & Anti-Abuse:**
   - Enforce name length (`1–20` chars), trimmed whitespace, allowed avatar/color/reaction enums, room capacity (`2–10`), and reaction throttle/cooldown.
5. **Credential Hygiene:**
   - Add `.env.example` (`VITE_SUPABASE_URL`, `VITE_SUPABASE_ANON_KEY`).
   - Never expose `SUPABASE_SERVICE_ROLE_KEY` in client code or `.env` `VITE_*` variables.

---

## 8. Recommended Implementation Order

Execute incrementally and verify after each milestone:

### Milestone 1 — Foundation, Bug Fixes & Catalog Seeding
1. Fix `HomePage.tsx` unused `setMessage` lint error and hero glow mobile horizontal overflow (`overflow-hidden` / wrapper centering); fix `MessageTicker` reduced motion & seamless loop; fix `Navbar` mobile active state; fix `DraftPreview` skip/closure/flying bugs; replace Bolt.new `og:image` and add `.env.example`.
2. Audit and repair `src/data/categories.ts`: add **Italian Brainrot** category, fix typos/duplicates/hallucinations (`brassierre`, `Ronin (Rinaldo)`, `Blossom (Time Squad)`, `Aku Aku (evil twin)`, `Barbara Schternvell`, `Ella "Ellie" Williams`, `Bunny Love`, etc.), fix `ITEM_FAMILIES` to include base characters (`Goku`, `Gohan`, `Vegeta`, `Cell`, `Majin Buu`, `Frieza`, plus Tekken/Fictional Villains variants), replace word-count pricing in `scripts/generate-seed.mjs` with balanced `$1–$10` tier pricing (`min5 <= $10` per category), add authentic 1-line blurbs and legal open-licensed image URLs + attributions.
3. Seed Supabase (`categories` + `category_items`) and verify counts + playable price distributions.
4. Add `src/lib/supabase.ts` + Category Browser page (`/categories`) reading live from Supabase (with local fallback only if offline/error).

### Milestone 2 — Anonymous Auth, Room Creation & Lobby
1. Enable & wire Supabase Anonymous Auth (`useAuth` context/hook) + `PlayerIdentity` sync.
2. Create SQL migration for `rooms`, `room_players`, RLS policies, and `create_room`, `join_room`, `update_lobby_settings`, `toggle_ready`, `leave_room` RPCs.
3. Build `/create` (host setup: nickname, avatar, rounds, draft timer, wheel mode, brainrot intensity) and `/join` + `/join/:code` (clean up or wire `JoinModal.tsx`).
4. Build Real-time Room Lobby (`/room/:code`) with copyable invite link, player roster, ready badges, host settings summary, and start-game gate (`>= 2` players).

### Milestone 3 — Category Nominations, Voting & Wheel of Brainrot
1. Create SQL migration for `rounds`, `category_nominations`, `category_votes`, and wheel/vote RPCs.
2. Build Category Nomination & Voting UI (pick/nominate from groups or random 5-card slate, live vote tallies, `VOTING_MESSAGES` commentary, countdown timer).
3. Build **Wheel of Brainrot** component (responsive SVG/Canvas wheel, Fair Chaos / Democracy Chaos / Absolute Brainrot modes, **Mystery Slice**, reduced-motion mode, synchronized server spin result & dramatic reveal).

### Milestone 4 — Server-Authoritative $20 Draft Room
1. Create SQL migration for `player_round_states`, `draft_picks`, deck dealing (with `family` rules + guaranteed affordable `$20` path), `draft_action` RPC, and `finalize_draft_timeouts` RPC.
2. Build live Draft Board UI (sequential card flip with artwork/attribution/price/tag, Buy/Skip buttons, 5-slot dock, remaining `$20` budget + reserve warning, countdown timer, subtle "other players still cooking" progress indicators without leaking picks).

### Milestone 5 — Reveal, Group Voting, Reactions & Leaderboards
1. Build `draft_votes` + scoring RPC (`100 / 60 / 30 / 10` tie-aware points) and `room_reactions` broadcast/table.
2. Build **Draft Reveal** stage (card-by-card or player-by-player reveal, `DRAFT_TITLES` awards, live `GAME_REACTIONS` emoji bursts).
3. Build **Group Voting** screen (view all lineups side-by-side, self-vote disabled, live countdown) and **Round Results + Session Leaderboard** podium.

### Milestone 6 — Brainrot Intensity, Shareable Results, Replay & Polish
1. Wire `brainrot_intensity` (`mild | normal | unhinged`) across reaction pools, wheel modifiers, and UI flair.
2. Build **Shareable Results** (copyable text summary + shareable result image via HTML Canvas / SVG export + share URL).
3. Implement **Replay / Rematch** (`reset_room_for_replay` RPC preserving players and rotating/retaining host).
4. Performance pass, mobile QA (360px–430px), and accessibility audit.

---

## 9. Testing Requirements

- **Static & Unit Tests (add Vitest):**
  - Budget/slot reservation invariant (`canAffordPick`, `minRemainingCost`, timeout auto-fill never exceeds `$20` and always reaches `5` picks).
  - `family` conflict rule (cannot draft two variants sharing a `family`, including base form + transformation).
  - Wheel mode weighting math (`Fair Chaos`, `Democracy Chaos`, `Absolute Brainrot`, `Mystery Slice` probability).
  - Scoring & tie-breaking (`100 / 60 / 30 / 10` across 2–10 players including multi-way ties).
  - Catalog validator script ensuring every active category has `>= 25` unique items, `min5 <= $12`, `$1` items present, valid `image_url`/`attribution` format, and zero duplicate `(category, name)`.
- **Database / Security Tests:**
  - Verify RLS prevents reading other players' `draft_picks` during `drafting` phase.
  - Verify RLS blocks direct client inserts/mutations to `rounds`, `score`, `categories`, `category_items`.
  - Verify RPC rejects overspending, >5 picks, self-voting, double-voting, and non-host spin/start actions.
- **End-to-End Multiplayer Tests (Playwright / 2+ browser contexts):**
  - Host creates room -> Player 2 joins via code -> both ready up -> nominate & vote -> Wheel spins synchronously -> both complete 5-pick $20 draft (including 1 timeout auto-fill case) -> reveal -> vote -> leaderboard updates -> replay starts cleanly.
- **Mobile & Cross-Browser Verification:**
  - Zero horizontal overflow (`scrollWidth <= innerWidth`) across `360px`, `375px`, `414px`, `768px`, and `1280px` on every route/phase.
  - `prefers-reduced-motion` disables heavy floating/spin loops safely.

---

## 10. Public Deployment Requirements

- **Free-Tier Architecture:**
  - **Frontend:** Vercel, Netlify, or Cloudflare Pages (free static tier) with SPA rewrite rule (`/* -> /index.html` status `200`) so `/create`, `/join/:code`, and `/room/:code` load directly on refresh.
  - **Backend / Realtime / Auth:** Supabase Free Tier (Postgres + RLS + Realtime + Anonymous Auth; zero paid external APIs or runtime AI keys).
- **Supabase Production Configuration:**
  - Enable **Anonymous Sign-Ins** in Authentication -> Providers.
  - Enable **Realtime** replication on room/round/pick/vote tables.
  - Configure Auth rate limits and `pg_cron` (or lazy cleanup function) to purge expired rooms (`expires_at < now()`).
  - Store `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY` in hosting provider environment variables; keep `SUPABASE_SERVICE_ROLE_KEY` strictly outside client bundles.
- **Public Launch Hygiene:**
  - Replace Bolt.new OG/Twitter image tags in `index.html` with hosted Draft Chaos OG artwork and add favicon/manifest icons.
  - Remove or gate unused placeholder routes; add clear privacy/virtual-money disclaimer (no real money, no gambling, anonymous session IDs only).
  - Verify image licensing/attribution (`image_attribution` displayed cleanly where required by CC-BY / Wikimedia Commons).
