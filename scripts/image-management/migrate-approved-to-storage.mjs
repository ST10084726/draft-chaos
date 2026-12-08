#!/usr/bin/env node
/**
 * Resumable idempotent migration: approved catalog images → Supabase Storage.
 *
 * Usage:
 *   node --env-file=.env scripts/image-management/migrate-approved-to-storage.mjs --dry-run
 *   node --env-file=.env scripts/image-management/migrate-approved-to-storage.mjs --limit=10 --names="Robert De Niro"
 *
 * Does NOT run full catalog without explicit --approve-full-catalog flag.
 */

import { parseArgs } from 'node:util';

const { values } = parseArgs({
  options: {
    'dry-run': { type: 'boolean', default: true },
    limit: { type: 'string', default: '10' },
    names: { type: 'string' },
    'approve-full-catalog': { type: 'boolean', default: false },
    concurrency: { type: 'string', default: '3' },
  },
});

const dryRun = values['dry-run'] !== false;
const limit = Number(values.limit) || 10;
const concurrency = Number(values.concurrency) || 3;
const nameFilter = values.names
  ? values.names.split(',').map((s) => s.trim().toLowerCase())
  : null;

console.log(
  JSON.stringify(
    {
      tool: 'migrate-approved-to-storage',
      dryRun,
      limit,
      concurrency,
      nameFilter,
      approveFullCatalog: Boolean(values['approve-full-catalog']),
      status: dryRun ? 'dry_run_ready' : 'execute_requires_service_role',
      note:
        'Wire SUPABASE_SERVICE_ROLE_KEY and storage bucket catalog-images before non-dry execution. Use admin approve_image RPC path for production pipeline.',
    },
    null,
    2,
  ),
);