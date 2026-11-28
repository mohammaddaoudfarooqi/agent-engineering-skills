# Skill Format Reference

Specification for a skill in this repository. For motivation and design
context, see [Workflow Router Pattern](workflow-router-pattern.md). For
contribution process, see [CONTRIBUTING](../CONTRIBUTING.md).

## Directory layout

```
skills/<skill-name>/
  SKILL.md
  references/
    <topic>.md
    ...
```

`<skill-name>` MUST be kebab-case and MUST match the `name` field in the
SKILL.md frontmatter.

`references/` is required. It contains supporting documents linked from
SKILL.md phases. A skill with no reference documents MAY ship an empty
`references/` directory.

## SKILL.md structure

```
---
name: <kebab-case-name>
description: >
  <body of description, under 1000 characters>
---

# <Title Case Skill Name>

<one-paragraph overview>

## Workflow Router

<router flowchart and signal table>

---

## Phase 0: <Phase Name>

<phase content>

## Phase 1: <Phase Name>

<phase content>

...

## Reference Files

<links to references/*.md>
```

## Frontmatter

YAML between `---` fences at the top of SKILL.md.

| Field | Required | Type | Constraint |
| --- | --- | --- | --- |
| `name` | Yes | string | Kebab-case. Must match the directory name. |
| `description` | Yes | string | One block; folded scalar (`>`) recommended. See *Description content* below. |

Additional fields are permitted but not required. The CI validator
ignores them.

### Description content

The description is the agent's primary signal for auto-invocation.
Order content as follows:

1. **Summary** — one sentence stating what the skill does.
2. **Workflow coverage** — sentence listing which workflows the skill
   handles (greenfield, brownfield, refactor, bugfix, audit, or a subset).
3. **Use when** — sentence beginning with "Use when..." listing concrete
   scenarios.
4. **Triggers on phrases** — paragraph beginning "Triggers on phrases
   like..." enumerating specific phrases users say.
5. **Triggers when** — paragraph beginning "Triggers when..." listing
   file patterns, code artifacts, or repo states that signal the skill
   applies.
6. **Do NOT use** — sentence beginning "Do NOT use..." listing exclusions.

The combined description SHOULD stay under 1000 characters.
Skills in this repository target that to stay well under
**Claude Code's 1536-character per-skill cap**
(`skillListingMaxDescChars` in Claude Code `settings.json`). Beyond
the cap, Claude Code shortens descriptions automatically — usually by
truncating the trailing trigger keywords, which hurts auto-invocation
accuracy. Other agents have similar caps.

If you need longer descriptions (e.g., for an internal skill where you
control the agent config), users can raise the cap, but the trade-off
is more tokens spent on skill listings every session.

## Body

### Title

Top-level heading (`# Title Case Skill Name`) immediately after the
frontmatter. Title MAY differ from the `name` field (e.g., `name:
spec-driven-tdd`, title: `Spec-Driven Test-Driven Development`).

### Workflow Router section (required)

A `## Workflow Router` heading containing:

1. A flowchart (ASCII or markdown table) classifying the request into
   workflow types.
2. Phases listed inline for each workflow (e.g., `Phases: Analyze ->
   Plan -> Write -> Verify`).
3. A signal table mapping user phrases to workflow types.

The router MUST be the first major section after the title. The CI
validator checks for the literal string `## Workflow Router` in the
body.

### Phase sections

One `## Phase N: <Name>` heading per phase. Start at 0 when the first
phase is an optional discovery step that only some workflows run (Explore,
Analyze, Discover); otherwise start at 1. Skills that drive deterministic
scripts MAY instead use a `## Workflow` section with `### Step N — <Name>`
headings (see `production-readiness`). Each phase SHOULD include:

- What the phase produces.
- Inputs required from prior phases.
- Decision criteria when the phase has variants per workflow.
- Links to relevant `references/` files.

### Convergent phases

