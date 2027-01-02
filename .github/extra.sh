#!/bin/bash
# The issue's page, the cases measured in Edge, timings, and Mermaid's own command line program, against the built program.
B="$HOME/.local/bin/blood-browser"; bad=0; mkdir -p /tmp/fo && cd /tmp/fo
cat > issue.html <<'PAGE_END'
<!doctype html>
<svg width="300" height="100"><foreignObject width="0" height="0"><div id="label" style="display:table;white-space:nowrap">Start</div></foreignObject></svg>
<p id="out"></p>
<script>
const r = document.getElementById('label').getBoundingClientRect()
out.textContent = `label is ${Math.round(r.width)} x ${Math.round(r.height)}`
</script>
PAGE_END
cat > std.html <<'PAGE_END'
<!doctype html><meta charset=utf-8>
<style>body{margin:8px;font:16px/20px "Liberation Sans",Arial}svg{display:block}.b{width:40px;height:20px}</style><div id=box style="position:relative;width:500px"></div><pre id=out></pre>
<script>
const B='<div id=m class=b></div>', F=(a,c)=>`<foreignObject ${a}>${c||B}</foreignObject>`, S=(c,a)=>`<svg ${a||'width=300 height=100'}>${c}</svg>`
const f=v=>Math.round(v*10)/10
const cases={
 plain:S(F('x=10 y=20 width=0 height=0')),
 rtl:S(F('x=10 y=20 width=100 height=50'),'width=300 height=100 style="direction:rtl"'),
 rtl0:S(F('x=10 y=20 width=0 height=0'),'width=300 height=100 style="direction:rtl"'),
 rtlpage:'<div dir=rtl>'+S(F('x=10 y=20 width=100 height=50'))+'</div>',
 vrl:S(F('x=10 y=20 width=100 height=50'),'width=300 height=100 style="writing-mode:vertical-rl"'),
 vlr:S(F('x=10 y=20 width=100 height=50'),'width=300 height=100 style="writing-mode:vertical-lr"'),
 vrl0:S(F('x=10 y=20 width=0 height=0'),'width=300 height=100 style="writing-mode:vertical-rl"'),
 vinner:S(F('x=10 y=20 width=100 height=50','<div style="writing-mode:vertical-rl;width:80px;height:40px">'+B+'</div>')),
 abs:S(F('x=10 y=20 width=100 height=50','<div id=m class=b style="position:absolute;right:0;bottom:0"></div>')),
 fixed:S(F('x=10 y=20 width=100 height=50','<div id=m class=b style="position:fixed;right:5px;top:3px"></div>')),
 pct:S(F('x=10 y=20 width=100 height=50','<div id=m style="width:50%;height:50%"></div>')),
 rot:S('<g transform="rotate(90)">'+F('x=10 y=-60 width=100 height=50')+'</g>'),
 innerrot:S(F('x=10 y=20 width=100 height=50','<div id=m class=b style="transform:scale(2)"></div>')),
 fotransform:S(F('x=10 y=20 width=100 height=50 transform="translate(5,6) scale(2)"')),
 csstransform:S('<g style="transform:translate(30px,10px)">'+F('x=10 y=20 width=100 height=50')+'</g>'),
 zero:S('<g transform="translate(7,9) scale(2)">'+F('x=10 y=20 width=0 height=0')+'</g>','width=0 height=0'),
 zerow:S('<g transform="translate(7,9) scale(2)">'+F('x=10 y=20 width=0 height=0')+'</g>','width=0 height=50'),
 zerovb:S('<g transform="translate(7,9)">'+F('x=10 y=20 width=0 height=0')+'</g>','width=0 height=0 viewBox="0 0 100 100"'),
 zerovbox:S(F('x=10 y=20 width=0 height=0'),'width=300 height=100 viewBox="0 0 0 0"'),
 nested0:S('<svg x=5 y=6 width=0 height=0>'+F('x=10 y=20 width=0 height=0')+'</svg>'),
 nested:S('<svg x=5 y=6 width=100 height=50 viewBox="0 0 50 25">'+F('x=10 y=5 width=50% height=50%','<div id=m style="height:5px"></div>')+'</svg>'),
 hidden:S('<g visibility=hidden>'+F('x=10 y=20 width=0 height=0')+'</g>'),
 zoom:S(F('x=10 y=20 width=100 height=50'),'width=300 height=100 style="zoom:2"'),
 zoomin:S(F('x=10 y=20 width=100 height=50','<div id=m class=b style="zoom:2"></div>')),
 cssgeom:S(F('style="x:15px;y:25px;width:60px;height:30px"','<div id=m style="height:10px"></div>')),
 padding:S(F('x=10 y=20 width=100 height=50 style="padding:5px;border:2px solid"','<div id=m style="height:10px"></div>')),
 margin:S(F('x=10 y=20 width=100 height=50','<div id=m class=b style="margin:16px 4px"></div>')),
 center:S('<g style="text-align:center">'+F('x=10 y=20 width=100 height=50','<div><span id=m style="display:inline-block;width:20px;height:10px"></span></div>')+'</g>'),
 flex:S(F('x=10 y=20 width=100 height=50','<div style="display:flex;justify-content:center;align-items:center;height:100%">'+B+'</div>')),
 flexfo:S(F('x=10 y=20 width=100 height=50 style="display:flex;justify-content:flex-end"')),
 inlinesvg:'ab<br><span>'+S(F('x=10 y=20 width=100 height=50'),'width=300 height=100 style="display:inline;vertical-align:top;margin:3px;padding:4px"')+'</span>',
 scroller:'<div id=sc style="overflow:auto;height:50px;width:200px">'+S(F('x=10 y=60 width=100 height=50'),'width=400 height=300')+'</div>',
 float:S(F('x=10 y=20 width=100 height=50','<div id=m class=b style="float:right"></div>')),
 contents:S(F('x=10 y=20 width=100 height=50','<div id=m style="display:contents"><b>x</b></div>')),
 none:S(F('x=10 y=20 width=100 height=50','<div id=m style="display:none">x</div>')),
 use:S('<defs><g id=u>'+F('width=100 height=50')+'</g></defs><use href="#u"/>'),
 svgnone:S(F('x=10 y=20 width=100 height=50'),'style="display:none"'),
 svghtml:S(F('x=10 y=20 width=200 height=80','<div style="padding:3px">'+S('<rect id=m x=4 y=5 width=20 height=10 />','width=50 height=40')+'</div>')),
 svgsvg:S(F('x=10 y=20 width=200 height=80','<div style="padding:3px">'+S(F('x=4 y=5 width=0 height=0'),'width=50 height=40')+'</div>')),
 svgitself:S(F('x=10 y=20 width=200 height=80','<div style="padding:3px"><svg id=m width=50 height=40></svg></div>')),
 rectinfo:S(F('x=10 y=20 width=200 height=80','<rect id=m width=10 height=10 />')),
 table:S(F('x=10 y=20 width=0 height=0','<table cellspacing=0 cellpadding=0><tr><td>a<td id=m class=b></table>')),
 border:S(F('x=10 y=20 width=100 height=50','<div id=m style="border:3px solid;padding:2px;width:30px;height:10px;overflow:scroll"></div>')),
 neg:S(F('x=-10 y=-20 width=-5 height=-5')),
 em:S('<g style="font-size:20px">'+F('x=1em y=2em width=5em height=1em','<div id=m style="height:1em"></div>')+'</g>'),
 symbol:S('<symbol>'+F('width=100 height=50')+'</symbol>'),
 desc:S('<desc>'+B+'</desc>'),
 title:S('<title>'+B+'</title>'),
 switchlang:S('<switch>'+F('width=100 height=50 systemLanguage="de"','<div>x</div>')+F('x=3 y=4 width=100 height=50')+'</switch>'),
 image:S(F('x=10 y=20 width=100 height=50','<img id=m width=30 height=12>')),
 input:S(F('x=10 y=20 width=100 height=50','<input id=m style="box-sizing:border-box;width:60px;height:22px;margin:0">')),
 scrolled:S(F('x=10 y=20 width=100 height=50'))+'<p style="height:5000px">',
 scrollfixed:S(F('x=10 y=20 width=100 height=50','<div id=m class=b style="position:fixed;left:5px;top:3px"></div>'))+'<p style="height:5000px">',
}
const L=[]
for(const k in cases){ box.innerHTML=cases[k]; if(k.startsWith('scroll')&&k!='scroller')scrollTo(0,40); if(k=='scroller')sc.scrollTop=25
 const m=document.getElementById('m'); const r=m.getBoundingClientRect(), o=box.getBoundingClientRect(), n=m.getClientRects().length
 L.push(k+': '+(n||r.width||r.height?[f(r.x-o.x),f(r.y-o.y),f(r.width),f(r.height)].join(' '):'-')+' n'+n+' o'+[m.offsetWidth,m.offsetHeight,m.clientWidth,m.clientHeight,m.scrollWidth,m.scrollHeight].join(',')+' v'+m.checkVisibility()); scrollTo(0,0)}
