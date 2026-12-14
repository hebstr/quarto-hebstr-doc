#!/usr/bin/env bash

set -euo pipefail

repo_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
work_dir=$(mktemp -d)
trap 'rm -rf -- "$work_dir"' EXIT

cp -R -- "${repo_root}/_extensions" "${work_dir}/_extensions"
cp -- "${repo_root}/tests/fixtures/hello.R" "${work_dir}/hello.R"

render() {
  local name=$1 log=${work_dir}/${1}.log
  cp -- "${repo_root}/tests/${name}.qmd" "${work_dir}/${name}.qmd"
  if ! (cd -- "$work_dir" && quarto render "${name}.qmd" --to hebstr-doc-html) >"$log" 2>&1; then
    cat -- "$log" >&2
    printf 'FAIL  %s did not render\n' "$name" >&2
    exit 1
  fi
  if grep -q 'ERROR' "$log"; then
    cat -- "$log" >&2
    printf 'FAIL  %s reported an error and exited 0 anyway\n' "$name" >&2
    exit 1
  fi
  tr -d '\n' <"${work_dir}/${name}.html" >"${work_dir}/${name}.flat"
}

render code-window-probe
render code-window-off-probe

checks=0
failures=0

assert() {
  local mode=$1 name=$2 needle=$3 why=$4 found
  checks=$((checks + 1))
  if grep -qF -- "$needle" "${work_dir}/${name}.flat"; then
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

on=code-window-probe
off=code-window-off-probe

assert yes "$on" '<div class="code-with-filename code-window-auto"><div class="code-with-filename-file"><pre><strong>sql' \
  'a fence with a language gets its window, marked code-window-auto at render'
assert yes "$on" '<div data-code-filename="hello.R"><details class="code-fold"><summary>Code</summary><div class="code-with-filename code-window-auto">' \
  'the script block gets its window, and the fold sits outside it'
assert yes "$on" '<details open class="code-fold"><summary>Code</summary><div class="code-with-filename code-window-auto">' \
  'a fold shown open sits outside the window too'
assert yes "$on" '<details class="code-fold"><summary>Code</summary><div class="code-with-filename"><div class="code-with-filename-file"><pre><strong>demo.R' \
  'a fold sits outside the window of an author-set filename'
assert no "$on" 'code-window-auto"><details' \
  'no auto-labelled window wraps a fold'
assert no "$on" '<div class="code-with-filename"><details' \
  'no author-named window wraps a fold'
assert no "$on" 'cw-auto' \
  'no block keeps the cw-auto marker'
assert yes "$off" '<pre class="sourceCode sql' \
  'with code-window off, the plain sql fence still renders'
assert no "$off" '<pre><strong>sql' \
  'with code-window off, upstream gives the plain fence no window either'
assert yes "$off" '<div data-code-filename="hello.R"><details class="code-fold"><summary>Code</summary><div class="code-copy-outer-scaffold">' \
  'a document that turns code-window off gets no window from the script block'
assert no "$off" 'cw-auto' \
  'a script block with no window carries no cw-auto marker'
assert yes "$off" '<details class="code-fold"><summary>Code</summary><div class="code-with-filename"><div class="code-with-filename-file"><pre><strong>demo.R' \
  'with code-window off, a fold sits outside the box of an author-set filename too'

if [ "$failures" -ne 0 ]; then
  printf '\n%s of %s assertions failed. Read each FAIL line: a missing code-window-auto\n' \
    "$failures" "$checks" >&2
  printf 'means post-render.lua is unwired or moved upstream, a fold inside the window means\n' >&2
  printf 'filters/code-fold-window.lua no longer matches the markup Quarto folds with, and\n' >&2
  printf 'a script block with no window means its DecoratedCodeBlock no longer reaches Quarto.\n' >&2
  printf 'With code-window off, a window means the shortcode or upstream main.lua no longer\n' >&2
  printf 'reads extensions.code-window.enabled, and cw-auto means a bare block keeps the marker.\n' >&2
  exit 1
fi

printf '\n%s assertions passed.\n' "$checks"
