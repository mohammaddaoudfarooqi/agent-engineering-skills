#!/usr/bin/env bash
# Phase: Containers — Trivy fs (CVE+secret+misconfig) + Hadolint per Dockerfile + Dockle (image when available).
set -uo pipefail
REPO_ROOT="${1:?}"; RAW_DIR="${2:?}"
cd "${REPO_ROOT}" || exit 1

if command -v trivy >/dev/null 2>&1; then
  # Repeated --skip-dirs flags work across all Trivy versions; CSV form is recent only.
  trivy fs --quiet --format json \
    --skip-dirs node_modules \
    --skip-dirs .venv \
    --skip-dirs dist \
    --skip-dirs build \
    --skip-dirs .production-readiness \
    --scanners vuln,secret,misconfig "${REPO_ROOT}" \
    > "${RAW_DIR}/containers.trivy-fs.json" 2>/dev/null || true
fi

if command -v hadolint >/dev/null 2>&1; then
  TMP="$(mktemp -d)"
  trap 'rm -rf "${TMP}"' EXIT
  i=0
  while IFS= read -r df; do
    [[ -z "${df}" ]] && continue
    out="${TMP}/h.${i}.json"
    hadolint --format json "${df}" 2>/dev/null \
      | jq --arg p "${df}" 'map(. + {file:$p})' > "${out}" 2>/dev/null || echo "[]" > "${out}"
    i=$((i+1))
  done < <(find "${REPO_ROOT}" -maxdepth 4 -name 'Dockerfile' -not -path '*/node_modules/*' 2>/dev/null)
  if compgen -G "${TMP}/h.*.json" > /dev/null; then
    jq -s 'add // []' "${TMP}"/h.*.json > "${RAW_DIR}/containers.hadolint.json" 2>/dev/null || echo "[]" > "${RAW_DIR}/containers.hadolint.json"
  else
    echo "[]" > "${RAW_DIR}/containers.hadolint.json"
  fi
fi

# Dockle is image-based. We can scan a built local image if PRR_IMAGE_TAG is set,
# otherwise we skip silently — without an image, Dockle has nothing to do.
if command -v dockle >/dev/null 2>&1 && [[ -n "${PRR_IMAGE_TAG:-}" ]]; then
  dockle -f json -o "${RAW_DIR}/containers.dockle.json" "${PRR_IMAGE_TAG}" 2>/dev/null || true
fi
