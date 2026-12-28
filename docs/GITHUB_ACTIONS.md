# Blood Browser in GitHub Actions

The action in this repository installs a released program, checks its SHA-256 and puts it on PATH for the later steps of the job. It needs no token and no extra permissions.

```yaml
- uses: context-dot-dev/blood-browser@RELEASE_TAG
- run: blood-browser screenshot https://example.com -o page.png
```

Replace `RELEASE_TAG` with the tag of a [release](https://github.com/context-dot-dev/blood-browser/releases) that contains `action.yml`, or with a full commit hash. This chooses the action, not the program: set `version` too if every run should use the same program.

| Input | Default | Meaning |
|---|---|---|
| `version` | `latest` | The program's release tag, such as `v0.1.12`, or `latest` |
| `serve` | `none` | `cdp` starts a DevTools server in the background |

| Output | Meaning |
|---|---|
| `path` | The full path of the program |
| `endpoint` | With `serve: cdp`, the server's address, such as `http://127.0.0.1:41873` |

## Playwright

This workflow starts the server and runs a script against it. No Chromium is downloaded.

```yaml
name: Browser check
on: [push]
permissions:
  contents: read
jobs:
  check:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v7
      - id: browser
        uses: context-dot-dev/blood-browser@RELEASE_TAG
        with:
          serve: cdp
      - run: npm install --no-save playwright-core@1.66.1
      - run: node check.mjs
        env:
          BROWSER_ENDPOINT: ${{ steps.browser.outputs.endpoint }}
```

Save this as `check.mjs` in your repository.

```js
import { chromium } from 'playwright-core';

const browser = await chromium.connectOverCDP(process.env.BROWSER_ENDPOINT);
try {
  const page = await browser.newPage();
  await page.setContent(`
    <h1>Draft</h1>
    <button onclick="document.querySelector('h1').textContent='Saved'">Save</button>
  `);
  await page.locator('button').click();
  console.log(await page.locator('h1').textContent());
} finally {
  await browser.close();
}
```

Expect `Saved`. For Puppeteer, pass the same address as `browserURL` to `puppeteer.connect`.

The server listens only on `127.0.0.1`, on a free port, and ends with the job. The step waits up to 30 seconds until it answers. If it doesn't, the step fails and shows the server's log. Other programs on the same runner can connect too. On a shared self-hosted runner, set `BLOOD_BROWSER_TOKEN` for the job: the server then [asks for it](../apps/web/content/docs/playwright.mdx), and pages can't reach private addresses, including `localhost`.

## Runners

| Runner | Install | `serve: cdp` |
|---|---|---|
| Linux x64 with AVX2, or Arm64 with dot product, glibc 2.28 or later | yes | yes |
| macOS 15 or later on Apple silicon | yes | yes |
| Windows x64 with AVX2 and PowerShell 7 | yes | no |

On any other runner the step fails and says what is missing. A minimal container also needs `curl` and CA certificates.