box.innerHTML='';out.textContent=L.join('\n')
</script>

PAGE_END
cat > quirks.html <<'PAGE_END'
<meta charset=utf-8>
<style>body{margin:8px;font:16px/20px "Liberation Sans",Arial}svg{display:block}.b{width:40px;height:20px}</style><div id=box style="position:relative;width:500px"></div><pre id=out></pre>
<script>
const B='<div id=m class=b></div>', F=(a,c)=>`<foreignObject ${a}>${c||B}</foreignObject>`, S=(c,a)=>`<svg ${a||'width=300 height=100'}>${c}</svg>`
const f=v=>Math.round(v*10)/10
const cases={
 plain:S(F('x=10 y=20 width=0 height=0')),
 rtl:S(F('x=10 y=20 width=100 height=50'),'width=300 height=100 style="direction:rtl"'),
 rtl0:S(F('x=10 y=20 width=0 height=0'),'width=300 height=100 style="direction:rtl"'),
 rtlpage:'<div dir=rtl>'+S(F('x=10 y=20 width=100 height=50'))+'</div>',
 vrl:S(F('x=10 y=20 width=100 height=50'),'width=300 height=100 style="writing-mode:vertical-rl"'),
 vlr:S(F('x=10 y=20 width=100 height=50'),'width=300 height=100 style="writing-mode:vertical-lr"'),
 vrl0:S(F('x=10 y=20 width=0 height=0'),'width=300 height=100 style="writing-mode:vertical-rl"'),
 vinner:S(F('x=10 y=20 width=100 height=50','<div style="writing-mode:vertical-rl;width:80px;height:40px">'+B+'</div>')),
 abs:S(F('x=10 y=20 width=100 height=50','<div id=m class=b style="position:absolute;right:0;bottom:0"></div>')),
 fixed:S(F('x=10 y=20 width=100 height=50','<div id=m class=b style="position:fixed;right:5px;top:3px"></div>')),
 pct:S(F('x=10 y=20 width=100 height=50','<div id=m style="width:50%;height:50%"></div>')),
 rot:S('<g transform="rotate(90)">'+F('x=10 y=-60 width=100 height=50')+'</g>'),
 innerrot:S(F('x=10 y=20 width=100 height=50','<div id=m class=b style="transform:scale(2)"></div>')),
 fotransform:S(F('x=10 y=20 width=100 height=50 transform="translate(5,6) scale(2)"')),
 csstransform:S('<g style="transform:translate(30px,10px)">'+F('x=10 y=20 width=100 height=50')+'</g>'),
 zero:S('<g transform="translate(7,9) scale(2)">'+F('x=10 y=20 width=0 height=0')+'</g>','width=0 height=0'),
 zerow:S('<g transform="translate(7,9) scale(2)">'+F('x=10 y=20 width=0 height=0')+'</g>','width=0 height=50'),
 zerovb:S('<g transform="translate(7,9)">'+F('x=10 y=20 width=0 height=0')+'</g>','width=0 height=0 viewBox="0 0 100 100"'),
 zerovbox:S(F('x=10 y=20 width=0 height=0'),'width=300 height=100 viewBox="0 0 0 0"'),
 nested0:S('<svg x=5 y=6 width=0 height=0>'+F('x=10 y=20 width=0 height=0')+'</svg>'),
 nested:S('<svg x=5 y=6 width=100 height=50 viewBox="0 0 50 25">'+F('x=10 y=5 width=50% height=50%','<div id=m style="height:5px"></div>')+'</svg>'),
 hidden:S('<g visibility=hidden>'+F('x=10 y=20 width=0 height=0')+'</g>'),
 zoom:S(F('x=10 y=20 width=100 height=50'),'width=300 height=100 style="zoom:2"'),
 zoomin:S(F('x=10 y=20 width=100 height=50','<div id=m class=b style="zoom:2"></div>')),
 cssgeom:S(F('style="x:15px;y:25px;width:60px;height:30px"','<div id=m style="height:10px"></div>')),
 padding:S(F('x=10 y=20 width=100 height=50 style="padding:5px;border:2px solid"','<div id=m style="height:10px"></div>')),
 margin:S(F('x=10 y=20 width=100 height=50','<div id=m class=b style="margin:16px 4px"></div>')),
 center:S('<g style="text-align:center">'+F('x=10 y=20 width=100 height=50','<div><span id=m style="display:inline-block;width:20px;height:10px"></span></div>')+'</g>'),
 flex:S(F('x=10 y=20 width=100 height=50','<div style="display:flex;justify-content:center;align-items:center;height:100%">'+B+'</div>')),
 flexfo:S(F('x=10 y=20 width=100 height=50 style="display:flex;justify-content:flex-end"')),
 inlinesvg:'ab<br><span>'+S(F('x=10 y=20 width=100 height=50'),'width=300 height=100 style="display:inline;vertical-align:top;margin:3px;padding:4px"')+'</span>',
 scroller:'<div id=sc style="overflow:auto;height:50px;width:200px">'+S(F('x=10 y=60 width=100 height=50'),'width=400 height=300')+'</div>',
 float:S(F('x=10 y=20 width=100 height=50','<div id=m class=b style="float:right"></div>')),
 contents:S(F('x=10 y=20 width=100 height=50','<div id=m style="display:contents"><b>x</b></div>')),
 none:S(F('x=10 y=20 width=100 height=50','<div id=m style="display:none">x</div>')),
 use:S('<defs><g id=u>'+F('width=100 height=50')+'</g></defs><use href="#u"/>'),
 svgnone:S(F('x=10 y=20 width=100 height=50'),'style="display:none"'),
 svghtml:S(F('x=10 y=20 width=200 height=80','<div style="padding:3px">'+S('<rect id=m x=4 y=5 width=20 height=10 />','width=50 height=40')+'</div>')),
 svgsvg:S(F('x=10 y=20 width=200 height=80','<div style="padding:3px">'+S(F('x=4 y=5 width=0 height=0'),'width=50 height=40')+'</div>')),
 svgitself:S(F('x=10 y=20 width=200 height=80','<div style="padding:3px"><svg id=m width=50 height=40></svg></div>')),
 rectinfo:S(F('x=10 y=20 width=200 height=80','<rect id=m width=10 height=10 />')),
 table:S(F('x=10 y=20 width=0 height=0','<table cellspacing=0 cellpadding=0><tr><td>a<td id=m class=b></table>')),
 border:S(F('x=10 y=20 width=100 height=50','<div id=m style="border:3px solid;padding:2px;width:30px;height:10px;overflow:scroll"></div>')),
 neg:S(F('x=-10 y=-20 width=-5 height=-5')),
 em:S('<g style="font-size:20px">'+F('x=1em y=2em width=5em height=1em','<div id=m style="height:1em"></div>')+'</g>'),
 symbol:S('<symbol>'+F('width=100 height=50')+'</symbol>'),
 desc:S('<desc>'+B+'</desc>'),
 title:S('<title>'+B+'</title>'),
 switchlang:S('<switch>'+F('width=100 height=50 systemLanguage="de"','<div>x</div>')+F('x=3 y=4 width=100 height=50')+'</switch>'),
 image:S(F('x=10 y=20 width=100 height=50','<img id=m width=30 height=12>')),
 input:S(F('x=10 y=20 width=100 height=50','<input id=m style="box-sizing:border-box;width:60px;height:22px;margin:0">')),
 scrolled:S(F('x=10 y=20 width=100 height=50'))+'<p style="height:5000px">',
 scrollfixed:S(F('x=10 y=20 width=100 height=50','<div id=m class=b style="position:fixed;left:5px;top:3px"></div>'))+'<p style="height:5000px">',
}
const L=[]
for(const k in cases){ box.innerHTML=cases[k]; if(k.startsWith('scroll')&&k!='scroller')scrollTo(0,40); if(k=='scroller')sc.scrollTop=25
 const m=document.getElementById('m'); const r=m.getBoundingClientRect(), o=box.getBoundingClientRect(), n=m.getClientRects().length
 L.push(k+': '+(n||r.width||r.height?[f(r.x-o.x),f(r.y-o.y),f(r.width),f(r.height)].join(' '):'-')+' n'+n+' o'+[m.offsetWidth,m.offsetHeight,m.clientWidth,m.clientHeight,m.scrollWidth,m.scrollHeight].join(',')+' v'+m.checkVisibility()); scrollTo(0,0)}
