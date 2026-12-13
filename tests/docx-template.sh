#!/usr/bin/env bash

set -euo pipefail

repo_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
probe=${repo_root}/tests/docx-template-probe.qmd
staged=${repo_root}/docx-template-probe.qmd
rendered=${repo_root}/docx-template-probe.docx
render_log=$(mktemp)

cleanup() {
  rm -rf -- "$staged" "$rendered" "$render_log" "${repo_root}/docx-template-probe_files"
}
trap cleanup EXIT

cp -- "$probe" "$staged"
if ! quarto render "$staged" --to hebstr-doc-docx >"$render_log" 2>&1; then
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
