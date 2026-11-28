#!/usr/bin/env bash
# Phase (opt-in): DAST — OWASP ZAP baseline scan against TARGET_URL.
set -uo pipefail
REPO_ROOT="${1:?}"; RAW_DIR="${2:?}"; TARGET_URL="${3:-}"
cd "${REPO_ROOT}" || exit 1

skip_with() {
  printf '{"skipped":%s}\n' "$(printf '%s' "$1" | (command -v jq >/dev/null 2>&1 && jq -Rs .) || printf '"%s"' "$1")" \
    > "${RAW_DIR}/dast.note.json"
  # render_report.py only consumes dast.zap.json, so write an empty array there
  # so the dispatcher doesn't try to parse the note as ZAP output.
  echo "{}" > "${RAW_DIR}/dast.zap.json"
  exit 0
}

if [[ -z "${TARGET_URL}" ]]; then
  skip_with "no --target-url provided"
fi
if ! command -v docker >/dev/null 2>&1; then
  skip_with "docker not available"
fi

docker run --rm \
  --user "$(id -u):$(id -g)" \
  -v "${RAW_DIR}:/zap/wrk:rw" \
  ghcr.io/zaproxy/zaproxy:stable \
  zap-baseline.py -t "${TARGET_URL}" -J zap.json 2>/dev/null || true

if [[ -f "${RAW_DIR}/zap.json" ]]; then
  mv "${RAW_DIR}/zap.json" "${RAW_DIR}/dast.zap.json"
else
  skip_with "zap baseline produced no output (network failure or container error)"
fi
