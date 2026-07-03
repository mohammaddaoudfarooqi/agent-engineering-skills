#!/usr/bin/env python3
"""Aggregate raw scanner JSON output into a single Markdown production-readiness report.

Reads .production-readiness/raw/*.json, normalizes each tool's output to a common
finding schema, applies the scoring rubric, and renders PRODUCTION_READINESS.md
using assets/report-template.md as the skeleton.
"""
from __future__ import annotations

import argparse
import json
import re
import string
import sys
from collections import defaultdict
from dataclasses import dataclass
from pathlib import Path
from typing import Any, Iterable

SEVERITY_RANK = {"BLOCK": 0, "HIGH": 1, "WARN": 2, "INFO": 3, "OK": 4}

VALID_FINDING_KEYS = {"severity", "category", "message", "tool", "path", "line", "remediation"}


def _s(x: Any) -> str:
    """Coerce a JSON value to string. None → ''."""
    return "" if x is None else str(x)


@dataclass
class Finding:
    severity: str
    category: str
    message: str
    tool: str
    path: str = ""
    line: int = 0
    remediation: str = ""

    @property
    def cite(self) -> str:
        if self.path and self.line:
            return f"{self.path}:{self.line}"
        return self.path or ""


def _norm_sev(s: str) -> str:
    s = (s or "").upper()
    return {
        "CRITICAL": "BLOCK",
        "ERROR": "HIGH",
        "WARNING": "WARN",
        "MEDIUM": "WARN",
        "LOW": "INFO",
        "NOTE": "INFO",
        "UNKNOWN": "INFO",
    }.get(s, s if s in SEVERITY_RANK else "INFO")


def _cvss_score_from_vector(vec: str) -> float | None:
    if not vec:
        return None
    m = re.match(r"^\s*(\d+(?:\.\d+)?)", vec)
    if m:
        try:
            return float(m.group(1))
        except ValueError:
            return None
    return None


# ---------- per-tool parsers ----------

def parse_trufflehog(data: Any) -> Iterable[Finding]:
    if not isinstance(data, list):
        return
    for item in data:
        if not isinstance(item, dict):
            continue
        meta = (item.get("SourceMetadata") or {}).get("Data", {}).get("Git", {}) or {}
        yield Finding(
            severity="BLOCK",
            category="secrets",
            message=f"Verified secret: {_s(item.get('DetectorName')) or 'unknown'}",
            tool="trufflehog",
            path=_s(meta.get("file")),
            line=int(meta.get("line") or 0),
            remediation="Rotate the credential and remove it from git history (BFG/git-filter-repo).",
        )


def parse_gitleaks(data: Any) -> Iterable[Finding]:
    if not isinstance(data, list):
        return
    for item in data:
        if not isinstance(item, dict):
            continue
        yield Finding(
            severity="HIGH",
            category="secrets",
            message=f"Potential secret: {_s(item.get('RuleID')) or 'unknown'}",
            tool="gitleaks",
            path=_s(item.get("File")),
            line=int(item.get("StartLine") or 0),
            remediation="Verify and rotate; add to .gitleaksignore if false positive.",
        )


def parse_osv(data: Any) -> Iterable[Finding]:
    for r in (data or {}).get("results", []) or []:
        src = _s((r.get("source") or {}).get("path"))
        for pkg in r.get("packages") or []:
            name = _s((pkg.get("package") or {}).get("name")) or "?"
            for v in pkg.get("vulnerabilities") or []:
                score = None
                for s in v.get("severity") or []:
                    score = _cvss_score_from_vector(_s(s.get("score")))
                    if score is not None:
                        break
                db_sev = _s((v.get("database_specific") or {}).get("severity"))
                if score is not None:
                    if score >= 9.0:
                        sev = "BLOCK"
                    elif score >= 7.0:
                        sev = "HIGH"
                    elif score >= 4.0:
                        sev = "WARN"
                    else:
                        sev = "INFO"
                else:
                    sev = _norm_sev(db_sev) if db_sev else "HIGH"
                yield Finding(
                    severity=sev,
                    category="dependencies",
                    message=f"{name}: {_s(v.get('id'))} — {_s(v.get('summary'))[:120]}",
                    tool="osv-scanner",
                    path=src,
                    remediation=f"Upgrade {name}; see {_s(v.get('id'))}.",
                )


