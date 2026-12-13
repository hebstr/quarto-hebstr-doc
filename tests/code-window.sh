#!/usr/bin/env bash

set -euo pipefail

repo_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
work_dir=$(mktemp -d)
trap 'rm -rf -- "$work_dir"' EXIT
staged=${work_dir}/code-window-probe.qmd
rendered=${work_dir}/code-window-probe.html
flat=${work_dir}/flat.html
render_log=${work_dir}/render.log

cp -R -- "${repo_root}/_extensions" "${work_dir}/_extensions"
cp -- "${repo_root}/tests/code-window-probe.qmd" "$staged"
cp -- "${repo_root}/tests/fixtures/hello.R" "${work_dir}/hello.R"

if ! (cd -- "$work_dir" && quarto render "$staged" --to hebstr-doc-html) >"$render_log" 2>&1; then
  cat -- "$render_log" >&2
  printf 'FAIL  the probe did not render\n' >&2
  exit 1
fi
if grep -q 'ERROR' "$render_log"; then
  cat -- "$render_log" >&2
  printf 'FAIL  the render reported an error and exited 0 anyway\n' >&2
  exit 1
fi

tr -d '\n' <"$rendered" >"$flat"

checks=0
failures=0

assert() {
  local mode=$1 needle=$2 why=$3 found
  checks=$((checks + 1))
  if grep -qF -- "$needle" "$flat"; then
    found=yes
  else
    found=no
  fi
  if [ "$found" = "$mode" ]; then
    printf 'ok    %s\n' "$why"
  else
    printf 'FAIL  %s: expected %s to be %s\n' "$why" "$needle" \
      "$([ "$mode" = yes ] && printf present || printf absent)" >&2
    failures=$((failures + 1))
  fi
}

assert yes '<div class="code-with-filename code-window-auto"><div class="code-with-filename-file"><pre><strong>sql' \
  'a fence with a language gets its window, marked code-window-auto at render'
assert yes '<div data-code-filename="hello.R"><details class="code-fold"><summary>Code</summary><div class="code-with-filename code-window-auto">' \
  'the script block gets its window, and the fold sits outside it'
assert no '<div class="code-with-filename code-window-auto"><details' \
  'no window wraps a fold'
assert no 'cw-auto' \
  'no block keeps the cw-auto marker'

if [ "$failures" -ne 0 ]; then
  printf '\n%s of %s assertions failed. Read each FAIL line: a missing code-window-auto\n' \
    "$failures" "$checks" >&2
  printf 'means post-render.lua is unwired or moved upstream, a fold inside the window means\n' >&2
  printf 'filters/code-fold-window.lua no longer matches the markup Quarto folds with, and\n' >&2
  printf 'a script block with no window means its DecoratedCodeBlock no longer reaches Quarto.\n' >&2
  exit 1
fi

printf '\n%s assertions passed.\n' "$checks"
