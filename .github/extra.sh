#!/bin/bash
B="$HOME/.local/bin/blood-browser"; rc=0; D=$PWD
cat > /tmp/repro.mjs <<'EOF_JS'
// node repro.mjs /path/to/browser
import { spawn } from 'node:child_process';
import { mkdtempSync, rmSync } from 'node:fs';
import http from 'node:http';
import { tmpdir } from 'node:os';
import { join } from 'node:path';

const a = `<script>
onload = () => setTimeout(() => {
  sessionStorage.before = history.length;
  location.href = '/b';
  setTimeout(() => {
    history.replaceState(null, '', '/b');
    fetch('/replaced');
  }, 300);
}, 100);
</script>`;
const b = `<script>fetch('/report?' + (history.length - sessionStorage.before))</script>`;

let answerB;
const server = http.createServer((req, res) => {
  const html = (text) => { res.writeHead(200, { 'content-type': 'text/html' }); res.end(text); };
  if (req.url === '/a') return html(a);
  if (req.url === '/b') { console.log('/b requested'); answerB = () => html(b); return; }
  html('');
  if (req.url === '/replaced') {
    console.log('replaceState called, /b not answered yet');
    setTimeout(() => answerB?.(), 300);
  }
  if (req.url.startsWith('/report?')) {
    console.log('history entries added: expected 1, actual', req.url.slice(8));
    process.exit(0);
  }
});
await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));