def parse_semgrep(data: Any, category_override: str | None = None) -> Iterable[Finding]:
    for r in (data or {}).get("results") or []:
        ext = r.get("extra") or {}
        sev = _norm_sev(_s(ext.get("severity")) or "INFO")
        rule = _s(r.get("check_id"))
        if category_override:
            cat = category_override
        else:
            cat = "sast"
            low = rule.lower()
            if "secret" in low:
                cat = "secrets"
            elif "owasp" in low:
                cat = "security"
        yield Finding(
            severity=sev,
            category=cat,
            message=(_s(ext.get("message")) or rule)[:200],
            tool="semgrep",
            path=_s(r.get("path")),
            line=int((r.get("start") or {}).get("line") or 0),
            remediation=_s(ext.get("fix")),
        )


def parse_semgrep_resilience(data: Any) -> Iterable[Finding]:
    yield from parse_semgrep(data, category_override="resilience")


def parse_bandit(data: Any) -> Iterable[Finding]:
    for r in (data or {}).get("results") or []:
        yield Finding(
            severity=_norm_sev(_s(r.get("issue_severity")) or "INFO"),
            category="sast",
            message=_s(r.get("issue_text"))[:200],
            tool="bandit",
            path=_s(r.get("filename")),
            line=int(r.get("line_number") or 0),
        )


def parse_ruff(data: Any) -> Iterable[Finding]:
    if not isinstance(data, list):
        return
    for item in data:
        if not isinstance(item, dict):
            continue
        yield Finding(
            severity="INFO",
            category="code-quality",
            message=f"{_s(item.get('code'))}: {_s(item.get('message'))[:160]}",
            tool="ruff",
            path=_s(item.get("filename")),
            line=int((item.get("location") or {}).get("row") or 0),
        )


def parse_trivy_fs(data: Any) -> Iterable[Finding]:
    for res in (data or {}).get("Results") or []:
        target = _s(res.get("Target"))
        cls = _s(res.get("Class"))
        # Trivy Class values: lang-pkgs, os-pkgs, config, secret, license-file, custom.
        if cls in ("lang-pkgs", "os-pkgs"):
            vuln_cat = "dependencies"
        elif cls == "secret":
            vuln_cat = "secrets"
        else:
            vuln_cat = "containers"

        for v in res.get("Vulnerabilities") or []:
            sev = _norm_sev(_s(v.get("Severity")) or "INFO")
            yield Finding(
                severity=sev,
                category=vuln_cat,
                message=f"{_s(v.get('PkgName')) or '?'}@{_s(v.get('InstalledVersion')) or '?'}: {_s(v.get('VulnerabilityID'))}",
                tool="trivy",
                path=target,
                remediation=f"Upgrade to {_s(v.get('FixedVersion'))}" if v.get("FixedVersion") else "",
            )
        for m in res.get("Misconfigurations") or []:
            yield Finding(
                severity=_norm_sev(_s(m.get("Severity")) or "WARN"),
                category="iac",
                message=f"{_s(m.get('ID'))}: {_s(m.get('Title'))}",
                tool="trivy",
                path=target,
                line=int((m.get("CauseMetadata") or {}).get("StartLine") or 0),
                remediation=_s(m.get("Resolution")),
            )
        for s in res.get("Secrets") or []:
            yield Finding(
                severity="HIGH",
                category="secrets",
                message=f"{_s(s.get('RuleID'))}: {_s(s.get('Title'))}",
                tool="trivy",
                path=target,
                line=int(s.get("StartLine") or 0),
            )


def parse_hadolint(data: Any) -> Iterable[Finding]:
    items = data if isinstance(data, list) else []
    for item in items:
        if not isinstance(item, dict):
            continue
        yield Finding(
            severity=_norm_sev(_s(item.get("level")) or "INFO"),
            category="containers",
            message=f"{_s(item.get('code'))}: {_s(item.get('message'))}",
            tool="hadolint",
            path=_s(item.get("file")),
            line=int(item.get("line") or 0),
        )


def parse_dockle(data: Any) -> Iterable[Finding]:
    details = (data or {}).get("details") or []
    if not isinstance(details, list):
        return
    for d in details:
        if not isinstance(d, dict):
            continue
        level = _s(d.get("level")).upper()
        sev = {"FATAL": "HIGH", "WARN": "WARN", "INFO": "INFO", "PASS": "INFO", "SKIP": "INFO"}.get(level, "INFO")
        yield Finding(
            severity=sev,
            category="containers",
            message=f"{_s(d.get('code'))}: {_s(d.get('title'))}",
            tool="dockle",
        )


