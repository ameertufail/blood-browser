#!/bin/bash
B=$HOME/.local/bin/blood-browser; bad=0
t() { # name, want, script
  got=$(timeout 60 $B eval 'data:text/html,<!doctype html><style>body{margin:0;font-size:10px}</style><p>x</p><div></div>' --script "const p=document.querySelector('p'),h=e=>e.getBoundingClientRect().height;$3" 2>&1 | tr -d '"' | tail -1)
  if [ "$got" = "$2" ]; then echo "ok $1"; else echo "FAIL $1: want [$2] got [$got]"; bad=1; fi
}
S="p.style.height='1234567px';"
t issue 1234567 "${S}h(p)"
t same-text 1234568 "${S}h(p);p.style.height='1234568px';h(p)"
t transform 1234567 "const y=p.getBoundingClientRect().top;p.style.transform='translateY(1234567px)';p.getBoundingClientRect().top-y"
t text 1.23457e+06px "${S}p.style.height"
t typed 1234567 "${S}p.attributeStyleMap.set('color','red');h(p)"
t sibling-index 1234567 "const q=document.querySelector('div').appendChild(document.createElement('p'));q.style.height='calc(1234567px * sibling-index())';h(q)"
t outer-html 1234570 "${S}p.outerHTML=p.outerHTML;h(document.querySelector('p'))"
t commit-styles '5px 1234567' "${S}const m=p.animate({width:['1px','5px']},{duration:1,fill:'forwards'});m.finish();m.commitStyles();m.cancel();p.style.width+' '+h(p)"
t batch 1234567 "${S}for(let i=0;i<300;i++){p.style.width=(50+i)+'px';p.offsetWidth}h(p)"
t observer 2 "p.style.color='red';const o=new MutationObserver(()=>{});o.observe(p,{attributes:true});${S}p.style.height='1234568px';p.style.height='1234568px';o.takeRecords().length"
t frame 1234567 "${S}const f=document.createElement('iframe');document.body.append(f);const c=f.contentDocument.importNode(p,true);f.contentDocument.body.append(c);h(c)"
room=$(python3 tools/type_graph_room.py 2>&1) && echo "ok room" || { echo "FAIL room"; bad=1; }; echo "$room" | tail -3
exit $bad
