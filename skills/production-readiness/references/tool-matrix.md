# Tool ↔ Dimension Matrix (OSS-only)

Every tool listed is open-source (Apache/MIT/LGPL/MPL/BSD/AGPL/GPL). No paid SaaS dependencies.

**Legend:**
- ✅ **Wired** — the skill installs (via `bootstrap_tools.sh`) and invokes (via a phase script) this tool automatically.
- 📚 **Advisory** — listed here as a recommended OSS option for the dimension; not currently auto-wired. Add it manually or extend a phase script if you want it in the report.

## Secrets

| Tool | License | Purpose | Install |
|---|---|---|---|
| ✅ TruffleHog | Apache-2.0 | Verified-secrets across git history (uses live verifiers) | `brew install trufflehog` |
| ✅ Gitleaks | MIT | Pattern-based secrets, fast pre-commit | `brew install gitleaks` |
| ✅ detect-secrets | Apache-2.0 | Baseline-driven; pre-commit prevents new leaks | `pipx install detect-secrets` |

## Dependencies / SBOM

| Tool | License | Purpose | Install |
|---|---|---|---|
| ✅ OSV-Scanner | Apache-2.0 | Google's OSV database for npm/pnpm/pip/go/cargo | `brew install osv-scanner` |
| ✅ pnpm audit / npm audit | MIT | First-party JS dep scan | built-in |
| ✅ pip-audit | Apache-2.0 | Python deps | `pipx install pip-audit` |
| 📚 Syft | Apache-2.0 | SBOM generation (CycloneDX/SPDX) — bootstrap-installed but not yet invoked | `brew install syft` |
| 📚 Grype | Apache-2.0 | Vuln scan against the SBOM — bootstrap-installed but not yet invoked | `brew install grype` |
| ✅ OpenSSF Scorecard | Apache-2.0 | Repo-hygiene score | `brew install scorecard` |

## SAST / code quality

| Tool | License | Purpose | Install |
|---|---|---|---|
| ✅ Semgrep CE | LGPL-2.1 | Multi-language rule packs (`p/owasp-top-ten`, `p/typescript`, `p/react`, `p/python`) | `brew install semgrep` |
| ✅ Bandit | Apache-2.0 | Python SAST | `pipx install bandit` |
| ✅ Ruff | MIT | Python lint + format | `brew install ruff` |
| 📚 ESLint + plugins | MIT | TS/JS lint, security, jsx-a11y — project-local, not auto-wired | `pnpm add -D eslint` |

## Containers

| Tool | License | Purpose | Install |
|---|---|---|---|
| ✅ Trivy | Apache-2.0 | CVE + secret + IaC + SBOM (image + fs) | `brew install trivy` |
| ✅ Hadolint | GPL-3.0 | Dockerfile linter | `brew install hadolint` |
| ✅ Dockle | Apache-2.0 | CIS container hardening — runs only when `PRR_IMAGE_TAG=…` is set | `brew install goodwithtech/r/dockle` |

## K8s / IaC

| Tool | License | Purpose | Install |
|---|---|---|---|
| ✅ Checkov | Apache-2.0 | K8s/Helm/Terraform/Compose policies | `pipx install checkov` |
| ✅ kube-score | MIT | Probes, limits, NetworkPolicy, PDB | `brew install kube-score` |
| ✅ Polaris | Apache-2.0 | K8s best-practice audit | `brew install FairwindsOps/tap/polaris` |
| ✅ kubescape | Apache-2.0 | NSA/MITRE/CIS frameworks | `brew install kubescape` |
| 📚 kube-linter | Apache-2.0 | K8s misconfig — overlap with kube-score; not auto-wired | `brew install kube-linter` |
| 📚 Conftest | Apache-2.0 | Custom OPA/Rego policies — not auto-wired | `brew install conftest` |

## Frontend perf / a11y

| Tool | License | Purpose | Install |
|---|---|---|---|
| ✅ Lighthouse CI | Apache-2.0 | Perf + a11y + SEO + best-practices budgets — runs via `npx` against built dist/ | `pnpm add -D @lhci/cli` |
| 📚 axe-core | MPL-2.0 | A11y rule engine — Lighthouse already includes axe-core findings | `pnpm add -D @axe-core/cli` |
| 📚 pa11y | LGPL-3.0 | A11y CLI — overlaps with Lighthouse; not auto-wired | `pnpm add -D pa11y` |

## DAST (opt-in)

| Tool | License | Purpose | Install |
|---|---|---|---|
| ✅ OWASP ZAP | Apache-2.0 | Baseline DAST — only on `--include=dast`, requires Docker + `--target-url=URL` | `docker pull ghcr.io/zaproxy/zaproxy:stable` |
| 📚 Nuclei | MIT | Template-driven vuln scan — not auto-wired | `brew install nuclei` |

## Load / perf testing (opt-in)

| Tool | License | Purpose | Install |
|---|---|---|---|
| ✅ k6 OSS | AGPL-3.0 | Load + perf testing — only on `--include=load`, requires scripts under `tests/load/` | `brew install k6` |

## Visual QA (opt-in)

| Tool | License | Purpose | Install |
|---|---|---|---|
| ✅ Playwright | Apache-2.0 | Desktop + mobile screenshots, console/page-error capture, navigation status — only on `--include=visual` | installed phase-locally on first run |

Invoke with `--include=visual --target-url=URL`. Routes default to `/,/login,/dashboard`; override via `PRR_VISUAL_ROUTES=/,/about,/admin`. Screenshots land in `.production-readiness/raw/visual/`.

## Mutation / contract testing

| Tool | License | Purpose | Install |
|---|---|---|---|
| 📚 Stryker | Apache-2.0 | JS/TS mutation testing — not auto-wired | `pnpm add -D @stryker-mutator/core` |
| 📚 mutmut | BSD | Python mutation testing — not auto-wired | `pipx install mutmut` |
| 📚 Schemathesis | MIT | OpenAPI fuzzing / contract — not auto-wired | `pipx install schemathesis` |

## Observability (self-hosted, advisory only)

These are stacks to install in your own infrastructure for runtime observability — the skill detects whether your *code* references them (e.g., `opentelemetry`) but never deploys or queries them.

| Stack | License | Purpose |
|---|---|---|
| 📚 OpenTelemetry Collector | Apache-2.0 | OTel pipeline |
| 📚 Prometheus + Grafana OSS + Loki + Tempo | Apache-2.0 | Metrics/logs/traces |
| 📚 SigNoz | MIT | Full APM stack |
| 📚 GlitchTip | MIT | Sentry-compatible OSS error tracking |
| 📚 Jaeger | Apache-2.0 | Distributed tracing |

## Trail of Bits skills (AGPL-3.0)

Listed at `github.com/trailofbits/skills`:
- `agentic-actions-auditor` — CI YAML hardening
- `static-analysis` — CodeQL + Semgrep + SARIF
- `supply-chain-risk-auditor`
- `insecure-defaults`
- `differential-review`
- `mutation-testing`, `property-based-testing`
- `modern-python` — uv/ruff/pytest hygiene
- `devcontainer-setup`
