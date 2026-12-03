# Draft Chaos V3.1 — Final visual polish

## Food image audit (pre-SQL production)

Categories: `fast-food` (35), `snacks` (35), `south-african-food` (35) = **105** food items.

Confirmed wrong/missing examples:

| Item | Issue |
| --- | --- |
| Soft Serve Cone | Album cover (`Irresistiblebliss`) |
| Loaded Fries / Zinger / KFC Bucket / Fish & Chips | Missing |
| Ice Cream Tub | Blackpink single art |
| BBQ Chips | Unrelated Chicken BBQ photo |
| Doritos / Cheetos / Pringles / Lays / Twix / Simba | Logos |
| Durban Curry | Duncan Curry portrait |
| Kota | Kota Kinabalu cityscape |
| Pickled Fish | Musician portrait |
| Smiley / Walkie Talkies | Emoji SVG / radios |

`UPDATE_FOOD_IMAGES_V3_1.sql` updates **41** priority food rows and clears known wrong-entity fingerprints. Remaining missing snacks (Kit Kat, Gummy Worms, Granola Bars, Rice Krispies Treats, Chappies, Nik Naks, Hertzoggies, etc.) stay unresolved until authorised photography is found.

Client registry: `src/data/foodImageRegistry.ts` merged into canonical `IMAGE_REGISTRY`.

## Reaction root cause

Arena buttons sent `laugh` / `shock`, but `post_draft_reaction` only allowed `fire`/`skull` (+ older keys). Errors were swallowed and Arena never rendered a reaction feed or subscribed to `room_reactions`.

Fix: `SETUP_FINAL_POLISH.sql` expands allowlist + 2s rate limit; `useRoomReactions` + commentary lane show `Name reacted 🔥` with captions.

## Chaos Recap

Renamed export to **THE CHAOS RECAP**. Formats: Portrait 1080×1350 (default), Landscape 1920×1080, Story 1080×1920. Adaptive grids for 2–6 players. FREE labels, votes, draw/joint winners from authoritative result payload.

## Apply order (wait before main merge)

1. `scripts/UPDATE_CATALOG_IMAGES_V3_0.sql` (if not applied)
2. `scripts/SETUP_IMAGE_RELIABILITY_V3_0.sql` (if not applied)
3. `scripts/UPDATE_FOOD_IMAGES_V3_1.sql`
4. `scripts/SETUP_FINAL_POLISH.sql`

Gate: `npm run backend:check -- --expect=ready_for_polish_v31`
