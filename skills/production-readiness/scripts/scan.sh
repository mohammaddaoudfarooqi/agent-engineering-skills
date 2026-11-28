#!/usr/bin/env bash
# Production-readiness orchestrator. Runs detect + bootstrap + phases in parallel,
# aggregates raw output to .production-readiness/raw/<phase>.<tool>.json, then
# renders a Markdown report via render_report.py.
set -uo pipefail

REPO_ROOT="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
SKILL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT_DIR="${REPO_ROOT}/.production-readiness"
RAW_DIR="${OUT_DIR}/raw"
mkdir -p "${RAW_DIR}"

# Self-gitignore so the user's working tree stays clean.
if [[ ! -f "${OUT_DIR}/.gitignore" ]]; then
  echo '*' > "${OUT_DIR}/.gitignore"
fi

ONLY=""
SKIP=""
INCLUDE=""
FRESH=0
CACHED=0
NO_BOOTSTRAP=0
OUT_FILE="${REPO_ROOT}/PRODUCTION_READINESS.md"
TARGET_URL=""
PHASE_TIMEOUT="${PRR_PHASE_TIMEOUT_SEC:-600}"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --only=*)        ONLY="${1#*=}";        shift ;;
    --skip=*)        SKIP="${1#*=}";        shift ;;
    --include=*)     INCLUDE="${1#*=}";     shift ;;
    --target-url=*)  TARGET_URL="${1#*=}";  shift ;;
    --fresh)         FRESH=1;               shift ;;
    --cached)        CACHED=1;              shift ;;
    --no-bootstrap)  NO_BOOTSTRAP=1;        shift ;;
    --out=*)         OUT_FILE="${1#*=}";    shift ;;
    *) echo "Unknown arg: $1" >&2; exit 2 ;;
  esac
done

# Detect timeout binary (BSD systems / macOS may have only gtimeout via coreutils).
TIMEOUT_BIN="$(command -v timeout 2>/dev/null || command -v gtimeout 2>/dev/null || true)"
if [[ -z "${TIMEOUT_BIN}" ]]; then
  echo "[warn] no timeout/gtimeout found — phases will run without a timeout. Install coreutils on macOS: brew install coreutils" >&2
fi

HEAD_SHA="$(git -C "${REPO_ROOT}" rev-parse --verify HEAD 2>/dev/null || echo no-git)"
CACHE_KEY_FILE="${OUT_DIR}/.cache-key"

if [[ "${CACHED}" == 1 ]]; then
  if [[ ! -f "${OUT_FILE}" ]]; then
    echo "[error] --cached: no report at ${OUT_FILE}" >&2; exit 3
  fi
  CACHED_KEY="$(cat "${CACHE_KEY_FILE}" 2>/dev/null || echo "")"
  if [[ "${CACHED_KEY}" != "${HEAD_SHA}" ]]; then
    echo "[error] --cached: HEAD has moved (cache=${CACHED_KEY:-empty} vs HEAD=${HEAD_SHA}). Re-run without --cached." >&2
    exit 3
  fi
  echo "Using cached report at ${OUT_FILE} (HEAD=${HEAD_SHA})"
  exit 0
fi

if [[ "${FRESH}" == 1 ]]; then
  rm -rf "${RAW_DIR}"
  mkdir -p "${RAW_DIR}"
  rm -f "${OUT_DIR}/errors.log" "${CACHE_KEY_FILE}"
fi
printf '# %s — HEAD=%s\n' "$(date -u +%FT%TZ)" "${HEAD_SHA}" > "${OUT_DIR}/errors.log"

# Step 1: stack detect (writes stack.json — used to gate phases).
"${SKILL_DIR}/scripts/detect_stack.sh" >>"${OUT_DIR}/errors.log" 2>&1 || \
  echo "[warn] detect_stack.sh failed; phases will not be gated by stack" >&2

# Step 2: bootstrap missing tools, unless explicitly skipped.
if [[ "${NO_BOOTSTRAP}" != 1 ]]; then
  "${SKILL_DIR}/scripts/bootstrap_tools.sh" || true
fi

# Read stack.json for phase gating.
STACK_JSON="${OUT_DIR}/stack.json"
has_stack_key() {
  # has_stack_key '.languages.python' — returns 0 if true.
  command -v jq >/dev/null 2>&1 || return 0  # without jq, don't gate
  [[ -f "${STACK_JSON}" ]] || return 0
  local val
  val="$(jq -r "$1 // false" "${STACK_JSON}" 2>/dev/null || echo false)"
  [[ "${val}" == "true" ]]
}

# Default and opt-in phase sets.
ALL_PHASES=(secrets deps sast containers k8s_iac repo_posture observability frontend resilience docs)
OPTIONAL_PHASES=(dast load visual)

