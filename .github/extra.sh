#!/bin/bash
# html5lib conformance and the parser's own benchmark, on this branch and on main.
export PATH="$HOME/.blood/bin:$HOME/.local/bin:$PATH"; unset BLOOD_QUERY_V2_COLD
rc=0; W=$PWD/bopen; mkdir -p "$W"
python3 - "$W" <<'P'
import sys
w=sys.argv[1]+"/"
D,M=20000,100000
for name,a,b,c in [("table","","<div>","<table></table>"),("h1","","<div>","</h1>"),("body","","<div>","</body>"),
 ("li","<li><ul>","<span>","</li>"),("scope","<div><object>","<span>","</div>"),("other","<x-a><div>","<span>","</x-a>"),
 ("th","<table><th><table><td>","<span>","</th>"),("ruby","<ruby>","<span>","<rt></rt>"),("svg","<svg>","<g>","</a>")]:
    open(w+"deep-"+name+".html","w").write(a+b*D+c*M)
open(w+"deep-divs.html","w").write("<div>"*M+"</div>"*M)
row="<div class=card><h2><a href='/x'>Title <b>bold</b></a></h2><p>Some text <i>and</i> more <span>text</span><ul><li>one<li>two</ul><table><tr><td>1<td>2</table></div>\n"
open(w+"flat.html","w").write("<!doctype html><title>t</title>"+row*8000)
P
cp docs/*.html "$W"/ 2>/dev/null
tests/html5lib/fetch.sh || { echo "FAIL fetch"; exit 1; }
suite() { for c in 0 1; do python3 tests/html5lib/run.py --filter tree-construction --chunk-size $c -v > "$W/$1-$c.txt" 2>&1; echo "$1 chunk $c: $(tail -1 "$W/$1-$c.txt")"; grep -A8 -m3 error "$W/$1-$c.txt"; done; }
bench() { for f in "${@:2}"; do echo "$1 $(timeout 400 python3 tests/html5lib/run.py --bench "$f" 2>&1 | grep -oE '[a-z0-9-]+\.html [0-9]+ bytes|[0-9]+ iterations, [0-9]+ ns, .*|timed out.*' | tr '\n' ' ')"; done; }
suite new; bench new "$W"/deep-*.html; bench new "$W"/flat.html "$W"/flat.html "$W"/flat.html
for s in $SRC; do git checkout -q "$BASE" -- "$s"; done
# fuzz_tests.blood names what main doesn't have, and would keep the package from compiling.
git checkout -q "$BASE" -- pkg/html/fuzz_tests.blood
echo "old tests: $(blood test pkg/html/open_elements_tests.blood --timeout 60 2>&1 | tail -25)"
git checkout -q HEAD -- pkg/html/fuzz_tests.blood
suite old; bench old "$W"/flat.html "$W"/flat.html "$W"/flat.html; bench old "$W"/deep-*.html
git checkout -q HEAD -- $SRC
for c in 0 1; do cmp -s "$W/new-$c.txt" "$W/old-$c.txt" && echo "ok same html5lib results, chunk $c" || { echo "FAIL html5lib results differ, chunk $c"; diff "$W/new-$c.txt" "$W/old-$c.txt" | head -20; rc=1; }; done
exit $rc
