#!/usr/bin/env bash
# Detect the stack composition of the repo and write .production-readiness/stack.json
set -euo pipefail

REPO_ROOT="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
OUT_DIR="${REPO_ROOT}/.production-readiness"
mkdir -p "${OUT_DIR}"

# Capture HEAD safely. --verify rejects non-SHA output (e.g. "HEAD" on empty repos).
GIT_HEAD="$(git rev-parse --verify HEAD 2>/dev/null || true)"
[[ -z "${GIT_HEAD}" ]] && GIT_HEAD="unknown"

has() { [[ -e "$1" ]] && echo true || echo false; }
find_first() { find "${REPO_ROOT}" -maxdepth 4 -name "$1" -not -path '*/node_modules/*' -not -path '*/.venv/*' -not -path '*/dist/*' -not -path '*/build/*' 2>/dev/null | head -1; }
count() { find "${REPO_ROOT}" -maxdepth 4 -name "$1" -not -path '*/node_modules/*' -not -path '*/.venv/*' 2>/dev/null | wc -l | tr -d ' '; }

cat > "${OUT_DIR}/stack.json" <<JSON
{
  "repo_root": "${REPO_ROOT}",
  "languages": {
    "typescript": $([[ -n "$(find_first 'tsconfig.json')" ]] && echo true || echo false),
    "javascript": $([[ -n "$(find_first 'package.json')" ]] && echo true || echo false),
    "python": $([[ -n "$(find_first 'pyproject.toml')$(find_first 'requirements.txt')$(find_first 'setup.py')" ]] && echo true || echo false),
    "go": $(has "${REPO_ROOT}/go.mod"),
    "rust": $(has "${REPO_ROOT}/Cargo.toml")
  },
  "package_managers": {
    "pnpm": $(has "${REPO_ROOT}/pnpm-workspace.yaml"),
    "npm": $(has "${REPO_ROOT}/package-lock.json"),
    "yarn": $(has "${REPO_ROOT}/yarn.lock"),
    "pip": $([[ -n "$(find_first 'requirements.txt')" ]] && echo true || echo false),
    "uv": $(has "${REPO_ROOT}/uv.lock"),
    "poetry": $(has "${REPO_ROOT}/poetry.lock")
  },
  "containers": {
    "dockerfile_count": $(count Dockerfile),
    "compose": $([[ -n "$(find_first 'docker-compose*.yml')$(find_first 'docker-compose*.yaml')" ]] && echo true || echo false)
  },
  "k8s": {
    "manifests_dir": "$([[ -d "${REPO_ROOT}/environments" ]] && echo environments || ([[ -d "${REPO_ROOT}/k8s" ]] && echo k8s || echo ""))",
    "helm_chart": $([[ -d "${REPO_ROOT}/chart" || -d "${REPO_ROOT}/charts" ]] && echo true || echo false)
  },
  "iac": {
    "terraform": $([[ -n "$(find_first '*.tf')" ]] && echo true || echo false)
  },
  "ci": {
    "github_actions": $([[ -d "${REPO_ROOT}/.github/workflows" ]] && echo true || echo false),
    "drone": $(has "${REPO_ROOT}/.drone.yml"),
    "gitlab": $(has "${REPO_ROOT}/.gitlab-ci.yml")
  },
  "frontend": {
    "vite": $([[ -n "$(find_first 'vite.config.ts')$(find_first 'vite.config.js')" ]] && echo true || echo false),
    "next": $([[ -n "$(find_first 'next.config.js')$(find_first 'next.config.ts')$(find_first 'next.config.mjs')" ]] && echo true || echo false),
    "react": $(find "${REPO_ROOT}" -maxdepth 4 -name package.json -not -path '*/node_modules/*' -exec grep -l '"react"' {} + 2>/dev/null | head -1 | grep -q . && echo true || echo false)
  },
  "git_head": "${GIT_HEAD}"
}
JSON

echo "stack.json written to ${OUT_DIR}/stack.json"
