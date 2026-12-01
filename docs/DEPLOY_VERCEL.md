# Deploy Draft Chaos to Vercel (private GitHub)

This app is a Vite + React SPA. Production assets go to `dist/`. Multiplayer uses your existing Supabase project (anon/publishable key only). Solo Practice is client-only.

## 1. Required environment variables

Set these in **Vercel → Project → Settings → Environment Variables** for Production (and Preview if you want preview deploys to work):

| Name | Value |
|------|--------|
| `VITE_SUPABASE_URL` | `https://YOUR_PROJECT_REF.supabase.co` |
| `VITE_SUPABASE_ANON_KEY` | Supabase **anon** JWT or **publishable** key |

**Do not** add `SUPABASE_SERVICE_ROLE_KEY` (or any service-role secret) to Vercel for this frontend. Never use a `VITE_` prefix for privileged keys.

## 2. Supabase checklist (before go-live)

1. Auth → Providers → **Anonymous** sign-ins enabled.
2. Migrations M1–M5 applied (catalog, rooms, wheel, draft, reveal/voting/scoring).
3. Catalog seeded (`SETUP_SEED_AND_REALTIME.sql` + `npm run seed:push` from a trusted machine).
4. Realtime publication includes rooms / players / rounds / draft tables (`enable_realtime.sql` if needed).
5. In Supabase **Authentication → URL configuration**, add your Vercel URL(s) to Site URL / Redirect URLs if you later add OAuth (anonymous auth does not require redirects today).
6. Confirm RLS: client uses SECURITY DEFINER RPCs + member SELECT policies; direct table inserts from anon should fail (`npm run backend:check`).

## 3. Create a private GitHub repo

Git was not initialized previously. From the project root (after reviewing the files):

```bash
git init
git add .
git status
# Confirm .env is NOT listed. .env.example and vercel.json SHOULD be listed.
git commit -m "Prepare Draft Chaos for Vercel deployment"
```

Then create a **private** GitHub repository and push:

```bash
gh repo create YOUR_GITHUB_USER/draft-chaos --private --source=. --remote=origin --push
```

Or via the GitHub website: New repository (Private) → add remote → push:

```bash
git remote add origin https://github.com/YOUR_GITHUB_USER/draft-chaos.git
git branch -M main
git push -u origin main
```

## 4. Connect Vercel

1. Go to [vercel.com](https://vercel.com) → **Add New Project** → Import the private GitHub repo.
2. Framework Preset: **Vite** (or leave auto-detect; `vercel.json` sets `framework`, `buildCommand`, `outputDirectory`).
3. Root Directory: project root (where `package.json` and `vercel.json` live).
4. Build Command: `npm run build` (already in `vercel.json`).
5. Output Directory: `dist` (already in `vercel.json`).
6. Add the two `VITE_*` env vars → Deploy.

`vercel.json` rewrites non-asset routes to `index.html` so refreshing `/solo`, `/create`, `/join`, `/join/:code`, and `/room/:code` works.

## 5. Post-deploy smoke test

1. Open the Vercel URL → homepage loads.
2. Hard-refresh `/solo`, `/create`, `/join` — should not 404.
3. Play Solo once (no Supabase room required).
4. Create a room + join from a second browser/incognito (anon auth + RPCs).
5. Confirm Realtime/lobby updates (or 3s polling fallback).

## 6. Local verification commands

```bash
npm run typecheck
npm run lint
npm run test:unit
npm run build
npm run backend:check
```

## Security notes

- Browser bundle contains only the **anon/publishable** key (expected). Protect data with RLS + RPCs.
- Rate limiting is primarily RPC/server-side (e.g. reaction limits). Consider Supabase abuse controls / WAF for public traffic.
- `npm audit --omit=dev` should be clean before deploy; re-check after dependency updates.
- Keep the GitHub repo **private** if you are not ready for a public marketing launch.