# Stack-based skip rules. If the stack says "no python", we skip the python-only
# half of deps/sast (the phases themselves are mixed; we just skip if BOTH halves
# are absent).
phase_relevant() {
  local p="$1"
  case "${p}" in
    frontend)
      has_stack_key '.frontend.vite' || has_stack_key '.frontend.next' || has_stack_key '.frontend.react'
      ;;
    k8s_iac)
      has_stack_key '.k8s.helm_chart' || \
      [[ -n "$(jq -r '.k8s.manifests_dir // ""' "${STACK_JSON}" 2>/dev/null)" ]]
      ;;
    *) return 0 ;;
  esac
}

selected() {
  local p="$1"
  if [[ -n "${ONLY}" ]]; then
    [[ ",${ONLY}," == *",${p},"* ]] && return 0 || return 1
  fi
  if [[ ",${SKIP}," == *",${p},"* ]]; then return 1; fi
  return 0
}

opted_in() {
  local p="$1"
  [[ ",${INCLUDE}," == *",${p},"* ]] && return 0
  [[ ",${ONLY}," == *",${p},"* ]] && return 0
  return 1
}

run_phase() {
  local phase="$1"
  local script="${SKILL_DIR}/scripts/phases/${phase}.sh"
  if [[ ! -x "${script}" ]]; then
    echo "[skip] ${phase}: no script at ${script}" >&2
    return 0
  fi
  echo "[start] ${phase}"
  local cmd
  if [[ -n "${TIMEOUT_BIN}" ]]; then
    cmd=( "${TIMEOUT_BIN}" "${PHASE_TIMEOUT}" "${script}" "${REPO_ROOT}" "${RAW_DIR}" "${TARGET_URL}" )
  else
    cmd=( "${script}" "${REPO_ROOT}" "${RAW_DIR}" "${TARGET_URL}" )
  fi
  local rc=0
  ( "${cmd[@]}" > "${RAW_DIR}/${phase}.log" 2>&1 ) || rc=$?
  echo "${rc}" > "${RAW_DIR}/${phase}.status"
  echo "[done]  ${phase} (rc=${rc})"
}

# Purge results from a prior run so a scoped (--only/--skip) or re-gated run
# never reports another phase's stale findings under the current HEAD.
rm -f "${RAW_DIR}"/*.status "${RAW_DIR}"/*.json 2>/dev/null || true

PIDS=()
for phase in "${ALL_PHASES[@]}"; do
  # `--only` is an explicit override and bypasses stack-based gating.
  if selected "${phase}" && { [[ -n "${ONLY}" ]] || phase_relevant "${phase}"; }; then
    run_phase "${phase}" &
    PIDS+=($!)
  fi
done

for phase in "${OPTIONAL_PHASES[@]}"; do
  if opted_in "${phase}"; then
    run_phase "${phase}" &
    PIDS+=($!)
  fi
done

# ${arr[@]+...} guard: bash < 4.4 treats an empty array as unbound under set -u.
for pid in ${PIDS[@]+"${PIDS[@]}"}; do wait "${pid}" || true; done

# Collect per-phase status (avoids interleaved appends to errors.log).
FAILED_PHASES=()
for sf in "${RAW_DIR}"/*.status; do
  [[ -f "${sf}" ]] || continue
  rc="$(cat "${sf}")"
  if [[ "${rc}" != "0" ]]; then
    phase="$(basename "${sf}" .status)"
    FAILED_PHASES+=("${phase}=${rc}")
  fi
done
if [[ ${#FAILED_PHASES[@]} -gt 0 ]]; then
  printf '%s\n' "${FAILED_PHASES[@]}" >> "${OUT_DIR}/errors.log"
fi

# Render report (always, even on partial failure).
RENDER_RC=0
python3 "${SKILL_DIR}/scripts/render_report.py" \
  --raw-dir "${RAW_DIR}" \
  --stack "${STACK_JSON}" \
  --template "${SKILL_DIR}/assets/report-template.md" \
  --out "${OUT_FILE}" || RENDER_RC=$?

# Cache key policy: persist on render success regardless of individual phase
# failures. Phase failures are surfaced via `errors.log` and `<phase>.log`, so
# users still see them, but a single timeout doesn't permanently disable
# `--cached`. If you want strict cache invalidation, set PRR_STRICT_CACHE=1.
if [[ "${RENDER_RC}" == 0 ]]; then
  if [[ "${PRR_STRICT_CACHE:-0}" == 1 && ${#FAILED_PHASES[@]} -gt 0 ]]; then
    rm -f "${CACHE_KEY_FILE}"
  else
    echo "${HEAD_SHA}" > "${CACHE_KEY_FILE}"
  fi
else
  rm -f "${CACHE_KEY_FILE}"
fi

echo ""
echo "Report: ${OUT_FILE}"
echo "Raw findings: ${RAW_DIR}"
[[ ${#FAILED_PHASES[@]} -gt 0 ]] && echo "Failed phases: ${FAILED_PHASES[*]}"
[[ "${RENDER_RC}" != 0 ]] && exit "${RENDER_RC}"
exit 0
