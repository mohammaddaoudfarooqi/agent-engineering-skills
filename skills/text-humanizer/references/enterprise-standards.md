# Enterprise Writing Standards

Rules for making enterprise and technical text clear, specific, and credible.
Apply these alongside the AI-pattern removal in `pattern-catalog.md`. Removing AI
tells is only half the job; the other half is replacing them with the standards
below.

These rules draw on the Google developer documentation style guide, the Microsoft
Writing Style Guide, plainlanguage.gov, and Strunk & White. Apply them as fixed
constraints, not suggestions.

## Primary Principle

Optimize for clarity, information density, and natural variation. Never optimize
for sounding smart, balanced, or polished at the expense of direct communication.
If a sentence exists primarily because it sounds good rather than because it
conveys information, delete it.

---

## Be Specific and Quantify

The single highest-impact move for credible technical prose: replace every vague
qualitative claim with a number or a concrete observation.

| Vague (AI-ish) | Specific (human) |
|----------------|------------------|
| processes data efficiently | processes ~50,000 events/sec per collector |
| significantly faster | 3.2x faster (p50 dropped from 120 ms to 38 ms) |
| highly scalable | tested to 10,000 concurrent connections per node |
| robust / reliable | 99.95% uptime over the last 90 days |
| a large dataset | 4.2 TB across 1.1 billion rows |
| improved performance | cut p99 from 800 ms to 210 ms |
| handles high traffic | sustained 8,400 req/sec in load testing |

When exact data is unavailable, substitute a concrete observation, not another
vague word. "The query was slow" → "The query took 4-6 seconds on the 2M-row
table." If a figure is unknown, say so plainly and state what *is* known.

## Name Specific Referents

