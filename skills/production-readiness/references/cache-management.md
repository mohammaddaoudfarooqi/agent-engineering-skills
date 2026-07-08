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
└── raw/                             ← per-tool output + per-phase .log/.status files
```

Each tool writes `raw/<phase>.<tool>.json` (e.g. `secrets.trufflehog.json`,
`k8s_iac.checkov.json`), plus a `<phase>.log` and `<phase>.status` per phase.
Non-obvious cases:

- `deps.pnpm.json` vs `deps.npm.json` — depends on the detected package manager; `deps.pip-audit.<dir>.<file>.json` is per Python project.
- `containers.dockle.json` — only if `PRR_IMAGE_TAG` is set.
- `observability.json`, `docs.json`, `visual.json` — passthrough schema (phase writes the finding schema directly).
- `<phase>.note.json` — present when that phase was skipped (e.g. `frontend.note.json`, `load.note.json`).
- `lhci/` — raw Lighthouse `LHR-*.json` reports; `visual/` — screenshots + `run.log` (only with `--include=visual`).
- `dast.zap.json` (`--include=dast`), `load.summary.<name>.json` (per k6 script, `--include=load`).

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
