# Production Readiness Checklist

Synthesized from Google SRE PRR, 12-Factor App, AWS/Azure Well-Architected, Susan Fowler's Production-Ready Microservices, and the Mercari + SecDevOpsPro K8s checklists. Use this as the master rubric when interpreting scanner output.

## 1. Secrets management
- [ ] No hardcoded secrets in source or git history (TruffleHog `--only-verified` clean)
- [ ] `.env*`, `*.pem`, `*.key` in `.gitignore`
- [ ] Production secrets sourced from a vault (Infisical/Vault/ksec) — not env files committed to repo
- [ ] Secret rotation procedure documented in RUNBOOK
- [ ] Build-time secrets not baked into container layers (Trivy image scan clean)

## 2. Supply chain & dependencies
- [ ] Lockfile checked in (`pnpm-lock.yaml`, `requirements.txt` or `uv.lock`, `poetry.lock`)
- [ ] No HIGH/CRITICAL CVEs in production deps (OSV-Scanner + Trivy fs)
- [ ] Direct deps reviewed for active maintenance + license compliance
- [ ] SBOM generated for releases (Syft) and stored
- [ ] OpenSSF Scorecard ≥ 7

## 3. Container hardening
- [ ] Multi-stage build, slim base (alpine/distroless/slim)
- [ ] Runs as non-root user (`USER`)
- [ ] No `latest` tag in `FROM`
- [ ] `HEALTHCHECK` defined or K8s probes configured
- [ ] No secrets in environment variables baked into image
- [ ] Hadolint + Dockle pass

## 4. K8s / IaC posture
- [ ] `requests` and `limits` set on every container
- [ ] `livenessProbe`, `readinessProbe`, `startupProbe` (where applicable)
- [ ] `PodDisruptionBudget` for replicas >1
- [ ] `NetworkPolicy` defined or default-deny in cluster
- [ ] HPA configured with sensible min/max
- [ ] Anti-affinity for HA workloads
- [ ] Read-only root filesystem
- [ ] `securityContext.runAsNonRoot: true`
- [ ] No privileged containers
- [ ] Checkov + kube-score + kubescape NSA framework pass

## 5. Observability
- [ ] Structured JSON logs (pino/winston/structlog/loguru) — no raw `console.log`/`print`
- [ ] Request IDs propagated end-to-end
- [ ] Prometheus metrics endpoint (`/metrics`) or OTLP exporter configured
- [ ] OpenTelemetry tracing instrumented
- [ ] Dashboards + alerts referenced in RUNBOOK
- [ ] Log levels configurable via env

## 6. Health & lifecycle
- [ ] `/healthz` (liveness) and `/readyz` (readiness) endpoints
- [ ] Graceful shutdown on SIGTERM (drain inflight, close DB pools)
- [ ] Idempotent startup (restart-safe)
- [ ] `terminationGracePeriodSeconds` matches actual drain time

## 7. Resilience
- [ ] All outbound HTTP/DB calls have explicit timeouts (resilience.yml Semgrep clean)
- [ ] Retries with backoff + jitter where idempotent
- [ ] Circuit breakers for external dependencies
- [ ] No bare `except:` or swallowed errors
- [ ] Connection pools sized + bounded

## 8. Performance (frontend SPA)
- [ ] Lighthouse Performance ≥ 0.8
- [ ] Lighthouse Accessibility ≥ 0.9
- [ ] Lighthouse SEO ≥ 0.9
- [ ] Code splitting per route
- [ ] Bundle size budget enforced
- [ ] Images optimized (WebP/AVIF, lazy loading)
- [ ] Core Web Vitals monitored (CLS, LCP, INP)

## 9. Performance (backend)
- [ ] p95 latency budget defined per endpoint
- [ ] k6 OSS load tests for critical paths
- [ ] DB queries indexed (no N+1, no full collection scans)
- [ ] Cache hit ratio targets defined where applicable

## 10. Security (app)
- [ ] OWASP Top 10 Semgrep pack passes (no HIGH)
- [ ] CSP header set in `nginx.conf` / framework middleware
- [ ] HTTPS enforced; HSTS header
- [ ] AuthN + AuthZ on every non-public endpoint
- [ ] Input validation at every boundary (Zod/Pydantic)
- [ ] Rate limiting on public endpoints
- [ ] CORS allowlist (no `*` in production)

## 11. Testing & CI/CD
- [ ] Unit + integration test coverage ≥ team threshold
- [ ] Boundary tests for every public API
- [ ] CI fails on Trivy HIGH+, Checkov HIGH+, kube-score critical
- [ ] No direct push to `main`; required reviews + status checks
- [ ] Pre-commit hooks: lint, format, secret scan
- [ ] Dependabot / renovate enabled
- [ ] CI uses pinned action SHAs (not floating tags)

## 12. Config & 12-factor
- [ ] All config from env vars (12-factor III)
- [ ] No env-specific code branches (`if env === 'prod'`)
- [ ] Stateless processes (12-factor VI)
- [ ] Backing services swappable via config (12-factor IV)
- [ ] Logs to stdout/stderr (12-factor XI)

## 13. Docs & runbooks
- [ ] README covers: what, why, how to run, how to deploy
- [ ] RUNBOOK: on-call procedures, common alerts, rollback steps
- [ ] ARCHITECTURE diagram + key decisions
- [ ] ADRs for major decisions
- [ ] CHANGELOG kept up to date
- [ ] Incident playbook + escalation path

## 14. Cost & scaling
- [ ] requests/limits right-sized (no over-provisioning)
- [ ] HPA min/max set
- [ ] Idle resource cleanup (TTL on temp data)
- [ ] Cost dashboards reviewed monthly

## 15. Data & compliance
- [ ] PII classification documented
- [ ] Encryption at rest + in transit
- [ ] Backup + restore tested
- [ ] Data retention policy
- [ ] DSR/GDPR procedures (if applicable)
