#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
project=$PWD
source vampire-version.env

mkdir -p .cache
repo="$project/.cache/upstream.git"
if [[ ! -d "$repo" ]]; then
  git init --bare "$repo"
fi
if ! git --git-dir="$repo" cat-file -e "$VAMPIRE_REF^{commit}" 2>/dev/null; then
  git --git-dir="$repo" fetch --no-tags --depth=1 "$VAMPIRE_REPO" "$VAMPIRE_REF"
fi

work=$(mktemp -d "$project/.cache/build.XXXXXX")
trap 'git --git-dir="$repo" worktree remove --force "$work/vampire" 2>/dev/null || true; rm -rf "$work"' EXIT
git --git-dir="$repo" worktree add --detach "$work/vampire" "$VAMPIRE_REF"

(
  cd "$work/vampire"
  git apply --check "$project/scripts/vampire.patch"
  git apply "$project/scripts/vampire.patch"
  if [[ -f .gitmodules ]]; then
    git submodule update --init --recursive -- cadical viras
  fi
  export EM_CACHE="${EM_CACHE:-$project/.cache/emscripten}"
  bash "$project/scripts/smallWasmBuild.sh"
)

mkdir "$work/dist"
cp "$work/vampire/build-ems/"{vampire.js,vampire.wasm} "$work/dist/"
cp "$work/vampire/"{AUTHORS,LICENCE} "$work/dist/"
if [[ -f "$work/vampire/cadical/LICENSE" ]]; then
  cp "$work/vampire/cadical/LICENSE" "$work/dist/CaDiCaL-LICENSE"
fi
./scripts/stage-browser.sh "$work/dist"
rm "$work/dist/"{vampire.js,vampire.wasm}
rm -rf dist
mv "$work/dist" dist
