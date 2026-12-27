// Which font draws each symbol, and how much ink it has, in Chrome and in Blood Browser.
import puppeteer from 'puppeteer-core'; import { PNG } from 'pngjs'; import fs from 'node:fs';
const [chrome, blood] = process.argv.slice(2), CH = ['✓', '→', '↗', '↓', '★', 'G'];
const fam = { dm: "'DM Sans',sans-serif", dmonly: "'DM Sans'", sans: 'sans-serif' };
let h = '<!doctype html><link rel=stylesheet href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;700&display=block"><style>div{display:inline-block;width:90px;height:90px;font-size:64px;line-height:90px;text-align:center;color:#000;background:#fff}body{margin:0;width:1200px}</style>';
const ids = []; for (const f in fam) for (const w of [400, 700]) for (const c of CH) { ids.push([f, w, c]); h += `<div id=x${ids.length - 1} style="font-family:${fam[f].replace(/"/g, "'")};font-weight:${w}">${c}</div>`; }
async function run(name, executablePath) {
  const b = await puppeteer.launch({ executablePath, args: ['--no-sandbox'] }), p = await b.newPage(), out = {};
  await p.setViewport({ width: 1200, height: 800, deviceScaleFactor: 2 }); await p.goto('data:text/html;charset=utf-8,' + encodeURIComponent(h), { waitUntil: 'networkidle0' });
  await p.evaluate(() => document.fonts.ready.then(() => 1)); await new Promise((r) => setTimeout(r, 800));
  const img = PNG.sync.read(Buffer.from(await p.screenshot({ type: 'png' }))), k = 2, s = await p.createCDPSession();
  let node = null; try { await s.send('DOM.enable'); await s.send('CSS.enable'); node = (await s.send('DOM.getDocument', { depth: -1 })).root; } catch (e) { console.log(name, 'no CSS domain', e.message); }
  for (let i = 0; i < ids.length; i++) {
    const r = await p.evaluate((i) => { const r = document.getElementById('x' + i).getBoundingClientRect(); return [r.x, r.y, r.width, r.height]; }, i); let ink = 0, x0 = 1e9, x1 = -1;
    for (let y = Math.round(r[1] * k); y < (r[1] + r[3]) * k; y++) for (let x = Math.round(r[0] * k); x < (r[0] + r[2]) * k; x++) { const v = 255 - img.data[(y * img.width + x) * 4]; ink += v / 255; if (v > 100) { x0 = Math.min(x0, x); x1 = Math.max(x1, x); } }
    let font = '?'; if (node) try { const q = await s.send('DOM.querySelector', { nodeId: node.nodeId, selector: '#x' + i }); font = (await s.send('CSS.getPlatformFontsForNode', { nodeId: q.nodeId })).fonts.map((f) => f.postScriptName || f.familyName).join('+'); } catch (e) { font = '!' + e.message.slice(0, 30); }
    out[i] = { ink: Math.round(ink), w: x1 - x0 + 1, font };
  }
  console.log(name, await b.version()); await b.close(); return out;
}
const C = await run('chrome', chrome), B = await run('blood', blood); let t = '';
ids.forEach(([f, w, c], i) => { t += `${f} ${w} ${c} | chrome ink ${C[i].ink} w ${C[i].w} ${C[i].font} | blood ink ${B[i].ink} w ${B[i].w} ${B[i].font}\n`; });
console.log(t); const L = t.trim().split('\n'); for (let i = 0; i < L.length; i += 12) console.log('::notice::' + L.slice(i, i + 12).join('%0A'));
