#!/bin/bash
# The same pages by clients before and after: load waits for style images, same picture and click, CPU and time.
export PATH="$HOME/.blood/bin:$HOME/.local/bin:$PATH"; unset BLOOD_QUERY_V2_COLD
B="$HOME/.local/bin/blood-browser"; W=$PWD/bins; mkdir -p "$W"; rc=0
cp "$B" "$W/new"
git diff --name-only --diff-filter=M "$BASE" HEAD -- pkg | xargs git checkout -q "$BASE" --
git diff --name-only --diff-filter=A "$BASE" HEAD -- pkg | xargs rm -f
./install.sh build > b1.txt 2>&1 && cp "$B" "$W/old" || { tail -20 b1.txt; echo "FAIL old build"; exit 1; }
cmp -s "$W/new" "$W/old" && { echo "FAIL the programs are the same"; rc=1; }
npm ci --prefix tests/cdp >/dev/null 2>&1; npm ci --prefix bench/color-animation >/dev/null 2>&1
cat > tests/cdp/zz-wait.mjs <<'J'
import http from 'node:http';
import {createHash} from 'node:crypto';
import {spawn} from 'node:child_process';
import {chromium} from 'playwright-core';
import {serve} from './server.mjs';
const site=await serve(); let sent=0;
const P={'/sheet':'<style>p{background:url(/slow.png)}</style><p>x</p>','/inline':'<p style="background:url(/slow.png)">x</p>','/attr':'<body background=/slow.png>x',
 '/var':'<style>:root{--a:url(/slow.png)}p{background:var(--a)}</style><p>x</p>','/import':'<style>@import "/i.css";</style><p>x</p>',
 '/adopted':'<p>x</p><script>const s=new CSSStyleSheet;s.replaceSync("p{background:url(/slow.png)}");document.adoptedStyleSheets=[s]</script>'};
const png=Buffer.from(await (await fetch(site.base+'/image.png')).arrayBuffer());
const srv=http.createServer((q,r)=>{
  if(q.url==='/slow.png') return setTimeout(()=>{sent++;r.setHeader('content-type','image/png');r.end(png)},400);
  if(q.url==='/i.css'){r.setHeader('content-type','text/css');return r.end('p{background:url(/slow.png)}')}
  r.setHeader('content-type','text/html');r.end('<!doctype html><script>onload=()=>fetch("/loaded")</script>'+(P[q.url]??''))});
await new Promise(r=>srv.listen(0,'127.0.0.1',r)); const at='http://127.0.0.1:'+srv.address().port;
const p=spawn(process.argv[2],['--remote-debugging-port=0']);
const ws=await new Promise(r=>{let t='';p.stderr.on('data',c=>{t+=c;const m=t.match(/listening on (\S+)\n/);if(m)r(m[1])})});
const b=await chromium.connectOverCDP(ws);
for(const k of Object.keys(P)){const c=await b.newContext(),q=await c.newPage(),n=sent;await q.goto(at+k);console.log(k,sent>n?'waited':'DID NOT WAIT');await c.close()}
const c=await b.newContext(),q=await c.newPage();
await q.goto(site.base+'/assets');console.log('picture',createHash('sha1').update(await q.screenshot()).digest('hex'));
console.log('style',await q.evaluate("getComputedStyle(document.querySelector('#p')).color"));
await q.goto(site.base+'/roles');await q.getByRole('button',{name:'Save'}).click();console.log('clicked');
p.kill();site.close();srv.close();process.exit(0);
J
for v in old new; do timeout 120 node tests/cdp/zz-wait.mjs "$W/$v" > w-$v.txt 2>&1 || { echo "FAIL pages $v"; rc=1; }; sed "s/^/$v /" w-$v.txt; done
grep -q 'DID NOT' w-new.txt && { echo "FAIL load did not wait"; rc=1; }
cmp -s w-old.txt w-new.txt && echo "ok same results" || { echo "FAIL old and new differ"; rc=1; }
for v in old new; do
  sudo mkdir -p /sys/fs/cgroup/b-$v
  printf '#!/bin/bash\necho $$ | sudo tee /sys/fs/cgroup/b-%s/cgroup.procs >/dev/null\nexec "%s" "$@"\n' $v "$W/$v" > "$W/run-$v"; chmod +x "$W/run-$v"
done
cpu() { awk '/^usage_usec/{print $2}' /sys/fs/cgroup/b-$1/cpu.stat; }
bench() { local name=$1 n=$2 v a ms; shift 2
  for v in $ORDER; do
    a=$(cpu $v); ms=$("${@/BIN/$W/run-$v}" 2>err.txt) || { echo "FAIL $name $v"; tail -5 err.txt; rc=1; continue; }
    sleep 0.3; echo "$name $v $(( ($(cpu $v) - a) / n )) $(echo "$ms" | grep -oE '"(msPerRun|work)":[0-9.]+' | head -1 | cut -d: -f2)" >> rows.txt
  done; }
: > rows.txt
for i in $(seq 1 12); do
  if [ $((i % 2)) = 0 ]; then ORDER="old new"; else ORDER="new old"; fi
  bench session-pw-4 150 node tests/cdp/session-speed.mjs BIN pw 150 4
  bench session-pp-1 80 node tests/cdp/session-speed.mjs BIN pp 80 1
  bench fields-react 40 node tests/cdp/live-speed.mjs fields-react-0-40-4-300 1 BIN
  bench form-react 40 node tests/cdp/live-speed.mjs form-react-0-40-4-300 1 BIN
done
sed 's/^/row /' rows.txt
python3 - <<'Y'
import collections,statistics as s
d=collections.defaultdict(list)
for l in open('rows.txt'):
    a=l.split()
    if len(a)==4: d[a[0],a[1],0].append(float(a[2])); d[a[0],a[1],1].append(float(a[3]))
for n in sorted({k[0] for k in d}):
    for i,u in ((0,'us CPU per page'),(1,'ms wall')):
        o,w=(s.median(d[n,v,i]) for v in ('old','new'))
        p=s.median(b/a-1 for a,b in zip(d[n,'old',i],d[n,'new',i]))*100
        print(f'RESULT {n} {u}: old {o:g} new {w:g} ({(w/o-1)*100:+.1f}%, paired {p:+.1f}%)')
Y
[ $rc = 0 ] && echo "ok measured"
exit $rc
