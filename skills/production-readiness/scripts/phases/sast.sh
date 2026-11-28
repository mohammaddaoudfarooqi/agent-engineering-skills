#!/usr/bin/env bash
# Phase: SAST — Semgrep CE (TS/React/Python/OWASP), Bandit (Python), Ruff (Python).
set -uo pipefail
REPO_ROOT="${1:?}"; RAW_DIR="${2:?}"
cd "${REPO_ROOT}" || exit 1

if command -v semgrep >/dev/null 2>&1; then
  semgrep scan \
    --config p/owasp-top-ten \
    --config p/typescript \
    --config p/react \
    --config p/python \
    --config p/dockerfile \
    --config p/secrets \
    --json \
    --quiet \
    --metrics off \
    --exclude node_modules --exclude dist --exclude build --exclude .venv --exclude .production-readiness \
    "${REPO_ROOT}" > "${RAW_DIR}/sast.semgrep.json" 2>/dev/null || true
fi

if command -v bandit >/dev/null 2>&1 && find "${REPO_ROOT}" -maxdepth 4 -name '*.py' -not -path '*/.venv/*' | head -1 | grep -q .; then
  bandit -r "${REPO_ROOT}" -f json -x 'node_modules,.venv,dist,build,.production-readiness' \
    > "${RAW_DIR}/sast.bandit.json" 2>/dev/null || true
fi

if command -v ruff >/dev/null 2>&1 && find "${REPO_ROOT}" -maxdepth 4 -name '*.py' -not -path '*/.venv/*' | head -1 | grep -q .; then
  ruff check --output-format json "${REPO_ROOT}" > "${RAW_DIR}/sast.ruff.json" 2>/dev/null || true
fi