def parse_checkov(data: Any) -> Iterable[Finding]:
    groups = data if isinstance(data, list) else [data] if isinstance(data, dict) else []
    for g in groups:
        if not isinstance(g, dict):
            continue
        results = g.get("results") if isinstance(g.get("results"), dict) else g
        for failed in (results.get("failed_checks") or []):
            yield Finding(
                severity=_norm_sev(_s(failed.get("severity")) or "WARN"),
                category="iac",
                message=f"{_s(failed.get('check_id'))}: {_s(failed.get('check_name'))[:160]}",
                tool="checkov",
                path=_s(failed.get("file_path")),
                line=int((failed.get("file_line_range") or [0])[0] or 0),
                remediation=_s(failed.get("guideline")),
            )


def parse_kube_score(data: Any) -> Iterable[Finding]:
    items = data if isinstance(data, list) else []
    for obj in items:
        if not isinstance(obj, dict):
            continue
        path = _s(obj.get("fileName") or obj.get("file_name"))
        for chk in obj.get("checks") or []:
            grade = chk.get("grade", 10)
            if grade >= 10:
                continue
            sev = "WARN" if grade >= 5 else "HIGH"
            comments = chk.get("comments") or []
            msg = _s((chk.get("check") or {}).get("name"))
            for c in comments:
                yield Finding(
                    severity=sev,
                    category="k8s",
                    message=f"{msg}: {_s(c.get('summary'))[:160]}",
                    tool="kube-score",
                    path=path,
                )


def parse_polaris(data: Any) -> Iterable[Finding]:
    for res in (data or {}).get("Results") or []:
        for ctr in (res.get("PodResult") or {}).get("ContainerResults") or []:
            for k, v in (ctr.get("Results") or {}).items():
                if v.get("Success"):
                    continue
                yield Finding(
                    severity=_norm_sev(_s(v.get("Severity")) or "WARN"),
                    category="k8s",
                    message=f"{k}: {_s(v.get('Message'))[:160]}",
                    tool="polaris",
                    path=_s(res.get("Name")),
                )


def parse_kubescape(data: Any) -> Iterable[Finding]:
    for r in (data or {}).get("results") or []:
        for ctrl in r.get("controls") or []:
            if (ctrl.get("status") or {}).get("status") == "passed":
                continue
            yield Finding(
                severity="WARN",
                category="k8s",
                message=f"{_s(ctrl.get('controlID'))}: {_s(ctrl.get('name'))}",
                tool="kubescape",
                path=_s(r.get("resourceID")),
            )


def parse_scorecard(data: Any) -> Iterable[Finding]:
    if not isinstance(data, dict) or data.get("skipped"):
        return
    score = data.get("score", -1)
    if isinstance(score, (int, float)) and score >= 0:
        sev = "INFO" if score >= 7 else ("WARN" if score >= 5 else "HIGH")
        yield Finding(
            severity=sev,
            category="repo-posture",
            message=f"OpenSSF Scorecard: {score}/10",
            tool="scorecard",
        )
    for c in data.get("checks") or []:
        cscore = c.get("score")
        if cscore is None:
            continue
        if isinstance(cscore, (int, float)) and cscore < 5:
            yield Finding(
                severity="WARN",
                category="repo-posture",
                message=f"{_s(c.get('name'))}: {_s(c.get('reason'))[:160]}",
                tool="scorecard",
            )


def parse_pnpm_npm_audit(data: Any) -> Iterable[Finding]:
    """Modern (pnpm v7+, npm v7+) and legacy (npm v6) audit schema."""
    if not isinstance(data, dict):
        return
    vulns = data.get("vulnerabilities")
    metadata_total = ((data.get("metadata") or {}).get("vulnerabilities") or {})
    has_modern = isinstance(vulns, dict) and vulns
    if has_modern:
        for name, v in vulns.items():
            if not isinstance(v, dict):
                continue
            sev = _norm_sev(_s(v.get("severity")) or "WARN")
            via = v.get("via")
            title = ""
            if isinstance(via, list) and via:
                first = via[0]
                if isinstance(first, dict):
                    title = _s(first.get("title")) or _s(first.get("source"))
                else:
                    title = _s(first)
            fix = v.get("fixAvailable")
            if isinstance(fix, dict):
                rem = f"Upgrade {_s(fix.get('name'))} to {_s(fix.get('version'))}"
            elif fix:
                rem = "Run `pnpm audit --fix`"
            else:
                rem = ""
            yield Finding(
                severity=sev,
                category="dependencies",
                message=f"{name}: {title[:160]}",
                tool="npm-audit",
                remediation=rem,
            )
        return
    # Legacy v6: {advisories: {...}}
    advisories = data.get("advisories") or {}
    if advisories:
        for _, a in advisories.items():
            if not isinstance(a, dict):
                continue
            yield Finding(
                severity=_norm_sev(_s(a.get("severity")) or "WARN"),
                category="dependencies",
                message=f"{_s(a.get('module_name')) or '?'}: {_s(a.get('title'))[:160]}",
                tool="npm-audit",
                remediation=f"Upgrade to {_s(a.get('patched_versions'))}" if a.get("patched_versions") else "",
            )


