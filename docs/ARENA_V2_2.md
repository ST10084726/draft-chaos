# Draft Chaos Arena V2.2

## SQL execution order (manual in Supabase SQL Editor)

1. `scripts/SETUP_ARENA_V2_2.sql` — gameplay RPCs (self-bid reject, auto-fill last squad, disable give, squad payloads with images)
2. `scripts/UPDATE_CATEGORY_IMAGES_V2_2.sql` — prepared catalog image URL updates

Do not merge/deploy production until step 1 is confirmed applied.

## Root cause of missing images

- Catalog rows had `image_url = NULL` (0 / 1194 in live audit).
- Enrichment tooling existed but was never applied to Supabase.
- `ItemImage` also kept stale `src` across item changes (fixed with effect + `key`).

## Terminology

| UI | Meaning |
| --- | --- |
| The Arena | Multiplayer auction screen |
| Squad | Player lineup (5 slots) |
| Live Pick | Current auction item |
| Balance | Remaining budget |
| In the Lead | Highest bidder |
| Squad Locked | Completed 5 picks |
| Auto Pick | Forced $0 allocation |
| Final Showdown | Results |
| Run It Back | Play again |
