# Report Format & Verdict Logic

## Severity scale

| Level | Meaning | Examples |
|---|---|---|
| `BLOCK` | Must-fix before deploy | Verified secret in git, CRITICAL CVE in prod path, `runAsRoot` in K8s, missing CSP on public site |
| `HIGH` | Fix before next release | HIGH CVE, missing probes, no timeouts on outbound calls, missing /healthz |
| `WARN` | Address in next sprint | Hadolint warnings, missing structured logger, low Lighthouse perf, Polaris warnings |
| `INFO` | Note for posterity | Style nits, Ruff warnings, intentional patterns |

## Verdict logic

```
if any(severity == BLOCK):           NO-GO
elif count(severity == HIGH) >= 5:    NO-GO
elif any(severity == HIGH)
     or count(severity == WARN) >=10: GO WITH RISKS
else:                                 GO
```

Override rules:
- A category with **0 raw findings AND 0 tool errors** is reported as "What's Good".
- A category with raw findings but only `INFO` is reported as `OK with notes`.
- Tools that errored or were skipped are listed under "Coverage gaps" with the install command.

## Report sections (in order)

1. **Verdict banner** — GO / NO-GO / GO WITH RISKS, with the one-sentence reason.
2. **Severity counts** — table of BLOCK/HIGH/WARN/INFO totals.
3. **What's Good** — categories with no high-severity findings (always present, even if short).
4. **Stack** — detected languages, package managers, container files, K8s manifests (raw JSON).
5. **Findings by category** — secrets, dependencies, SAST, containers, IaC, K8s, observability, resilience, repo-posture, code-quality, docs, security, performance, accessibility, frontend, visual.
   - Each finding: severity, tool, `file:line` cite, message, remediation.
   - Cap 50 per category; remainder linked to raw JSON.
6. **Coverage gaps** — phases that errored or whose tools weren't installed (link to `errors.log` and `bootstrap.log`).
7. **Recommended next actions** — chained skill calls (security-review, github-actions, doc-authoring, kanopy-drone-deployer).
8. **Appendix** — raw scanner output paths.

## Report-rendering rules

- Always include `file:line` for every finding that has one. If no path, omit the cite column rather than printing "—".
- Group multi-tool overlapping findings (e.g., a CVE in both `pnpm audit` and OSV-Scanner) into one row, listing both tools.
- Surface the `What's Good` section even when most categories fail — it gives signal that scanners *did* run those checks.
- Use absolute repo-relative paths (no `/Users/...`).
- Output is Markdown; companion `findings.sarif` is emitted at `.production-readiness/findings.sarif` for GitHub code-scanning.

## Triage hints (when interpreting findings for the user)

- A `console.log` in `src/lib/logger.ts` is intentional → INFO not WARN.
- A `latest` tag in a Dockerfile referenced only from `docker/dev.Dockerfile` is OK if the file is dev-only.
- A scorecard score of 4/10 on a brand-new repo without published releases is expected; surface as INFO.
- Lighthouse perf < 0.8 on an internal admin SPA is INFO unless the user flagged perf as critical.

## What NOT to include

- No "X% production-ready" score — false precision.
- No emoji status badges in the report body (only in the verdict banner).
- No re-prints of every CVE summary; link to OSV/NVD instead.
- No PII in the report (e.g., redact email addresses found by secret scanners).