const dir = mkdtempSync(join(tmpdir(), 'repro-'));
const browser = spawn(process.argv[2], ['--headless', '--remote-debugging-port=0', `--user-data-dir=${dir}`, `http://127.0.0.1:${server.address().port}/a`], { stdio: 'ignore' });
process.on('exit', () => { browser.kill('SIGKILL'); try { rmSync(dir, { recursive: true, force: true, maxRetries: 5 }); } catch {} });
browser.on('error', () => { console.log('could not start the browser'); process.exit(2); });
setTimeout(() => { console.log('gave up after 15 s'); process.exit(2); }, 15000);
EOF_JS
cat > /tmp/modes.py <<'EOF_PY'
import http.server, threading, subprocess, os, sys, time, tempfile, shutil, json
here=os.path.dirname(os.path.abspath(__file__))
S={
'location, then replaceState target':"location.href='/b'; later(()=>history.replaceState(null,'','/b'))",
'self, then replaceState away':"location.href='/a'; later(()=>history.replaceState(null,'','/c'))",
'link, then replaceState target':"k.href='/b';k.click(); later(()=>history.replaceState(null,'','/b'))",
'link self, then away':"k.href='/a';k.click(); later(()=>history.replaceState(null,'','/c'))",
'form GET, then target':"f.action='/b';f.submit(); later(()=>history.replaceState(null,'','/b?q=1'))",
'form POST, then target':"f.method='post';f.action='/b';f.submit(); later(()=>history.replaceState(null,'','/b'))",
'form POST self':"f.method='post';f.action='/a';f.submit(); later(()=>0)",
'form POST self, then away':"f.method='post';f.action='/a';f.submit(); later(()=>history.replaceState(null,'','/c'))",
'location, target in same script':"location.href='/b'; history.replaceState(null,'','/b'); later(()=>0)",
'self, away in same script':"location.href='/a'; history.replaceState(null,'','/c'); later(()=>0)",
'link, target in same script':"k.href='/b';k.click(); history.replaceState(null,'','/b'); later(()=>0)",
'link self, away in same script':"k.href='/a';k.click(); history.replaceState(null,'','/c'); later(()=>0)",
'form, target in same script':"f.method='post';f.action='/b';f.submit(); history.replaceState(null,'','/b'); later(()=>0)",
'form self, away in same script':"f.method='post';f.action='/a';f.submit(); history.replaceState(null,'','/c'); later(()=>0)",
'redirect back to self':"location.href='/toa'; later(()=>0)",
'self redirects to other':"location.href='/toself'; later(()=>0)",
'redirect to b, replaceState b':"location.href='/tob'; later(()=>history.replaceState(null,'','/b'))",
'self, then pushState':"location.href='/a'; later(()=>history.pushState(null,'','/c'))",
'location, then pushState target':"location.href='/b'; later(()=>history.pushState(null,'','/b'))",
'parent sends same-origin frame to its url':"FRAME/fr|w.location.href=w.location.href; later(()=>0)",
'parent sends cross-origin frame to its url':"FRAMEX/fr|w.location.href=g.src; later(()=>0)",
'parent sends same-origin frame on, frame replaceState target':"FRAME/fr|w.location.href='/fr2'; later(()=>w.history.replaceState(null,'','/fr2'))",
'parent sends frame to its url, frame replaceState away':"FRAME/fr|w.location.href='/fr'; later(()=>w.history.replaceState(null,'','/fr2'))",

'GET form, target in same script':"f.action='/b';f.submit(); history.replaceState(null,'','/b?q=1'); later(()=>0)",
'GET form self, away in same script':"history.replaceState(null,'','/a?q=1');f.action='/a';f.submit(); history.replaceState(null,'','/c'); later(()=>0)",
'GET form self, then away':"history.replaceState(null,'','/a?q=1');f.action='/a';f.submit(); later(()=>history.replaceState(null,'','/c'))",
'button GET form self, away in same script':"history.replaceState(null,'','/a?q=1');f.action='/a';f.requestSubmit(); history.replaceState(null,'','/c'); later(()=>0)",
'self that redirects to b':"history.replaceState(null,'','/tob');location.href='/tob'; later(()=>0)",
'form POST self event type':"f.method='post';f.action='/a';navigation.onnavigate=e=>fetch('/type-'+e.navigationType);f.submit(); later(()=>0)",
'form GET event type':"history.replaceState(null,'','/a?q=1');f.action='/a';navigation.onnavigate=e=>fetch('/type-'+e.navigationType);f.submit(); later(()=>0)",
'form POST into same-origin frame at its url':"FRAME/fr|g.name='n';document.body.insertAdjacentHTML('beforeend','<form id=f target=n method=post action=/fr></form>');g.contentWindow.name='n';f.submit();later(()=>0)",
'src set again, cross origin':"FRAMEX/fr|g.src=g.src;later(()=>0)",
'src set again, same origin':"FRAME/fr|g.src='/fr';later(()=>0)",
'link b, then location self':"k.href='/b';k.click();location.href='/a';later(()=>0)",
'location b, then link self':"location.href='/b';k.href='/a';k.click();later(()=>0)",
'form b, then location self':"f.method='post';f.action='/b';f.submit();location.href='/a';later(()=>0)",
'location self, then form b':"location.href='/a';f.method='post';f.action='/b';f.submit();later(()=>0)",
'onclick location b on link to self':"k.href='/a';k.onclick=()=>{location.href='/b'};k.click();later(()=>0)",
'form b, then reload':"f.method='post';f.action='/b';f.submit();location.reload();later(()=>0)",
'link self, then location b':"k.href='/a';k.click();location.href='/b';later(()=>0)",
}
cur=None; go=threading.Event(); done=threading.Event(); res=None; hits={}
class H(http.server.BaseHTTPRequestHandler):
    def log_message(s,*a): pass
    def out(s,t,code=200,h={}):
        try:
            s.send_response(code); s.send_header('content-type','text/html'); s.send_header('cache-control','no-store')
            for k,v in h.items(): s.send_header(k,v)
            b=t.encode(); s.send_header('content-length',str(len(b))); s.end_headers(); s.wfile.write(b)
        except OSError: pass
    def do_POST(s):
        s.rfile.read(int(s.headers.get('content-length') or 0)); s.do_GET()
    def do_GET(s):
        global res
        p=s.path.split('?')[0]
        if p=='/go': go.set(); return s.out('')
        if p=='/report': res=s.path.split('?')[1]; done.set(); return s.out('')
        if p=='/favicon.ico': return s.out('',404)
        code=S[cur]; frame=code.startswith('FRAME'); hits[p]=hits.get(p,0)+1
        n=sum(hits.values())
        if p.startswith('/fr'):
            if n>2: go.wait(5); time.sleep(.3); 
            return s.out("<script>onload=()=>parent.postMessage('up','*')</script>")
        if n>1: go.wait(5); time.sleep(.2)
        if p=='/toa' : return s.out('',302,{'location':'/a'})
        if p=='/tob' : return s.out('',302,{'location':'/b'})
        if p=='/toself': return s.out('',302,{'location':'/b'})
        if frame:
            pre,js=code.split('|',1); src=('http://localhost:%d/fr'%port) if pre.startswith('FRAMEX') else '/fr'
            return s.out("<iframe id=g src='%s'></iframe><script>const later=x=>setTimeout(()=>{x();fetch('/go')},300);let c=0,b;onmessage=()=>{c++; if(c==1)setTimeout(()=>{b=history.length;let w=g.contentWindow;%s},100); if(c==2)setTimeout(()=>fetch('/report?'+(history.length-b)),100)}</script>"%(src,js))
        s.out("<a id=k>k</a><form id=f><input name=q value=1></form><script>const later=x=>setTimeout(()=>{x();fetch('/go')},300);onload=()=>setTimeout(()=>{if(sessionStorage.b)fetch('/report?'+(history.length-sessionStorage.b)+','+location.pathname);else{sessionStorage.b=history.length;%s}},100)</script>"%code)
