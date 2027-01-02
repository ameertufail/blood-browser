#!/bin/bash
B="$HOME/.local/bin/blood-browser"; rc=0
node tests/apis/compare.mjs "$B" offline_audio globals > c.txt 2>&1 || true; cat c.txt
if grep -q '^offline_audio: 19/19' c.txt; then echo "ok offline audio as Chrome"; else echo "FAIL offline audio as Chrome"; rc=1; fi
cat > tone.html <<'H'
<!doctype html><p id="live"></p><p id="offline"></p><script>
try { const ctx = new AudioContext(); live.textContent = 'AudioContext: ' + ctx.state; } catch (e) { live.textContent = 'AudioContext: ' + e; }
(async () => { try {
 const ctx = new OfflineAudioContext(1, 4410, 44100), osc = ctx.createOscillator(), gain = ctx.createGain();
 osc.connect(gain).connect(ctx.destination); osc.start();
 const buf = await ctx.startRendering();
 offline.textContent = 'Offline peak: ' + Math.max(...buf.getChannelData(0)).toFixed(2);
} catch (e) { offline.textContent = 'Offline: ' + e; } })();
</script>
H
python3 -m http.server 8123 --bind 127.0.0.1 >/dev/null 2>&1 & S=$!; sleep 1
"$B" text http://127.0.0.1:8123/tone.html | tee t.txt
if grep -q 'Offline peak: 1.00' t.txt; then echo "ok issue page"; else echo "FAIL issue page"; rc=1; fi
"$B" eval --script '(async()=>{const r=[];for(const n of [1,20]){const c=new OfflineAudioContext(1,441000,44100);for(let i=0;i<n;i++){const o=c.createOscillator();o.type="sawtooth";o.frequency.value=100+i;o.connect(c.destination);o.start()}const t=performance.now();await c.startRendering();r.push(n+" notes of 10 s: "+Math.round(performance.now()-t)+" ms")}return r.join("; ")})()' http://127.0.0.1:8123/tone.html
kill $S; exit $rc
