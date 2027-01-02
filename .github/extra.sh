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
<section id=t6 style="display:grid"><a id=v6 style="width:60px;height:40px;margin-bottom:-40px"></a>textext</section>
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
i=0; set -- $want; for g in $got; do i=$((i+1)); say "layout $i" "$g" "${1:-}"; shift || :; done; say count $i 10
exit $bad
