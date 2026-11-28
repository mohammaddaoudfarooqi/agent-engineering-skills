# agent-engineering-skills

Engineering discipline for AI coding agents.
Spec-driven development, CI/CD, production-readiness audits, and
documentation as composable skills.

[![License](https://img.shields.io/badge/license-Apache--2.0-blue)](LICENSE)
[![skills.sh](https://skills.sh/b/mohammaddaoudfarooqi/agent-engineering-skills)](https://skills.sh/mohammaddaoudfarooqi/agent-engineering-skills)

---

## What this is

A small, opinionated set of agent skills that cover the core engineering
loop: **spec → ship → audit → document**. Each skill is built on the same
[Workflow Router Pattern](docs/workflow-router-pattern.md) — a router that
classifies your request, then runs only the phases that workflow needs.

| Skill | What it does | When to use |
| --- | --- | --- |
| [`spec-driven-tdd`](skills/spec-driven-tdd/) | Turns ambiguous requests into specs, derives tests from them, and runs strict red-green-refactor TDD. Handles greenfield, brownfield (with or without existing tests), refactors, and complex bug fixes. | Building a new module, adding a feature with unclear requirements, refactoring legacy code without tests, or fixing a bug where the root cause is non-obvious. |
| [`github-actions`](skills/github-actions/) | Generates production-grade GitHub Actions workflows from repo analysis. Security-hardened (action pinning by SHA, OIDC, least-privilege), with caching and optimisation. Handles greenfield, brownfield, and audits. | Bootstrapping CI for a new project, hardening an existing pipeline against supply-chain risks, auditing workflows for security and efficiency, or migrating from another CI system. |
| [`production-readiness`](skills/production-readiness/) | Runs an OSS-only readiness audit (Trivy, Semgrep, TruffleHog, OSV-Scanner, Checkov, and more), then synthesizes the results into one Markdown report with file:line findings and a Go/No-Go verdict. Detection is deterministic; the agent only triages and synthesizes. | Deciding whether a codebase is safe to ship, running a pre-release audit, or scanning for security, observability, and reliability gaps before going live. |
| [`doc-authoring`](skills/doc-authoring/) | Generates accurate, maintainable documentation classified by [Diataxis](https://diataxis.fr) type (tutorial, how-to, reference, explanation). Handles greenfield, brownfield, audits, and identifying what documentation is missing. | Generating a README for a fresh repo, refreshing stale documentation, restructuring scattered docs into a Diataxis layout, or auditing what documentation a project is missing. |
| [`text-humanizer`](skills/text-humanizer/) | Rewrites AI-generated prose so it reads as human-authored: cuts marketing language, uniform cadence, over-explaining, and false balance, while preserving technical accuracy and matching the document's register. | Polishing generated documentation, a README, a design doc, or a status report before it ships, or de-AI-ing any prose that must not read as machine-written. |
| [`eli5`](skills/eli5/) | Explains code, systems, errors, and engineering concepts in plain chat text pitched to a named audience. Leads with a one-sentence answer, uses at most one analogy and says where it breaks, cites `file:line` for code, and keeps every simplification true at the next level of detail. | Onboarding onto an unfamiliar repo or PR, explaining an incident to a manager, or understanding a concept, error, or trade-off without wading through jargon. |

The skills compose. Spec the feature, ship it through CI, audit it for
production, then document it — and `doc-authoring` hands its prose-heavy
output to `text-humanizer` so what ships reads as if a person wrote it.
`eli5` sits alongside the loop: use it whenever someone needs to understand
what the code, the CI run, or the audit finding actually means.

---

## Quickstart

After installing (see below), invoke a skill from your agent. The session
below is an *illustrative example* of the workflow shape, not literal
agent output — actual phrasing, question count, and timings vary by agent
and project.

```
> use spec-driven-tdd to add a rate-limiter to the API

[Workflow Router]
  Existing codebase + has tests → Brownfield (with tests)
  Phases: Explore → Clarify → Specify (delta) → Test Plan → TDD → Verify

[Phase 0 — Explore]
  Reading src/api/handlers/, src/middleware/, tests/...
  Existing rate-limiting? None found.
  Test framework: pytest, ~120 tests, 78% coverage on src/api/.

[Phase 1 — Clarify] 3 questions:
  1. Per-IP, per-user, or per-API-key limits?
  2. In-memory or Redis-backed (multi-instance)?
  3. Reject with 429 + Retry-After, or queue?

> per-API-key, redis, 429 + Retry-After

[Phase 2 — Specify (delta)]
  REQ-01: WHEN a request arrives THE SYSTEM SHALL identify caller via API key.
  REQ-02: WHILE caller exceeds N req/min THE SYSTEM SHALL respond 429.
  ... (4 more)

[Phase 4 — Test Plan] 11 tests across 3 files. Approve? (y/n)
> y

[Phase 5 — TDD] Red-Green-Refactor for each test...
[Phase 6 — Verify] All 131 tests passing. Coverage on src/api/ now 84%.
```

Each skill follows the same shape: route → declare phases → run them →
verify. You always know what's coming next, and you can interrupt at any
phase boundary.

---

## Install

**One command, no questions asked:**

```bash
npx skills add mohammaddaoudfarooqi/agent-engineering-skills -g --all -y
```

This installs all six skills globally for every supported agent —
Claude Code, Cursor, Codex, Copilot, OpenCode, Cline, Gemini CLI,
Windsurf, and 50+ more. Skills only activate when you launch the agent
that reads them; nothing runs in the background.

### Other install patterns

```bash
# Just one specific agent
npx skills add mohammaddaoudfarooqi/agent-engineering-skills -g -a claude-code -y

# Just one specific skill
npx skills add mohammaddaoudfarooqi/agent-engineering-skills -g --skill spec-driven-tdd -y

# Project-local instead of global (commit with your team, omit -g)
npx skills add mohammaddaoudfarooqi/agent-engineering-skills --all -y

# Interactive mode (omit -y/--all) to pick skills and agents manually
npx skills add mohammaddaoudfarooqi/agent-engineering-skills
```

See [`vercel-labs/skills`](https://github.com/vercel-labs/skills) for the
full CLI reference.

### Updating

To pull the latest version of every installed skill:

```bash
npx skills update -g
```

The CLI reports which skills changed. Running agents pick up the new
content on their next message — no restart needed. See the
[CHANGELOG](CHANGELOG.md) for what's new.

### Claude Code (manual)

If you prefer not to use the CLI:

```bash
# Clone anywhere
git clone https://github.com/mohammaddaoudfarooqi/agent-engineering-skills.git

# Symlink each skill into ~/.claude/skills/
cd agent-engineering-skills
for s in skills/*/; do
  ln -s "$PWD/$s" ~/.claude/skills/$(basename "$s")
done
```

This puts each `SKILL.md` exactly where Claude Code expects it:
`~/.claude/skills/<skill-name>/SKILL.md`.

### Other agents (manual)

Each skill is a directory containing `SKILL.md` (Anthropic skills format:
YAML frontmatter with `name` and `description`, plus a body). Most modern
AI coding agents accept this format directly or via a small adapter; the
skills.sh CLI above handles the adapter step automatically.

If you're loading manually into another agent, point it at
`skills/<skill-name>/SKILL.md` and let it discover `references/` from
relative paths.

---

## The Workflow Router Pattern

Every skill in this repo starts with a router that asks one question:
**what kind of task is this?**

```
Request + Repo state
        |
        v
+-----------------+
| Workflow Router |
+-----------------+
        |
        +--> Greenfield  --+
        |                  |
        +--> Brownfield ---+
        |                  |
        +--> Refactor   ---+
        |                  |
        +--> Bugfix     ---+
        |                  |
        +--> Audit      ---+
                           |
                           v
                  Shared verification
```

*Each skill picks the subset of workflows that fits its domain.*
`spec-driven-tdd` uses Greenfield, Brownfield (×2), Refactor (×2), and Bugfix.
`github-actions` and `doc-authoring` use Greenfield, Brownfield, and
Audit. `production-readiness` routes by audit scope (full, scoped, deep,
cached), `text-humanizer` routes by task mode (rewrite, edit-in-place,
author, detect), and `eli5` routes by subject (concept, code-path,
incident, tradeoff). The router collapses
what would otherwise be several narrow skills into one with a single
discoverable entry point. All workflows converge on a shared verification
phase.

Read the full pattern: [`docs/workflow-router-pattern.md`](docs/workflow-router-pattern.md).

---

## Documentation

- [Getting Started](docs/getting-started.md) — install and run your first skill in ten minutes.
- [Workflow Router Pattern](docs/workflow-router-pattern.md) — the design pattern shared by every skill in this repo.
- [Skill Format Reference](docs/skill-format-reference.md) — frontmatter, body structure, validation rules. For contributors.
- [CONTRIBUTING](CONTRIBUTING.md) — how to propose a new skill.
- [CHANGELOG](CHANGELOG.md) — version history.

---

## What this is not

- **Not one-shot codegen.** Each skill runs a multi-phase workflow with
  human checkpoints. Approve the spec before tests are written. Approve
  the test plan before code is written. The skills slow the agent down
  on purpose.
- **Not a substitute for code review.** Generated specs, tests,
  workflows, and docs are starting points that still need a human to
  read them.
- **Not framework-specific.** The skills work across Python, JS/TS, Go,
  Rust, and other ecosystems. Domain-specific tooling (e.g. a particular
  test runner) is detected at the Discover/Explore phase.

---

## Built on

These skills wrap publicly known engineering methodologies, applied
consistently to AI coding agent workflows:

- [Diataxis](https://diataxis.fr) — Daniele Procida's documentation framework.
- [EARS notation](https://alistairmavin.com/ears/) — Easy Approach to Requirements Syntax.
- [Spec-driven development](https://github.com/github/spec-kit) — popularised by GitHub's spec-kit.
- Characterization tests — Michael Feathers, *Working Effectively with Legacy Code*.
- Red-Green-Refactor TDD — Kent Beck.

The skills don't claim to invent any of these. They package them as
agent-runnable workflows so your AI assistant follows the discipline by
default.

---

## License

Apache License 2.0. See [LICENSE](LICENSE) and [NOTICE](NOTICE).

---

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). New skills are welcome if they
follow the Workflow Router pattern and address a distinct engineering
domain.

---

## Author

Mohammad Daoud Farooqi —
[GitHub](https://github.com/mohammaddaoudfarooqi) ·
[LinkedIn](https://www.linkedin.com/in/farooqimdd)
