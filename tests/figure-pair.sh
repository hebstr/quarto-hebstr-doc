#!/usr/bin/env bash

set -euo pipefail

repo_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
work_dir=$(mktemp -d)
trap 'rm -rf -- "$work_dir"' EXIT
staged=${work_dir}/figure-pair-probe.qmd
rendered=${work_dir}/figure-pair-probe.html
project=${work_dir}/figure-pair-project
render_log=${work_dir}/render.log

cp -R -- "${repo_root}/_extensions" "${work_dir}/_extensions"
mkdir -p -- "${work_dir}/tests/fixtures"
cp -R -- "${repo_root}/tests/fixtures/figure-pair" "${work_dir}/tests/fixtures/figure-pair"
cp -- "${repo_root}/tests/figure-pair-probe.qmd" "$staged"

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

checks=0
failures=0

assert_count() {
  local pattern=$1 want=$2 why=$3 got
  checks=$((checks + 1))
  got=$(grep -oE -- "$pattern" "$rendered" | wc -l) || got=0
  if [ "$got" -eq "$want" ]; then
    printf 'ok    %s\n' "$why"
  else
    printf 'FAIL  %s: expected %s occurrences of %s, found %s\n' "$why" "$want" "$pattern" "$got" >&2
    failures=$((failures + 1))
  fi
}

assert_count '<figure[ >]' 5 'the pairing adds no figure: the two-panel float, its two panels and the two other floats make five'
assert_count 'class="light-content ' 3 'each paired image carries light-content'
assert_count 'class="dark-content ' 3 'each paired image gets a dark-content twin'
assert_count 'class="img-fluid figure-img"' 1 'the figure with no dark twin is left untouched'
assert_count '\?@fig' 0 'no cross-reference is left unresolved'
assert_count 'class="quarto-xref">Figure' 3 'the three references resolve'
assert_count 'style="width:50.0%"' 4 'out.width reaches the two panels and their twins'
assert_count '<img [^>]*data-ref-parent="fig-two"' 4 'the sub-captioned layout keeps its four images under fig-two'

mkdir -p -- "${project}/sub" "${project}/out"
ln -s -- ../_extensions "${project}/_extensions"
cp -- "$repo_root"/tests/fixtures/figure-pair/a-light.svg "$repo_root"/tests/fixtures/figure-pair/a-dark.svg "${project}/out/"
printf 'project:\n  type: default\n  execute-dir: project\n' >"${project}/_quarto.yml"
printf 'resource-path:\n  - ..\n' >"${project}/sub/_metadata.yml"
cp -- "${repo_root}/tests/figure-pair-project-probe.qmd" "${project}/sub/probe.qmd"

if ! (cd -- "$project" && quarto render sub/probe.qmd --to hebstr-doc-html) >"$render_log" 2>&1; then
  cat -- "$render_log" >&2
  printf 'FAIL  the project probe did not render\n' >&2
  exit 1
fi
if grep -q 'ERROR' "$render_log"; then
  cat -- "$render_log" >&2
  printf 'FAIL  the project render reported an error and exited 0 anyway\n' >&2
  exit 1
fi

rendered=${project}/sub/probe.html
assert_count '<img [^>]*light-content' 1 'a root-relative figure in a subdirectory document carries light-content'
assert_count '<img [^>]*dark-content' 1 'and gets its dark-content twin'
assert_count '\?@fig' 0 'the project render leaves no cross-reference unresolved'

if [ "$failures" -ne 0 ]; then
  printf '\n%s of %s assertions failed.\n' "$failures" "$checks" >&2
  exit 1
fi

printf '\n%s assertions passed.\n' "$checks"
