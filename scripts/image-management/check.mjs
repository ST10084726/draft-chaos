/**
 * Release gate — fails when active playable items lack approved images.
 *   node --env-file=.env scripts/image-management/check.mjs
 *   node --env-file=.env scripts/image-management/check.mjs --warn-only
 */
import { readFileSync, existsSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const warnOnly = process.argv.includes('--warn-only');
const __dirname = dirname(fileURLToPath(import.meta.url));
const auditPath = join(__dirname, '../../reports/image-audit.json');

if (!existsSync(auditPath)) {
  console.error('Run npm run images:audit first to generate reports/image-audit.json');
  process.exit(2);
}

const report = JSON.parse(readFileSync(auditPath, 'utf8'));
const s = report.summary;
const categories = report.categories ?? [];

const blockers = [];

if ((s.incorrect ?? 0) > 0) {
  blockers.push(`${s.incorrect} active items flagged incorrect (unsafe fingerprints)`);
}
if ((s.missing ?? 0) > 0) {
  blockers.push(`${s.missing} active items missing image_url`);
}

const notApproved = (s.pending_review ?? 0) + (s.rejected ?? 0);
if (notApproved > 0) {
  blockers.push(`${notApproved} active items not image-approved (pending/rejected)`);
}

const notSixPlayer = categories.filter((c) => c.category_active && !c.playable_6p);
if (notSixPlayer.length) {
  blockers.push(
    `${notSixPlayer.length} categories lack enough approved unique items for 6-player rooms`,
  );
}

const approvedPct =
  s.items_active > 0 ? ((s.approved / s.items_active) * 100).toFixed(1) : '0.0';

console.log(
  JSON.stringify(
    {
      gate: 'image-management',
      approved_coverage_active_pct: Number(approvedPct),
      blockers,
      warn_only: warnOnly,
    },
    null,
    2,
  ),
);

if (blockers.length && !warnOnly) {
  process.exit(1);
}