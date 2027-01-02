#!/bin/bash
# The issue's own script, with the Rustwright it names, against the built program; then the same protocol steps without it.
B="$HOME/.local/bin/blood-browser"; bad=0
say() { if [ "$2" = "$3" ]; then echo "ok $1"; else echo "FAIL $1: wanted [$2] got [$3]"; bad=1; fi; }
mkdir -p /tmp/rw && cd /tmp/rw && npm init -y >/dev/null && npm i --ignore-scripts --no-audit --no-fund rustwright@0.3.0 2>&1 | tail -1
cat > fill.cjs <<'JS'
const { chromium } = require('rustwright');
(async () => {
  const b = await chromium.launch({executablePath: process.argv[2],headless:true, args: ['--no-sandbox']});
  try {
    const p = await b.newPage();
    await p.goto(process.argv[3]);
    for (const text of ['example', 'again']) {
      try { await p.fill('#name', text, {timeout:5000}); }
      catch (e) { console.log('fill:',e.message); }
      console.log('value', await p.evaluate("document.querySelector('#name').value"));
    }
    try { await p.click('button', {timeout:5000}); }
    catch(e){console.log('click:',e.message)}
    console.log('title',await p.title());
  } finally {await b.close()}
})();
JS
want=$'value example\nvalue again\ntitle 123'
say "rustwright input" "$want" "$(timeout 60 node fill.cjs "$B" 'data:text/html,<input id="name"><button onclick="document.title=123">Go</button>' 2>&1)"
say "rustwright textarea" "$want" "$(timeout 60 node fill.cjs "$B" 'data:text/html,<textarea id="name">old</textarea><button onclick="document.title=123">Go</button>' 2>&1)"
cat > steps.mjs <<'JS'
import { spawn } from 'node:child_process'; import fs from 'node:fs'; import os from 'node:os'; import path from 'node:path'
const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'b-')), sleep = ms => new Promise(r => setTimeout(r, ms))
const pr = spawn(process.argv[2], ['--headless', '--remote-debugging-port=0', '--user-data-dir=' + dir, 'about:blank'], { stdio: 'ignore' })
setTimeout(() => { console.log('gave up'); pr.kill('SIGKILL'); process.exit(2) }, 40000)
const f = path.join(dir, 'DevToolsActivePort'); while (!fs.existsSync(f)) await sleep(100); await sleep(200)
const [port, at] = fs.readFileSync(f, 'utf8').split('\n')
const ws = new WebSocket(`ws://127.0.0.1:${port}${at}`); await new Promise(r => ws.onopen = r)
let n = 0, log = []; const wait = new Map(), name = {}
ws.onmessage = e => { const m = JSON.parse(e.data); if (m.id) { log.push('reply'); wait.get(m.id)(m.result ?? m.error) } else if (m.method == 'Runtime.bindingCalled') log.push(name[m.sessionId] + ':' + m.params.payload) }
const raw = (method, params = {}, sessionId) => new Promise(r => { wait.set(++n, r); ws.send(JSON.stringify({ id: n, method, params, sessionId })) })
const { targetId } = await raw('Target.createTarget', { url: 'data:text/html,<p>1' }); await sleep(300)
const open = async s => { const { sessionId } = await raw('Target.attachToTarget', { targetId, flatten: true }); name[sessionId] = s; return (m, p) => raw(m, p, sessionId) }
const A = await open('A'), B = await open('B')
const run = async (title, c, params) => { log = []; await c('Runtime.evaluate', { awaitPromise: true, ...params }); await sleep(50); console.log(title, log.join(' ')) }
const frameId = (await A('Page.getFrameTree')).frameTree.frame.id
const contextId = (await A('Page.createIsolatedWorld', { frameId, worldName: 'W' })).executionContextId
await A('Runtime.addBinding', { name: 'b' })
await run('main', A, { expression: "b('1')" })
await run('world', A, { expression: "b('2')", contextId })
await run('promise', A, { expression: "new Promise(r => setTimeout(r, 20)).then(() => { b('3') })", contextId })
await run('microtask', A, { expression: "Promise.resolve().then(() => 1).then(() => { b('4') })", contextId })
await B('Runtime.enable'); await run('B enabled', B, { expression: "b('5')" })
await B('Runtime.addBinding', { name: 'b' }); await run('both', A, { expression: "b('6')" })
await A('Runtime.enable'); await A('Runtime.removeBinding', { name: 'b' })
await A('Page.navigate', { url: 'data:text/html,<p>2' }); await sleep(400)
await run('A removed, next page', A, { expression: "b('7')" })
pr.kill('SIGKILL'); process.exit(0)
JS
say "protocol" $'main A:1 reply\nworld A:2 reply\npromise A:3 reply\nmicrotask A:4 reply\nB enabled A:5 reply\nboth A:6 B:6 reply\nA removed, next page B:7 reply' "$(timeout 60 node steps.mjs "$B" 2>&1)"
exit $bad
