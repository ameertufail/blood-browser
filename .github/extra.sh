#!/bin/bash
# The issue's reproduction, the local settle test, and load times of three builds: the first one, main's and this change built again after it.
b="$HOME/.local/bin/blood-browser"; bad=0; W=/tmp/ntc; mkdir -p $W; cp "$b" $W/new
ok() { if [ "$2" = 0 ]; then echo "ok $1"; else echo "FAIL $1: $3"; bad=1; fi; }
o=$("$b" eval 'data:text/html,<p>timers</p>' --script 'new Promise(done => {
  let n = 0;
  setTimeout(() => done("500 ms timer fired first"), 500);
  (function next() { if (n++ < 200) setTimeout(next, 0); else done("200 nested timers finished first"); })();
})' 2>&1); [[ "$o" == *"500 ms timer fired first"* ]]; ok issue $? "$o"
git checkout -q HEAD~2 -- pkg && ./install.sh build > $W/b.txt 2>&1 && cp "$b" $W/old || { tail -5 $W/b.txt; echo "FAIL old build"; exit 1; }
git checkout -q HEAD -- pkg && ./install.sh build > $W/b.txt 2>&1 && cp "$b" $W/again || { tail -5 $W/b.txt; echo "FAIL new build"; exit 1; }
sha256sum $W/new $W/old $W/again | sed 's/^/INFO /'; ls -l $W/new $W/old $W/again | sed 's/^/INFO /'
for v in old new; do timeout 300 node tests/page/settle.mjs $W/$v > $W/s.txt 2>&1; echo "INFO settle.mjs $v exit $? $(grep -m2 -E 'Assertion|settle.mjs:|OK' $W/s.txt | tr '\n' ' ')"; done
cat > $W/t.py <<'P'
import subprocess,time,statistics as s,sys
W='/tmp/ntc/'
P={'plain':'setTimeout(()=>{a.textContent="done"},0)',
'chain30':'let n=0;(function next(){if(n++<30)setTimeout(next,0);else a.textContent="done"})()',
'chain300':'let n=0;(function next(){if(n++<300)setTimeout(next,0);else a.textContent="done"})()',
'work300':'let n=0;(function next(){a.textContent="step "+n;if(n++<300)setTimeout(next,0);else a.textContent="done"})()',
'interval1':'let n=0,h=setInterval(()=>{if(++n==100){clearInterval(h);a.textContent="done"}},1)'}
V=['old','new','again']
for p,c in P.items():
    open(W+p+'.html','w').write('<!doctype html><p id=a>start</p><script>'+c+'</script>')
    T={v:[] for v in V}; O={}
    for i in range(61):
        for v in V[i%3:]+V[:i%3]:
            t=time.perf_counter(); r=subprocess.run([W+v,'eval','file://'+W+p+'.html','--script','a.textContent'],capture_output=True,text=True); T[v].append((time.perf_counter()-t)*1000); O[v]=r.stdout.strip()
    print('INFO median of 60',p,'  '.join('%s %.2f ms %s'%(v,s.median(T[v][1:]),O[v]) for v in V))
P
python3 $W/t.py
exit $bad
