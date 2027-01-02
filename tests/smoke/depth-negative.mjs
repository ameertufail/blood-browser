// Run with node tests/smoke/depth-negative.mjs out/blood-browser on Unix.
// Replace only the 500-level subprocess; every other depth check must pass.
import assert from 'node:assert/strict';
import { chmodSync, mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, resolve } from 'node:path';
import { depth } from './depth.mjs';

const dir = mkdtempSync(join(tmpdir(), 'depth-negative-'));
try {
  const wrapper = join(dir, 'browser');
  process.env.DEPTH_BROWSER = resolve(process.argv[2]);
  writeFileSync(wrapper, `#!/bin/sh
if [ "$1" = eval ] && [ "$3" = '<p>' ]; then
  case "$5" in *'completed 500'*) exit 42 ;; esac
fi
exec "$DEPTH_BROWSER" "$@"
`);
  chmodSync(wrapper, 0o700);
  const failures = [];
  await depth(wrapper, (name, ok, why) => { if (!ok) failures.push([name, why]); });
  assert.deepEqual(failures.map(([name]) => name), ['depth: 500 levels on the usual stack']);
  assert.match(failures[0][1], /exit 42/);
} finally {
  rmSync(dir, { recursive: true, force: true });
}