def parse_pip_audit(data: Any) -> Iterable[Finding]:
    items = (data or {}).get("dependencies", []) if isinstance(data, dict) else (data or [])
    if not isinstance(items, list):
        items = []
    for d in items:
        if not isinstance(d, dict):
            continue
        for v in d.get("vulns") or []:
            fixes = v.get("fix_versions") or []
            rem = f"Upgrade to {','.join(_s(x) for x in fixes)}" if fixes else ""
            yield Finding(
                severity="HIGH",
                category="dependencies",
                message=f"{_s(d.get('name')) or '?'}: {_s(v.get('id'))}",
                tool="pip-audit",
                remediation=rem,
            )


def parse_detect_secrets(data: Any) -> Iterable[Finding]:
    if not isinstance(data, dict):
        return
    for path, hits in (data.get("results") or {}).items():
        if not isinstance(hits, list):
            continue
        for h in hits:
            if not isinstance(h, dict):
                continue
            yield Finding(
                severity="HIGH",
                category="secrets",
                message=f"detect-secrets: {_s(h.get('type')) or 'potential secret'}",
                tool="detect-secrets",
                path=_s(path),
                line=int(h.get("line_number") or 0),
                remediation="Verify and rotate; add to .secrets.baseline if false positive.",
            )


def parse_lhci(data: Any) -> Iterable[Finding]:
    """Lighthouse CI: list of LHR JSON reports."""
    items = data if isinstance(data, list) else [data] if isinstance(data, dict) else []
    for r in items:
        if not isinstance(r, dict):
            continue
        cats = r.get("categories") or {}
        url = _s(r.get("finalUrl") or r.get("requestedUrl"))
        thresholds = {"performance": 0.8, "accessibility": 0.9, "best-practices": 0.8, "seo": 0.9}
        for key, threshold in thresholds.items():
            cat = cats.get(key) or {}
            score = cat.get("score")
            if score is None:
                continue
            if score < threshold * 0.7:
                sev = "HIGH"
            elif score < threshold:
                sev = "WARN"
            else:
                sev = "INFO"
            yield Finding(
                severity=sev,
                category="performance" if key == "performance" else (
                    "accessibility" if key == "accessibility" else "frontend"
                ),
                message=f"Lighthouse {key}: {score:.2f} (target {threshold:.2f}) — {url}",
                tool="lighthouse-ci",
                remediation="See lhci report under .production-readiness/raw/lhci/",
            )


def parse_zap(data: Any) -> Iterable[Finding]:
    if not isinstance(data, dict):
        return
    for site in data.get("site") or []:
        if not isinstance(site, dict):
            continue
        host = _s(site.get("@host") or site.get("@name"))
        for alert in site.get("alerts") or []:
            if not isinstance(alert, dict):
                continue
            risk = _s(alert.get("riskdesc")).split()[0] if alert.get("riskdesc") else ""
            sev_map = {"High": "HIGH", "Medium": "WARN", "Low": "INFO", "Informational": "INFO"}
            sev = sev_map.get(risk, "WARN")
            yield Finding(
                severity=sev,
                category="security",
                message=f"{_s(alert.get('alert'))} ({_s(alert.get('pluginid'))}) on {host}",
                tool="zap",
                remediation=_s(alert.get("solution"))[:200],
            )


def parse_k6(data: Any) -> Iterable[Finding]:
    """k6 summary export — emit threshold breaches."""
    if not isinstance(data, dict):
        return
    metrics = data.get("metrics") or {}
    for name, m in metrics.items():
        if not isinstance(m, dict):
            continue
        thresholds = m.get("thresholds") or {}
        for tname, t in thresholds.items():
            if not isinstance(t, dict):
                continue
            if t.get("ok") is False:
                yield Finding(
                    severity="HIGH",
                    category="performance",
                    message=f"k6 threshold breach: {name} {tname}",
                    tool="k6",
                )


