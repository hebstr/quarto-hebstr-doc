#!/usr/bin/env bash

set -euo pipefail

repo_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
work_dir=$(mktemp -d)
trap 'rm -rf -- "$work_dir"' EXIT
staged=${work_dir}/r-syntax-probe.qmd
rendered=${work_dir}/r-syntax-probe.html
render_log=${work_dir}/render.log

cp -R -- "${repo_root}/_extensions" "${work_dir}/_extensions"
cp -- "${repo_root}/tests/r-syntax-probe.qmd" "$staged"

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

render_checks=0
render_failures=0
source_checks=0
source_failures=0

assert_token() {
  local class=$1 text=$2 why=$3
  render_checks=$((render_checks + 1))
  if grep -qF -- "class=\"${class}\">${text}" "$rendered"; then
    printf 'ok    %s\n' "$why"
  else
    printf 'FAIL  %s: expected class="%s" on %s\n' "$why" "$class" "$text" >&2
    render_failures=$((render_failures + 1))
  fi
}

assert() {
  local mode=$1 needle=$2 why=$3 file=${4:-$rendered} found
  if [ "$file" = "$rendered" ]; then
    render_checks=$((render_checks + 1))
  else
    source_checks=$((source_checks + 1))
  fi
  if grep -qF -- "$needle" "$file"; then
    found=yes
  else
    found=no
  fi
  if [ "$found" = "$mode" ]; then
    printf 'ok    %s\n' "$why"
  else
    printf 'FAIL  %s: expected %s to be %s\n' "$why" "$needle" \
      "$([ "$mode" = yes ] && printf present || printf absent)" >&2
    if [ "$file" = "$rendered" ]; then
      render_failures=$((render_failures + 1))
    else
      source_failures=$((source_failures + 1))
    fi
  fi
}

assert yes '```r' 'the probe still holds a markdown fence rather than an executable chunk' "$staged"

assert_token kw library 'library reads as a keyword, not an ordinary call'
assert_token im dplyr 'the package name in front of :: carries a namespace token'
assert_token dt L 'the suffix of an integer literal is tokenised'
assert_token sc ':=' ':= is one operator, not a colon followed by an error'
assert_token sc ',' 'the argument separator is tokenised'
assert_token ot '=' 'the = of a named argument leaves the argument name its own token'
assert_token re '(' 'brackets carry a class a stylesheet can reach'
assert_token sc '==' 'an equality is one operator, not a named argument'
assert no 'class="at">x' 'the left operand of == keeps its own token'

assert yes '<code class="sourceCode r">' 'the fork keeps the language name out of the code element'
assert yes 'data-filename="r"' 'code-window reads the block as R, not as the synthetic class'
assert no 'data-filename="rhebstr"' 'the synthetic class reaches no Quarto stage that reads the language'

checks=$((render_checks + source_checks))
failures=$((render_failures + source_failures))

if [ "$failures" -ne 0 ]; then
  if [ "$source_failures" -ne 0 ]; then
    printf '\n%s of %s assertions failed, %s of them on the probe source: it no\n' \
      "$failures" "$checks" "$source_failures" >&2
    printf 'longer carries the authoring form the other conditions rest on.\n' >&2
  else
    printf '\n%s of %s render assertions failed. Read each FAIL line: most of the\n' \
      "$render_failures" "$render_checks" >&2
    printf "token classes wrong at once means Quarto's own r.xml won the last-wins\n" >&2
    printf 'list or the rhebstr class is no longer prepended, where one or two mean\n' >&2
    printf 'a rule of syntax/r.xml, or of the upstream base it tracks, regressed.\n' >&2
  fi
  exit 1
fi

printf '\n%s assertions passed.\n' "$checks"
