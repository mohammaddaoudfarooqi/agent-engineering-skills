#!/usr/bin/env bash
# Phase (opt-in): Load test — k6 OSS. Requires user-provided k6 scripts under tests/load/.
# Each script's summary is exported as load.summary.<name>.json so render_report.py
# can parse it via the load.summary prefix.
set -uo pipefail
REPO_ROOT="${1:?}"; RAW_DIR="${2:?}"
cd "${REPO_ROOT}" || exit 1

if ! command -v k6 >/dev/null 2>&1; then
  echo "[]" > "${RAW_DIR}/load.k6.json"
  echo "{\"skipped\":\"k6 not installed\"}" > "${RAW_DIR}/load.note.json"
  exit 0
fi

LOAD_DIR=""
for d in tests/load load; do
  [[ -d "${REPO_ROOT}/${d}" ]] && LOAD_DIR="${REPO_ROOT}/${d}" && break
done
if [[ -z "${LOAD_DIR}" ]]; then
  echo "[]" > "${RAW_DIR}/load.k6.json"
  echo "{\"skipped\":\"no tests/load directory\"}" > "${RAW_DIR}/load.note.json"
  exit 0
fi

ran_any=0
produced_any=0
for script in "${LOAD_DIR}"/*.js; do
  [[ -f "${script}" ]] || continue
  ran_any=1
  base="$(basename "${script}" .js)"
  out="${RAW_DIR}/load.summary.${base}.json"
  k6 run --quiet --summary-export="${out}" "${script}" 2>/dev/null || true
  [[ -s "${out}" ]] && produced_any=1
done

if [[ "${ran_any}" == 0 ]]; then
  echo "[]" > "${RAW_DIR}/load.k6.json"
  echo "{\"skipped\":\"no .js scripts under ${LOAD_DIR}\"}" > "${RAW_DIR}/load.note.json"
elif [[ "${produced_any}" == 0 ]]; then
  echo "{\"skipped\":\"all k6 runs produced no summary (network/script error)\"}" > "${RAW_DIR}/load.note.json"
fi
