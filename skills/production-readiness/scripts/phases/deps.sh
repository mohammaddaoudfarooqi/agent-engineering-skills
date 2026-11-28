#!/usr/bin/env bash
# Phase: Dependencies — OSV-Scanner across full repo + per-stack audits.
set -uo pipefail
REPO_ROOT="${1:?}"; RAW_DIR="${2:?}"
cd "${REPO_ROOT}" || exit 1

if command -v osv-scanner >/dev/null 2>&1; then
  osv-scanner scan source --recursive --format json "${REPO_ROOT}" \
    > "${RAW_DIR}/deps.osv.json" 2>/dev/null || true
fi

if [[ -f "${REPO_ROOT}/pnpm-workspace.yaml" || -f "${REPO_ROOT}/package.json" ]]; then
  if command -v pnpm >/dev/null 2>&1; then
    (cd "${REPO_ROOT}" && pnpm audit --json --prod 2>/dev/null) > "${RAW_DIR}/deps.pnpm.json" || true
  elif command -v npm >/dev/null 2>&1; then
    (cd "${REPO_ROOT}" && npm audit --json --omit=dev 2>/dev/null) > "${RAW_DIR}/deps.npm.json" || true
  fi
fi

# Python: try every known requirements file (quoted-safe).
if command -v pip-audit >/dev/null 2>&1; then
  while IFS= read -r req; do
    [[ -z "${req}" ]] && continue
    parent="$(basename "$(dirname "${req}")")"
    fname="$(basename "${req}" .txt)"
    pip-audit --format json -r "${req}" \
      > "${RAW_DIR}/deps.pip-audit.${parent}.${fname}.json" 2>/dev/null || true
  done < <(find "${REPO_ROOT}" -maxdepth 4 -name 'requirements*.txt' -not -path '*/node_modules/*' -not -path '*/.venv/*' 2>/dev/null)
fi