def parse_passthrough(data: Any) -> Iterable[Finding]:
    """For phase scripts that already emit our schema. Robust to bad items."""
    if not isinstance(data, list):
        return
    for item in data:
        if not isinstance(item, dict) or "severity" not in item:
            continue
        try:
            kwargs = {k: item[k] for k in VALID_FINDING_KEYS if k in item}
            kwargs.setdefault("category", "")
            kwargs.setdefault("message", "")
            kwargs.setdefault("tool", "")
            yield Finding(**kwargs)
        except Exception as e:
            print(f"[render_report] passthrough item dropped: {e}", file=sys.stderr)


# Prefix-based parser dispatch. The first matching prefix wins.
# Prefixes are matched against the filename (basename), not the full path.
PARSER_PREFIXES: list[tuple[str, Any]] = [
    ("secrets.trufflehog", parse_trufflehog),
    ("secrets.gitleaks", parse_gitleaks),
    ("secrets.detect-secrets", parse_detect_secrets),
    ("deps.osv", parse_osv),
    ("deps.pnpm", parse_pnpm_npm_audit),
    ("deps.npm", parse_pnpm_npm_audit),
    ("deps.pip-audit", parse_pip_audit),
    ("sast.semgrep", parse_semgrep),
    ("sast.bandit", parse_bandit),
    ("sast.ruff", parse_ruff),
    ("containers.trivy-fs", parse_trivy_fs),
    ("containers.hadolint", parse_hadolint),
    ("containers.dockle", parse_dockle),
    ("k8s_iac.checkov", parse_checkov),
    ("k8s_iac.kube-score", parse_kube_score),
    ("k8s_iac.polaris", parse_polaris),
    ("k8s_iac.kubescape", parse_kubescape),
    ("repo_posture.scorecard", parse_scorecard),
    ("observability", parse_passthrough),
    ("docs", parse_passthrough),
    ("resilience.semgrep", parse_semgrep_resilience),
    ("frontend.lhci", parse_lhci),
    ("dast.zap", parse_zap),
    ("load.k6", parse_k6),
    ("load.summary", parse_k6),
    ("visual", parse_passthrough),
]


def dispatch(fname: str):
    base = fname
    for prefix, parser in PARSER_PREFIXES:
        if base.startswith(prefix):
            return parser
    return None


def load_findings(raw_dir: Path) -> list[Finding]:
    findings: list[Finding] = []
    for path in sorted(raw_dir.glob("*.json")):
        if path.stat().st_size == 0:
            continue
        # Skip auxiliary "note" files etc.
        if path.name.endswith(".note.json"):
            continue
        parser = dispatch(path.name)
        if parser is None:
            continue
        try:
            data = json.loads(path.read_text() or "null")
        except Exception as e:
            print(f"[render_report] cannot parse {path.name}: {e}", file=sys.stderr)
            continue
        try:
            for f in parser(data):
                findings.append(f)
        except Exception as e:
            print(f"[render_report] parser failed for {path.name}: {e}", file=sys.stderr)
    return findings


def deduplicate(findings: list[Finding]) -> list[Finding]:
    seen: dict[tuple, Finding] = {}
    for f in findings:
        key = (f.category, f.path, f.line, f.message[:100])
        if key not in seen or SEVERITY_RANK.get(f.severity, 99) < SEVERITY_RANK.get(seen[key].severity, 99):
            seen[key] = f
    return list(seen.values())


def verdict(findings: list[Finding]) -> tuple[str, str]:
    blocks = [f for f in findings if f.severity == "BLOCK"]
    highs = [f for f in findings if f.severity == "HIGH"]
    warns = [f for f in findings if f.severity == "WARN"]
    if blocks:
        return "NO-GO", f"{len(blocks)} blocking issue(s) (verified secrets, critical CVEs, or critical IaC misconfigs)."
    if len(highs) >= 5:
        return "NO-GO", f"{len(highs)} high-severity issues exceed threshold (5)."
    if highs or len(warns) >= 10:
        return "GO WITH RISKS", f"{len(highs)} HIGH and {len(warns)} WARN findings — fix before next release."
    return "GO", "No blocking or high-severity findings."


