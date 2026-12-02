#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
if [[ $# != 1 || ! "$1" =~ ^[[:alnum:]][[:alnum:]._-]*$ ]]; then
  echo 'Usage: npm run pin-vampire -- <upstream-tag>' >&2
  exit 2
fi
source vampire-version.env
tag=$1
refs=$(git ls-remote --exit-code "$VAMPIRE_REPO" "refs/tags/$tag" "refs/tags/$tag^{}")
ref=$(awk '$2 ~ /\^\{\}$/ { print $1; found=1 } NR == 1 { first=$1 } END { if (!found) print first }' <<<"$refs")
printf 'VAMPIRE_REPO=%s\nVAMPIRE_TAG=%s\nVAMPIRE_REF=%s\n' "$VAMPIRE_REPO" "$tag" "$ref" > vampire-version.env