Quantifying is one case of a broader rule: name the actual thing. This is not only
numbers. Wherever the draft gestures at something, name it. The exact library and
version, the specific error string, the vendor, the config key, the ticket, the
date, the person who owns it. AI writing stays abstract precisely here ("a caching
layer," "the relevant documentation," "industry best practices," "a recent study"),
and that generic-but-fluent quality is one of the strongest AI signals, because
concrete external referents are what a model rounds off and a person keeps.

| Generic (AI-ish) | Named (human) |
|------------------|---------------|
| a third-party payments API | the Stripe API |
| following best practices | per Stripe's idempotency-key guidance |
| the relevant documentation | the Aurora failover runbook, section 4 |
| a recent study | the 2023 DORA State of DevOps report |
| a known caching library | Redis 7.2 |
| certain edge cases | requests with an empty `Idempotency-Key` header |
| the appropriate team | the Payments on-call rotation |

Never fabricate a name. If you do not know the exact referent, say what is known and
flag the gap rather than inventing one. See pattern 40.

## State Assumptions Explicitly

Unstated assumptions are the most common failure in design docs and the thing AI
text most often elides. Make them visible.

> This recommendation assumes daily ingestion stays below 5 TB. Above that, the
> single-writer design becomes the bottleneck and you need the sharded variant.

## Take a Position; Avoid False Balance

Enterprise readers need a recommendation, not a symmetric list of pros and cons.
When evidence supports a position, take it and name the trade-off you accept.

- **Weak:** "Both options have merits; the choice depends on many factors."
- **Strong:** "Use the managed service. It costs ~20% more but removes the on-call
  burden. Self-host only if data-residency rules forbid the managed option."

This mirrors Strunk & White's "put statements in positive form." Symmetric hedging
reads as machine-generated caution. See pattern 38.

## Remove Marketing Language

Replace promotional adjectives with the specific capability they gesture at.

- **Before:** "Enterprise-grade, best-in-class platform."
- **After:** "Platform supporting multi-region deployment, automated failover, and
  role-based access control."

See `word-lists.md` for the full marketing/jargon blacklist with replacements.

## Lead With the Conclusion (BLUF)

Bottom Line Up Front, especially for executives and status reports. State the
decision, result, or ask in the first sentence. Put supporting detail after.

- **Buried:** "After evaluating three vendors over six weeks and considering cost,
  support, and integration effort, we have decided to proceed with Vendor B."
- **BLUF:** "We should sign with Vendor B. It is the only option that meets the
  SOC 2 requirement, and its integration effort is the lowest of the three."

## Do Not Overexplain or Over-Resolve

Assume professional competence unless told otherwise. Do not define terms the
audience already knows or restate what the reader can infer. Cut the warm-up.

Two structural habits belong here because they are the same instinct at document
scale. First, **over-determination**: stating a point, then adding a takeaway
sentence, then a generalization about why it matters. State it once and trust the
reader (pattern 39). Second, **manufactured closure**: resolving every risk and
answering every open question so the piece ends tidy. Real work has unresolved
edges. Keep the honest open items, pending benchmarks, and accepted risks instead of
tying a bow on each one (pattern 41). Both make the text longer and less trustworthy.

---

## Sentence-Level Rules

- **One idea per sentence.** If "and" joins two separate concepts, split it.
- **Active voice by default.** "The server returns a 404," not "A 404 is returned."
  Passive is acceptable only when the actor is unknown, irrelevant, or when the
  object deserves focus.
- **Imperative for instructions.** "Run the migration," not "You should run the migration."
- **Name the subject.** "The scheduler retries the job," not "It retries the job."
- **Present tense.** Avoid "currently," "as of this writing," "in the future."
- **Vary sentence length deliberately.** Uniform length is an AI tell (pattern 34).
- **Cut intensifiers:** very, really, quite, extremely, deeply, simply, just, basically.
- **Cut certainty markers:** clearly, obviously, of course, undeniably, without a
  doubt. Let the evidence carry the claim (see pattern 24).

---

## Punctuation Standards

Punctuation should serve grammar, not style.

**Periods.** The default. Prefer several clear sentences over one punctuation-heavy
construction.

> The collector receives telemetry. It enriches the payload, then forwards events to the database.

**Commas.** Use when grammatically required. Avoid sentences with multiple nested
clauses. Use the Oxford comma in lists of three or more.

**Colons.** Use to introduce a list, an explanation, or a definition.

> The deployment includes three components: the collector, the storage layer, and the dashboard.

**Semicolons.** Use sparingly, only to join closely related independent clauses.

> The deployment succeeded; the monitoring config still needs validation.

**Em dashes and en dashes.** Do not use them. Replace with a period, comma, colon,
or parentheses. This is a hard constraint. See pattern 14.

**Parentheses.** For genuinely optional information. Never hide critical information
inside them.

**Bullets.** Use for actions, requirements, or alternatives. Do not convert every
paragraph into a list. Keep items parallel in structure. A bulleted item that runs
to several sentences belongs in prose.

---

## Editing Pass Checklist

Before finalizing any document, run this pass:

1. Remove em dashes and en dashes (scan for `—` and `–`).
2. Remove contrast formulas ("not X, but Y") and tailing negations.
3. Remove filler transitions (however, moreover, furthermore, additionally) unless they carry meaning.
4. Remove generic conclusions and upbeat sign-offs.
5. Replace marketing adjectives with factual capability statements.
6. Replace AI-vocabulary words (leverage, utilize, robust, seamless, delve) with plain verbs.
7. Vary sentence length: merge some, split others.
8. Shorten verbose paragraphs; cut sentences that only re-summarize.
9. Verify every claim is specific. Replace vague descriptors with numbers or observations, and name real referents where the draft stayed generic (pattern 40).
10. Confirm punctuation serves grammar, not style.
11. Strip chatbot artifacts, sycophancy, and markup leakage.
12. Confirm the document takes a position where the evidence supports one.
13. Cut over-determination: state each point once, drop the takeaway-and-generalization tail (pattern 39).
14. Keep honest open questions and accepted risks; do not manufacture closure (pattern 41).
15. Check structure follows content, not a default skeleton: no restating intro, no empty recap, weights matched to substance (pattern 42).
