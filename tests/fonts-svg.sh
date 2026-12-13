#!/usr/bin/env bash

set -euo pipefail

repo_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
source_qmd=${repo_root}/example.qmd
work_dir=$(mktemp -d)
staged=${work_dir}/example.qmd
rendered=${work_dir}/example.html
render_log=${work_dir}/render.log

keep=
cleanup() {
  if [ "$keep" = "" ]; then
    rm -rf -- "$work_dir"
  fi
}
trap cleanup EXIT

cp -R -- "${repo_root}/_extensions" "${work_dir}/_extensions"
cp -R -- "${repo_root}/scripts" "${work_dir}/scripts"
cp -- "$source_qmd" "${repo_root}/example.bib" "${repo_root}/filetree.yml" "$work_dir"

if ! (cd -- "$work_dir" && quarto render "$staged" --to hebstr-doc-html) >"$render_log" 2>&1; then
  cat -- "$render_log" >&2
  printf 'FAIL  example.qmd did not render\n' >&2
  exit 1
fi
if grep -q 'ERROR' "$render_log"; then
  cat -- "$render_log" >&2
  printf 'FAIL  the render reported an error and exited 0 anyway\n' >&2
  exit 1
fi

python3 "${repo_root}/tests/fonts-svg-assert.py" "$rendered" "$source_qmd" || {
  rc=$?
  keep=1
  printf 'FAIL  the rendered output is kept at %s\n' "$rendered" >&2
  exit "$rc"
}
