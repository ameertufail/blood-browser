b=$HOME/.local/bin/blood-browser; rc=0
issue() { got=$("$b" eval "data:text/html,<!doctype html><body style=\"margin:0\"><div dir=\"rtl\" style=\"width:400px\"><div style=\"float:$1;width:60px;height:60px\"></div><div id=\"buttons\" style=\"display:$2;width:100px;height:20px;$3\"></div></div>" --script 'buttons.getBoundingClientRect().left+" "+getComputedStyle(buttons).marginRight' 2>&1 | tr -d '"\n'); if [ "$got" = "$4" ]; then echo "ok issue $*"; else echo "FAIL issue $*: $got"; rc=1; fi; }
for k in flex grid table flow-root 'block;overflow:hidden'; do
issue right "$k" margin-inline-start:auto '0 300px'
issue right "$k" margin-right:auto '0 300px'
issue left "$k" margin-right:auto '60 240px'
done
cat > probe.js <<'PROBE'
(()=>{const out=[];const F=(s,w,h)=>`<div style="float:${s};width:${w||60}px;height:${h||60}px"></div>`;
const t=(name,outer,pre,tag,style,post,attr)=>{const o=document.createElement('div');o.style.cssText='width:400px;position:relative;'+outer;if(attr)for(const k in attr)o.setAttribute(k,attr[k]);o.innerHTML=pre+`<${tag} class=x style="${style}"></${tag}>`+(post||'');document.body.append(o);const x=o.querySelector('.x'),a=x.getBoundingClientRect(),p=o.getBoundingClientRect(),c=getComputedStyle(x),n=v=>Math.round(v*100)/100;out.push(name+' | '+[n(a.left-p.left),n(a.top-p.top),n(a.width),c.marginLeft,c.marginRight,o.scrollWidth].join(' '));o.remove()};
const fx='display:flex;width:100px;height:20px;';
for(const d of ['rtl','ltr']){const D='direction:'+d+';';
for(const s of ['left','right'])for(const [n,m] of [['l','margin-left:auto'],['r','margin-right:auto'],['both','margin:0 auto'],['is','margin-inline-start:auto'],['ie','margin-inline-end:auto'],['l,r30','margin-left:auto;margin-right:30px'],['l,r80','margin-left:auto;margin-right:80px'],['r,l30','margin-right:auto;margin-left:30px'],['r,l80','margin-right:auto;margin-left:80px'],['r,l-20','margin-right:auto;margin-left:-20px'],['l,r-20','margin-left:auto;margin-right:-20px']]){
 t([d,s,n].join(' '),D,F(s),'div',fx+m);
 t([d,s,n,'auto-width'].join(' '),D,F(s),'div','display:flex;height:20px;'+m);
 t([d,s,n,'max-width'].join(' '),D,F(s),'div','display:flex;height:20px;max-width:100px;'+m);}
for(const m of ['margin-left:auto','margin-right:auto','margin:0 auto']){
 t([d,'two floats',m].join(' '),D,F('left',50)+F('right',70),'div',fx+m);
 t([d,'drops below',m].join(' '),D,F('left',350,30),'div',fx+m);
 t([d,'drops to wider',m].join(' '),D,F('right',60,80)+F('left',300,30),'div',fx+m);
 t([d,'tall passes float2',m].join(' '),D,F('right',40,20)+F('right',340,20),'div','display:flex;width:100px;height:60px;'+m);
 t([d,'too wide',m].join(' '),D,F('left'),'div','display:flex;height:20px;width:500px;'+m);
 t([d,'exact fit',m].join(' '),D,F('left'),'div','display:flex;height:20px;width:340px;'+m);
 t([d,'padding scroll',m].join(' '),D+'overflow:auto;padding:0 15px;',F('left'),'div',fx+m);
 t([d,'percent',m].join(' '),D,F('right'),'div','display:flex;height:20px;width:33.3%;'+m);
 t([d,'relative',m].join(' '),D,F('right'),'div',fx+'position:relative;left:7px;'+m);
 t([d,'box own dir ltr',m].join(' '),D,F('right'),'div',fx+'direction:ltr;'+m);
 t([d,'box own dir rtl',m].join(' '),D,F('right'),'div',fx+'direction:rtl;'+m);
 t([d,'clear',m].join(' '),D,F('right'),'div',fx+'clear:both;'+m);
 t([d,'justify-self end',m].join(' '),D,F('right'),'div',fx+'justify-self:end;'+m);
 t([d,'nested float from outside',m].join(' '),D,F('right')+'<div style="padding:0 20px">','div',fx+m,'</div>');
 t([d,'flow-root auto float h',m].join(' '),D,F('right'),'div','display:table;height:20px;width:100px;'+m);
 t([d,'fieldset',m].join(' '),D,F('right'),'fieldset','width:100px;height:20px;padding:0;border:0;min-width:0;'+m);
 t([d,'hr',m].join(' '),D,F('right'),'hr','width:100px;'+m);
 t([d,'block img',m].join(' '),D,F('right'),'canvas','display:block;width:100px;height:20px;'+m);
 t([d,'canvas auto size',m].join(' '),D,F('right'),'canvas','display:block;'+m);
 t([d,'table auto',m].join(' '),D,F('left'),'table','width:auto;height:20px;border:3px solid;'+m);
 t([d,'columns',m].join(' '),D,F('right'),'div','columns:2;width:100px;height:20px;'+m);
 t([d,'vertical child',m].join(' '),D,F('right'),'div','writing-mode:vertical-rl;width:100px;height:20px;'+m);
 t([d,'border-box',m].join(' '),D,F('right'),'div',fx+'border:5px solid;box-sizing:content-box;'+m);
 t([d,'align center',m].join(' '),D,F('right'),'div',fx+m,'',{align:'center'});
}
for(const wm of ['vertical-rl','vertical-lr'])for(const m of ['margin-top:auto','margin-bottom:auto','margin:auto 0'])t([d,wm,m].join(' '),D+'writing-mode:'+wm+';height:400px;',F('right',30,60),'div','display:flow-root;width:20px;height:100px;'+m);
}
for(const d of ['rtl','ltr'])for(const al of ['left','center','right'])t('LEGACY '+d+' align='+al,'direction:'+d,F(d=='rtl'?'right':'left'),'div',fx,'',{align:al});
{const h=document.createElement('div');h.style.width='400px';h.style.position='relative';document.body.append(h);const r=h.attachShadow({mode:'open'});r.innerHTML='<div dir=rtl>'+F('right')+'<slot></slot></div>';h.innerHTML='<div style="'+fx+'margin-right:auto"></div>';const x=h.firstChild,q=()=>x.getBoundingClientRect().left-h.getBoundingClientRect().left+' '+getComputedStyle(x).marginLeft+' '+getComputedStyle(x).marginRight;const w=[q()];x.style.marginRight='0px';w.push(q());x.style.marginRight='auto';w.push(q());r.firstChild.firstChild.style.float='left';w.push(q());r.firstChild.firstChild.style.display='none';w.push(q());r.firstChild.firstChild.style.display='';x.style.width='120px';w.push(q());r.firstChild.style.width='300px';w.push(q());out.push('slot, changes | '+w.join(', '));h.remove()}
return out.join('\n')})()
PROBE
cat > edge.txt <<'EDGE'
rtl left l | 300 0 100 300px 0px 400
rtl left l auto-width | 60 0 340 60px 0px 400
rtl left l max-width | 300 0 100 300px 0px 400
rtl left r | 60 0 100 0px 240px 400
rtl left r auto-width | 60 0 340 0px 0px 400
rtl left r max-width | 60 0 100 0px 240px 400
rtl left both | 180 0 100 180px 120px 400
rtl left both auto-width | 60 0 340 60px 0px 400
rtl left both max-width | 180 0 100 180px 120px 400
rtl left is | 60 0 100 0px 240px 400
rtl left is auto-width | 60 0 340 0px 0px 400
rtl left is max-width | 60 0 100 0px 240px 400
rtl left ie | 300 0 100 300px 0px 400
rtl left ie auto-width | 60 0 340 60px 0px 400
rtl left ie max-width | 300 0 100 300px 0px 400
rtl left l,r30 | 270 0 100 270px 30px 400
rtl left l,r30 auto-width | 60 0 310 60px 30px 400
rtl left l,r30 max-width | 270 0 100 270px 30px 400
rtl left l,r80 | 220 0 100 220px 80px 400
rtl left l,r80 auto-width | 60 0 260 60px 80px 400
rtl left l,r80 max-width | 220 0 100 220px 80px 400
rtl left r,l30 | 60 0 100 30px 240px 400
rtl left r,l30 auto-width | 60 0 340 30px 0px 400
rtl left r,l30 max-width | 60 0 100 30px 240px 400
rtl left r,l80 | 80 0 100 80px 220px 400
rtl left r,l80 auto-width | 80 0 320 80px 0px 400
rtl left r,l80 max-width | 80 0 100 80px 220px 400
rtl left r,l-20 | 60 0 100 -20px 240px 400
rtl left r,l-20 auto-width | 60 0 340 -20px 0px 400
rtl left r,l-20 max-width | 60 0 100 -20px 240px 400
rtl left l,r-20 | 300 0 100 300px -20px 400
rtl left l,r-20 auto-width | 60 0 340 60px -20px 400
rtl left l,r-20 max-width | 300 0 100 300px -20px 400
rtl right l | 240 0 100 240px 0px 400
rtl right l auto-width | 0 0 340 0px 0px 400
rtl right l max-width | 240 0 100 240px 0px 400
rtl right r | 0 0 100 0px 300px 400
rtl right r auto-width | 0 0 340 0px 60px 400
rtl right r max-width | 0 0 100 0px 300px 400
rtl right both | 120 0 100 120px 180px 400
rtl right both auto-width | 0 0 340 0px 60px 400
rtl right both max-width | 120 0 100 120px 180px 400
rtl right is | 0 0 100 0px 300px 400
rtl right is auto-width | 0 0 340 0px 60px 400
rtl right is max-width | 0 0 100 0px 300px 400
rtl right ie | 240 0 100 240px 0px 400
rtl right ie auto-width | 0 0 340 0px 0px 400
rtl right ie max-width | 240 0 100 240px 0px 400
rtl right l,r30 | 240 0 100 240px 30px 400
rtl right l,r30 auto-width | 0 0 340 0px 30px 400
rtl right l,r30 max-width | 240 0 100 240px 30px 400
rtl right l,r80 | 220 0 100 220px 80px 400
rtl right l,r80 auto-width | 0 0 320 0px 80px 400
rtl right l,r80 max-width | 220 0 100 220px 80px 400
rtl right r,l30 | 30 0 100 30px 270px 400
rtl right r,l30 auto-width | 30 0 310 30px 60px 400
rtl right r,l30 max-width | 30 0 100 30px 270px 400
rtl right r,l80 | 80 0 100 80px 220px 400
rtl right r,l80 auto-width | 80 0 260 80px 60px 400
rtl right r,l80 max-width | 80 0 100 80px 220px 400
rtl right r,l-20 | 0 0 100 -20px 300px 400
rtl right r,l-20 auto-width | 0 0 340 -20px 60px 400
rtl right r,l-20 max-width | 0 0 100 -20px 300px 400
rtl right l,r-20 | 240 0 100 240px -20px 400
rtl right l,r-20 auto-width | 0 0 340 0px -20px 400
rtl right l,r-20 max-width | 240 0 100 240px -20px 400
rtl two floats margin-left:auto | 230 0 100 230px 0px 400
rtl drops below margin-left:auto | 300 30 100 300px 0px 400
rtl drops to wider margin-left:auto | 240 30 100 240px 0px 400
rtl tall passes float2 margin-left:auto | 300 20 100 300px 0px 400
rtl too wide margin-left:auto | -100 60 500 -100px 0px 500
rtl exact fit margin-left:auto | 60 0 340 60px 0px 400
rtl padding scroll margin-left:auto | 315 0 100 300px 0px 430
rtl percent margin-left:auto | 206.81 0 133.19 206.812px 0px 400
rtl relative margin-left:auto | 247 0 100 240px 0px 400
rtl box own dir ltr margin-left:auto | 240 0 100 240px 0px 400
rtl box own dir rtl margin-left:auto | 240 0 100 240px 0px 400
rtl clear margin-left:auto | 300 60 100 300px 0px 400
rtl justify-self end margin-left:auto | 240 0 100 240px 0px 400
rtl nested float from outside margin-left:auto | 240 0 100 220px 0px 400
rtl flow-root auto float h margin-left:auto | 240 0 100 240px 0px 400
rtl fieldset margin-left:auto | 240 0 100 240px 2px 400
rtl hr margin-left:auto | 119 0 102 119px 179px 400
rtl block img margin-left:auto | 240 0 100 240px 0px 400
rtl canvas auto size margin-left:auto | 40 0 300 40px 0px 400
rtl table auto margin-left:auto | 394 0 6 394px 0px 400
rtl columns margin-left:auto | 240 0 100 240px 0px 400
rtl vertical child margin-left:auto | 240 0 100 240px 0px 400
rtl border-box margin-left:auto | 230 0 110 230px 0px 400
rtl align center margin-left:auto | 240 0 100 240px 0px 400
rtl two floats margin-right:auto | 50 0 100 0px 250px 400
rtl drops below margin-right:auto | 0 30 100 0px 300px 400
rtl drops to wider margin-right:auto | 0 30 100 0px 300px 400
rtl tall passes float2 margin-right:auto | 0 20 100 0px 300px 400
rtl too wide margin-right:auto | -100 60 500 0px 0px 500
rtl exact fit margin-right:auto | 60 0 340 0px 0px 400
rtl padding scroll margin-right:auto | 75 0 100 0px 240px 430
rtl percent margin-right:auto | 0 0 133.19 0px 266.812px 400
rtl relative margin-right:auto | 7 0 100 0px 300px 400
rtl box own dir ltr margin-right:auto | 0 0 100 0px 300px 400
rtl box own dir rtl margin-right:auto | 0 0 100 0px 300px 400
rtl clear margin-right:auto | 0 60 100 0px 300px 400
rtl justify-self end margin-right:auto | 0 0 100 0px 300px 400
rtl nested float from outside margin-right:auto | 20 0 100 0px 260px 400
rtl flow-root auto float h margin-right:auto | 0 0 100 0px 300px 400
rtl fieldset margin-right:auto | 2 0 100 2px 298px 400
rtl hr margin-right:auto | 119 0 102 119px 179px 400
rtl block img margin-right:auto | 0 0 100 0px 300px 400
rtl canvas auto size margin-right:auto | 0 0 300 0px 100px 400
rtl table auto margin-right:auto | 60 0 6 0px 334px 400
rtl columns margin-right:auto | 0 0 100 0px 300px 400
rtl vertical child margin-right:auto | 0 0 100 0px 300px 400
rtl border-box margin-right:auto | 0 0 110 0px 290px 400
rtl align center margin-right:auto | 0 0 100 0px 300px 400
rtl two floats margin:0 auto | 140 0 100 140px 160px 400
rtl drops below margin:0 auto | 150 30 100 150px 150px 400
rtl drops to wider margin:0 auto | 120 30 100 120px 180px 400
rtl tall passes float2 margin:0 auto | 150 20 100 150px 150px 400
rtl too wide margin:0 auto | -100 60 500 -100px 0px 500
rtl exact fit margin:0 auto | 60 0 340 60px 0px 400
rtl padding scroll margin:0 auto | 195 0 100 180px 120px 430
rtl percent margin:0 auto | 103.41 0 133.19 103.406px 163.406px 400
rtl relative margin:0 auto | 127 0 100 120px 180px 400
rtl box own dir ltr margin:0 auto | 120 0 100 120px 180px 400
rtl box own dir rtl margin:0 auto | 120 0 100 120px 180px 400
rtl clear margin:0 auto | 150 60 100 150px 150px 400
rtl justify-self end margin:0 auto | 120 0 100 120px 180px 400
rtl nested float from outside margin:0 auto | 130 0 100 110px 150px 400
rtl flow-root auto float h margin:0 auto | 120 0 100 120px 180px 400
rtl fieldset margin:0 auto | 120 0 100 120px 180px 400
rtl hr margin:0 auto | 119 0 102 119px 179px 400
rtl block img margin:0 auto | 120 0 100 120px 180px 400
rtl canvas auto size margin:0 auto | 20 0 300 20px 80px 400
rtl table auto margin:0 auto | 227 0 6 227px 167px 400
rtl columns margin:0 auto | 120 0 100 120px 180px 400
rtl vertical child margin:0 auto | 120 0 100 120px 180px 400
rtl border-box margin:0 auto | 115 0 110 115px 175px 400
rtl align center margin:0 auto | 120 0 100 120px 180px 400
rtl vertical-rl margin-top:auto | 380 240 20 0px 0px 400
rtl vertical-rl margin-bottom:auto | 380 0 20 0px 0px 400
rtl vertical-rl margin:auto 0 | 380 120 20 0px 0px 400
rtl vertical-lr margin-top:auto | 0 240 20 0px 0px 400
rtl vertical-lr margin-bottom:auto | 0 0 20 0px 0px 400
rtl vertical-lr margin:auto 0 | 0 120 20 0px 0px 400
ltr left l | 300 0 100 300px 0px 400
ltr left l auto-width | 60 0 340 60px 0px 400
ltr left l max-width | 300 0 100 300px 0px 400
ltr left r | 60 0 100 0px 240px 400
ltr left r auto-width | 60 0 340 0px 0px 400
ltr left r max-width | 60 0 100 0px 240px 400
ltr left both | 180 0 100 180px 120px 400
ltr left both auto-width | 60 0 340 60px 0px 400
ltr left both max-width | 180 0 100 180px 120px 400
ltr left is | 300 0 100 300px 0px 400
ltr left is auto-width | 60 0 340 60px 0px 400
ltr left is max-width | 300 0 100 300px 0px 400
ltr left ie | 60 0 100 0px 240px 400
ltr left ie auto-width | 60 0 340 0px 0px 400
ltr left ie max-width | 60 0 100 0px 240px 400
ltr left l,r30 | 270 0 100 270px 30px 400
ltr left l,r30 auto-width | 60 0 310 60px 30px 400
ltr left l,r30 max-width | 270 0 100 270px 30px 400
ltr left l,r80 | 220 0 100 220px 80px 400
ltr left l,r80 auto-width | 60 0 260 60px 80px 400
ltr left l,r80 max-width | 220 0 100 220px 80px 400
ltr left r,l30 | 60 0 100 30px 240px 400
ltr left r,l30 auto-width | 60 0 340 30px 0px 400
ltr left r,l30 max-width | 60 0 100 30px 240px 400
ltr left r,l80 | 80 0 100 80px 220px 400
ltr left r,l80 auto-width | 80 0 320 80px 0px 400
ltr left r,l80 max-width | 80 0 100 80px 220px 400
ltr left r,l-20 | 60 0 100 -20px 240px 400
ltr left r,l-20 auto-width | 60 0 340 -20px 0px 400
ltr left r,l-20 max-width | 60 0 100 -20px 240px 400
ltr left l,r-20 | 300 0 100 300px -20px 400
ltr left l,r-20 auto-width | 60 0 340 60px -20px 400
ltr left l,r-20 max-width | 300 0 100 300px -20px 400
ltr right l | 240 0 100 240px 0px 400
ltr right l auto-width | 0 0 340 0px 0px 400
ltr right l max-width | 240 0 100 240px 0px 400
ltr right r | 0 0 100 0px 300px 400
ltr right r auto-width | 0 0 340 0px 60px 400
ltr right r max-width | 0 0 100 0px 300px 400
ltr right both | 120 0 100 120px 180px 400
ltr right both auto-width | 0 0 340 0px 60px 400
ltr right both max-width | 120 0 100 120px 180px 400
ltr right is | 240 0 100 240px 0px 400
ltr right is auto-width | 0 0 340 0px 0px 400
ltr right is max-width | 240 0 100 240px 0px 400
ltr right ie | 0 0 100 0px 300px 400
ltr right ie auto-width | 0 0 340 0px 60px 400
ltr right ie max-width | 0 0 100 0px 300px 400
ltr right l,r30 | 240 0 100 240px 30px 400
ltr right l,r30 auto-width | 0 0 340 0px 30px 400
ltr right l,r30 max-width | 240 0 100 240px 30px 400
ltr right l,r80 | 220 0 100 220px 80px 400
ltr right l,r80 auto-width | 0 0 320 0px 80px 400
ltr right l,r80 max-width | 220 0 100 220px 80px 400
ltr right r,l30 | 30 0 100 30px 270px 400
ltr right r,l30 auto-width | 30 0 310 30px 60px 400
ltr right r,l30 max-width | 30 0 100 30px 270px 400
ltr right r,l80 | 80 0 100 80px 220px 400
ltr right r,l80 auto-width | 80 0 260 80px 60px 400
ltr right r,l80 max-width | 80 0 100 80px 220px 400
ltr right r,l-20 | 0 0 100 -20px 300px 400
ltr right r,l-20 auto-width | 0 0 340 -20px 60px 400
ltr right r,l-20 max-width | 0 0 100 -20px 300px 400
ltr right l,r-20 | 240 0 100 240px -20px 400
ltr right l,r-20 auto-width | 0 0 340 0px -20px 400
ltr right l,r-20 max-width | 240 0 100 240px -20px 400
ltr two floats margin-left:auto | 230 0 100 230px 0px 400
ltr drops below margin-left:auto | 300 30 100 300px 0px 400
ltr drops to wider margin-left:auto | 240 30 100 240px 0px 400
ltr tall passes float2 margin-left:auto | 300 20 100 300px 0px 400
ltr too wide margin-left:auto | 0 60 500 0px 0px 500
ltr exact fit margin-left:auto | 60 0 340 60px 0px 400
ltr padding scroll margin-left:auto | 315 0 100 300px 0px 430
ltr percent margin-left:auto | 206.81 0 133.19 206.812px 0px 400
ltr relative margin-left:auto | 247 0 100 240px 0px 400
ltr box own dir ltr margin-left:auto | 240 0 100 240px 0px 400
ltr box own dir rtl margin-left:auto | 240 0 100 240px 0px 400
ltr clear margin-left:auto | 300 60 100 300px 0px 400
ltr justify-self end margin-left:auto | 240 0 100 240px 0px 400
ltr nested float from outside margin-left:auto | 240 0 100 220px 0px 400
ltr flow-root auto float h margin-left:auto | 240 0 100 240px 0px 400
ltr fieldset margin-left:auto | 240 0 100 240px 2px 400
ltr hr margin-left:auto | 119 0 102 119px 179px 400
ltr block img margin-left:auto | 240 0 100 240px 0px 400
ltr canvas auto size margin-left:auto | 40 0 300 40px 0px 400
ltr table auto margin-left:auto | 394 0 6 394px 0px 400
ltr columns margin-left:auto | 240 0 100 240px 0px 400
ltr vertical child margin-left:auto | 240 0 100 240px 0px 400
ltr border-box margin-left:auto | 230 0 110 230px 0px 400
ltr align center margin-left:auto | 240 0 100 240px 0px 400
ltr two floats margin-right:auto | 50 0 100 0px 250px 400
ltr drops below margin-right:auto | 0 30 100 0px 300px 400
ltr drops to wider margin-right:auto | 0 30 100 0px 300px 400
ltr tall passes float2 margin-right:auto | 0 20 100 0px 300px 400
ltr too wide margin-right:auto | 0 60 500 0px -100px 500
ltr exact fit margin-right:auto | 60 0 340 0px 0px 400
ltr padding scroll margin-right:auto | 75 0 100 0px 240px 430
ltr percent margin-right:auto | 0 0 133.19 0px 266.812px 400
ltr relative margin-right:auto | 7 0 100 0px 300px 400
ltr box own dir ltr margin-right:auto | 0 0 100 0px 300px 400
ltr box own dir rtl margin-right:auto | 0 0 100 0px 300px 400
ltr clear margin-right:auto | 0 60 100 0px 300px 400
ltr justify-self end margin-right:auto | 0 0 100 0px 300px 400
ltr nested float from outside margin-right:auto | 20 0 100 0px 260px 400
ltr flow-root auto float h margin-right:auto | 0 0 100 0px 300px 400
ltr fieldset margin-right:auto | 2 0 100 2px 298px 400
ltr hr margin-right:auto | 119 0 102 119px 179px 400
ltr block img margin-right:auto | 0 0 100 0px 300px 400
ltr canvas auto size margin-right:auto | 0 0 300 0px 100px 400
ltr table auto margin-right:auto | 60 0 6 0px 334px 400
ltr columns margin-right:auto | 0 0 100 0px 300px 400
ltr vertical child margin-right:auto | 0 0 100 0px 300px 400
ltr border-box margin-right:auto | 0 0 110 0px 290px 400
ltr align center margin-right:auto | 0 0 100 0px 300px 400
ltr two floats margin:0 auto | 140 0 100 140px 160px 400
ltr drops below margin:0 auto | 150 30 100 150px 150px 400
ltr drops to wider margin:0 auto | 120 30 100 120px 180px 400
ltr tall passes float2 margin:0 auto | 150 20 100 150px 150px 400
ltr too wide margin:0 auto | 0 60 500 0px -100px 500
ltr exact fit margin:0 auto | 60 0 340 60px 0px 400
ltr padding scroll margin:0 auto | 195 0 100 180px 120px 430
ltr percent margin:0 auto | 103.41 0 133.19 103.406px 163.406px 400
ltr relative margin:0 auto | 127 0 100 120px 180px 400
ltr box own dir ltr margin:0 auto | 120 0 100 120px 180px 400
ltr box own dir rtl margin:0 auto | 120 0 100 120px 180px 400
ltr clear margin:0 auto | 150 60 100 150px 150px 400
ltr justify-self end margin:0 auto | 120 0 100 120px 180px 400
ltr nested float from outside margin:0 auto | 130 0 100 110px 150px 400
ltr flow-root auto float h margin:0 auto | 120 0 100 120px 180px 400
ltr fieldset margin:0 auto | 120 0 100 120px 180px 400
ltr hr margin:0 auto | 119 0 102 119px 179px 400
ltr block img margin:0 auto | 120 0 100 120px 180px 400
ltr canvas auto size margin:0 auto | 20 0 300 20px 80px 400
ltr table auto margin:0 auto | 227 0 6 227px 167px 400
ltr columns margin:0 auto | 120 0 100 120px 180px 400
ltr vertical child margin:0 auto | 120 0 100 120px 180px 400
ltr border-box margin:0 auto | 115 0 110 115px 175px 400
ltr align center margin:0 auto | 120 0 100 120px 180px 400
ltr vertical-rl margin-top:auto | 380 240 20 0px 0px 400
ltr vertical-rl margin-bottom:auto | 380 0 20 0px 0px 400
ltr vertical-rl margin:auto 0 | 380 120 20 0px 0px 400
ltr vertical-lr margin-top:auto | 0 240 20 0px 0px 400
ltr vertical-lr margin-bottom:auto | 0 0 20 0px 0px 400
ltr vertical-lr margin:auto 0 | 0 120 20 0px 0px 400
LEGACY rtl align=left | 0 0 100 0px 0px 400
LEGACY rtl align=center | 120 0 100 0px 0px 400
LEGACY rtl align=right | 240 0 100 0px 0px 400
LEGACY ltr align=left | 60 0 100 0px 0px 400
LEGACY ltr align=center | 180 0 100 0px 0px 400
LEGACY ltr align=right | 300 0 100 0px 0px 400
slot, changes | 0 0px 300px, 240 0px 0px, 0 0px 300px, 60 0px 240px, 0 0px 300px, 60 0px 220px, 60 0px 120px
EDGE
"$b" eval --html '<!doctype html><body style="margin:0">' --script "$(cat probe.js)" > raw.txt 2>&1
python3 - <<'PY'
import json
s=open('raw.txt').read().strip()
try: s=json.loads(s)
except Exception: pass
m=dict(l.split(' | ',1) for l in s.split('\n') if ' | ' in l)
n=0
for l in open('edge.txt').read().strip().split('\n'):
    k,v=l.split(' | ',1)
    if m.get(k)==v: n+=1
    else: print('DIFF',k,'| edge',v,'| blood',m.get(k))
print('probe cases equal to Edge:',n)
PY
exit $rc
