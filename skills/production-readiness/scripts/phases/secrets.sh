#!/usr/bin/env bash
# Phase: Secrets — TruffleHog (verified) + Gitleaks + detect-secrets baseline diff.
set -uo pipefail
REPO_ROOT="${1:?}"; RAW_DIR="${2:?}"
cd "${REPO_ROOT}" || exit 1

if command -v trufflehog >/dev/null 2>&1; then
  trufflehog git "file://${REPO_ROOT}" --only-verified --json 2>/dev/null \
    | jq -s 'map(select(type == "object"))' \
    > "${RAW_DIR}/secrets.trufflehog.json" 2>/dev/null \
    || echo "[]" > "${RAW_DIR}/secrets.trufflehog.json"
fi

if command -v gitleaks >/dev/null 2>&1; then
  gitleaks detect --source "${REPO_ROOT}" --report-format json \
    --report-path "${RAW_DIR}/secrets.gitleaks.json" --no-banner --redact 2>/dev/null || true
fi

if command -v detect-secrets >/dev/null 2>&1; then
  detect-secrets scan --all-files \
    --exclude-files 'node_modules|\.venv|dist|build|\.production-readiness' \
    > "${RAW_DIR}/secrets.detect-secrets.json" 2>/dev/null || true
fi
