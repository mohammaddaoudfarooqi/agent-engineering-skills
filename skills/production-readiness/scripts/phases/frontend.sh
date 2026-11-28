#!/usr/bin/env bash
# Phase: Frontend — Lighthouse CI (perf/a11y/SEO/best-practices), bundle stats.
# Requires a built SPA. Skips gracefully if no build is available.
set -uo pipefail
REPO_ROOT="${1:?}"; RAW_DIR="${2:?}"
cd "${REPO_ROOT}" || exit 1

FRONTEND_DIR=""
for d in apps/web web frontend client; do
  [[ -d "${REPO_ROOT}/${d}" && -f "${REPO_ROOT}/${d}/package.json" ]] && FRONTEND_DIR="${REPO_ROOT}/${d}" && break
done
[[ -z "${FRONTEND_DIR}" ]] && { echo "[]" > "${RAW_DIR}/frontend.lhci.json"; exit 0; }

DIST=""
for d in dist build out .next; do
  [[ -d "${FRONTEND_DIR}/${d}" ]] && DIST="${FRONTEND_DIR}/${d}" && break
done

if [[ -z "${DIST}" ]]; then
  echo "[]" > "${RAW_DIR}/frontend.lhci.json"
  echo "{\"skipped\":\"no build artifact under ${FRONTEND_DIR}\"}" > "${RAW_DIR}/frontend.note.json"
  exit 0
fi

# Always start from a clean lhci output dir for this run.
LHCI_DIR="${RAW_DIR}/lhci"
rm -rf "${LHCI_DIR}"
mkdir -p "${LHCI_DIR}"

if command -v npx >/dev/null 2>&1; then
  ( cd "${FRONTEND_DIR}" && \
    npx --yes @lhci/cli@0.13.x autorun \
      --collect.staticDistDir="${DIST}" \
      --collect.numberOfRuns=1 \
      --upload.target=filesystem \
      --upload.outputDir="${LHCI_DIR}" 2>/dev/null ) || true

  # Lighthouse names full reports lhr-*.json. Restrict the glob accordingly.
  if compgen -G "${LHCI_DIR}/lhr-*.json" > /dev/null; then
    jq -s . "${LHCI_DIR}"/lhr-*.json 2>/dev/null > "${RAW_DIR}/frontend.lhci.json" \
      || echo "[]" > "${RAW_DIR}/frontend.lhci.json"
  else
    echo "[]" > "${RAW_DIR}/frontend.lhci.json"
  fi
fi
