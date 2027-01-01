#!/bin/bash
# The same page with and without a doctype, and the command of the issue.
B=$HOME/.local/bin/blood-browser; bad=0
S='var root=host.attachShadow({mode:"open"});root.innerHTML="<style>.a::after{content:\"after\"}.b::before{content:\"before\"}</style><details><summary>More</summary><slot></slot></details>";host.innerHTML="<div style=\"height:100px\">Slotted</div>";var inner=root.querySelector("details"),start=box.getBoundingClientRect().top,seen=[];for(const open of [false,true]){box.open=inner.open=open;for(const name of ["","a","","b","a b",""]){box.className=inner.className=name;const hit=document.elementFromPoint(20,start+70)===info;seen.push([box.offsetHeight,inner.offsetHeight,below.getBoundingClientRect().top-start,hit].join())}};document.compatMode+" "+seen.join(" ")'
H='<style>.a::after{content:"after"}.b::before{content:"before"}</style><div style="line-height:20px"><details id=box><summary>More</summary><div id=info style="height:100px">Hidden</div></details><div id=below>Next</div><div id=host></div></div>'
W='20,20,20,false 40,40,40,false 20,20,20,false 40,40,40,false 60,60,60,false 20,20,20,false 120,120,120,true 140,140,140,true 120,120,120,true 140,140,140,true 160,160,160,true 120,120,120,true'
is() { if [ "$2" = "$3" ]; then echo "ok $1: $2"; else echo "FAIL $1: got $2 want $3"; bad=1; fi; }
D=$(mktemp -d); echo "$H" > $D/quirks.html; echo "<!doctype html>$H" > $D/plain.html
run() { "$B" eval "file://$D/$1.html" --script "$S" 2>&1 | tr -d '"'; }
is quirks "$(run quirks)" "BackCompat $W"
is standards "$(run plain)" "CSS1Compat $W"
I=$("$B" eval 'data:text/html,<!doctype html><style>.on::after{content:"after"}</style><details id=d style="line-height:20px"><summary>summary</summary><div style="height:100px">hidden</div></details><script>const before=d.offsetHeight; d.className="on"; const after=d.offsetHeight</script>' --script '[d.open, before, after].join()' 2>&1 | tr -d '"')
is issue "$I" "false,20,40"
exit $bad
