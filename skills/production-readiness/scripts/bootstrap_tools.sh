#!/usr/bin/env bash
# Install missing OSS production-readiness scanners. Idempotent.
# Never installs paid/SaaS clients. Prefers brew on macOS, pipx for Python tools,
# falling back to upstream install scripts (printed for the user, not auto-piped).
set -uo pipefail

REPO_ROOT="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
OUT_DIR="${REPO_ROOT}/.production-readiness"
mkdir -p "${OUT_DIR}"
LOG="${OUT_DIR}/bootstrap.log"
: > "${LOG}"

OS="$(uname -s)"
HAS_BREW=$(command -v brew >/dev/null 2>&1 && echo 1 || echo 0)
HAS_APT=$(command -v apt-get >/dev/null 2>&1 && echo 1 || echo 0)
HAS_PIPX=$(command -v pipx >/dev/null 2>&1 && echo 1 || echo 0)

# Sudo gating — never prompt. Use sudo only if root or passwordless sudo works.
SUDO=""
if [[ "$(id -u)" == 0 ]]; then
  SUDO=""
elif sudo -n true 2>/dev/null; then
  SUDO="sudo -n"
fi

log()  { printf '[bootstrap] %s\n' "$*" | tee -a "${LOG}"; }
warn() { printf '[bootstrap][WARN] %s\n' "$*" | tee -a "${LOG}" >&2; }
need() { command -v "$1" >/dev/null 2>&1; }

install_brew() {
  if [[ "${HAS_BREW}" == 1 ]]; then brew install "$1" >>"${LOG}" 2>&1 && return 0; fi
  return 1
}

install_apt() {
  if [[ "${HAS_APT}" == 1 ]] && { [[ -n "${SUDO}" ]] || [[ "$(id -u)" == 0 ]]; }; then
    ${SUDO} apt-get update -y >>"${LOG}" 2>&1 || true
    ${SUDO} apt-get install -y "$1" >>"${LOG}" 2>&1 && return 0
  fi
  return 1
}

install_pipx() {
  if [[ "${HAS_PIPX}" == 1 ]]; then pipx install "$1" >>"${LOG}" 2>&1 && return 0; fi
  if need pip3; then pip3 install --user "$1" >>"${LOG}" 2>&1 && return 0; fi
  return 1
}

ensure() {
  local bin="$1"; shift
  if need "${bin}"; then log "OK: ${bin} already installed"; return 0; fi
  log "Installing ${bin}..."
  for method in "$@"; do
    case "${method}" in
      brew:*)  install_brew  "${method#brew:}"  && need "${bin}" && { log "OK: ${bin} via brew"; return 0; } ;;
      apt:*)   install_apt   "${method#apt:}"   && need "${bin}" && { log "OK: ${bin} via apt"; return 0; } ;;
      pipx:*)  install_pipx  "${method#pipx:}"  && need "${bin}" && { log "OK: ${bin} via pipx"; return 0; } ;;
      script:*)
        local url="${method#script:}"
        warn "${bin} not auto-installable here. Run manually: curl -sSfL ${url} | sh"
        return 1
        ;;
    esac
  done
  warn "Could not install ${bin}. Phases using ${bin} will be skipped."
  return 1
}

# coreutils is needed on macOS for 'gtimeout' (used by scan.sh when 'timeout' is absent).
if [[ "${OS}" == "Darwin" ]] && ! need timeout && ! need gtimeout; then
  install_brew coreutils && log "OK: coreutils (provides gtimeout)" || warn "coreutils not installed; phases will run without timeouts"
fi

# --- Tool list (OSS-only). Drop dead apt: entries that are never in stock distro repos.
ensure trivy        brew:trivy        script:https://raw.githubusercontent.com/aquasecurity/trivy/main/contrib/install.sh
ensure semgrep      brew:semgrep      pipx:semgrep
ensure trufflehog   brew:trufflehog   script:https://raw.githubusercontent.com/trufflesecurity/trufflehog/main/scripts/install.sh
ensure gitleaks     brew:gitleaks
ensure detect-secrets pipx:detect-secrets
ensure osv-scanner  brew:osv-scanner  script:https://raw.githubusercontent.com/google/osv-scanner/main/scripts/install.sh
ensure pip-audit    pipx:pip-audit
ensure bandit       pipx:bandit
ensure ruff         brew:ruff         pipx:ruff
ensure hadolint     brew:hadolint
ensure dockle       brew:goodwithtech/r/dockle
ensure checkov      pipx:checkov
ensure kube-score   brew:kube-score
ensure polaris      brew:FairwindsOps/tap/polaris
ensure kubescape    brew:kubescape    script:https://raw.githubusercontent.com/kubescape/kubescape/master/install.sh
ensure scorecard    brew:scorecard
ensure syft         brew:syft         script:https://raw.githubusercontent.com/anchore/syft/main/install.sh
ensure grype        brew:grype        script:https://raw.githubusercontent.com/anchore/grype/main/install.sh
# jq is required by phase scripts; ensure it.
ensure jq           brew:jq           apt:jq

# Lighthouse CI / axe / pa11y / Playwright are project-local via npx; not installed globally.

log "Bootstrap finished. See ${LOG} for details."
