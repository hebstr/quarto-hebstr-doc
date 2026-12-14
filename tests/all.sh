#!/usr/bin/env bash

set -euo pipefail

repo_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
cd -- "$repo_root"

in_ci=false
if [[ ${GITHUB_ACTIONS-} == true ]]; then
  in_ci=true
fi

checks=0
failures=()

run() {
  local name=$1
  shift
  checks=$((checks + 1))
  if "$in_ci"; then
    printf '::group::%s\n' "$name"
  else
    printf '\n==> %s\n' "$name"
  fi
  local status=0
  "$@" || status=$?
  if "$in_ci"; then
    printf '::endgroup::\n'
  fi
  if ((status != 0)); then
    failures+=("$name (exit $status)")
    if "$in_ci"; then
      printf '::error title=%s::exit %d\n' "$name" "$status"
    fi
  fi
}

run 'Lua unit tests' quarto pandoc lua tests/run.lua

for probe in tests/*.sh; do
  if [[ $probe == tests/all.sh ]]; then
    continue
  fi
  run "${probe#tests/}" bash "$probe"
done

run 'thread-docx.py' python3 tests/thread-docx.py

if ((${#failures[@]} > 0)); then
  printf '\n%d of %d checks failed:\n' "${#failures[@]}" "$checks" >&2
  printf 'FAIL  %s\n' "${failures[@]}" >&2
  exit 1
fi
printf '\nAll %d checks passed\n' "$checks"
