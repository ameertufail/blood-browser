#!/bin/bash
# Which interfaces automated pages build, and CPU, time and memory of a page before and after.
export PATH="$HOME/.blood/bin:$HOME/.local/bin:$PATH"; unset BLOOD_QUERY_V2_COLD
B="$HOME/.local/bin/blood-browser"; W=$PWD/bins; mkdir -p "$W"; rc=0
cp "$B" "$W/new"
S=pkg/engine/web/window_seed.blood
make() { # name, list
  git checkout -q HEAD -- $S
  if [ "$1" = old ]; then git checkout -q "$BASE" -- $S; else n=$(echo "$2" | wc -w); sed -i "s/^priv const SEED_INTERFACES.*/priv const SEED_INTERFACES: [u16; $n] = [$(echo $2 | sed 's/ /, /g')]/" $S; grep 'priv const SEED' $S; fi
  ./install.sh build > b.txt 2>&1 && cp "$B" "$W/$1" || { tail -20 b.txt; echo "FAIL build $1"; exit 1; }
}
make old
make elem "CLS_HTML_ELEMENT"
make noperf "CLS_HTML_ELEMENT CLS_EVENT CLS_PAGE_TRANSITION_EVENT CLS_PERFORMANCE_NAVIGATION_TIMING CLS_VISIBILITY_STATE_ENTRY"
git checkout -q HEAD -- $S
V="old elem noperf new"
npm ci --prefix tests/cdp >/dev/null 2>&1; npm ci --prefix bench/color-animation >/dev/null 2>&1
cat > tests/cdp/zz-probe.mjs <<'J'
import {spawn} from 'node:child_process';
import {chromium} from 'playwright-core';
import puppeteer from 'puppeteer-core';
import {serve} from './server.mjs';
const site=await serve(), p=spawn(process.argv[2],['--remote-debugging-port=0']);
const ws=await new Promise(r=>{let t='';p.stderr.on('data',c=>{t+=c;const m=t.match(/listening on (\S+)\n/);if(m)r(m[1])})});
const made=`Object.getOwnPropertyNames(window).filter(k=>k.startsWith('__made_')).map(k=>k.slice(7)).join(' ')`;
for (const kind of ['pw','pp']) {
  const b=kind==='pw'?await chromium.connectOverCDP(ws):await puppeteer.connect({browserWSEndpoint:ws});
  for (const path of ['/assets','/roles','/mouse','/post','/console']) {
    const c=kind==='pw'?await b.newContext():await b.createBrowserContext(), q=await c.newPage();
    try {
      await q.goto(site.base+path);
      console.log('made',kind,path,'goto:',await q.evaluate(made));
      if (path==='/post') { if (kind==='pw') await q.locator('#f').fill('x'); else await q.type('#f','x'); }
      if (path==='/roles') { if (kind==='pw') await q.getByRole('button',{name:'Save'}).click(); else await q.click('button'); }
      await q.evaluate(()=>document.querySelector('body').textContent);
      console.log('made',kind,path,'used:',await q.evaluate(made));
    } catch(e) { console.log('probe error',kind,path,e.message); }
    await c.close();
  }
  await (kind==='pw'?b.close():b.disconnect());
}
p.kill(); site.close(); process.exit(0);
J
[ ! -f "$W/probe" ] || timeout 120 node tests/cdp/zz-probe.mjs "$W/probe"
# Memory of open pages: what each one adds to the whole browser.
cat > tests/cdp/zz-mem.mjs <<'J'
import fs from 'node:fs';
import {spawn} from 'node:child_process';
import {chromium} from 'playwright-core';
import {serve} from './server.mjs';
const site=await serve(), n=16, cg='/sys/fs/cgroup/'+process.env.CG, p=spawn(process.argv[2],['--remote-debugging-port=0']);
const ws=await new Promise(r=>{let t='';p.stderr.on('data',c=>{t+=c;const m=t.match(/listening on (\S+)\n/);if(m)r(m[1])})});
const anon=()=>+fs.readFileSync(cg+'/memory.stat','utf8').match(/^anon (\d+)/m)[1]/1024;
const wait=ms=>new Promise(r=>setTimeout(r,ms));
const b=await chromium.connectOverCDP(ws);
const open=async url=>{const c=await b.newContext(),q=await c.newPage(); if(url) await q.goto(url); await q.evaluate('document.title'); return c;};
await (await open()).close(); await wait(1500);
const out=[];
for (const url of [null,site.base+'/assets']) {
  const a=anon(), all=[]; for(let i=0;i<n;i++) all.push(await open(url));
  await wait(1500); out.push(Math.round((anon()-a)/n)); for(const c of all) await c.close(); await wait(1500);
}
console.log(`${out[0]} ${out[1]}`); p.kill(); site.close(); process.exit(0);
J
for v in $V; do
  sudo mkdir -p /sys/fs/cgroup/b-$v
  printf '#!/bin/bash\necho $$ | sudo tee /sys/fs/cgroup/b-%s/cgroup.procs >/dev/null\nexec "%s" "$@"\n' $v "$W/$v" > "$W/run-$v"; chmod +x "$W/run-$v"
done
cpu() { awk '/^usage_usec/{print $2}' /sys/fs/cgroup/b-$1/cpu.stat; }
nproc; grep -m1 'model name' /proc/cpuinfo
sudo apt-get install -y -qq linux-tools-$(uname -r) >/dev/null 2>&1; sudo perf stat -e instructions:u true 2>&1 | grep -i instr
bench() {
  local name=$1 n=$2 v a; shift 2
  for v in $ORDER; do
    a=$(cpu $v); "${@/BIN/$W/run-$v}" > out.txt 2>err.txt || { echo "FAIL $name $v"; tail -5 err.txt; rc=1; continue; }
    sleep 0.3; echo "$name $v $(( ($(cpu $v) - a) / n )) $(tail -1 out.txt)" >> rows.txt
  done
}
: > rows.txt; ORDER=$V
for i in $(seq 1 24); do
  bench pw-1 80 node tests/cdp/session-speed.mjs BIN pw 80 1
  bench pp-1 80 node tests/cdp/session-speed.mjs BIN pp 80 1
  bench pw-4 120 node tests/cdp/session-speed.mjs BIN pw 120 4
  for v in $ORDER; do [ $i -gt 3 ] || echo "mem $v $(CG=b-$v timeout 100 node tests/cdp/zz-mem.mjs "$W/run-$v")" >> rows.txt; done
  ORDER="${ORDER#* } ${ORDER%% *}"
done
python3 - <<'Y'
import collections,json,statistics as s
d=collections.defaultdict(list)
for l in open('rows.txt'):
    a=l.split(None,3)
    if a[0]=='mem': d['mem-blank',a[1]].append(float(a[2])); d['mem-assets',a[1]].append(float(a[3])); continue
    j=json.loads(a[3]); d[a[0]+' cpu',a[1]].append(float(a[2])); d[a[0]+' wall',a[1]].append(j['msPerRun'])
    for k,x in j['summary'].items(): d[a[0]+' p50 '+k,a[1]].append(x['p50'])
for n in dict.fromkeys(k[0] for k in d):
    o=d[n,'old']; t=f'RESULT {n}: old {s.median(o):g}'
    for v in ('elem','noperf','new'):
        w=d[n,v]; r=[y/x-1 for x,y in zip(o,w)]
        t+=f' | {v} {s.median(w):g} ({s.median(r)*100:+.1f}%, lower {sum(y<x for x,y in zip(o,w))}/{len(r)})'
    print(t)
Y
[ $rc = 0 ] && echo "ok measured"
exit $rc
