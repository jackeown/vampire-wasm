import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import { createServer } from 'node:http';
import { test } from 'node:test';
import { chromium } from 'playwright';

const problem = 'fof(a,axiom,p(a)).\nfof(c,conjecture,p(a)).';

test('proves a TPTP conjecture and handles interactive input in the browser', { timeout: 60_000 }, async () => {
  const assets = {
    '/example/script.js': 'text/javascript',
    '/example/worker.js': 'text/javascript',
    '/example/vampire.js': 'text/javascript',
    '/example/vampire.wasm': 'application/wasm',
  };
  const server = createServer(async (req, res) => {
    res.setHeader('Cross-Origin-Opener-Policy', 'same-origin');
    res.setHeader('Cross-Origin-Embedder-Policy', 'require-corp');
    if (req.url === '/') {
      res.writeHead(200, { 'Content-Type': 'text/html' });
      res.end('<!doctype html><title>Vampire WASM smoke test</title>');
    } else if (Object.hasOwn(assets, req.url)) {
      const file = new URL('../dist/' + req.url.split('/').pop(), import.meta.url);
      try {
        const data = await readFile(file);
        res.writeHead(200, { 'Content-Type': assets[req.url] });
        res.end(data);
      } catch {
        res.writeHead(404).end();
      }
    } else {
      res.writeHead(404).end();
    }
  });

  await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
  try {
    const browser = await chromium.launch();
    try {
      const page = await browser.newPage();
      await page.goto(`http://127.0.0.1:${server.address().port}`);
      const result = await page.evaluate(async (tptp) => {
        const { runVampireRaw } = await import('/example/script.js');
        return runVampireRaw({ tptp, args: '--time_limit 5' });
      }, problem);

      assert.equal(result.code, 0, result.stderr);
      assert.match(result.stdout, /SZS status Theorem/);

      const interactive = await page.evaluate(async () => {
        const { runVampireRaw } = await import('/example/script.js');
        let cancel;
        let requests = 0;
        const tptp = 'cnf(a,axiom,p(X)|q(X)).\ncnf(b,axiom,~p(a)).\ncnf(c,negated_conjecture,~q(a)).';
        const result = await runVampireRaw({
          tptp,
          args: '--manual_cs on --show_everything on --avatar off --time_limit 5',
          onReady: ready => { cancel = ready.cancel; },
          requestInput: () => {
            requests += 1;
            if (requests === 1) return 'not-an-id';
            cancel();
            return '';
          },
        });
        return { result, requests };
      });

      assert.equal(interactive.requests, 2, JSON.stringify(interactive.result));
      assert.match(interactive.result.stdout, /Invalid clause id 'not-an-id'/);
      assert.equal(interactive.result.code, -1);
    } finally {
      await browser.close();
    }
  } finally {
    await new Promise(resolve => server.close(resolve));
  }
});
