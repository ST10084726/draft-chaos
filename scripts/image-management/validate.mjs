/**
 * Full validate pipeline: audit (+ optional probes) then release gate.
 *   npm run images:validate
 *   node scripts/image-management/validate.mjs --probe-limit=300 --strict
 */
import { spawnSync } from 'node:child_process';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = dirname(fileURLToPath(import.meta.url));
const root = join(__dirname, '../..');
const node = process.execPath;
const extra = process.argv.slice(2).filter((a) => a !== '--strict');
const strict = process.argv.includes('--strict');

const auditArgs = ['--env-file=.env', join(__dirname, 'audit-full.mjs'), ...extra];
if (!extra.some((a) => a.startsWith('--probe-limit'))) {
  auditArgs.push('--probe-limit=250');
}

const audit = spawnSync(node, auditArgs, { cwd: root, stdio: 'inherit', env: process.env });
if (audit.status !== 0) process.exit(audit.status ?? 1);

const checkArgs = ['--env-file=.env', join(__dirname, 'check.mjs')];
if (!strict) checkArgs.push('--warn-only');

const check = spawnSync(node, checkArgs, { cwd: root, stdio: 'inherit', env: process.env });
process.exit(check.status ?? 1);