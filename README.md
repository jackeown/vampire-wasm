<div align="center">
  <img src="docs/logo.svg" alt="Vampire logo" width="140">
  <h1>Vampire WASM</h1>
  <p>Run the Vampire theorem prover in your browser.</p>
  <a href="https://github.com/jackeown/vampire-wasm/releases/latest/download/vampire-wasm.zip"><strong>⬇️ Download browser bundle</strong></a>
  ·
  <a href="https://vprover.github.io/vampireGuide/docs/playground">🧪 Try the VampireGuide playground</a>
</div>

<details open>
<summary><strong>🚀 Run locally</strong></summary>

Download and unzip the browser bundle. Open a terminal in the extracted folder and run:

```sh
python3 serve.py
```

Open **http://127.0.0.1:8000** and click **Run Vampire**. The prefilled TPTP example returns `SZS status Theorem`. To use another port, pass `--port 8080`.

</details>

<details>
<summary><strong>🌐 Embed Vampire in a site</strong></summary>

Copy the four runtime files (`script.js`, `worker.js`, `vampire.js`, and `vampire.wasm`) together into a folder on your site, such as `/vampire/`. Include the license and attribution files when redistributing the bundle.

```html
<script type="module">
  import { runVampireRaw } from '/vampire/script.js';

  const { stdout, stderr, code } = await runVampireRaw({
    tptp: 'fof(a, axiom, p(a)).\nfof(c, conjecture, p(a)).',
    args: '--time_limit 5',
  });
  console.log({ stdout, stderr, code });
</script>
```

Serve the page and runtime files from the same origin over HTTPS or localhost. Set these response headers on your site to enable WebAssembly threads:

```http
Cross-Origin-Opener-Policy: same-origin
Cross-Origin-Embedder-Policy: require-corp
```

Serve `vampire.wasm` with the `application/wasm` content type. The bundled local server handles the headers and content types.

</details>

<details>
<summary><strong>🎛️ Stream output and select clauses</strong></summary>

Pass `onStdout(line)` and `onStderr(line)` to receive output as Vampire runs. For interactive clause selection, pass `--manual_cs on --show_everything on --avatar off` and provide a `requestInput(prompt)` callback that returns the selected clause ID as a string or a promise. The `onReady` callback receives a handle with `cancel()`.

</details>

<details>
<summary><strong>🛠️ Build and update Vampire</strong></summary>

Install Git, CMake, Make, Node.js 24 and the Emscripten version in [`emsdk-version`](emsdk-version). Activate Emscripten, then run:

```sh
npm ci
npm run build
npx playwright install --only-shell chromium
npm test
python3 dist/serve.py
```

Run `npm run pin-vampire -- <upstream-tag>` to pin a new [Vampire release](https://github.com/vprover/vampire/releases). If upstream changes overlap the browser changes, refresh [the WASM patch](scripts/vampire.patch) against the new commit and rerun the browser tests.

Push a new `v*` tag to have GitHub Actions build, test, and publish `vampire-wasm.zip` to GitHub Releases. Each bundle records the exact upstream commit in `vampire-version.env`.

</details>

<details>
<summary><strong>📜 License and attribution</strong></summary>

The bundle includes [Vampire’s license](https://github.com/vprover/vampire/blob/master/LICENCE), its authors, and the CaDiCaL license.

</details>
