import assert from 'node:assert/strict';
import fs from 'node:fs';

// Another try after a failure that may pass, with --retries.
export function retries({site,add,cli,tmp}) {
  // Busy once, then fine. A page without the element is asked for only once.
  function busy(path,times) {
    const seen = {hits:0};
    seen.url = site.route(path,(_,r)=>{
      const wait = seen.hits++ < times;
      r.writeHead(wait?503:200,{'content-type':'text/html'});
      r.end(wait?'<p>Busy</p>':'<p>Ready</p>');
    });
    return seen;
  }
  add('retries/one',async()=>{
    const page = busy('/retries/one',1);
    const c = await cli(['text','--retries','2',page.url]);
    assert.deepEqual([c.code,c.stderr,c.stdout.toString().trim(),page.hits],[0,'','Ready',2]);
  });
  add('retries/cookie-jar',async()=>{
    const jar = tmp+'/retry-cookies.json';
    const seen = [];
    const url = site.route('/retries/cookie-jar',(q,r)=>{
      seen.push(q.headers.cookie);
      const ready = q.headers.cookie === 'route=ready';
      if (seen.length === 1) r.setHeader('Set-Cookie','route=ready; Path=/');
      r.writeHead(ready?200:503,{'content-type':'text/html'});
      r.end(ready?'<p>Ready</p>':'<p>Busy</p>');
    });
    const c = await cli(['text','--cookie-jar',jar,'--retries','1',url]);
    assert.deepEqual(seen,[undefined,'route=ready']);
    assert.deepEqual([c.code,c.stderr,c.stdout.toString().trim()],[0,'','Ready']);
    const cookies = JSON.parse(fs.readFileSync(jar,'utf8'));
    assert(cookies.some(c=>c.name==='route' && c.value==='ready'));
  });
  add('retries/batch',async()=>{
    const slow = busy('/retries/first',1), fine = busy('/retries/second',0), down = busy('/retries/third',9);
    const c = await cli(['text','-j','3','--retries','1',slow.url,fine.url,down.url]);
    assert.equal(c.code,0,c.stderr);
    assert.deepEqual(c.stdout.toString().trim().split('\n').map(s=>JSON.parse(s).content.trim()),['Ready','Ready','Busy']);
    assert.deepEqual([slow.hits,fine.hits,down.hits],[2,1,2]);
  });
  add('retries/selector',async()=>{
    const page = busy('/retries/lost',0);
    const c = await cli(['text','--retries','2','--selector','#lost',page.url]);
    assert.deepEqual([c.code,page.hits],[6,1]);
    assert(c.stderr.startsWith('blood-browser: page 1: no_such_element: nothing matches #lost'),c.stderr);
  });
}
