#!/usr/bin/env bash
# Phase (opt-in): Visual QA — Playwright captures desktop + mobile screenshots
# of priority routes against a running --target-url. Emits passthrough findings
# at .production-readiness/raw/visual.json with screenshot paths.
#
# Requires: --include=visual --target-url=URL  (e.g. http://localhost:5173).
# Routes can be customised via PRR_VISUAL_ROUTES (comma-separated).
set -uo pipefail
: "${1:?}"  # repo root: unused here, but keeps the shared phase-script signature
RAW_DIR="${2:?}"; TARGET_URL="${3:-}"

OUT="${RAW_DIR}/visual.json"
SHOT_DIR="${RAW_DIR}/visual"
mkdir -p "${SHOT_DIR}"

skip_with() {
  local sev="$1" msg="$2"
  printf '[{"severity":"%s","category":"visual","message":%s,"tool":"playwright"}]\n' \
    "${sev}" "$(printf '%s' "${msg}" | jq -Rs .)" > "${OUT}"
  exit 0
}

if [[ -z "${TARGET_URL}" ]]; then
  skip_with "INFO" "visual skipped: no --target-url provided"
fi
if ! command -v npx >/dev/null 2>&1 || ! command -v node >/dev/null 2>&1; then
  skip_with "INFO" "visual skipped: node/npx not available"
fi

ROUTES_CSV="${PRR_VISUAL_ROUTES:-/,/login,/dashboard}"
SCRIPT_FILE="${SHOT_DIR}/run.mjs"

cat > "${SCRIPT_FILE}" <<'JS'
import { chromium, devices } from 'playwright';
import { mkdirSync } from 'node:fs';
import { join } from 'node:path';

const target = process.env.PRR_TARGET;
const outDir = process.env.PRR_OUT;
const routes = (process.env.PRR_ROUTES || '/').split(',').map(r => r.trim()).filter(Boolean);
mkdirSync(outDir, { recursive: true });

const findings = [];
const safeName = s => s.replace(/[^a-z0-9]+/gi, '_').replace(/^_+|_+$/g, '') || 'root';

const browser = await chromium.launch();
for (const profileName of ['desktop', 'mobile']) {
  const ctx = profileName === 'desktop'
    ? await browser.newContext({ viewport: { width: 1440, height: 900 } })
    : await browser.newContext({ ...devices['iPhone 13'] });
  for (const route of routes) {
    const url = new URL(route, target).toString();
    const page = await ctx.newPage();
    const errors = [];
    page.on('pageerror', e => errors.push(String(e)));
    page.on('console', m => { if (m.type() === 'error') errors.push(m.text()); });
    let status = 'OK';
    let detail = '';
    try {
      const resp = await page.goto(url, { waitUntil: 'networkidle', timeout: 30000 });
      const code = resp ? resp.status() : 0;
      const shotPath = join(outDir, `${profileName}__${safeName(route)}.png`);
      await page.screenshot({ path: shotPath, fullPage: true });
      if (!resp || code >= 400) {
        status = 'WARN'; detail = `HTTP ${code}`;
      } else if (errors.length) {
        status = 'INFO'; detail = `${errors.length} console/page error(s)`;
      }
      findings.push({
        severity: status, category: 'visual', tool: 'playwright',
        message: `${profileName} ${route}: ${detail || 'captured'}`,
        path: shotPath, line: 0,
      });
    } catch (e) {
      findings.push({
        severity: 'WARN', category: 'visual', tool: 'playwright',
        message: `${profileName} ${route} failed: ${String(e).slice(0, 200)}`,
        path: '', line: 0,
      });
    } finally {
      await page.close();
    }
  }
  await ctx.close();
}
await browser.close();

process.stdout.write(JSON.stringify(findings, null, 2));
JS

# Install Playwright into a phase-local node_modules so `import 'playwright'`
# resolves. `npx -p playwright node SCRIPT` does NOT add the package to Node's
# module resolution — it only puts the bin on PATH.
NODE_HOME="${SHOT_DIR}/.node"
mkdir -p "${NODE_HOME}"
if [[ ! -d "${NODE_HOME}/node_modules/playwright" ]]; then
  ( cd "${NODE_HOME}" && \
    { [[ -f package.json ]] || echo '{"name":"prr-visual","private":true,"type":"module"}' > package.json; } && \
    npm install --no-audit --no-fund --silent playwright >>"${SHOT_DIR}/run.log" 2>&1 ) \
    || skip_with "WARN" "visual skipped: failed to install playwright; see ${SHOT_DIR}/run.log"
  # Browser binary; ignore failures (might already be installed system-wide)
  ( cd "${NODE_HOME}" && npx --yes playwright install chromium >>"${SHOT_DIR}/run.log" 2>&1 ) || true
fi

PRR_TARGET="${TARGET_URL}" \
PRR_OUT="${SHOT_DIR}" \
PRR_ROUTES="${ROUTES_CSV}" \
NODE_PATH="${NODE_HOME}/node_modules" \
node "${SCRIPT_FILE}" > "${OUT}" 2>>"${SHOT_DIR}/run.log" \
  || skip_with "WARN" "visual run failed; see ${SHOT_DIR}/run.log"
