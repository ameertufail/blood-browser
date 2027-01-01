cat > /tmp/v.mjs <<J
import { spawn } from 'node:child_process';
import { decode } from '$PWD/tests/lab/png.mjs';
J
cat >> /tmp/v.mjs <<'J'
const b = spawn(process.env.HOME + '/.local/bin/blood-browser', ['--headless=new', '--remote-debugging-pipe', '--no-startup-window'], { stdio: ['ignore', 'inherit', 'inherit', 'pipe', 'pipe'] });
let id = 0, buf = Buffer.alloc(0), bad = 0; const wait = new Map(), ev = [];
b.stdio[4].on('data', d => { buf = Buffer.concat([buf, d]); let i; while ((i = buf.indexOf(0)) >= 0) { const m = JSON.parse(buf.subarray(0, i)); buf = buf.subarray(i + 1); if (m.id) wait.get(m.id)(m); else ev.push(m); } });
const send = (method, params = {}, sessionId) => new Promise(r => { const n = ++id; wait.set(n, r); b.stdio[3].write(JSON.stringify({ id: n, method, params, sessionId }) + '\0'); });
const ok = (c, s) => { console.log((c ? 'ok ' : 'FAIL ') + s); if (!c) bad = 1; };
const kill = setTimeout(() => { console.log('FAIL timeout'); process.exit(1); }, 240000);
const html = '<!doctype html><body style="margin:0;background:blue"><div style="width:50px;height:699px;background:red"></div><div style="height:6000px"></div>';
const targetId = (await send('Target.createTarget', { url: 'data:text/html,' + encodeURIComponent(html) })).result.targetId;
const attach = async () => (await send('Target.attachToTarget', { targetId, flatten: true })).result.sessionId;
const one = await attach(), two = await attach();
await send('Page.enable', {}, one);
await new Promise(r => setTimeout(r, 2000));
const shot = async (p = {}) => { const t = Date.now(), r = await send('Page.captureScreenshot', p, one); if (r.error) { ok(false, JSON.stringify(r.error)); return { w: 0, data: [] }; } const m = decode(Buffer.from(r.result.data, 'base64')); console.log('ok time', JSON.stringify(p).slice(0, 60), m.w, m.h, Date.now() - t, 'ms'); return m; };
const px = (m, x, y) => [...m.data.subarray((y * m.w + x) * 4, (y * m.w + x) * 4 + 3)];
const near = (a, w, off, s) => ok(a.length === 3 && a.every((v, i) => Math.abs(v - w[i]) <= off), s + ' ' + a);
const set = (type, s = one) => send('Emulation.setEmulatedVisionDeficiency', { type }, s);
for (const [type, want] of Object.entries({ none: [255, 0, 0], achromatopsia: [127, 127, 127], protanopia: [109, 95, 0], deuteranopia: [163, 144, 0], tritanopia: [255, 0, 16], reducedContrast: [255, 187, 187], blurredVision: [255, 0, 0] })) { ok(!(await set(type)).error, 'set ' + type); near(px(await shot(), 20, 20), want, 1, type); }
near(px(await shot(), 49, 25), [203, 0, 170], 8, 'blur edge');
const tall = { captureBeyondViewport: true, clip: { x: 0, y: 0, width: 6000, height: 5600, scale: 1 } };
let m = await shot(tall); near(px(m, 20, 698), [203, 0, 170], 8, 'tall blur at the seam'); near(px(m, 20, 699), [170, 0, 203], 8, 'tall blur after the seam');
await set('protanopia'); near(px(await shot(tall), 20, 20), [109, 95, 0], 1, 'tall protanopia');
await send('Page.startScreencast', { format: 'png' }, one); await new Promise(r => setTimeout(r, 1500));
const f = ev.filter(e => e.method === 'Page.screencastFrame').at(-1); near(f ? px(decode(Buffer.from(f.params.data, 'base64')), 20, 20) : [], [109, 95, 0], 1, 'screencast');
await send('Page.stopScreencast', {}, one);
ok((await set('myopia')).error?.code === -32602, 'unknown type');
await set('protanopia', two); near(px(await shot(), 20, 20), [109, 95, 0], 1, 'other session');
await send('Target.detachFromTarget', { sessionId: two }); near(px(await shot(), 20, 20), [255, 0, 0], 0, 'after its detach');
clearTimeout(kill); b.kill(); process.exit(bad);
J
node /tmp/v.mjs