box.innerHTML='';out.textContent=L.join('\n')
</script>

PAGE_END
cat > ctm.html <<'PAGE_END'
<!doctype html><meta charset=utf-8><style>body{margin:8px}svg{display:block}</style><div id=box></div><pre id=out></pre><script>
const M=m=>m?[m.a,m.b,m.c,m.d,m.e,m.f].map(v=>Math.round(v*10)/10).join(' '):'null', L=[]
const T=(k,a,pre='',post='')=>{box.innerHTML=`<svg ${a}>${pre}<g transform="translate(7,9) scale(2)"><rect id=r x=1 y=1 width=10 height=10 /><foreignObject id=f x=10% y=10% width=50% height=50%><div id=m style="height:5px"></div></foreignObject></g>${post}</svg>`
 const q=m.getBoundingClientRect(),o=box.getBoundingClientRect(),w=r.getBoundingClientRect(),v=f.getBoundingClientRect(),F=q=>[q.x-o.x,q.y-o.y,q.width,q.height].map(v=>Math.round(v*10)/10).join(' ')
 L.push(k+': m '+F(q)+' | rect '+F(w)+' | fo '+F(v)+' | ctm '+M(r.getCTM())+' | screen '+M(r.getScreenCTM()))}
T('normal','width=300 height=100')
T('zero','width=0 height=0')
T('zero pad','width=0 height=0 style="padding:5px"')
T('w0','width=0 height=50')
T('zero vb','width=0 height=0 viewBox="10 10 100 50"')
T('w0 vb','width=0 height=50 viewBox="10 10 100 50"')
T('vb0','width=300 height=100 viewBox="0 0 0 0"')
T('vb w0','width=300 height=100 viewBox="5 5 0 20"')
T('nested0','width=300 height=100','<svg x=5 y=6 width=0 height=0>','</svg>')
T('nested0vb','width=300 height=100','<svg x=5 y=6 width=0 height=0 viewBox="10 10 100 50">','</svg>')
T('nested vb0','width=300 height=100','<svg x=5 y=6 width=80 height=40 viewBox="0 0 0 0">','</svg>')
out.textContent=L.join('\n')</script>

