#!/bin/bash
# Instructions and time of a text screenshot, and its pixels, with main's fitting and with the new one.
set -u
W=$(mktemp -d); new=$W/new; old=$W/old; cp -L "$HOME/.local/bin/blood-browser" $new
git checkout -q "$BASE" -- pkg/fonts/autofit.blood pkg/fonts/font.blood && ./install.sh build > $W/b.txt 2>&1 || { tail -5 $W/b.txt; echo "FAIL old build"; exit 1; }
cp -L "$HOME/.local/bin/blood-browser" $old; cmp -s $old $new && { echo "FAIL same program"; exit 1; }
# Fresh copies of both, so that neither has a better place in the page cache.
again=$W/again; for x in old new; do cat $W/$x > $W/$x.c; chmod +x $W/$x.c; done; cat $W/old > $again; chmod +x $again; old=$old.c; new=$new.c; sync
sudo apt-get install -y -qq valgrind linux-tools-common linux-tools-$(uname -r) fonts-dejavu-core >/dev/null 2>&1
sudo sysctl -q kernel.perf_event_paranoid=-1
cat > $W/one.html <<'P'
<!doctype html><body style="font:16px 'Liberation Sans'"><p>The quick brown fox jumps over the lazy dog.</p></body>
P
cat > $W/four.html <<'P'
<!doctype html><body style="font:16px 'Liberation Sans'"><h1>Heading in bold</h1><p>The quick brown fox jumps over the lazy dog.</p><p style="font-family:'Liberation Serif'">Serif text, Ελληνικά, Русский</p><pre style="font-family:'Liberation Mono'">mono text</pre></body>
P
cat > $W/dejavu.html <<'P'
<!doctype html><body style="font:16px 'DejaVu Sans'"><p>The quick brown fox jumps over the lazy dog.</p></body>
P
rc=0
for p in one four dejavu; do
 for v in old new; do "${!v}" screenshot file://$W/$p.html -o $W/$p-$v.png --viewport 800x600 >/dev/null 2>$W/e.txt || { echo "FAIL $p $v"; head -3 $W/e.txt; rc=1; }; done
 cmp -s $W/$p-old.png $W/$p-new.png && echo "ok $p: same picture" || { echo "FAIL $p: pictures differ"; rc=1; }
 for v in old new; do
  timeout 600 valgrind --tool=callgrind --callgrind-out-file=$W/$p-$v.cg "${!v}" screenshot file://$W/$p.html -o $W/x.png --viewport 800x600 2>&1 | grep -E "Collected|rror|nrecog" | head -3 | sed "s/^/CALLGRIND $p $v /"
  callgrind_annotate --inclusive=yes $W/$p-$v.cg 2>/dev/null | grep -iE "autofit|claim_glyphs|cmap_raw|cmap_lookup|PROGRAM TOTALS" | cut -c1-160 | head -6 | sed "s/^/  $p $v /"
 done
 python3 - $p $old $new file://$W/$p.html $W/x.png $again <<'E'
import sys,subprocess,resource,statistics as s
p,o,n,u,x,z=sys.argv[1:]
def t(b):
    a=resource.getrusage(resource.RUSAGE_CHILDREN); r=subprocess.run([b,'screenshot',u,'-o',x,'--viewport','800x600'],capture_output=True); c=resource.getrusage(resource.RUSAGE_CHILDREN)
    assert r.returncode==0,r.stderr
    return (c.ru_utime-a.ru_utime+c.ru_stime-a.ru_stime)*1000
B=[o,n,z]; T=[[],[],[]]
for b in B: t(b)
for i in range(300):
    for k in range(3): k=(k+i)%3; T[k].append(t(B[k]))
m=[s.median(v) for v in T]
print("CPU ms",p,"medians: old %.2f new %.2f old again %.2f; paired old-new %.2f, old-again %.2f"%(*m,s.median(a-b for a,b in zip(T[0],T[1])),s.median(a-b for a,b in zip(T[0],T[2]))))
E
done
exit $rc
