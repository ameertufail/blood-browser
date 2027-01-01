#!/bin/bash
# The worker case of issue 443 through the built program, and what commits cost.
B="$HOME/.local/bin/blood-browser"; rc=0
LIB='const open = () => new Promise(r => { const q = indexedDB.open("d", 1); q.onupgradeneeded = () => q.result.createObjectStore("s"); q.onsuccess = () => r(q.result); });
const put = (db, key) => new Promise(r => { const t = db.transaction("s", "readwrite"); t.objectStore("s").put(1, key); t.oncomplete = () => r(); });
const keys = db => new Promise(r => { db.transaction("s").objectStore("s").getAllKeys().onsuccess = e => r(e.target.result); });'
GOT=$("$B" eval --html '<p>x</p>' --script '(async () => {
  const lib = `'"$LIB"'`;
  const worker = new Worker(URL.createObjectURL(new Blob([lib + `let db; onmessage = async e => { db ??= await open(); if (e.data) await put(db, e.data); postMessage(await keys(db)); };`])));
  const ask = key => new Promise(r => { worker.onmessage = e => r(e.data); worker.postMessage(key); });
  const { open, put, keys } = new Function(lib + "return { open, put, keys }")();
  const db = await open();
  await put(db, "page1");
  const out = {};
  out.workerAfterItsWrite = await ask("worker1");
  out.pageAfterWorkerWrite = await keys(db);
  await put(db, "page2");
  out.workerAfterPageWrite = await ask("");
  db.close();
  out.pageAfterReopen = await keys(await open());
  return out;
})()' http://example.test/ 2>&1 | tr -d ' \n')
WANT='{"workerAfterItsWrite":["page1","worker1"],"pageAfterWorkerWrite":["page1","worker1"],"workerAfterPageWrite":["page1","page2","worker1"],"pageAfterReopen":["page1","page2","worker1"]}'
[ "$GOT" = "$WANT" ] && echo "ok issue script: $GOT" || { echo "FAIL issue script: $GOT"; rc=1; }
for w in alone frame; do
  for n in 1 2 3; do
    T=$("$B" eval --timeout-ms 120000 --html '<p>x</p>' --script '(async () => { '"$LIB"'
      if ("'$w'" === "frame") document.body.append(document.createElement("iframe"));
      const db = await open(), t = performance.now();
      for (let i = 0; i < 1000; i++) await put(db, i);
      return Math.round(performance.now() - t); })()' http://example.test/ 2>&1 | tail -3 | tr '\n' ' ')
    echo "time 1000 commits, $w: $T ms"
  done
done
exit $rc