PAGE_END
cat > perf.html <<'PAGE_END'
<!doctype html><div id=box></div><pre id=out></pre><script>
const L=[],T=(k,f)=>{const a=performance.now();f();L.push(k+' '+Math.round(performance.now()-a)+' ms')}
const F=i=>`<g transform="translate(0,${i*20})"><foreignObject width="0" height="0"><div class=l style="display:table;white-space:nowrap">Label <b>${i}</b></div></foreignObject></g>`
T('400 labels, all nodes read',()=>{box.innerHTML='<svg width=300 height=100>'+Array.from({length:400},(_,i)=>F(i)).join('')+'</svg>';let s=0;for(const e of document.querySelectorAll('*'))s+=e.getBoundingClientRect().width;L.push('sum>0 '+(s>0))})
T('same again',()=>{for(const e of document.querySelectorAll('*'))e.getBoundingClientRect()})
T('200 labels, measure then size',()=>{const s=document.querySelector('svg');s.innerHTML='';for(let i=0;i<200;i++){s.insertAdjacentHTML('beforeend',F(i));const f=s.lastChild.firstChild,r=f.firstChild.getBoundingClientRect();f.setAttribute('width',r.width);f.setAttribute('height',r.height)}})
T('3000 spans in one',()=>{box.innerHTML='<svg width=300 height=100><foreignObject width=300 height=100><div>'+'<span>ab</span> '.repeat(3000)+'</div></foreignObject></svg>';for(const e of box.querySelectorAll('span'))e.getBoundingClientRect()})
T('20000 hidden divs, no svg',()=>{box.innerHTML='<div style="display:none">'+'<p>a</p>'.repeat(20000)+'</div>';for(const e of box.querySelectorAll('p'))e.getBoundingClientRect()})
let deep='<div id=deep style="width:10px;height:5px"></div>';for(let i=0;i<7;i++)deep='<svg width=300 height=100><foreignObject x=1 y=1 width=200 height=80>'+deep+'</foreignObject></svg>'
T('7 deep',()=>{box.innerHTML=deep;L.push('deep '+deep.length+' '+document.getElementById('deep').getBoundingClientRect().width)})
out.textContent=L.join('\n')</script>
PAGE_END
cat > std.want <<'PAGE_END'
plain: 10 20 40 20 n1 o40,20,40,20,40,20 vtrue
rtl: 70 20 40 20 n1 o40,20,40,20,40,20 vtrue
rtl0: -30 20 40 20 n1 o40,20,40,20,40,20 vtrue
rtlpage: 270 20 40 20 n1 o40,20,40,20,40,20 vtrue
vrl: 70 20 40 20 n1 o40,20,40,20,40,20 vtrue
vlr: 10 20 40 20 n1 o40,20,40,20,40,20 vtrue
vrl0: -30 20 40 20 n1 o40,20,40,20,40,20 vtrue
vinner: 50 20 40 20 n1 o40,20,40,20,40,20 vtrue
abs: 70 50 40 20 n1 o40,20,40,20,40,20 vtrue
fixed: 65 23 40 20 n1 o40,20,40,20,40,20 vtrue
pct: 10 20 50 25 n1 o50,25,50,25,50,25 vtrue
rot: 40 10 20 40 n1 o40,20,40,20,40,20 vtrue
innerrot: -10 10 80 40 n1 o40,20,40,20,40,20 vtrue
fotransform: 25 46 80 40 n1 o40,20,40,20,40,20 vtrue
csstransform: 40 30 40 20 n1 o40,20,40,20,40,20 vtrue
zero: 27 49 80 40 n1 o40,20,40,20,40,20 vtrue
zerow: 27 49 80 40 n1 o40,20,40,20,40,20 vtrue
zerovb: 17 29 40 20 n1 o40,20,40,20,40,20 vtrue
zerovbox: 10 20 40 20 n1 o40,20,40,20,40,20 vtrue
nested0: 15 26 40 20 n1 o40,20,40,20,40,20 vtrue
nested: 25 16 50 10 n1 o25,5,25,5,25,5 vtrue
hidden: 10 20 40 20 n1 o40,20,40,20,40,20 vtrue
zoom: 20 40 80 40 n1 o40,20,40,20,40,20 vtrue
zoomin: 10 20 80 40 n1 o40,20,40,20,40,20 vtrue
cssgeom: 15 25 60 10 n1 o60,10,60,10,60,10 vtrue
padding: 17 27 86 10 n1 o86,10,86,10,86,10 vtrue
margin: 14 36 40 20 n1 o40,20,40,20,40,20 vtrue
center: 50 25 20 10 n1 o20,10,20,10,20,10 vtrue
flex: 40 35 40 20 n1 o40,20,40,20,40,20 vtrue
flexfo: 10 20 40 20 n1 o40,20,40,20,40,20 vtrue
inlinesvg: 17 47 40 20 n1 o40,20,40,20,40,20 vtrue
scroller: 10 35 40 20 n1 o40,20,40,20,40,20 vtrue
float: 70 20 40 20 n1 o40,20,40,20,40,20 vtrue
contents: - n0 o0,0,0,0,0,0 vfalse
none: - n0 o0,0,0,0,0,0 vfalse
use: - n0 o0,0,0,0,0,0 vfalse
svgnone: - n0 o0,0,0,0,0,0 vfalse
svghtml: 17 28 20 10 n1 o,,0,0,0,0 vtrue
svgsvg: 17 28 40 20 n1 o40,20,40,20,40,20 vtrue
svgitself: 13 23 50 40 n1 o,,50,40,50,40 vtrue
rectinfo: 10 20 0 0 n1 o0,0,0,0,0,0 vtrue
table: 18.9 20 0 20 n1 o0,20,0,20,0,20 vtrue
border: 10 20 40 20 n1 o40,20,19,0,19,0 vtrue
neg: -10 -20 40 20 n1 o40,20,40,20,40,20 vtrue
em: 20 40 100 20 n1 o100,20,100,20,100,20 vtrue
symbol: - n0 o0,0,0,0,0,0 vfalse
desc: - n0 o0,0,0,0,0,0 vfalse
title: - n0 o0,0,0,0,0,0 vfalse
switchlang: 3 4 40 20 n1 o40,20,40,20,40,20 vtrue
image: 10 23 30 12 n1 o30,12,30,12,30,12 vtrue
input: 10 20 60 22 n1 o60,22,52,18,52,18 vtrue
scrolled: 10 20 40 20 n1 o40,20,40,20,40,20 vtrue
scrollfixed: 15 23 40 20 n1 o40,20,40,20,40,20 vtrue
PAGE_END
cat > quirks.want <<'PAGE_END'
plain: 10 20 40 20 n1 o40,20,40,20,40,20 vtrue
rtl: 70 20 40 20 n1 o40,20,40,20,40,20 vtrue
rtl0: -30 20 40 20 n1 o40,20,40,20,40,20 vtrue
rtlpage: 270 20 40 20 n1 o40,20,40,20,40,20 vtrue
vrl: 70 20 40 20 n1 o40,20,40,20,40,20 vtrue
vlr: 10 20 40 20 n1 o40,20,40,20,40,20 vtrue
vrl0: -30 20 40 20 n1 o40,20,40,20,40,20 vtrue
vinner: 50 20 40 20 n1 o40,20,40,20,40,20 vtrue
abs: 70 50 40 20 n1 o40,20,40,20,40,20 vtrue
fixed: 65 23 40 20 n1 o40,20,40,20,40,20 vtrue
pct: 10 20 50 25 n1 o50,25,50,25,50,25 vtrue
rot: 40 10 20 40 n1 o40,20,40,20,40,20 vtrue
innerrot: -10 10 80 40 n1 o40,20,40,20,40,20 vtrue
fotransform: 25 46 80 40 n1 o40,20,40,20,40,20 vtrue
csstransform: 40 30 40 20 n1 o40,20,40,20,40,20 vtrue
zero: 27 49 80 40 n1 o40,20,40,20,40,20 vtrue
zerow: 27 49 80 40 n1 o40,20,40,20,40,20 vtrue
zerovb: 17 29 40 20 n1 o40,20,40,20,40,20 vtrue
zerovbox: 10 20 40 20 n1 o40,20,40,20,40,20 vtrue
nested0: 15 26 40 20 n1 o40,20,40,20,40,20 vtrue
nested: 25 16 50 10 n1 o25,5,25,5,25,5 vtrue
hidden: 10 20 40 20 n1 o40,20,40,20,40,20 vtrue
zoom: 20 40 80 40 n1 o40,20,40,20,40,20 vtrue
zoomin: 10 20 80 40 n1 o40,20,40,20,40,20 vtrue
cssgeom: 15 25 60 10 n1 o60,10,60,10,60,10 vtrue
padding: 17 27 86 10 n1 o86,10,86,10,86,10 vtrue
margin: 14 36 40 20 n1 o40,20,40,20,40,20 vtrue
center: 50 20 20 10 n1 o20,10,20,10,20,10 vtrue
flex: 40 35 40 20 n1 o40,20,40,20,40,20 vtrue
flexfo: 10 20 40 20 n1 o40,20,40,20,40,20 vtrue
inlinesvg: 17 47 40 20 n1 o40,20,40,20,40,20 vtrue
scroller: 10 35 40 20 n1 o40,20,40,20,40,20 vtrue
float: 70 20 40 20 n1 o40,20,40,20,40,20 vtrue
contents: - n0 o0,0,0,0,0,0 vfalse
none: - n0 o0,0,0,0,0,0 vfalse
use: - n0 o0,0,0,0,0,0 vfalse
svgnone: - n0 o0,0,0,0,0,0 vfalse
svghtml: 17 28 20 10 n1 o,,0,0,0,0 vtrue
svgsvg: 17 28 40 20 n1 o40,20,40,20,40,20 vtrue
svgitself: 13 23 50 40 n1 o,,50,40,50,40 vtrue
rectinfo: 10 20 0 0 n1 o0,0,0,0,0,0 vtrue
table: 18.9 20 0 20 n1 o0,20,0,20,0,20 vtrue
border: 10 20 40 20 n1 o40,20,19,0,19,0 vtrue
neg: -10 -20 40 20 n1 o40,20,40,20,40,20 vtrue
em: 20 40 100 20 n1 o100,20,100,20,100,20 vtrue
symbol: - n0 o0,0,0,0,0,0 vfalse
desc: - n0 o0,0,0,0,0,0 vfalse
title: - n0 o0,0,0,0,0,0 vfalse
switchlang: 3 4 40 20 n1 o40,20,40,20,40,20 vtrue
image: 10 20 30 12 n1 o30,12,30,12,30,12 vtrue
input: 10 20 60 22 n1 o60,22,52,18,52,18 vtrue
scrolled: 10 20 40 20 n1 o40,20,40,20,40,20 vtrue
scrollfixed: 15 23 40 20 n1 o40,20,40,20,40,20 vtrue
PAGE_END
cat > ctm.want <<'PAGE_END'
normal: m 67 29 300 10 | rect 9 11 20 20 | fo 67 29 300 100 | ctm 2 0 0 2 7 9 | screen 2 0 0 2 15 17
zero: m 7 9 0 10 | rect 9 11 20 20 | fo 7 9 0 0 | ctm 2 0 0 2 7 9 | screen 2 0 0 2 15 17
zero pad: m 12 14 0 10 | rect 14 16 20 20 | fo 12 14 0 0 | ctm 2 0 0 2 7 9 | screen 2 0 0 2 20 22
w0: m 7 19 0 10 | rect 9 11 20 20 | fo 7 19 0 50 | ctm 2 0 0 2 7 9 | screen 2 0 0 2 15 17
zero vb: m 27 19 100 10 | rect 9 11 20 20 | fo 27 19 100 50 | ctm 2 0 0 2 7 9 | screen 2 0 0 2 15 17
w0 vb: m 27 19 100 10 | rect 9 11 20 20 | fo 27 19 100 50 | ctm 2 0 0 2 7 9 | screen 2 0 0 2 15 17
vb0: m 67 29 300 10 | rect 9 11 20 20 | fo 67 29 300 100 | ctm 2 0 0 2 7 9 | screen 2 0 0 2 15 17
vb w0: m 67 29 300 10 | rect 9 11 20 20 | fo 67 29 300 100 | ctm 2 0 0 2 7 9 | screen 2 0 0 2 15 17
nested0: m 12 15 0 10 | rect 14 17 20 20 | fo 12 15 0 0 | ctm 2 0 0 2 12 15 | screen 2 0 0 2 20 23
nested0vb: m 32 25 100 10 | rect 14 17 20 20 | fo 32 25 100 50 | ctm 2 0 0 2 12 15 | screen 2 0 0 2 20 23
nested vb0: m 28 23 80 10 | rect 14 17 20 20 | fo 28 23 80 40 | ctm 2 0 0 2 12 15 | screen 2 0 0 2 20 23
PAGE_END

