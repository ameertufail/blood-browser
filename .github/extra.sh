b=$HOME/.local/bin/blood-browser; rc=0
t() { got=$("$b" eval --html "$2" --script "$3" 2>&1 | tr -d ' \n'); if [ "$got" = "$4" ]; then echo "ok $1"; else echo "FAIL $1: $got"; rc=1; fi; }
t rename '<body><form><input name=prior></form>' '(()=>{const e=document.body.firstElementChild; const x=e.prior;x.remove();x.name="nextName";e.append(x);return [e.prior===x,e.nextName===x]})()' '[false,true]'
t replace '<body><form><img name=group><img name=group></form>' '(()=>{const e=document.body.firstElementChild; const old=e.group;e.innerHTML="<input name=group><input name=group>";return [old.length,e.group.length,e.elements.namedItem("group").length]})()' '[0,2,2]'
t row '<body><table><tbody><tr></tr></tbody></table>' '(()=>{const e=document.body.firstElementChild; const r=document.createRange(),o=new MutationObserver(()=>{});r.selectNode(e.rows[0]);o.observe(e,{childList:true,subtree:true});e.insertRow(0).insertCell();return [e.rows.length,r.endOffset,o.takeRecords().length]})()' '[2,2,2]'
t option '<body><select><option>A<option>B</select>' '(()=>{const e=document.body.firstElementChild; const r=document.createRange(),o=new MutationObserver(()=>{});r.selectNode(e.options[1]);o.observe(e,{childList:true});e.remove(0);return [e.length,r.endOffset,o.takeRecords().length]})()' '[1,1,1]'
t output '<body><output>0</output>' '(()=>{const e=document.body.firstElementChild; const r=document.createRange(),o=new MutationObserver(()=>{});r.selectNodeContents(e.firstChild);o.observe(e,{childList:true});e.value="1";return [r.startContainer===e,r.endOffset,o.takeRecords().length]})()' '[true,0,1]'
for n in 0 50 500; do
echo "names=$n [insert 5000 ms, remove 5000 ms]: $("$b" eval --html '<body><form></form><div></div>' --script "(()=>{const f=document.body.firstChild,d=document.body.lastChild;for(let i=0;i<$n;i++){const x=document.createElement('input');x.name='n'+i;f.append(x)}for(let i=0;i<$n;i++)f['n'+i];const l=[];for(let i=0;i<5000;i++)l.push(document.createElement('p'));let a=performance.now();for(const p of l)d.append(p);let b=performance.now();for(const p of l)p.remove();return [b-a,performance.now()-b]})()" 2>&1 | tr -d '\n')"
done
room=$(python3 tools/type_graph_room.py 2>&1) && echo "ok room" || { echo "FAIL room"; rc=1; }; echo "$room" | tail -3
exit $rc
