#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
dest=$(cd "${1:-dist}" && pwd)
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT

gzip -n -c "$dest/vampire.wasm" > "$scratch/vampire.wasm.gz"
{
  printf '/*! Vampire and bundled components\n'
  for notice in LICENCE AUTHORS CaDiCaL-LICENSE; do
    if [[ -f "$dest/$notice" ]]; then
      sed 's@\*/@* /@g' "$dest/$notice"
      printf '\n'
    fi
  done
  printf '*/\n'
} > "$scratch/notices.js"

./node_modules/.bin/esbuild src/script.js --bundle --format=esm --minify \
  --alias:vampire-emscripten="$dest/vampire.js" \
  --alias:vampire-wasm-binary="$scratch/vampire.wasm.gz" --loader:.gz=base64 \
  --banner:js="$(cat "$scratch/notices.js")" --outfile="$dest/vampire.min.js"
cp demo/{index.html,serve.py} vampire-version.env "$dest/"
