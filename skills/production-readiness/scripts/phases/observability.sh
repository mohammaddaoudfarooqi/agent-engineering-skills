#!/usr/bin/env bash
# Phase: Observability — heuristic checks for logger, OTel, /healthz, structured logs.
# Pure grep-based; emits a normalized JSON list to .production-readiness/raw/observability.json.
set -uo pipefail
REPO_ROOT="${1:?}"; RAW_DIR="${2:?}"
cd "${REPO_ROOT}" || exit 1

OUT="${RAW_DIR}/observability.json"

# This phase manipulates JSON via jq. Without jq, emit an empty array and bail.
if ! command -v jq >/dev/null 2>&1; then
  echo "[]" > "${OUT}"
  exit 0
fi

findings='[]'

push() {
  local sev="$1" cat="$2" msg="$3" path="${4:-}" line="${5:-0}"
  findings=$(jq --arg s "${sev}" --arg c "${cat}" --arg m "${msg}" --arg p "${path}" --argjson l "${line}" \
    '. += [{severity:$s,category:$c,message:$m,path:$p,line:$l,tool:"observability-check"}]' <<<"${findings}")
}

# 1) console.log usage outside obvious logger files (cap at 20 hits)
console_hits=$(grep -RIn --include='*.ts' --include='*.tsx' --include='*.js' --include='*.jsx' \
  -E 'console\.(log|warn|error)' "${REPO_ROOT}" \
  --exclude-dir=node_modules --exclude-dir=dist --exclude-dir=build \
  --exclude-dir=.production-readiness 2>/dev/null \
  | grep -v -E '/(logger|logging)\.(ts|tsx|js|jsx|mjs|cjs)' | head -20 || true)
if [[ -n "${console_hits}" ]]; then
  while IFS= read -r line; do
    [[ -z "${line}" ]] && continue
    file="${line%%:*}"; rest="${line#*:}"; ln="${rest%%:*}"
    [[ "${ln}" =~ ^[0-9]+$ ]] || ln=0
    push "INFO" "observability" "Direct console.* call (prefer structured logger)" "${file}" "${ln}"
  done <<<"${console_hits}"
fi

# 2) OpenTelemetry presence — check across whole repo
if ! grep -RIlq --include='*.ts' --include='*.tsx' --include='*.py' \
    'opentelemetry' "${REPO_ROOT}" \
    --exclude-dir=node_modules --exclude-dir=.venv 2>/dev/null; then
  push "WARN" "observability" "No OpenTelemetry instrumentation found" "" 0
fi

# 3) Health endpoints
if ! grep -RIlq -E '/health(z)?|/ready(z)?' "${REPO_ROOT}" \
    --exclude-dir=node_modules --exclude-dir=.venv \
    --exclude-dir=.production-readiness 2>/dev/null; then
  push "WARN" "observability" "No /healthz or /readyz endpoint found" "" 0
fi

# 4) Structured logger dependency — collect candidate files first; only grep if any exist.
candidates=()
[[ -f "${REPO_ROOT}/package.json" ]] && candidates+=("${REPO_ROOT}/package.json")
shopt -s nullglob
for f in "${REPO_ROOT}"/services/*/requirements*.txt "${REPO_ROOT}"/services/*/pyproject.toml; do
  candidates+=("${f}")
done
shopt -u nullglob
if [[ ${#candidates[@]} -gt 0 ]]; then
  if ! grep -ElIq 'pino|winston|structlog|loguru' "${candidates[@]}" 2>/dev/null; then
    push "INFO" "observability" "No structured logger dependency detected (pino/winston/structlog/loguru)" "" 0
  fi
fi

echo "${findings}" > "${OUT}"