got=$("$B" text "file://$PWD/issue.html"); if [[ "$got" =~ label\ is\ (3[0-9]|4[0-9])\ x\ (1[5-9]|2[0-3]) ]]; then echo "ok issue page: $(echo "$got" | tail -1)"; else echo "FAIL issue page: $got"; bad=1; fi
for p in std quirks ctm; do
 "$B" text "file://$PWD/$p.html" > $p.got 2>$p.err
 while IFS= read -r w; do k="${w%%:*}:"; g=$(grep -F -- "$k" $p.got | awk -v k="$k" 'index($0,k)==1' | head -1)
  if [ "$w" = "$g" ]; then echo "ok $p $w"; else echo "FAIL $p want $w"; echo "  got $g"; bad=1; fi
 done < $p.want; head -5 $p.err
done
time "$B" text "file://$PWD/perf.html" | sed 's/^/perf: /'
export PUPPETEER_SKIP_DOWNLOAD=1; npm init -y >/dev/null; npm i --no-audit --no-fund @mermaid-js/mermaid-cli puppeteer 2>&1 | tail -2
echo "{\"executablePath\":\"$B\",\"args\":[\"--no-sandbox\"]}" > pp.json; echo 'flowchart LR; A[Start] --> B{OK?}; B -->|yes| C[Done]' > a.mmd
timeout 120 npx mmdc -p pp.json -i a.mmd -o a.svg 2>&1 | tail -5
node -e 'const s=require("fs").readFileSync("a.svg","utf8"); const f=[...s.matchAll(/<foreignObject([^>]*)>(.*?)<\/foreignObject>/gs)].map(m=>[+(/width="([^"]*)"/.exec(m[1])||[])[1],+(/height="([^"]*)"/.exec(m[1])||[])[1],m[2].replace(/<[^>]*>/g,"")]).filter(x=>x[2].trim()); console.log("mermaid: "+JSON.stringify(f)); const ok=f.length===4&&f.every(x=>x[0]>5&&x[1]>5); console.log(ok?"ok mermaid labels have a size":"FAIL mermaid labels"); process.exit(ok?0:1)' || bad=1
exit $bad
