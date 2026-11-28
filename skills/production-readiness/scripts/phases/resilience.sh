#!/usr/bin/env bash
# Phase: Resilience — custom Semgrep rules for timeouts/retries/graceful shutdown.
set -uo pipefail
REPO_ROOT="${1:?}"; RAW_DIR="${2:?}"
SKILL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "${REPO_ROOT}" || exit 1

if command -v semgrep >/dev/null 2>&1; then
  semgrep scan \
    --config "${SKILL_DIR}/semgrep-rules/resilience.yml" \
    --json --quiet --metrics off \
    --exclude node_modules --exclude .venv --exclude dist --exclude build \
    "${REPO_ROOT}" > "${RAW_DIR}/resilience.semgrep.json" 2>/dev/null || true
else
  echo "[]" > "${RAW_DIR}/resilience.semgrep.json"
fi
