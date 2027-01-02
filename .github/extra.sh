#!/bin/bash
# Heights after generated content comes to a display: contents element, against Edge's numbers, with this branch and with main.
set -u
W=$(mktemp -d); new=$W/new; old=$W/old; cp -L "$HOME/.local/bin/blood-browser" $new
BASE=${BASE:-$(git merge-base HEAD origin/main)}
git checkout -q "$BASE" -- pkg/layout && ./install.sh build > $W/b.txt 2>&1 || { tail -5 $W/b.txt; echo "FAIL old build"; }
cp -L "$HOME/.local/bin/blood-browser" $old; cmp -s $old $new && echo "FAIL same program"
cat > $W/t.html <<'E'
<!doctype html><style>.on::after{content:"after";display:block}.b::before{content:"before";display:block}.l::after{content:" more words"}</style>
<div id=d style="line-height:20px"><div id=q style="display:contents">text</div></div>
<div id=host style="line-height:20px"><i id=li style="display:contents">text</i></div>
<div style="display:none"><div id=h style="display:contents">x</div></div><pre id=o></pre>
<script>
const r=[];const m=(e,c,b)=>{e.className=c;r.push(b.offsetHeight)};
r.push(d.offsetHeight);for(const c of ["on","","b","b on","l",""])m(q,c,d);
const s=host.attachShadow({mode:"open"});s.innerHTML='<style>.on::after{content:"after";display:block}</style><slot></slot>';const sl=s.querySelector("slot");
r.push(host.offsetHeight);m(sl,"on",host);m(sl,"",host);m(li,"on",host);m(li,"",host);
document.styleSheets[0].insertRule('#q::after{content:"z";display:block}');r.push(d.offsetHeight);
o.textContent=JSON.stringify(r)</script>
E
want='[20,40,20,40,60,20,20,20,40,20,40,20,40]'; bad=0
run() { "$1" eval "file://$W/t.html" --script 'JSON.parse(o.textContent)' 2>&1 | tr -d ' \n'; }
issue() { "$1" eval 'data:text/html,<!doctype html><style>.on::after{content:"after";display:block}</style><div id=d style="line-height:20px"><div id=q style="display:contents">text</div></div><script>const before=d.offsetHeight; q.className="on"; const after=d.offsetHeight</script>' --script '[before, after]' 2>&1 | tr -d ' \n'; }
n=$(run $new); [ "$n" = "$want" ] && echo "ok page $n" || { echo "FAIL page $n"; bad=1; }
n=$(issue $new); [ "$n" = "[20,40]" ] && echo "ok issue $n" || { echo "FAIL issue $n"; bad=1; }
n=$(run $old); [ "$n" != "$want" ] && echo "ok old page differs $n" || { echo "FAIL old page $n"; bad=1; }
n=$(issue $old); [ "$n" = "[20,20]" ] && echo "ok old issue $n" || { echo "FAIL old issue $n"; bad=1; }
exit $bad
