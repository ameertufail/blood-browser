#!/bin/bash
# #1454: the issue's command, then more floated boxes with an anonymous box in them, against what Edge gives.
B=$HOME/.local/bin/blood-browser; D=$(mktemp -d); bad=0
say() { if [ "$2" = "$3" ]; then echo "ok $1"; else echo "FAIL $1: got $2, want $3"; bad=1; fi; }
I=$("$B" eval 'data:text/html,<!doctype html><body style="margin:0"><div style="float:left"><a id=badge style="float:left;width:60px;height:40px;margin-right:-20px;background:gold"></a><div id=cell style="display:table-cell;width:200px;height:40px;background:silver"></div></div>' --script '[20, 50].map(x => document.elementFromPoint(x, 20).id)' 2>&1 | tr -d ' "\n')
say issue "$I" '[badge,badge]'
cat > $D/p.html <<'P'
<!doctype html><body style="margin:0">
<style>section{float:left;clear:both;width:300px;height:50px}.f{float:left;width:60px;height:40px;margin-right:-20px}.c{display:table-cell;width:200px;height:40px}
.b::before{content:"";float:left;width:60px;height:40px;margin-right:-20px} .l::first-letter{float:left;font-size:40px;line-height:40px;margin-right:-10px}</style>
<section id=t1 class=b><div id=u1 class=c></div></section>
<section id=t2 style="direction:rtl"><a id=v2 class=f style="float:right;margin:0 0 0 -20px"></a><div id=u2 class=c></div></section>
<section id=t3 style="writing-mode:vertical-rl;width:50px;height:120px"><a id=v3 style="float:left;width:40px;height:60px;margin-bottom:-20px"></a><div id=u3 style="display:table-cell;width:40px;height:90px"></div></section>
<section id=t4><section id=w4><a id=v4 class=f></a><div id=u4 class=c></div></section></section>
<section id=t5 style="overflow:hidden"><a id=v5 class=f></a><div id=u5 class=c></div></section>
<section id=t6 style="display:grid;font:20px/40px monospace"><a id=v6 style="width:60px;height:40px;margin-bottom:-40px"></a>textext</section>
<section id=t7 class=l style="font:20px/40px monospace"><span id=u7>Mextext</span></section>
<section id=t8><div id=u8 class=c></div><a id=v8 class=f style="margin-left:-200px"></a></section>
<section id=t9 style="opacity:.5"><a id=v9 class=f></a><div id=u9 class=c></div></section>
<div id=t10 style="float:left;clear:both"><a id=v10 style="float:left;width:60px;height:40px;margin-right:-20px"></a><div id=u10 style="display:table-cell;width:200px;height:40px"></div></div>
P
cat > $D/e.js <<'P'
[1,2,3,4,5,6,7,8,9,10].map(i=>{const e=document.getElementById('t'+i),r=e.getBoundingClientRect();return [[20,20],[50,20],[20,50],[r.width-50,20]].map(q=>{const z=document.elementFromPoint(r.x+q[0],r.y+q[1]);return z?z.id||z.tagName:'-'}).join('/')}).join(' ')
P
want='t1/t1/t2/t1 t2/t2/v3/v2 v3/HTML/v3/t3 v4/v4/v5/w4 v5/v5/v6/t5 t6/t6/u7/t6 u7/u7/u8/t7 u8/u8/v9/t8 v9/v9/v10/t9 v10/v10/HTML/u10'
got=$("$B" eval "file://$D/p.html" --script "$(cat $D/e.js)" 2>&1 | tr -d '"\n')
i=0; set -- $want; for g in $got; do i=$((i+1)); w=${1:-}; [ $i != 3 ] || { g=${g%/*}; w=${w%/*}; }; say "layout $i" "$g" "$w"; shift || :; done; say count $i 10
# Points without a float, floated box against the same box without its float: where both differ from Edge the cause is elsewhere.
cat > $D/k.html <<'P'
<!doctype html><body style="margin:0"><style>.v{writing-mode:vertical-rl;width:50px;height:120px;clear:both}.v a{float:left;width:40px;height:60px;margin-bottom:-20px}.v div{display:table-cell;width:40px;height:90px}.g{display:grid;width:300px;height:50px;clear:both}.g a{width:60px;height:40px;margin-bottom:-40px}</style>
<section class=v style="float:left"><a></a><div></div></section><section class=v><a></a><div></div></section>
<section class=g style="float:left"><a></a>textext</section><section class=g><a></a>textext</section>
P
cat > $D/k.js <<'P'
[...document.querySelectorAll('section')].map(e=>{const r=e.getBoundingClientRect(),n=e.className=='v',q=n?[0,20]:[50,20],z=document.elementFromPoint(r.x+q[0],r.y+q[1]),c=e.querySelector(n?'div':'a').getBoundingClientRect();return z.tagName+':'+[c.x-r.x,c.y-r.y,c.width,c.height].map(Math.round)}).join(' ')
P
set -- $("$B" eval "file://$D/k.html" --script "$(cat $D/k.js)" 2>&1 | tr -d '"\n')
echo "note here: $*"; echo "note Edge: SECTION:10,40,40,80 SECTION:10,40,40,80 SECTION:0,0,60,40 SECTION:0,0,60,40"
say "vertical cell as without the outer float" "$1" "$2"; say "grid text as without the outer float" "$3" "$4"
exit $bad
