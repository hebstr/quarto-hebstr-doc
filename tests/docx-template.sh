#!/usr/bin/env bash

set -euo pipefail

repo_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
work_dir=$(mktemp -d)
trap 'rm -rf -- "$work_dir"' EXIT
staged=${work_dir}/docx-template-probe.qmd
rendered=${work_dir}/docx-template-probe.docx
render_log=${work_dir}/render.log

cp -R -- "${repo_root}/_extensions" "${work_dir}/_extensions"
mkdir -- "${work_dir}/tests"
cp -- "${repo_root}/tests/docx-template-probe.bib" "${work_dir}/tests/"
cp -- "${repo_root}/tests/docx-template-probe.qmd" "$staged"
if ! (cd -- "$work_dir" && quarto render "$staged" --to hebstr-doc-docx) >"$render_log" 2>&1; then
  cat -- "$render_log" >&2
  printf 'FAIL  the probe did not render\n' >&2
  exit 1
fi
if grep -q 'ERROR' "$render_log"; then
  cat -- "$render_log" >&2
  printf 'FAIL  the render reported an error and exited 0 anyway\n' >&2
  exit 1
fi

Rscript "${repo_root}/tools/check-docx.R" "$rendered"
python3 "${repo_root}/tests/docx-template-assert.py" "$rendered" "$staged"