All workflows MUST converge on a shared verification phase (named
`Verify` or `Verification`) with a checklist that runs regardless of
workflow. A short phase may follow it when every workflow runs it too
(for example `eli5`'s Check). Audit-only skills whose output is a report
MAY make report synthesis the converging step, provided it re-checks
findings against the current tree.

### Reference Files section

A section at the end of the body (normally `## Reference Files`) listing
each file under `references/` with a one-line description and a relative
link.

## File size

| Limit | Threshold | Source |
| --- | --- | --- |
| SKILL.md soft limit | 50,000 characters | [agent-docs-spec](https://agentdocsspec.com) page-size guidance |
| SKILL.md hard limit | 100,000 characters | Claude Code web fetch truncation |
| Total skill (SKILL.md + references) | No enforced limit | Skills.sh CLI installs full directory |

The CI validator enforces only the description hard cap (see below). Authors SHOULD
keep SKILL.md under 50,000 characters and split overflow into
`references/` files.

## CI validation rules

The `validate-skills` workflow at
`.github/workflows/validate-skills.yml` enforces:

| Rule | Failure mode |
| --- | --- |
| `skills/<dir>/SKILL.md` exists | Missing file |
| Frontmatter fenced by `---` at the top of the file (regex check, not a YAML parse) | Missing frontmatter |
| `name` field present | Missing frontmatter field |
| `description` field present | Missing frontmatter field |
| `name` field equals directory name | Name/directory mismatch |
| Body contains the literal string `## Workflow Router` | Missing required section |
| `description` is at most 1536 characters | Description over Claude Code's cap |

A markdown link checker (lychee) runs as a second job and fails on dead
links in the root `*.md` files, `docs/**/*.md`, and each `skills/*/SKILL.md`.
It does not check `references/` files or heading anchors.

## Naming

| Element | Convention |
| --- | --- |
| Skill directory | kebab-case |
| `name` frontmatter field | kebab-case, matches directory |
| Title heading | Title Case |
| Phase headings | `Phase N: Title Case` |
| Reference file names | kebab-case, lowercase, `.md` extension |

## Distribution format

Skills are distributed as plain Git repositories. The
[skills.sh](https://www.skills.sh) CLI indexes any public GitHub repo
that follows this format. Install command:

```bash
npx skills add <owner>/<repo>
```

The CLI symlinks `skills/<skill-name>/` into the agent's expected
directory (e.g., `.claude/skills/<skill-name>/` for Claude Code).

## Compatibility

Skills following this format are compatible with agents that read the
[Anthropic skills format](https://docs.anthropic.com): `name` and
`description` frontmatter, body containing instructions for the agent.
Agents that auto-discover skills from a known directory (Claude Code,
Cursor, Cline, Codex, Gemini CLI, OpenCode, and others supported by the
skills.sh CLI) will load the skill without further configuration.

The Workflow Router section is a convention specific to this repository
and is not required by external agents. It enforces a contract for
authors maintaining skills in this repo.

## Versioning

Skills inherit the repository version. The repository follows
[Semantic Versioning](https://semver.org). Breaking changes to a
skill's router (changed phase names, removed workflow types) MUST bump
the major version. New phases, new workflows, or expanded reference
files are minor changes. Wording fixes, clarifications, and reference
file additions are patch changes.

## Examples

The six skills in this repository conform to this specification:

- [`skills/spec-driven-tdd/`](../skills/spec-driven-tdd/) — six
  workflows, Explore-Clarify-Specify-Test Plan-TDD-Verify pipeline.
- [`skills/github-actions/`](../skills/github-actions/) — seven
  workflows, Discover-Plan-Write-Verify pipeline.
- [`skills/production-readiness/`](../skills/production-readiness/) —
  Audit-only, routes by scope, Detect-Bootstrap-Scan-Synthesize pipeline.
- [`skills/doc-authoring/`](../skills/doc-authoring/) — seven
  workflows, Analyze-Plan-Write-Verify pipeline.
- [`skills/text-humanizer/`](../skills/text-humanizer/) — four task
  modes, Classify-Detect-Rewrite-Audit-Verify pipeline.
- [`skills/eli5/`](../skills/eli5/) — four subject flows,
  Classify-Ground-Distill-Build-Verify-Check pipeline.
