#!/bin/bash
B="$HOME/.local/bin/blood-browser"
sudo apt-get install -y -qq poppler-utils >/dev/null 2>&1
npm ci --prefix tests/cdp --ignore-scripts --no-audit --no-fund >/dev/null 2>&1 || { echo "FAIL npm ci"; exit 1; }
rc=0
if node tests/cdp/run.mjs --browser "$B" --filter pdf --jobs 1 > c.txt 2>&1; then echo "ok cdp pdf cases"; else echo "FAIL cdp pdf cases"; rc=1; fi
tail -15 c.txt
cat > tests/cdp/x427.mjs <<'E'
import puppeteer from 'puppeteer-core'; import http from 'node:http'; import fs from 'node:fs'; import { execFileSync } from 'node:child_process';
let bad = 0; const check = (n, v, got) => { console.log(`${v ? 'ok' : 'FAIL'} ${n}${v ? '' : ' got ' + JSON.stringify(got)}`); if (!v) bad = 1; };
const words = pdf => { fs.writeFileSync('x.pdf', pdf); const t = execFileSync('pdftotext', ['-bbox', 'x.pdf', '-']).toString(); let page = 0; const out = [];
  for (const l of t.split('\n')) { if (l.includes('<page ')) page++; const m = l.match(/xMin="([\d.]+)" yMin="([\d.]+)" xMax="([\d.]+)" yMax="([\d.]+)">(.*)<\/word>/); if (m) out.push({ page, x: m[1] / .75, y: m[2] / .75, r: m[3] / .75, b: m[4] / .75, t: m[5] }); } return out; };
const srv = http.createServer((q, r) => { r.setHeader('content-type', 'text/html'); r.end('<title>Doc &amp; Title</title><h1>Hello</h1><p style="break-before:page">Two<p style="break-before:page">Three'); });
await new Promise(r => srv.listen(0, '127.0.0.1', r)); const port = srv.address().port;
const b = await puppeteer.launch({ executablePath: process.argv[2] }); const page = await b.newPage();
await page.setContent('<!doctype html><html><head><title>Doc Title</title></head><body><h1>Hello</h1></body></html>');
const margin = { top: '0.5in', bottom: '0.6in', left: '0.5in', right: '0.5in' };
const footerTemplate = '<div style="width:100%;font-size:9px;text-align:right">Page <span class="pageNumber"></span> of <span class="totalPages"></span></div>';
let w = words(await page.pdf({ format: 'Letter', displayHeaderFooter: true, headerTemplate: '<span></span>', footerTemplate, margin }));
check('issue text', w.map(x => x.t).join(' ') === 'Hello Page 1 of 1', w);
const last = w.at(-1); check('issue footer at the bottom right as in Chrome', last && Math.abs(last.r - 816) < 1.5 && Math.abs(last.b - 1036) < 3, last);
await page.goto(`http://us:secret@127.0.0.1:${port}/a?q=1#h`);
const values = '<div style="font-size:12px"><i class=title></i> <i class=url></i> <i class=date></i></div>';
w = words(await page.pdf({ format: 'Letter', displayHeaderFooter: true, headerTemplate: values, footerTemplate, pageRanges: '2-3', margin, scale: .5 }));
const text = n => w.filter(x => x.page === n).map(x => x.t).join(' ');
console.log('ok text:', text(1).replaceAll('@', '(at)'), '//', text(2).replaceAll('@', '(at)'));
check('numbers of selected pages', /Page 2 of 3/.test(text(1)) && /Page 3 of 3/.test(text(2)), w.map(x => x.t));
check('title and address without its password', text(1).includes(`Doc &amp; Title http://127.0.0.1:${port}/a?q=1#h`), text(1));
check('date', /\d+\/\d+\/\d\d, \d+:\d\d [AP]M/.test(text(1)), text(1));
w = words(await page.pdf({ format: 'Letter', displayHeaderFooter: true, margin }));
check('defaults stay', /Doc &amp; Title/.test(text(1)) && /1 \/ 3/.test(text(1)), text(1));
w = words(await page.pdf({ format: 'Letter', headerTemplate: values, footerTemplate, margin }));
check('nothing without the option', text(1) === 'Hello', text(1));
check('the page is as before', await page.evaluate(() => document.title + document.querySelectorAll('.title').length) === 'Doc & Title0');
await b.close(); srv.close(); process.exit(bad);
E
timeout 120 node tests/cdp/x427.mjs "$B" || { echo "FAIL x427"; rc=1; }
exit $rc
