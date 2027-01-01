#!/bin/bash
# Docs samples for playwright and migrate, and every claim in the new text.
B="$HOME/.local/bin/blood-browser"; rc=0; BASE=11fa9ef580cbbaf89b50aec3b4915760031a925c
ok() { echo "ok $1"; }; no() { echo "FAIL $1"; rc=1; }
unset BLOOD_BROWSER_TOKEN
npm ci --prefix tests/cdp --ignore-scripts --no-audit --no-fund >/dev/null 2>&1 || no "npm ci"
only() { # the unmodified test file, limited to two pages
  sed "s#^  else await suite();#  else { for (const s of ['playwright','migrate']) await page(s,fences(file(root,s+'.mdx'))); }#" tests/docs/test.mjs > tests/docs/only.mjs
  grep -q "'playwright','migrate'\]) await page" tests/docs/only.mjs || { echo "no patch"; return 9; }
  node tests/docs/only.mjs --bin "$B"
}
if only > a.txt 2>&1; then ok "docs samples"; else no "docs samples"; fi; cat a.txt
git show $BASE:apps/web/content/docs/playwright.mdx > old.mdx; cp apps/web/content/docs/playwright.mdx new.mdx
cp old.mdx apps/web/content/docs/playwright.mdx
if only > b.txt 2>&1; then no 'old guide passes'; elif grep -q 'every sample needs a check: playwright' b.txt; then ok 'old guide fails the new check'; else no 'old guide fails for another reason'; fi; grep -m1 'every sample' b.txt
cp new.mdx apps/web/content/docs/playwright.mdx
if node tests/cdp/connect.mjs "$B" launch > c.txt 2>&1; then ok "connect.mjs launch cases"; else no "connect.mjs launch cases"; fi; cat c.txt

cat > tests/cdp/claims.mjs <<'JS'
import { chromium } from 'playwright-core';
import puppeteer from 'puppeteer-core';
import { createServer } from 'node:http';
import { spawn, execFileSync } from 'node:child_process';
const exe = process.argv[2];
if (process.argv[3] === 'hang') {
  const b = await chromium.launch({ executablePath: exe });
  await (await b.newPage()).setContent('x');
  console.log('up'); setInterval(() => {}, 1000);
} else {
  let bad = 0;
  const t = async (n, f) => { try { const r = await f(); if (r !== true) throw Error(JSON.stringify(r)); console.log('ok ' + n); } catch (e) { bad = 1; console.log('FAIL ' + n + ': ' + String(e.message).split('\n')[0]); } };
  const procs = () => { try { return execFileSync('pgrep', ['-f', exe + ' .*remote-debugging-pipe']).toString().trim().split('\n').length; } catch { return 0; } };
  const gone = async () => { for (let i = 0; i < 100; i++) { if (!procs()) return true; await new Promise(r => setTimeout(r, 50)); } return 'still ' + procs(); };
  const withPage = async (o, f) => { const b = await chromium.launch({ executablePath: exe, ...o }); try { return await f(await b.newPage(), b); } finally { await b.close(); } };
  const site = createServer((q, r) => { r.setHeader('content-type', 'text/html'); r.end('<title>Home</title>'); });
  await new Promise(r => site.listen(0, '127.0.0.1', r));
  const url = 'http://127.0.0.1:' + site.address().port + '/';
  await t('a pipe and no port', () => withPage({}, async () => { const c = execFileSync('ps', ['-eo', 'args']).toString().split('\n').filter(l => l.includes(exe) && l.includes('--remote-debugging-')); return c.length > 0 && c.every(l => l.includes('--remote-debugging-pipe') && !l.includes('--remote-debugging-port')) || c.length; }));
  await t('browser.close ends it', gone);
  await t('killing Node ends it', async () => { const c = spawn(process.execPath, [process.argv[1], exe, 'hang']); await new Promise(r => c.stdout.once('data', r)); if (!procs()) return 'not seen running'; c.kill('SIGKILL'); return gone(); });
  const heap = p => p.evaluate(() => { const a = []; try { for (let i = 0; i < 45; i++) a.push(new Array(1e6).fill(i + 0.5)); return true; } catch (e) { return e.message; } }).catch(e => e.message.split('\n')[0]);
  await t('a big page fits the default', () => withPage({}, heap));
  await t('--page-memory-mb in args is applied', () => withPage({ args: ['--page-memory-mb=256'] }, async p => { const r = await heap(p); console.log('   256 MiB: ' + r); return r !== true; }));
  await t('--page-memory-mb=1536 starts', () => withPage({ args: ['--page-memory-mb=1536'] }, heap));
  await t('an unknown flag is ignored', () => withPage({ args: ['--no-such-flag=1'] }, async p => (await p.goto(url)).ok()));
  await t('headless false works, no display', () => withPage({ headless: false }, async p => (await p.goto(url)).ok()));
  await t('localhost without a token', () => withPage({}, async p => (await p.goto(url)).ok()));
  await t('localhost refused with a token in the environment', () => withPage({ env: { ...process.env, BLOOD_BROWSER_TOKEN: 'x' } }, async p => { const r = await p.goto(url).then(() => 'loaded', e => e.message.split('\n')[0]); console.log('   ' + r); return /ERR_/.test(r); }));
  await t('puppeteer launch and close', async () => { const b = await puppeteer.launch({ executablePath: exe }); const p = await b.newPage(); await p.goto(url); const r = await p.title(); await b.close(); return r === 'Home'; });
  site.close(); process.exit(bad);
}
JS
env -u DISPLAY node tests/cdp/claims.mjs "$B" > d.txt 2>&1 || rc=1; cat d.txt

# The config sample, unmodified, with the real Playwright Test.
W=$(mktemp -d); cp new.mdx "$W/"; cd "$W"
npm init -y >/dev/null; npm i --no-audit --no-fund @playwright/test@1.66.1 >/dev/null 2>&1 || no "install @playwright/test"
awk '/^```js$/{n++;on=1;next} /^```$/{on=0} on&&n==3' new.mdx > playwright.config.mjs; cat playwright.config.mjs
cat > a.spec.mjs <<'JS'
import { test, expect } from '@playwright/test';
test('click', async ({ page, browser }) => {
  await page.setContent(`<button onclick="this.textContent='Saved'">Save</button>`);
  await page.getByRole('button').click();
  await expect(page.getByRole('button')).toHaveText('Saved');
});
JS
if PLAYWRIGHT_CHROMIUM_EXECUTABLE_PATH="$B" npx playwright test > e.txt 2>&1; then ok "Playwright Test with the config sample"; else no "Playwright Test with the config sample"; fi; tail -15 e.txt
if npx playwright test > f.txt 2>&1; then no "without the variable it used another browser"; else ok "without the variable it wants Playwright's Chromium"; fi; grep -m1 "Executable doesn" f.txt
exit $rc
