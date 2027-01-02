#!/bin/bash
# The reproduction of #1362 and the time of a collection, before and after.
export PATH="$HOME/.blood/bin:$HOME/.local/bin:$PATH"; unset BLOOD_QUERY_V2_COLD
B="$HOME/.local/bin/blood-browser"; W=$PWD/bins; mkdir -p "$W"; rc=0
cp "$B" "$W/new"
for s in $SRC; do git checkout -q "$BASE" -- "$s"; done
./install.sh build > b1.txt 2>&1 && cp "$B" "$W/old" || { tail -20 b1.txt; echo "FAIL old build"; exit 1; }
git checkout -q HEAD -- $SRC
cmp -s "$W/new" "$W/old" && { echo "FAIL the programs are the same"; rc=1; }
cat > heap.mjs <<'J'
import { spawn } from "node:child_process"
import { mkdtempSync, rmSync } from "node:fs"
import { tmpdir } from "node:os"
const mode = process.argv[3]
const loops = {
  "plain object":    "for (let n = 0; n < 200000; n++) { const o = { a: 1, b: 2 } }",
  "delete":          "for (let n = 0; n < 200000; n++) { const o = { a: 1, b: 2 }; delete o.a }",
  "delete and add":  "for (let n = 0; n < 200000; n++) { const o = { a: 1, b: 2 }; delete o.a; o.c = 1 }",
  "object by id":    "for (let n = 0; n < 500; n++) { const m = {}; for (let i = 0; i < 1000; i++) m[100000 + i * 7] = i }",
  "class in a loop": "for (let n = 0; n < 200; n++) { const data = new Array(10000).fill(n); class View { size() { return data.length } } new View().size() }",
  "one queue":       "const q = {}; for (let n = 0; n < 200000; n++) { q[1000000 + n] = n; delete q[1000000 + n] }",
}
const heaps = {
  "1M small objects":       "globalThis.keep = Array.from({ length: 1000000 }, (_, i) => ({ i }))",
  "300k of 3000 classes":   "globalThis.keep = []; for (let c = 0; c < 3000; c++) { class K { constructor(i) { this.i = i; this.c = c } } for (let i = 0; i < 100; i++) keep.push(new K(i)) }",
  "100k dictionaries":      "globalThis.keep = []; for (let i = 0; i < 100000; i++) { const o = { a: 1, b: 2 }; delete o.a; o.c = 1; keep.push(o) }",
}
const port = 9300 + process.pid % 600, profile = mkdtempSync(tmpdir() + "/heap-")
const browser = spawn(process.argv[2], ["--headless", `--remote-debugging-port=${port}`, `--user-data-dir=${profile}`], { stdio: "ignore" })
let code = 2
browser.on("exit", () => { rmSync(profile, { recursive: true, force: true, maxRetries: 9 }); process.exit(code) })
const stop = result => { code = result; browser.kill("SIGKILL") }
setTimeout(() => { console.log("no result after 100 seconds"); stop(2) }, 100000)
const json = `http://127.0.0.1:${port}/json/`
while (!await fetch(json + "version").catch(() => 0)) await new Promise(r => setTimeout(r, 100))
const connect = async () => {
  const ws = new WebSocket((await (await fetch(json + "new?about:blank", { method: "PUT" })).json()).webSocketDebuggerUrl)
  await new Promise(r => ws.onopen = r)
  return (method, params = {}) => new Promise(r => {
    ws.onmessage = e => { const m = JSON.parse(e.data); if (m.id) r(m.result) }
    ws.send(JSON.stringify({ id: 1, method, params }))
  })
}
const run = async (send, loop) => {
  const { exceptionDetails } = await send("Runtime.evaluate", { expression: `(() => { ${loop} })()` })
  if (exceptionDetails) { console.log("failed", exceptionDetails.exception?.description); stop(2); await new Promise(() => {}) }
}
let bad = 0
if (mode === "heap") {
  const send = await connect()
  const heap = async () => { await send("HeapProfiler.collectGarbage"); return (await send("Runtime.getHeapUsage")).usedSize / 1e6 }
  for (const [name, loop] of Object.entries(loops)) {
    const used = [await heap()], ms = []
    for (let i = 0; i < 3; i++) { const t = performance.now(); await run(send, loop); ms.push(performance.now() - t); used.push(await heap()) }
    if (used[3] > used[1] + 0.1) bad = 1
    console.log(name.padEnd(16) + used.map(x => x.toFixed(1).padStart(7)).join("") + "   ms " + ms.map(x => x.toFixed(0).padStart(5)).join(""))
  }
} else for (const [name, loop] of Object.entries(heaps)) {
  const send = await connect()
  await run(send, loop)
  for (let i = 0; i < 3; i++) await send("HeapProfiler.collectGarbage")
  const t = []
  for (let i = 0; i < 15; i++) { const a = performance.now(); await send("HeapProfiler.collectGarbage"); t.push(performance.now() - a) }
  console.log(`gc ${name.padEnd(22)} ${process.argv[4]} median ms ${t.sort((a, b) => a - b)[7].toFixed(1)}`)
}
stop(bad)
J
for v in old new; do echo "== $v: MB in use before and after each of three runs"; node heap.mjs "$W/$v" heap; c=$?; echo "exit $c"; [ $v = old ] || { [ $c = 0 ] && echo "ok nothing grows" || { echo "FAIL something grows"; rc=1; }; }; done
for i in 1 2 3; do for v in old new; do node heap.mjs "$W/$v" gc $v; done; done
L='for (let i = 0; i < 3000000; i++) { const o = { a: 1, b: 2, c: 3, d: 4, e: 5, f: 6, g: 7, h: 8, i: 9, j: 10, k: 11, l: 12 }; delete o.a } "done"'
for v in old new; do for i in 1 2 3; do r=$("$W/$v" eval 'data:text/html,' --script "$L" 2>&1 | head -1); echo "eval $v: $r"; [ $v = old ] || case "$r" in *done*) echo "ok eval";; *) echo "FAIL eval"; rc=1;; esac; done; done
# Shape numbers that are used again under the baseline compiler.
cat > reuse.mjs <<'J'
import { spawn } from "node:child_process"
import { mkdtempSync, readFileSync, rmSync } from "node:fs"
import { tmpdir } from "node:os"
const source = readFileSync("pkg/engine/js/shape_collection_tests.blood", "utf8").split('priv const REUSED: str = """')[1].split('"""')[0]
const port = 9300 + process.pid % 600, profile = mkdtempSync(tmpdir() + "/reuse-")
const browser = spawn(process.argv[2], ["--headless", `--remote-debugging-port=${port}`, `--user-data-dir=${profile}`], { stdio: "ignore", env: { ...process.env, BLOOD_JS_JIT: "baseline", BLOOD_JS_TIER: process.argv[3] } })
let code = 2
browser.on("exit", () => { rmSync(profile, { recursive: true, force: true, maxRetries: 9 }); process.exit(code) })
const stop = (result, text) => { console.log(text); code = result; browser.kill("SIGKILL") }
setTimeout(() => stop(2, "no result after 100 seconds"), 100000)
const json = `http://127.0.0.1:${port}/json/`
while (!await fetch(json + "version").catch(() => 0)) await new Promise(r => setTimeout(r, 100))
const ws = new WebSocket((await (await fetch(json + "new?about:blank", { method: "PUT" })).json()).webSocketDebuggerUrl)
await new Promise(r => ws.onopen = r)
const send = (method, params = {}) => new Promise(r => {
  ws.onmessage = e => { const m = JSON.parse(e.data); if (m.id) r(m.result ?? m) }
  ws.send(JSON.stringify({ id: 1, method, params }))
})
await send("Runtime.evaluate", { expression: source })
let done = 0, wrong = ""
for (let r = 0; r < 15 && !wrong; r++) {
  const n = 300, v = await send("Runtime.evaluate", { expression: `round(${r}, ${n})` })
  done += n
  if (v.result?.value !== done) wrong = `round ${r}: ${JSON.stringify(v)} instead of ${done}`
  await send("HeapProfiler.collectGarbage")
}
const stats = await send("Blood.getJitStats")
if (!wrong && !(stats.baselineAttempts > 0)) wrong = "nothing was compiled: " + JSON.stringify(stats)
stop(wrong ? 1 : 0, wrong || "compiled " + stats.baselineAttempts)
J
for t in "heat=4 poison=1" "heat=64 poison=1"; do r=$(node reuse.mjs "$W/new" "$t"); c=$?; [ $c = 0 ] && echo "ok baseline reuse, $t: $r" || { echo "FAIL baseline reuse, $t: $r"; rc=1; }; done
for f in late-names driver navigation; do node tests/jsjit/$f.mjs "$W/new" > j.txt 2>&1 && echo "ok jsjit $f" || { tail -20 j.txt; echo "FAIL jsjit $f"; rc=1; }; done
exit $rc
