#!/bin/bash
# A page whose picture never answers: one page, a batch and the service.
cat > /tmp/mw.mjs <<'J'
import http from 'node:http';import {execFile,spawn} from 'node:child_process';
const bin=process.env.HOME+'/.local/bin/blood-browser';let bad=0;
const check=(n,ok,x='')=>{console.log((ok?'ok ':'FAIL ')+n+(ok?'':' '+x));if(!ok)bad=1};
const run=(...a)=>new Promise(r=>{const t=Date.now();execFile(bin,a,{timeout:60000},(e,out,err)=>r({code:e?e.code:0,out,err,ms:Date.now()-t}))});
const srv=http.createServer((q,s)=>{if(q.url.startsWith('/page')){s.setHeader('content-type','text/html');s.end('<!doctype html><p>price 42</p><script async src=/hang></script><p>end</p>')}
 else if(q.url=='/away'){s.setHeader('content-type','text/html');s.end('<!doctype html><p>price 42</p><script>location="/never"</script>')}
 else if(q.url=='/busy'){s.setHeader('content-type','text/html');s.end('<!doctype html><p>price 42</p><script>onload=()=>{for(;;);}</script>')}
 else if(q.url=='/paper'){s.setHeader('content-type','text/html');s.end('<!doctype html><style>@page{size:500px 600px;margin:50px}body{margin:0}section{container-type:inline-size}div{height:50px}@container (min-width:450px){div{background:url(/hang.png)}}</style><section><div></div></section><b style="display:block;width:500px">wide</b>')}
 else if(q.url=='/part'){s.setHeader('content-type','text/html');s.write('<!doctype html><p>price 42</p><p>more')}});
await new Promise(r=>srv.listen(0,'127.0.0.1',r));const b='http://127.0.0.1:'+srv.address().port;
const show=o=>JSON.stringify(o).slice(0,600);
let o=await run('text','--max-wait-ms','800','--timeout','20000',b+'/page');
check('one page',o.code===0&&o.out.includes('price 42')&&o.err.includes('stopped loading')&&o.ms<8000,show(o));
o=await run('text','--max-wait-ms','800','--timeout','20000',b+'/part');
check('half a document',o.code===0&&o.out.includes('price 42')&&o.out.includes('more')&&o.ms<8000,show(o));
o=await run('text','--max-wait-ms','800','--timeout','20000','--json',b+'/page1',b+'/page2');
check('batch',o.code===0&&o.out.split('price 42').length===3&&o.ms<10000,show(o));
o=await run('text','--max-wait-ms','800','--timeout','20000',b+'/never');
check('no answer is a timeout',o.code===5&&o.ms<8000,show(o));
o=await run('text','--max-wait-ms','800','--timeout','20000',b+'/away');
check('a redirect without an answer is a timeout',o.code===5&&o.ms<8000,show(o));
o=await run('text','--max-wait-ms','800','--timeout','20000',b+'/busy');
check('a busy script',o.code===0&&o.out.includes('price 42')&&o.err.includes('stopped loading')&&o.ms<8000,show(o));
o=await run('pdf','--max-wait-ms','800','--timeout','20000','-o','/tmp/mw.pdf',b+'/paper');
check('a picture only the paper asks for',o.code===0&&o.err.includes('stopped loading')&&o.ms<8000,show(o));
o=await run('text','--timeout','1500','--json',b+'/page1',b+'/page2');
console.log('INFO batch with only --timeout 1500:',show(o));
const port=18471,s=spawn(bin,['serve','--port',String(port),'--workers','1'],{stdio:'ignore'}),api='http://127.0.0.1:'+port;
try{for(let i=0;i<100;i++){if(await fetch(api+'/ready').then(r=>r.ok,()=>false))break;await new Promise(r=>setTimeout(r,100))}
 const ask=body=>fetch(api+'/v1/text',{method:'POST',headers:{'content-type':'application/json'},body:JSON.stringify(body)}).then(async r=>({status:r.status,note:r.headers.get('x-blood-note'),text:await r.text()}));
 let r=await ask({url:b+'/page',max_wait_ms:800,timeout_ms:20000,json:false});
 check('service',r.status===200&&r.text.includes('price 42')&&(r.note||'').includes('stopped loading'),show(r));
 r=await ask({url:b+'/page',timeout_ms:1500,json:false});console.log('INFO service with only timeout_ms 1500:',show(r));
}finally{s.kill();srv.closeAllConnections();srv.close()}
process.exit(bad);
J
node /tmp/mw.mjs
