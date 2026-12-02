# Vampire WASM

Run the [Vampire theorem prover](https://github.com/vprover/vampire) in a browser. The package includes the WebAssembly binary, Emscripten module, and a JavaScript runner that supports ordinary TPTP runs and interactive clause selection.

```sh
npm install vampire-wasm
```

The same tarball is available from [GitHub Releases](https://github.com/jackeown/vampire-wasm/releases).

Serve the contents of `node_modules/vampire-wasm/dist/` together as static assets. For example, copy them into `public/vampire-runner/` and load the runner from a browser module:

```js
import { runVampireRaw } from '/vampire-runner/script.js';

const { stdout, stderr, code } = await runVampireRaw({
  tptp: 'fof(a,axiom,p(a)).\nfof(c,conjecture,p(a)).',
  args: '--time_limit 5',
});
```

The runner accepts `onStdout`, `onStderr`, and `requestInput` callbacks. Pass `--manual_cs on --avatar off` for interactive clause selection and return the selected clause ID from `requestInput(prompt)`. `onReady` receives a worker handle with `cancel()`. Lower-level callers can load `vampire-wasm/module` from an asset-aware browser integration.

The pthread build requires a cross-origin isolated page. Serve the HTML with `Cross-Origin-Opener-Policy: same-origin` and `Cross-Origin-Embedder-Policy: require-corp`, and use `application/wasm` for the binary. Serve the worker and module assets from the page's origin.

## Build and update

Install Git, CMake, Make, Node.js, and Emscripten using the version in `emsdk-version`. Activate Emscripten in your shell.

```sh
npm ci
npm run build
npx playwright install --only-shell chromium
npm test
npm pack
```

To update Vampire, run `npm run pin-vampire -- <upstream-tag>`. This replaces the upstream commit pin with the commit resolved from that tag. A clean checkout of the pin is patched at build time. If upstream changes overlap the browser changes, refresh `scripts/vampire.patch` against the new commit and run the browser test. The initial pin preserves the exact post-v5.0.0 source commit used by VampireGuide.

Bump `package.json` and the lockfile with `npm version <version> --no-git-tag-version`, commit the changes, and push the matching `v<version>` tag. GitHub Actions builds and tests the source, then uploads the same tarball to the GitHub release and, once enabled, to npm.

## npm publishing

For the initial publish, use the GitHub Actions release tarball with an authenticated npm maintainer account. Download the tarball from the release, then run the following with a current npm CLI and write access to this GitHub repository.

```sh
npm publish vampire-wasm-0.1.0.tgz --access public
npm trust github vampire-wasm --repo jackeown/vampire-wasm --file build.yml --allow-publish
gh variable set NPM_PUBLISH --repo jackeown/vampire-wasm --body true
```

Later version tags publish automatically via the [trusted publisher](https://docs.npmjs.com/trusted-publishers/).

Vampire's license and attribution ship in `dist/LICENCE` and `dist/AUTHORS`.
