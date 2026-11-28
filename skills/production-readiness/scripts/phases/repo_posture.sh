#!/usr/bin/env bash
# Phase: Repo posture — OpenSSF Scorecard (requires a github.com remote).
set -uo pipefail
REPO_ROOT="${1:?}"; RAW_DIR="${2:?}"
cd "${REPO_ROOT}" || exit 1

REMOTE="$(git config --get remote.origin.url 2>/dev/null || true)"
if [[ -z "${REMOTE}" ]] || ! command -v scorecard >/dev/null 2>&1; then
  echo "{\"skipped\": true, \"reason\": \"no remote or scorecard missing\"}" \
    > "${RAW_DIR}/repo_posture.scorecard.json"
  exit 0
fi

# Only github.com is supported by scorecard's --repo flag.
# Strip a trailing slash and the optional ".git" suffix so we tolerate variants:
#   git@github.com:org/repo(.git)?
#   https://github.com/org/repo(.git)?(/)?
#   ssh://git@github.com/org/repo(.git)?
#   git+ssh://git@github.com/org/repo(.git)?
#   git://github.com/org/repo(.git)?
ORG_REPO=""
strip_git() { local s="$1"; s="${s%/}"; s="${s%.git}"; printf '%s' "${s}"; }
if [[ "${REMOTE}" =~ ^git@github\.com:([^/]+/[^/]+)$ ]]; then
  ORG_REPO="$(strip_git "${BASH_REMATCH[1]}")"
elif [[ "${REMOTE}" =~ ^https?://github\.com/([^/]+/[^/]+/?)$ ]]; then
  ORG_REPO="$(strip_git "${BASH_REMATCH[1]}")"
elif [[ "${REMOTE}" =~ ^(ssh|git\+ssh)://git@github\.com/([^/]+/[^/]+)$ ]]; then
  ORG_REPO="$(strip_git "${BASH_REMATCH[2]}")"
elif [[ "${REMOTE}" =~ ^git://github\.com/([^/]+/[^/]+)$ ]]; then
  ORG_REPO="$(strip_git "${BASH_REMATCH[1]}")"
fi

if [[ -z "${ORG_REPO}" ]]; then
  echo "{\"skipped\": true, \"reason\": \"non-github remote: ${REMOTE}\"}" \
    > "${RAW_DIR}/repo_posture.scorecard.json"
  exit 0
fi

scorecard --repo "github.com/${ORG_REPO}" --format json \
  > "${RAW_DIR}/repo_posture.scorecard.json" 2>/dev/null || true
