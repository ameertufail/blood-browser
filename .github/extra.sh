#!/bin/bash
# Instructions and CPU time of loading sheets with layered shorthands, before and after, and that the rules read the same.
set -u
W=$(mktemp -d); rc=0
cat "$HOME/.local/bin/blood-browser" > $W/new
git checkout -q "$BASE" -- pkg/css/block.blood && ./install.sh build > $W/b.txt 2>&1 || { tail -5 $W/b.txt; echo "FAIL old build"; exit 1; }
cat "$HOME/.local/bin/blood-browser" > $W/old; chmod +x $W/old $W/new
cmp -s $W/old $W/new && { echo "FAIL same program"; exit 1; }
sudo apt-get install -y -qq valgrind >/dev/null 2>&1
# Two fresh copies of each program, written in turn, so that neither has a better place in the page cache.
for c in 1 2; do for v in old new; do cat $W/$v > $W/$v$c; chmod +x $W/$v$c; done; done; sync
# The 3,000-rule sheet of bench/pgo/train.mjs, which the issue calls libs.
{ sed -n '/^function sheet/,/^}/p' bench/pgo/train.mjs; echo 'process.stdout.write(sheet(3000))'; } > $W/sheet.mjs; node $W/sheet.mjs > $W/libs.css
python3 - $W <<'E'
import sys
w=sys.argv[1]
N=3000
def page(name,css): open(f'{w}/{name}.html','w').write('<!doctype html><style>'+css+'</style><p class="u-3">x</p>')
page('libs',open(w+'/libs.css').read())
page('background',''.join('.a%d{background:#%06x}'%(i,i*7) for i in range(N)))
page('layers',''.join('.a%d{background:url(a%d.png) no-repeat,url(b.png) 1px 2px,#%06x}'%(i,i,i*7) for i in range(N)))
page('mask',''.join('.a%d{mask:url(#m%d)}'%(i,i) for i in range(N)))
page('transition',''.join('.a%d{transition:opacity %dms,transform .3s}'%(i,i) for i in range(N)))
page('animation',''.join('.a%d{animation:k%d 1s}'%(i,i) for i in range(N)))
page('none',''.join('.a%d{margin-top:%dpx}'%(i,i) for i in range(N)))
E
J='[...document.styleSheets[0].cssRules].map(r=>r.cssText+(r.style?[...r.style].map(p=>p+":"+r.style.getPropertyValue(p)).join(";"):"")).join("\n")'
S='document.querySelector("p").offsetHeight'
for p in libs background layers mask transition animation none; do
  u=file://$W/$p.html
  for v in old new; do $W/$v eval $u --script "$J" > $W/$p-$v.txt 2>$W/e.txt || { echo "FAIL $p $v"; head -3 $W/e.txt; rc=1; }; done
  [ $(wc -c < $W/$p-old.txt) -gt 10000 ] && cmp -s $W/$p-old.txt $W/$p-new.txt && echo "ok $p: same rules" || { echo "FAIL $p: rules differ"; rc=1; }
  for v in old new; do
    i=$(timeout 300 valgrind --tool=callgrind --callgrind-out-file=$W/cg $W/$v eval $u --script "$S" 2>&1 | grep -oE "Collected : [0-9]+" | grep -oE "[0-9]+")
    echo "INSTR $p $v ${i:-none}"
  done
  python3 - $p $W $u "$S" <<'E'
import sys,subprocess,resource,statistics as s
p,w,u,j=sys.argv[1:]
B=['old1','new1','old2','new2']
def t(b):
    a=resource.getrusage(resource.RUSAGE_CHILDREN); subprocess.run([w+'/'+b,'eval',u,'--script',j],capture_output=True,check=True); c=resource.getrusage(resource.RUSAGE_CHILDREN)
    return (c.ru_utime-a.ru_utime+c.ru_stime-a.ru_stime)*1000
T={b:[] for b in B}
for b in B: t(b)
for i in range(200):
    for k in range(4): b=B[(k+i)%4]; T[b].append(t(b))
print('CPU ms %s: '%p+' '.join('%s %.2f'%(b,s.median(T[b])) for b in B)+' (medians of 200)')
E
done
exit $rc
