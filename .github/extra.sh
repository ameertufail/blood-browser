#!/bin/bash
# The issue's own script against the built program.
cat > /tmp/repro.mjs <<'JS_END'
// node repro.mjs /path/to/browser
import { spawn } from 'node:child_process';
import { mkdtempSync, rmSync } from 'node:fs';
import http from 'node:http';
import { tmpdir } from 'node:os';
import { join } from 'node:path';

const page = `<script>
onload = () => setTimeout(async () => {
  const entry = performance.getEntriesByType('navigation')[0];
  await fetch('/report?' + entry.type);
  const loads = sessionStorage.loads = Number(sessionStorage.loads || 0) + 1;
  if (loads === 1) location.reload();
  if (loads === 2) location.href = '/other';
}, 100);
</script>`;
const other = `<script>onload = () => setTimeout(() => history.back(), 100)</script>`;

const steps = [['first load', 'navigate'], ['location.reload()', 'reload'], ['history.back()', 'back_forward']];
const server = http.createServer((req, res) => {
  res.writeHead(200, { 'content-type': 'text/html', 'cache-control': 'no-store' });
  res.end(req.url === '/' ? page : req.url === '/other' ? other : '');
  if (!req.url.startsWith('/report?')) return;
  const [step, expected] = steps.shift();
  console.log(`${step}: expected ${expected}, actual ${req.url.slice(8)}`);
  if (!steps.length) process.exit(0);
});
await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));

const dir = mkdtempSync(join(tmpdir(), 'repro-'));
const browser = spawn(process.argv[2], ['--headless', '--remote-debugging-port=0', `--user-data-dir=${dir}`, `http://127.0.0.1:${server.address().port}/`], { stdio: 'ignore' });
process.on('exit', () => { browser.kill('SIGKILL'); try { rmSync(dir, { recursive: true, force: true, maxRetries: 5 }); } catch {} });
browser.on('error', () => { console.log('could not start the browser'); process.exit(2); });
setTimeout(() => { console.log('gave up after 15 s'); process.exit(2); }, 15000);
JS_END
bad=0
for i in 1 2 3; do
 node /tmp/repro.mjs "$HOME/.local/bin/blood-browser" > /tmp/repro.txt 2>&1; cat /tmp/repro.txt
 for want in 'first load: expected navigate, actual navigate' 'location.reload(): expected reload, actual reload' 'history.back(): expected back_forward, actual back_forward'; do
  if grep -qxF "$want" /tmp/repro.txt; then echo "ok $i $want"; else echo "FAIL $i $want"; bad=1; fi
 done
done
exit $bad
