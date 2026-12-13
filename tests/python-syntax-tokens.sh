#!/usr/bin/env bash

set -euo pipefail

repo_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
work_dir=$(mktemp -d)
trap 'rm -rf -- "$work_dir"' EXIT
staged=${work_dir}/python-syntax-probe.qmd
rendered=${work_dir}/python-syntax-probe.html
render_log=${work_dir}/render.log

cp -R -- "${repo_root}/_extensions" "${work_dir}/_extensions"
cp -- "${repo_root}/tests/python-syntax-probe.qmd" "$staged"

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

assert yes '```python' 'the probe still holds a markdown fence rather than an executable chunk' "$staged"

assert_token im 'def' 'def leaves the keyword style it shared with class and lambda'
assert_token kw 'import' 'import reads as a keyword rather than as an import token'
assert_token cn 'True' 'a language constant leaves the style it shared with self'
assert_token fu 'width' 'the name a def introduces is tokenised'
assert_token fu 'read_csv' 'a non-builtin call is tokenised'
assert_token fu '@cache' 'a decorator carries the function style'
assert_token op ',' 'the argument separator is tokenised'
assert_token op '.' 'the attribute separator is tokenised'
assert_token re 'MAX_ROWS' 'an ALL_CAPS name is tokenised'
assert_token op 'is' 'a logical operator leaves the keyword style'
assert_token op 'in' 'in reads as an operator where it compares'
assert_token cf 'in' 'in keeps the flow style in a for header'
assert_token kw 'TODO' 'a codetag leaves the comment colour for the keyword style'
assert_token fu 'ValueError' 'an exception name in a call carries the function style'
assert_token pp 'str' 'a builtin type read bare carries the editor type colour'
assert_token an 'class' 'class leaves the keyword style for the editor storage colour'
assert_token an 'lambda' 'lambda leaves the keyword style with it'
assert_token 'in' 'Frame' 'the name a class introduces is tokenised apart from a call'
assert_token re '{' 'an f-string placeholder takes the bracket gold'
assert_token re '(' 'a bracket takes the gold the editor paints its pair'

assert_token va 'self' 'self keeps the variable style the constants left'
assert_token bu 'len' 'a builtin function read bare keeps the builtin style'
assert_token pp 'KeyError' 'an exception name read bare takes the editor type colour'
assert no 'class="im">import' 'the import keyword no longer carries the namespace gold'
assert no 'class="kw">is' 'a logical operator no longer reads as a keyword'
assert no 'class="pp">ValueError' 'an exception name in a call no longer reads bare'
assert no 'class="kw">class' 'class no longer shares the keyword style with del'
assert no 'class="sc">{' 'an f-string placeholder no longer shares R comma style'
assert no 'class="op">-&gt;' 'a return annotation is left untokenised rather than read as an operator'

assert_token vs 'r&quot;' 'a raw string carries the verbatim-string class the theme styles'
assert_token bn '0xFF' 'a hexadecimal literal carries the base-N class the theme styles'
assert_token ch '\n' 'a string escape carries the char class the theme styles'

assert yes '<code class="sourceCode python">' 'the basename keeps the emitted language name'

checks=$((render_checks + source_checks))
failures=$((render_failures + source_failures))

if [ "$failures" -ne 0 ]; then
  if [ "$source_failures" -ne 0 ]; then
    printf '\n%s of %s assertions failed, %s of them on the probe source: it no\n' \
      "$failures" "$checks" "$source_failures" >&2
    printf 'longer carries the authoring form the other conditions rest on.\n' >&2
  else
    printf '\n%s of %s render assertions failed. Read each FAIL line: the twenty-one\n' \
      "$render_failures" "$render_checks" >&2
    printf "fork conditions wrong at once means Quarto now ships a python.xml of\n" >&2
    printf 'its own and won the last-wins list, where one or two mean a rule of\n' >&2
    printf 'syntax/python.xml, or of the upstream base it tracks, regressed.\n' >&2
  fi
  exit 1
fi

printf '\n%s assertions passed.\n' "$checks"
