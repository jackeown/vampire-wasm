#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
dest=${1:-dist}
for file in script worker; do
  ./node_modules/.bin/terser "src/$file.js" --module --compress --mangle --output "$dest/$file.js"
done
cp demo/{index.html,serve.py} vampire-version.env "$dest/"
