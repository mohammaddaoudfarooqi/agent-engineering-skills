#!/usr/bin/env bash
# Phase: K8s/IaC — Checkov, kube-score, Polaris, kubescape on K8s manifests.
set -uo pipefail
REPO_ROOT="${1:?}"; RAW_DIR="${2:?}"
cd "${REPO_ROOT}" || exit 1

K8S_DIR=""
for d in environments k8s deploy/k8s chart charts; do
  [[ -d "${REPO_ROOT}/${d}" ]] && K8S_DIR="${REPO_ROOT}/${d}" && break
done

if [[ -z "${K8S_DIR}" ]]; then
  echo "[]" > "${RAW_DIR}/k8s_iac.checkov.json"
  exit 0
fi

if command -v checkov >/dev/null 2>&1; then
  checkov -d "${K8S_DIR}" --quiet --output json \
    > "${RAW_DIR}/k8s_iac.checkov.json" 2>/dev/null || true
fi

if command -v kube-score >/dev/null 2>&1; then
  # Recurse to catch nested layouts like environments/staging/values.yaml.
  YAMLS=()
  while IFS= read -r f; do YAMLS+=("$f"); done < <(find "${K8S_DIR}" -type f \( -name '*.yaml' -o -name '*.yml' \) 2>/dev/null)
  if [[ ${#YAMLS[@]} -gt 0 ]]; then
    kube-score score --output-format json "${YAMLS[@]}" 2>/dev/null \
      > "${RAW_DIR}/k8s_iac.kube-score.json" || true
  else
    echo "[]" > "${RAW_DIR}/k8s_iac.kube-score.json"
  fi
fi

if command -v polaris >/dev/null 2>&1; then
  polaris audit --audit-path "${K8S_DIR}" --format json \
    > "${RAW_DIR}/k8s_iac.polaris.json" 2>/dev/null || true
fi

if command -v kubescape >/dev/null 2>&1; then
  kubescape scan framework nsa "${K8S_DIR}" --format json \
    --output "${RAW_DIR}/k8s_iac.kubescape.json" 2>/dev/null || true
fi
