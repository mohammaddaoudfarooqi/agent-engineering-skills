# Cache Management

The skill writes raw scanner output and the rendered report to `.production-readiness/`. This directory is auto-gitignored on first run.

## Layout

```
.production-readiness/
├── stack.json                       ← detected stack
├── bootstrap.log                    ← tool install log
├── errors.log                       ← phases that returned non-zero (rc summary)
├── .cache-key                       ← HEAD SHA used for the last successful scan
├── .gitignore                       ← auto-written; contains '*' so this dir self-excludes
├── findings.sarif                   ← aggregate, GitHub code-scanning compatible
└── raw/
    ├── secrets.trufflehog.json
    ├── secrets.gitleaks.json
    ├── secrets.detect-secrets.json
    ├── deps.osv.json
    ├── deps.pnpm.json               ← (or deps.npm.json depending on package manager)
    ├── deps.pip-audit.<dir>.<file>.json
    ├── sast.semgrep.json
    ├── sast.bandit.json
    ├── sast.ruff.json
    ├── containers.trivy-fs.json
    ├── containers.hadolint.json
    ├── containers.dockle.json       ← only if PRR_IMAGE_TAG is set
    ├── k8s_iac.checkov.json
    ├── k8s_iac.kube-score.json
    ├── k8s_iac.polaris.json
    ├── k8s_iac.kubescape.json
    ├── repo_posture.scorecard.json
    ├── observability.json           ← passthrough schema
    ├── resilience.semgrep.json
    ├── docs.json                    ← passthrough schema
    ├── frontend.lhci.json           ← Lighthouse CI runs (only if a build artifact exists)
    ├── frontend.note.json           ← present when frontend phase skipped
    ├── lhci/                        ← raw LHR-*.json reports
    ├── dast.zap.json                ← only if --include=dast
    ├── load.summary.<name>.json     ← per k6 script summary, only if --include=load
    ├── load.note.json               ← present when load phase skipped
    ├── visual.json                  ← passthrough schema, only if --include=visual
    ├── visual/                      ← screenshots + run.log (only if --include=visual)
    ├── <phase>.log                  ← stdout/stderr of each phase
    └── <phase>.status               ← exit code of each phase ("0" on success)
```

## Cache key

`.cache-key` is the **git HEAD SHA** of the most recent scan whose render succeeded. It is written when `render_report.py` exits 0, regardless of whether individual phases failed. Phase failures are surfaced via `errors.log` and the per-phase `<phase>.log` files — they don't suppress the cache.

To require full success (every phase rc=0) before persisting the cache, set `PRR_STRICT_CACHE=1` in the environment.

If `render_report.py` itself fails, `.cache-key` is removed so `--cached` refuses on the next run.

## Invalidation

- `--fresh` — delete `raw/` entirely, delete `.cache-key`, and rescan from scratch.
- `--cached` — refuse if `.cache-key` doesn't match `git rev-parse HEAD`. Otherwise print the cached report path and exit 0 (no scan run).
- Default (no flag) — full re-scan. There is **no** per-phase mtime check; every default invocation re-runs every selected phase.

## Errors log

`errors.log` is truncated at the start of every non-cached run. It contains one line per failing phase in the form `<phase>=<rc>` (e.g. `dast=124` for a timeout). To investigate a failed phase, read its corresponding `<phase>.log` for stdout+stderr.

## Gitignore

The skill writes `.production-readiness/.gitignore` containing `*` on first run, so the directory self-excludes from `git status`. No need to add an entry to the repo's root `.gitignore`.

## CI integration

In CI, prefer:
- `--fresh` (don't trust cache across runners)
- `PRR_PHASE_TIMEOUT_SEC=300` to fit common CI minute budgets
- Upload `findings.sarif` to GitHub code-scanning via `github/codeql-action/upload-sarif`
- Fail the job on NO-GO (parse the verdict from the first H1-banner line of the rendered report, or check the SARIF for `level: "error"` results)
