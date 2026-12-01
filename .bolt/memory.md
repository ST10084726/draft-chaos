# Project memory

## Product intent & audience

- Entertainment/humor app themed around "brainrot" content — a browsable catalog of cultural categories paired with a random-pick wheel game.
- Catalog currently includes 28 categories (e.g. Marvel Villains, Disney Characters, Disney Shows, Childhood Crushes, Fictional Villains, Cartoon Characters) with ~1,164 total draft items.
- Audience: casual users seeking quick, playful browsing and randomized picks.

## Brand personality & voice

- Playful, exaggerated, over-the-top tone (e.g. "THE WHEEL DECIDES YOUR FATE").
- Irreverent and fun; leans into "brainrot" meme culture without being crude.

## Visual design & UX direction

- Vite + React + Tailwind CSS; Lucide React for icons.
- `@/` path alias maps to `src/`.
- Production-quality, non-cookie-cutter visuals expected.
- Planned key surfaces: landing page with wheel section, category browser with search/filters/group filters/random pick, navigation linking all features.

## Decisions, constraints & rationale

- Database: Supabase with `categories` and `category_items` tables plus security rules; seed files generated but not yet applied.
- Data lives in-app as a draft data file alongside the DB catalog (dual source during migration).
- No extra UI/theme/icon packages beyond what the template provides unless explicitly requested.
- The last integration attempt was **not fully completed**; remaining work tracked below.

## Open questions & assumptions

- Remaining integration steps: (1) apply seed files to load all 28 categories + 1,164 items into DB; (2) create wheel/nominations tables (spin results, nominations, host settings); (3) build Wheel of Brainrot component + landing section; (4) build category browser page; (5) wire navigation; (6) run build, typecheck, and data verification.
- Assumption: all prepared content and seed files persist on disk and can be resumed without rework.
- Unresolved: exact schema for nominations/host settings; whether catalog should rely solely on DB after seeding or keep in-app data as fallback.