#!/bin/bash
B="$HOME/.local/bin/blood-browser"; rc=0; D=$PWD
cat > /tmp/e2e.mjs <<'EOF'
import http from 'node:http'; import { spawn } from 'node:child_process';
const s = http.createServer((q, r) => {
  const p = q.url.split('?')[0], port = s.address().port;
  const say = (c, l, b = '', x = {}) => { r.writeHead(c, { 'content-type': 'text/html', 'set-cookie': l, 'cache-control': 'no-store', ...x }); r.end(b); };
  if (p === '/in') return say(302, ['h=1; SameSite=None', 'hok=1'], '', { location: '/page' });
  if (p === '/page') return say(200, ['n=1; Domain=other.test', '__Host-d=1; Domain=other.test', 'fine=1'], `<img src="http://127.0.0.1:${port}/img"><script>fetch('/f').then(x=>x.text()).then(()=>document.title='done')</script>`);
  if (p === '/f') return say(302, ['f=1; SameSite=None'], '', { location: '/g' });
  if (p === '/g') return say(200, ['__Secure-g=1'], 'g');
  if (p === '/img') return say(200, ['i=1; SameSite=Strict', 'j=1', 'k=1; Secure; SameSite=None'], 'x', { 'content-type': 'image/png' });
  r.writeHead(404); r.end();
}).listen(0); await new Promise(r => s.once('listening', r));
const e = spawn(process.argv[2], ['--remote-debugging-port=0', 'about:blank'], { stdio: ['ignore', 'ignore', 'pipe'] });
const url = await new Promise(r => { let t = ''; e.stderr.on('data', d => { t += d; const m = t.match(/ws:\/\/\S+/); if (m) r(m[0]); }); });
const ws = new WebSocket(url); await new Promise(r => ws.onopen = r); let n = 0; const w = {}, got = {}, flags = [], name = {};
ws.onmessage = m => { const d = JSON.parse(m.data); if (d.id) return w[d.id]?.(d); const p = d.params;
  if (d.method === 'Network.requestWillBeSent') { if (p.redirectResponse) flags.push(p.redirectHasExtraInfo); name[p.requestId] = new URL(p.request.url).pathname; }
  if (d.method === 'Network.responseReceivedExtraInfo') got[name[p.requestId]] = p.blockedCookies.map(b => b.cookieLine + ' => ' + b.blockedReasons + (b.cookie ? ' +' + b.cookie.name : '')); };
const c = (method, params = {}, sessionId) => new Promise(r => { w[++n] = r; ws.send(JSON.stringify({ id: n, method, params, sessionId })); });
const t = (await c('Target.createTarget', { url: 'about:blank' })).result.targetId, k = (await c('Target.attachToTarget', { targetId: t, flatten: true })).result.sessionId;
await c('Network.enable', {}, k); await c('Page.navigate', { url: `http://localhost:${s.address().port}/in` }, k); await new Promise(r => setTimeout(r, 3000));
const L = 'SchemefulSameSite', want = { '/in': ['h=1; SameSite=None => SameSiteNoneInsecure +h'], '/page': ['n=1; Domain=other.test => InvalidDomain', '__Host-d=1; Domain=other.test => InvalidDomain,InvalidPrefix'],
  '/f': ['f=1; SameSite=None => SameSiteNoneInsecure +f'], '/g': ['__Secure-g=1 => InvalidPrefix'], '/img': [`i=1; SameSite=Strict => ${L}Strict +i`, `j=1 => ${L}UnspecifiedTreatedAsLax +j`] };
let bad = 0; for (const u in want) { const good = JSON.stringify(got[u]) === JSON.stringify(want[u]); bad |= !good; console.log(good ? 'ok' : 'FAIL', 'refused cookies of', u, good ? '' : JSON.stringify(got[u])); }
const f = JSON.stringify(flags) === '[true,true]'; bad |= !f; console.log(f ? 'ok' : 'FAIL', 'redirectHasExtraInfo', f ? '' : JSON.stringify(flags));
e.kill('SIGKILL'); process.exit(bad ? 1 : 0);
EOF
timeout 60 node /tmp/e2e.mjs "$B" || { echo "FAIL end to end"; rc=1; }
cd tests/cdp && npm ci --ignore-scripts --no-audit --no-fund >/dev/null 2>&1
timeout 1500 node run.mjs --browser "$B" --jobs 4 > /tmp/cdp.txt 2>&1; tail -25 /tmp/cdp.txt
if tail -40 /tmp/cdp.txt | grep -qiE '^fail|[1-9][0-9]* failed'; then echo "FAIL cdp library cases"; rc=1; else echo "ok cdp library cases"; fi
cd "$D"; python3 -m venv /tmp/v && /tmp/v/bin/pip -q install selenium websocket-client
for t in redirect network response_hold collectors; do if timeout 120 /tmp/v/bin/python tests/webdriver/$t.py "$B" > /tmp/w.txt 2>&1; then echo "ok webdriver $t"; else echo "FAIL webdriver $t"; tail -8 /tmp/w.txt; rc=1; fi; done
# A case that reads the timing without waiting for load: how often it fails here and, below, on main's code. Counted, not judged.
timing() { rm -f /tmp/n.*; for i in $(seq 15); do for k in 1 2 3 4 5 6; do (cd "$D/tests/cdp" && timeout 120 node run.mjs --browser "$B" --jobs 1 --filter 'navigation timing is present' > /tmp/n.$i.$k 2>&1) & done; wait; done; echo "$1: navigation timing case: $(cat /tmp/n.* | grep -c '^total: 1/1') passed, $(cat /tmp/n.* | grep -c '^total: 0/1') failed of 90"; cat /tmp/n.* | grep -i '^fail' | cut -c1-260 | sed 's/^FAIL/fails/' | sort | uniq -c | head -5; }
timing "branch"
# The same page on main's code has to fail.
git checkout -q HEAD~2 -- pkg && ./install.sh build > /tmp/b.txt 2>&1 || { echo "FAIL building the old code"; rc=1; }
if timeout 60 node /tmp/e2e.mjs "$B" > /tmp/o.txt; then echo "FAIL the old code passes"; rc=1; else echo "ok the old code fails"; fi
sed -e 's/^/old: /' -e 's/FAIL/fails/' /tmp/o.txt
timing "main"
exit $rc
