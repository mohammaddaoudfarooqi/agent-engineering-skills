#!/usr/bin/env bash
# Phase: Docs — checks presence/quality of README, RUNBOOK, ARCHITECTURE, ADRs.
set -uo pipefail
REPO_ROOT="${1:?}"; RAW_DIR="${2:?}"
cd "${REPO_ROOT}" || exit 1

OUT="${RAW_DIR}/docs.json"

if ! command -v jq >/dev/null 2>&1; then
  echo "[]" > "${OUT}"
  exit 0
fi

findings='[]'
push() {
  local sev="$1" msg="$2" path="${3:-}"
  findings=$(jq --arg s "${sev}" --arg m "${msg}" --arg p "${path}" \
    '. += [{severity:$s,category:"docs",message:$m,path:$p,line:0,tool:"docs-check"}]' <<<"${findings}")
}

[[ ! -f "${REPO_ROOT}/README.md" ]] && push "WARN" "Missing README.md" ""
[[ ! -f "${REPO_ROOT}/RUNBOOK.md" && ! -f "${REPO_ROOT}/docs/RUNBOOK.md" ]] && push "WARN" "Missing RUNBOOK.md" ""
[[ ! -f "${REPO_ROOT}/ARCHITECTURE.md" && ! -f "${REPO_ROOT}/docs/ARCHITECTURE.md" ]] && push "INFO" "Missing ARCHITECTURE.md" ""
[[ ! -f "${REPO_ROOT}/CONTRIBUTING.md" ]] && push "INFO" "Missing CONTRIBUTING.md" ""
[[ ! -d "${REPO_ROOT}/docs/adr" && ! -d "${REPO_ROOT}/docs/decisions" ]] && push "INFO" "No ADR directory" ""

if [[ -f "${REPO_ROOT}/README.md" ]]; then
  size=$(wc -c < "${REPO_ROOT}/README.md")
  [[ "${size}" -lt 500 ]] && push "WARN" "README.md is very short (<500 bytes)" "README.md"
fi

echo "${findings}" > "${OUT}"