def render(findings: list[Finding], stack: dict, template: str) -> str:
    by_cat: dict[str, list[Finding]] = defaultdict(list)
    for f in findings:
        by_cat[f.category].append(f)
    for k in by_cat:
        by_cat[k].sort(key=lambda f: SEVERITY_RANK.get(f.severity, 99))

    v, why = verdict(findings)

    counts = defaultdict(int)
    for f in findings:
        counts[f.severity] += 1

    summary_table = "| Severity | Count |\n|---|---|\n"
    for sev in ("BLOCK", "HIGH", "WARN", "INFO"):
        summary_table += f"| {sev} | {counts.get(sev,0)} |\n"

    good = []
    for cat in [
        "secrets", "dependencies", "containers", "iac", "k8s", "sast",
        "observability", "docs", "repo-posture", "resilience",
        "performance", "accessibility",
    ]:
        cat_findings = [f for f in by_cat.get(cat, []) if f.severity in ("BLOCK", "HIGH", "WARN")]
        if not cat_findings:
            good.append(f"- **{cat}** — no high-severity findings")

    findings_md = ""
    cat_order = [
        "secrets", "dependencies", "sast", "containers", "iac", "k8s",
        "observability", "resilience", "repo-posture", "code-quality",
        "docs", "security", "performance", "accessibility", "frontend", "visual",
    ]
    for cat in cat_order + [c for c in by_cat if c not in cat_order]:
        items = by_cat.get(cat, [])
        if not items:
            continue
        findings_md += f"\n### {cat}\n\n"
        any_cite = any(f.cite for f in items)
        if any_cite:
            findings_md += "| Sev | Tool | Location | Message | Remediation |\n|---|---|---|---|---|\n"
        else:
            findings_md += "| Sev | Tool | Message | Remediation |\n|---|---|---|---|\n"
        for f in items[:50]:
            msg = f.message.replace("|", "\\|")[:200]
            rem = f.remediation.replace("|", "\\|")[:160]
            if any_cite:
                cite = f"`{f.cite}`" if f.cite else ""
                findings_md += f"| {f.severity} | {f.tool} | {cite} | {msg} | {rem} |\n"
            else:
                findings_md += f"| {f.severity} | {f.tool} | {msg} | {rem} |\n"
        if len(items) > 50:
            findings_md += f"\n_…{len(items)-50} more findings in `.production-readiness/raw/`_\n"

    # Use string.Template (no risk of brace collisions inside substituted JSON).
    return string.Template(template).safe_substitute(
        verdict=v,
        verdict_reason=why,
        stack=json.dumps(stack, indent=2) if stack else "{}",
        summary_table=summary_table,
        whats_good="\n".join(good) if good else "_(no clean categories yet)_",
        findings=findings_md or "_(no findings parsed)_",
        total=str(len(findings)),
    )


def main() -> int:
    p = argparse.ArgumentParser()
    p.add_argument("--raw-dir", required=True)
    p.add_argument("--stack", required=True)
    p.add_argument("--template", required=True)
    p.add_argument("--out", required=True)
    args = p.parse_args()

    raw_dir = Path(args.raw_dir)
    stack: dict = {}
    if Path(args.stack).exists():
        try:
            stack = json.loads(Path(args.stack).read_text())
        except Exception as e:
            print(f"[render_report] could not load stack: {e}", file=sys.stderr)

    template = Path(args.template).read_text()
    findings = deduplicate(load_findings(raw_dir))

    out_path = Path(args.out)
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(render(findings, stack, template))

    def _sarif_location(f: Finding) -> list:
        if not f.path:
            return []
        loc: dict = {"artifactLocation": {"uri": f.path}}
        # Only emit a region when we actually have a line, so GitHub doesn't
        # show every line-less finding as line 1.
        if f.line and f.line > 0:
            loc["region"] = {"startLine": f.line}
        return [{"physicalLocation": loc}]

    sarif = {
        "$schema": "https://json.schemastore.org/sarif-2.1.0.json",
        "version": "2.1.0",
        "runs": [{
            "tool": {"driver": {"name": "production-readiness-skill", "version": "1.3.0"}},
            "results": [{
                "level": {"BLOCK": "error", "HIGH": "error", "WARN": "warning", "INFO": "note"}.get(f.severity, "note"),
                "message": {"text": f"[{f.tool}/{f.category}] {f.message}"},
                "locations": _sarif_location(f),
            } for f in findings]
        }]
    }
    (raw_dir.parent / "findings.sarif").write_text(json.dumps(sarif, indent=2))

    v, why = verdict(findings)
    print(f"\nVerdict: {v} — {why}")
    print(f"Total findings: {len(findings)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