srv=http.server.ThreadingHTTPServer(('127.0.0.1',0),H); port=srv.server_port
threading.Thread(target=srv.serve_forever,daemon=True).start()
E=[1, 0, 1, 0, 1, 1, 1, 1, 1, 0, 1, 0, 1, 1, 1, 1, 1, 1, 2, 0, 1, 1, 0, 1, 1, 1, 1, 0, 1, 1, 1, 1, 0, 0, 0, 0, 1, 0, 0, 1]
bad=0
for i,name in enumerate(S):
    cur=name; go.clear(); done.clear(); res=None; hits.clear()
    d=tempfile.mkdtemp()
    e=subprocess.Popen([sys.argv[1],'--headless','--remote-debugging-port=0','--user-data-dir='+d,'http://127.0.0.1:%d/a'%port],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
    done.wait(20); e.kill(); e.wait(); ok=res is not None and res.split(',')[0]==str(E[i]); bad|=not ok
    print('ok' if ok else 'FAIL',name,'' if ok else '=> %s, Edge %s %s'%(res,E[i],dict(hits)),flush=True)
sys.exit(1 if bad else 0)
EOF_PY
timeout 30 node /tmp/repro.mjs "$B" > /tmp/r.txt; if grep -q "expected 1, actual 1" /tmp/r.txt; then echo "ok script of the issue"; else echo "FAIL script of the issue: $(tail -1 /tmp/r.txt)"; rc=1; fi
timeout 900 python3 /tmp/modes.py "$B" || rc=1
cd tests/cdp && npm ci --ignore-scripts --no-audit --no-fund >/dev/null 2>&1
if timeout 120 node joint-history.mjs "$B" > /tmp/j.txt 2>&1; then echo "ok joint history"; else echo "FAIL joint history"; tail -8 /tmp/j.txt; rc=1; fi
timeout 1500 node run.mjs --browser "$B" --jobs 4 > /tmp/cdp.txt 2>&1; tail -25 /tmp/cdp.txt
if tail -40 /tmp/cdp.txt | grep -qiE '^fail|[1-9][0-9]* failed'; then echo "FAIL cdp library cases"; rc=1; else echo "ok cdp library cases"; fi
cd "$D"
# The same on main's code has to fail.
# HEAD is the test commit. Below it is a merge of main (its second parent) or one commit on main.
old=$(git rev-parse -q --verify "HEAD~1^2" || git rev-parse HEAD~2); echo "old code: $old"
git checkout -q "$old" -- pkg && ./install.sh build > /tmp/b.txt 2>&1 || { echo "FAIL building the old code"; rc=1; }
timeout 30 node /tmp/repro.mjs "$B" > /tmp/r.txt; if grep -q "expected 1, actual 0" /tmp/r.txt; then echo "ok the old code fails"; else echo "FAIL the old code passes"; rc=1; fi
timeout 900 python3 /tmp/modes.py "$B" | sed -e 's/^/old: /' -e 's/FAIL/fails/'
exit $rc
