#!/bin/bash
# Instructions and time of a text screenshot, and its pixels, with main's fitting and with the new one.
set -u
W=$(mktemp -d); new=$W/new; old=$W/old; cp -L "$HOME/.local/bin/blood-browser" $new
git checkout -q "$BASE" -- pkg/fonts/autofit.blood pkg/fonts/font.blood && ./install.sh build > $W/b.txt 2>&1 || { tail -5 $W/b.txt; echo "FAIL old build"; exit 1; }
cp -L "$HOME/.local/bin/blood-browser" $old; cmp -s $old $new && { echo "FAIL same program"; exit 1; }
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
 for v in old new; do "${!v}" screenshot $W/$p.html -o $W/$p-$v.png --viewport 800x600 >/dev/null 2>$W/e.txt || { echo "FAIL $p $v"; head -3 $W/e.txt; rc=1; }; done
 cmp -s $W/$p-old.png $W/$p-new.png && echo "ok $p: same picture" || { echo "FAIL $p: pictures differ"; rc=1; }
 for v in old new; do
  perf stat -x, -e instructions:u -r 10 "${!v}" screenshot $W/$p.html -o $W/x.png --viewport 800x600 2>&1 >/dev/null | grep instructions | sed "s/^/PERF $p $v /"
  timeout 600 valgrind --tool=callgrind --callgrind-out-file=$W/$p-$v.cg "${!v}" screenshot $W/$p.html -o $W/x.png --viewport 800x600 2>&1 | grep -E "Collected|rror|nrecog" | head -3 | sed "s/^/CALLGRIND $p $v /"
  callgrind_annotate --inclusive=yes $W/$p-$v.cg 2>/dev/null | grep -iE "autofit|claim_glyphs|cmap_raw|cmap_lookup|PROGRAM TOTALS" | cut -c1-160 | head -6 | sed "s/^/  $p $v /"
 done
 python3 - $p $old $new $W/$p.html $W/x.png <<'E'
import sys,subprocess,resource,statistics as s
p,o,n,u,x=sys.argv[1:]
def t(b):
    a=resource.getrusage(resource.RUSAGE_CHILDREN); subprocess.run([b,'screenshot',u,'-o',x,'--viewport','800x600'],capture_output=True); c=resource.getrusage(resource.RUSAGE_CHILDREN)
    return (c.ru_utime-a.ru_utime+c.ru_stime-a.ru_stime)*1000
t(o);t(n); r=[(t(o),t(n)) if i%2 else (t(n),t(o))[::-1] for i in range(150)]
print("CPU ms",p,"old median %.2f new %.2f, median of paired differences %.2f"%(s.median(a for a,_ in r),s.median(b for _,b in r),s.median(a-b for a,b in r)))
E
done
exit $rc
