# AI Writing Pattern Catalog

The full catalog of patterns that mark text as AI-generated, with before/after
rewrites. Each pattern has a stable number. Scan against these during the Detect
phase, rewrite during the Rewrite phase.

Patterns fall into six groups:

- **Content patterns** (1-6): inflated meaning, fake authority, padding
- **Language and grammar patterns** (7-13): word choice and sentence construction
- **Style and formatting patterns** (14-19): punctuation, markup, headings
- **Communication artifacts** (20-22): chatbot residue leaking into content
- **Filler and hedging** (23-29): low-information phrasing
- **Cadence and structure patterns** (30-38): rhythm, flow, and statistical tells
- **Discourse and structure patterns** (39-42): document-level choices that survive surface editing

The single most reliable tell is a **cluster**, not any one pattern. One em dash
means nothing. Em dashes plus rule-of-three plus "vibrant tapestry" plus a
"Challenges" section is a confession. See Detection Guidance at the end.

Patterns 39-42 work at a document level, not a sentence level, so they are the
harder half to fix and the half most work skips. See "Why structure matters more
than vocabulary" in Detection Guidance for the full argument.

---

## Content Patterns

### 1. Significance and Legacy Inflation

**Watch for:** stands/serves as, is a testament/reminder, a vital/significant/crucial/pivotal/key role, underscores/highlights its importance, reflects broader, symbolizing its ongoing/enduring/lasting, contributing to the, setting the stage for, marking/shaping the, represents/marks a shift, key turning point, evolving landscape, focal point, indelible mark, deeply rooted

**Problem:** LLMs puff up importance by asserting that arbitrary details represent or contribute to some broader trend.

**Before:**
> The platform migration was completed in 2024, marking a pivotal moment in the evolution of the company's data strategy and reflecting a broader industry shift toward cloud-native architectures.

**After:**
> The platform migration finished in 2024. It moved 40 TB of transactional data from on-premise Oracle to Aurora PostgreSQL.

### 2. Notability and Authority Name-Dropping

**Watch for:** widely recognized, industry-leading, trusted by, used by teams at, featured in, award-winning

**Problem:** Listing impressive-sounding affiliations without context, in place of a concrete claim.

**Before:**
> Our solution is trusted by leading enterprises and has been featured in major industry publications.

**After:**
> Three Fortune-500 logistics firms run this service in production, processing a combined 12M shipments per day.

### 3. Superficial Analyses with -ing Endings

**Watch for:** highlighting/underscoring/emphasizing..., ensuring..., reflecting/symbolizing..., contributing to..., enabling..., allowing..., streamlining..., showcasing...

**Problem:** Tacking present-participle phrases onto sentences to fake analytical depth. The clause adds no verifiable information.

**Before:**
> The service caches responses at the edge, reducing latency and improving the user experience while ensuring scalability across regions.

**After:**
> The service caches responses at edge locations. Median latency for cached reads is 12 ms versus 180 ms for origin reads.

### 4. Promotional and Marketing Language

**Watch for:** boasts a, vibrant, rich, profound, seamless, robust (vague), best-in-class, cutting-edge, state-of-the-art, world-class, enterprise-grade, powerful, comprehensive, intuitive, groundbreaking, next-generation, turnkey

**Problem:** LLMs default to brochure tone, especially in product and overview sections. The adjectives carry no information.

**Before:**
> Our enterprise-grade platform delivers a seamless, best-in-class experience with powerful, intuitive tooling.

**After:**
> The platform supports SSO, role-based access control, and audit logging. Configuration is managed through a web console or a REST API.

**Test:** If deleting the adjective does not change the factual content, delete it. Replace "enterprise-grade" and "robust" with the specific capability they gesture at (multi-region failover, 99.95% uptime, RBAC).

### 5. Vague Attributions and Weasel Words

**Watch for:** Industry reports, Observers have noted, Experts argue, Studies show, It is widely believed, several sources, many teams, research suggests

**Problem:** Attributing claims to unnamed authorities. The reader cannot check the claim.

**Before:**
> Industry experts agree that microservices improve scalability, and studies show significant gains in deployment velocity.

**After:**
> A 2023 DORA report found that teams using independent deployment pipelines deployed 3-5x more frequently than teams with a shared monolith pipeline.

### 6. Formulaic "Challenges and Future Outlook" Sections

**Watch for:** Despite its... faces several challenges, Despite these challenges, Challenges and Considerations, Future Outlook, Looking ahead

**Problem:** LLMs append a symmetrical "challenges" or "future" section that lists generic difficulties without specifics.

**Before:**
> Despite its many benefits, the system faces challenges typical of distributed architectures, including complexity and operational overhead. Despite these challenges, it continues to deliver value.

**After:**
> The main operational cost is cross-service tracing. The team added OpenTelemetry in Q2 2024 after three incidents took over an hour to diagnose.

---

## Language and Grammar Patterns

### 7. Overused "AI Vocabulary" Words

**High-frequency AI words:** additionally, align with, crucial, delve, emphasize, enduring, enhance, ensure, foster, garner, highlight (verb), interplay, intricate/intricacies, key (adjective), landscape (abstract), leverage, meticulous, pivotal, robust, seamless, showcase, streamline, tapestry, testament, underscore, utilize, valuable, vibrant

**Problem:** These words appear far more often in post-2023 text and tend to co-occur. See `word-lists.md` for the full list and plain replacements.

**Before:**
> Additionally, the framework leverages a robust caching layer to enhance performance and ensure a seamless experience.

**After:**
> The framework caches database reads in Redis. This cut average page-load time from 900 ms to 220 ms.

### 8. Copula Avoidance (Dodging "is" and "are")

**Watch for:** serves as, stands as, functions as, acts as, represents, marks, boasts, features, offers, provides, maintains

**Problem:** LLMs substitute elaborate verbs for plain "is" and "has."

**Before:**
> The gateway serves as the single entry point and features rate limiting, while the cache layer offers sub-millisecond reads.

**After:**
> The gateway is the single entry point. It applies rate limiting. The cache layer returns reads in under a millisecond.

### 9. Negative Parallelisms and Tailing Negations

**Watch for:** Not only... but also..., It's not just X, it's Y, This isn't about X, it's about Y, ..., no guessing, ..., no wasted effort

**Problem:** Manufactured contrast structures and clipped negation fragments tacked onto sentence ends.

**Before:**
> This isn't just a performance fix. It's a fundamental rethink of how the system handles concurrency.

**After:**
> The change replaces the global lock with per-shard locks, which removes the main contention point under high write load.

**Before (tailing negation):**
> The defaults are inferred from the project config, no manual setup.

**After:**
> The tool infers defaults from the project config, so no manual setup is required.

### 10. Rule of Three Overuse

**Problem:** Forcing ideas into groups of three to sound comprehensive.

**Before:**
> The release improves speed, reliability, and scalability while reducing cost, complexity, and risk.

**After:**
> The release cuts p99 latency by 40%. It also removes the manual failover step that caused two outages last quarter.

**Rule:** Use the number of items the content actually has. Two is fine. Four is fine. Do not pad to three.

### 11. Elegant Variation (Synonym Cycling)

**Problem:** Substituting synonyms for a repeated noun to avoid repetition, which makes the reader track multiple labels for one thing.

**Before:**
> The service validates the request. The endpoint then processes the payload. The handler returns a response.

**After:**
> The service validates the request, processes the payload, and returns a response.

**Rule:** Repeat the precise term when it is the clearest choice. In technical writing, consistent naming beats variety.

### 12. False Ranges

**Problem:** "From X to Y" constructions where X and Y are not endpoints of a real scale.

**Before:**
> The platform handles everything from authentication to analytics, from billing to backups.

**After:**
> The platform includes authentication, billing, analytics, and backup management.

### 13. Passive Voice and Subjectless Fragments

**Watch for:** is/are [verb]ed (no actor), No configuration needed, Results are preserved automatically

**Problem:** Hiding the actor or dropping the subject. Rewrite when active voice is clearer. (Passive is acceptable when the actor is unknown or irrelevant, or to keep the object in focus.)

**Before:**
> No configuration file needed. The results are preserved automatically and can be exported later.

**After:**
> You do not need a configuration file. The system saves results to `/var/results` and you can export them later.

---

## Style and Formatting Patterns

### 14. Em Dashes and En Dashes: Remove Them

**Rule:** The final rewrite contains no em dashes (—) or en dashes (–). The em dash is one of the most reliable AI tells. Treat removal as a hard constraint. Replace each one, in rough order of preference: a period (new sentence), a comma (tight aside), a colon (introducing an explanation), parentheses (a true aside), or restructure. Catch spaced em dashes (` — `) and double hyphens (` -- `) too.

**Before:**
> The rollout was paused — not because of bugs — but because the on-call rotation wasn't ready.

**After:**
> The rollout was paused, not because of bugs, but because the on-call rotation was not ready.

Before returning the final rewrite, scan it for `—` and `–`. Any hit means the draft is not done. (En dashes in genuine numeric ranges like `2020–2024` are acceptable in some house styles; confirm against the document's existing convention.)

### 15. Boldface Overuse

**Problem:** Mechanically bolding key terms throughout prose.

**Before:**
> The system uses **sharding** for **horizontal scaling** and **replication** for **high availability**.

**After:**
> The system shards data for horizontal scaling and replicates each shard for availability.

**Enterprise note:** Bold is legitimate for defined terms on first use, UI labels, and admonitions (Note, Warning) when that is the document's house style. Flag only mechanical, every-other-noun bolding.

### 16. Inline-Header Vertical Lists

**Problem:** Lists where every item starts with a bolded header and a colon, often restating the header.

**Before:**
> - **Performance:** Performance has improved through optimized queries.
> - **Security:** Security is strengthened with encryption at rest.
> - **Scalability:** The system scales horizontally.

**After:**
> The release adds query optimization, encryption at rest, and horizontal scaling.

**Enterprise note:** Bolded-term definition lists are legitimate in reference docs (glossaries, parameter tables). Flag only when the list is prose padded into bullet form or the header merely repeats the sentence.

### 17. Title Case in Headings

**Problem:** Capitalizing every major word in a heading. Both the Google and Microsoft style guides mandate sentence case.

**Before:**
> ## Configuring The Backup Retention Policy

**After:**
> ## Configuring the backup retention policy

**Enterprise note:** If the existing document or house style uses title case consistently, match it. Do not flip a whole doc to sentence case as a drive-by change.

### 18. Emojis as Decoration

**Problem:** Decorating headings or bullets with emojis.

**Before:**
> 🚀 **Launch:** Ships in Q3
> ✅ **Status:** On track

**After:**
> The feature ships in Q3 and is currently on track.

### 19. Curly Quotation Marks

**Problem:** Curly quotation marks (`U+201C "` and `U+201D "`) and curly apostrophes
(`U+2019 '`) where straight ASCII quotes (`"` and `'`) are expected, especially in
code, configs, and technical docs. The two look almost identical on screen, which is
why this tell is easy to miss.

**Before** (curly, will break a shell command):
```
Set the flag to "true" in the config.
```

**After** (straight ASCII quotes):
```
Set the flag to "true" in the config.
```

**Note:** Word, Google Docs, and most editors auto-curl by default, so curly quotes
alone are weak evidence in prose. They matter most in code blocks and command
examples, where the curly character is not valid syntax and breaks copy-paste.

---

## Communication Artifacts

### 20. Chatbot Correspondence Leaking Into Content

**Watch for:** I hope this helps, Certainly!, Of course!, Here is a..., Here's a quick overview, Would you like..., Want me to..., Let me know if..., Feel free to ask

**Problem:** Conversational chatbot framing pasted into a document.

**Before:**
> Here's a quick overview of the deployment process. I hope this helps! Let me know if you'd like me to expand any section.

**After:**
> The deployment process has four stages: build, test, stage, and promote.

### 21. Knowledge-Cutoff Disclaimers and Speculative Gap-Filling

**Watch for:** as of my last update, While specific details are limited, based on available information, it is believed that, likely, it appears that

**Problem:** Two related tells. (a) Leaving training-cutoff disclaimers in the text. (b) When the model lacks a fact, writing a paragraph about not having it and then inventing plausible filler. State what is not known, or cut the sentence. Do not present a guess as fact.

**Before:**
> While specific performance figures are not readily available, the system is believed to handle a significant volume of traffic.

**After:**
> Peak measured throughput is 8,400 requests per second per node (load test, March 2024). Production sustained traffic has not yet been benchmarked.

### 22. Sycophantic and Servile Tone

**Problem:** People-pleasing language, especially at the start of emails and replies.

**Before:**
> Great question! You're absolutely right to raise this. That's an excellent point about latency.

**After:**
> On latency: the current p99 is 210 ms, which is above the 150 ms target.

---

## Filler and Hedging

### 23. Filler Phrases

**Before → After:**
- "In order to achieve this" → "To do this"
- "Due to the fact that" → "Because"
- "At this point in time" → "Now"
- "In the event that" → "If"
- "Has the ability to" → "Can"
- "It is important to note that the data shows" → "The data shows"
- "For the purpose of" → "For" / "To"
- "A large number of" → "Many" / a specific count

### 24. Excessive Hedging

**Problem:** Stacking qualifiers, which weakens the claim rather than making it safer.

**Before:**
> It could potentially be argued that this change might possibly improve throughput in some cases.

**After:**
> This change improves throughput for write-heavy workloads. It has no measurable effect on read-heavy ones.

**Rule:** Either attach a number or condition, or drop the hedge. "Most users" → "73% of surveyed users (n=412)."

**The opposite tell, artificial certainty.** The same models that over-hedge also
over-assert, using confidence markers in place of evidence: *clearly, obviously, of
course, without a doubt, undeniably, undoubtedly, it goes without saying.* Both are
the same failure: asserting a stance the text has not earned. Cut the marker and let
the evidence carry the claim.

**Before:**
> Clearly, this is obviously the most scalable option available.

**After:**
> This option scales furthest: it shards writes across nodes, while the other two
> serialize writes through a single primary.

### 25. Generic Positive Conclusions

**Problem:** Vague upbeat endings that state nothing.

**Before:**
> The future looks bright, and the team is excited to continue this journey toward excellence.

**After:**
> The team plans to add multi-region replication in Q4 and deprecate the legacy API by January.

### 26. Hyphenated Word-Pair Overuse

**Watch for:** third-party, cross-functional, client-facing, data-driven, decision-making, well-known, high-quality, real-time, long-term, end-to-end

**Problem:** AI hyphenates these uniformly, including in predicate position ("the report is high-quality"). Humans hyphenate only attributively ("a high-quality report") and drop the hyphen otherwise ("the report is high quality").

**Before:**
> The team is cross-functional, the report is high-quality, and the pipeline is real-time.

**After:**
> The team is cross functional, the report is high quality, and the pipeline runs in real time.

### 27. Persuasive Authority Tropes

**Watch for:** The real question is, at its core, in reality, what really matters, fundamentally, the deeper issue, the heart of the matter

**Problem:** Pretending to cut through noise to a deeper truth, when the next sentence just restates an ordinary point.

**Before:**
> At its core, what really matters is whether the architecture can scale.

**After:**
> The architecture scales to about 50 nodes before the shared metadata store becomes the bottleneck.

### 28. Signposting and Announcements

**Watch for:** Let's dive in, let's explore, let's break this down, here's what you need to know, now let's look at, without further ado

**Problem:** Announcing what the text will do instead of doing it.

**Before:**
> Let's dive into how the retry logic works. Here's what you need to know.

**After:**
> The client retries failed requests up to three times with exponential backoff, starting at 200 ms.

### 29. Fragmented Headers

**Problem:** A one-line paragraph after a heading that just restates the heading before the real content.

**Before:**
> ## Performance
>
> Performance is important.
>
> Slow pages cause users to abandon checkout.

**After:**
> ## Performance
>
> Slow pages cause users to abandon checkout. Each 100 ms of added latency reduced conversion by 1.2% in A/B tests.

---

## Cadence and Structure Patterns

### 30. Diff-Anchored Writing

**Problem:** Documentation written as if narrating a change rather than describing the current state. Unless the document is version-scoped (changelogs, release notes, migration guides), it should read coherently without knowing what changed last commit.

**Before:**
> This function was added to replace the old loop-based approach that caused O(n²) performance.

**After:**
> This function uses a hash map for O(1) lookups.

### 31. Manufactured Punchlines and Staccato Drama

**Problem:** Making every sentence land like a quotable closer, then stacking short fragments to fake drama.

**Before:**
> The old system was slow. It was fragile. It was expensive. Then we rebuilt it. Everything changed.

**After:**
> The old system handled 200 requests per second before falling over, and a single node failure took down the whole cluster. The rewrite shards traffic across independent nodes and sustains 5,000 requests per second.

**Note:** A single short sentence for emphasis is fine. Flag a run of them.

### 32. Aphorism Formulas

**Watch for:** X is the Y of Z, X becomes a trap, X is not a tool but a, the language of, the currency of, the architecture of

**Problem:** Turning ordinary claims into reusable-sounding aphorisms that add no precision.

**Before:**
> In modern engineering, observability is the currency of trust.

**After:**
> Teams that can trace a request across services diagnose incidents faster. After adding distributed tracing, the median time to find a root cause dropped from 45 minutes to 8.

### 33. Conversational Rhetorical Openers

**Watch for:** Honestly?, Look,, Here's the thing, The thing is, Let's be honest, Real talk

**Problem:** A fake-candid hook to manufacture intimacy before an ordinary point.

**Before:**
> Is the migration worth it? Honestly? It depends on your scale.

**After:**
> The migration pays off above roughly 10 TB of data. Below that, the operational overhead outweighs the gains.

### 34. Uniform Sentence Length (Low Burstiness)

**Problem:** The strongest statistical tell and the one word-swaps cannot fix. AI prose settles into an even cadence, around 15-20 words per sentence, paragraph after paragraph. Human writing bursts: a three-word sentence, then a forty-word one, then a twelve-word one. AI-text detectors measure this directly as "burstiness."

**Before (uniform, ~18 words each):**
> The system processes incoming events through a validation layer before they reach the queue. The queue buffers events during traffic spikes to prevent the database from being overwhelmed. Workers pull events from the queue and write them to the database in batches.

**After (varied):**
> Incoming events hit a validation layer first. The queue then buffers them, which matters during spikes: without it, a burst of traffic would overwhelm the database directly. Workers drain the queue in batches and write to the database.

**How to apply:** After rewriting for word choice, read the draft and check sentence lengths. If most sentences are within a few words of each other, deliberately merge some and split others. Aim for a real mix of short, medium, and long. This is a required structural edit, not optional polish.

### 35. Paragraph-Reshuffle Immunity (No Argument Flow)

**Problem:** AI paragraphs are often self-contained summaries that could be reordered without anything breaking, because there is no real argument carrying from one to the next. Each paragraph restates the thesis at a slightly different angle.

**Test:** If two adjacent paragraphs could swap places and the text would read just as well, they probably are not advancing an argument. Real writing has dependency: paragraph three relies on what paragraph two established.

**Fix:** Give the piece a spine. State a claim, support it, then build on it. Cut paragraphs that only re-summarize. Use connectives that signal genuine logical dependence ("because of that," "which is why," "the consequence is") rather than additive filler ("additionally," "moreover," "furthermore").

### 36. Citation and Markup Leakage Artifacts

**Watch for:** `contentReference`, `oaicite`, `oai_citation`, `turn0search0`, `:contentReference[oaicite:...]`, stray `+1`, `utm_source=` parameters in pasted URLs, Markdown syntax bleeding into a plain-text or rich-text target, placeholder text like `[insert X here]`

**Problem:** Raw artifacts from the model's tool use or training data leak into the output. These are unambiguous tells and must be removed.

**Before:**
> The API returns a 429 status when rate-limited :contentReference[oaicite:3]{index=3}.

**After:**
> The API returns a 429 status when rate-limited.

### 37. Opening Clichés

**Watch for:** In today's fast-paced world, In the ever-evolving landscape of, In an era of, As technology continues to advance, In the digital age, Now more than ever

**Problem:** Generic scene-setting openers that delay the actual content.

**Before:**
> In today's fast-paced digital landscape, organizations must adapt to stay competitive.

**After:**
> Most of our competitors deploy daily. We deploy every two weeks, and that gap is costing us customers.

### 38. False Balance and Symmetric Hedging

**Problem:** Presenting every issue as a perfectly even trade-off and refusing to take a position. AI text's signature weakness is symmetric caution. Enterprise readers need a recommendation.

**Before:**
> There are advantages and disadvantages to both approaches. Each has its merits, and the right choice depends on many factors.

**After:**
> Use the managed service. It costs about 20% more per month but removes the on-call burden that currently consumes roughly one engineer-week per sprint. Self-hosting only wins if data residency rules forbid the managed option.

**Rule:** When the evidence supports a position, take it and state why. Name the trade-off you are accepting. Symmetric "it depends" hedging reads as machine-generated.

---

## Discourse and Structure Patterns

These four are document-level, not sentence-level. They persist after you fix every
word and dash above, because they are choices about what the document does, not how
a phrase reads. A study of AI vs. human fiction (Russell et al., 2026) found that
detectors using only these structural choices, with all vocabulary and style signals
removed, still separated AI from human text at 93% accuracy, and that running the AI
text through a style-editing pass barely moved that number. Surface fixes are
necessary but shallow. These are the durable half.

### 39. Over-Determination (Explaining Your Own Point)

**Problem:** The single largest structural gap between AI and human writing. AI
states its point, then restates it as a takeaway, then moralizes about why it
matters. It signposts the theme of every section and refuses to let the reader
infer anything. Humans state a thing once and trust the reader to carry it.

**Watch for:** "The key takeaway is," "This demonstrates the importance of," "In
essence," "What this really shows is," a closing sentence that re-states the opening
claim, a summary paragraph under a section that was already three sentences long.

**Before:**
> We cut the batch-job runtime from 40 minutes to 6 by parallelizing the export.
> This demonstrates the importance of identifying bottlenecks early. The key
> takeaway is that profiling before optimizing pays off, a principle that applies
> broadly across engineering.

**After:**
> We cut the batch-job runtime from 40 minutes to 6 by parallelizing the export.
> The bottleneck was a single-threaded CSV write; profiling caught it in an hour.

**Rule:** State the point once. Cut the takeaway sentence, the "this shows that"
gloss, and the generalization to a broader principle. If the reader can infer the
lesson from the fact, do not write the lesson.

### 40. Generic Where a Human Names Specifics

**Problem:** AI stays abstract exactly where a human reaches for a concrete external
referent. Humans name the actual library, the exact version, the specific error
string, the vendor, the ticket number, the date, the person. AI writes "a caching
layer," "the relevant documentation," "certain edge cases," "industry best
practices." This is close kin to the quantification rule (see `enterprise-standards.md`),
but broader: it covers every real-world referent, not only numbers. Vague-but-fluent
prose is one of the strongest and hardest-to-fake AI signals, because specifics are
what a model rounds off and a human hoards.

**Watch for:** "a popular framework," "the appropriate configuration," "a recent
study," "leading providers," "the standard approach," named nothing where a name
would fit.

**Before:**
> We hit a rate-limiting issue with a third-party API and resolved it by adding a
> retry mechanism with backoff, following common best practices.

**After:**
> Stripe's API started returning 429s at ~80 req/sec during the Friday batch. We
> added exponential backoff (250 ms base, 5 retries) per their idempotency-key
> guidance, and the errors stopped.

**Rule:** Wherever the text gestures at a thing, name the thing. The real library,
the exact version, the specific error, the actual document title, the date. Never
fabricate a name; if you do not know it, say what is known and flag the gap (see
pattern 21).

### 41. Manufactured Closure

**Problem:** AI resolves everything. Every open question gets an answer, every risk
gets a reassuring clause, the piece ends tidy. Real technical work is not tidy:
decisions have unresolved edges, benchmarks are pending, some risks are simply
accepted. AI papers over these to produce a clean arc. The result reads calm and
says less than it should.

**Watch for:** a "Risks" section where every risk is immediately mitigated, no
open questions anywhere in a design doc, a status report with no blocked or pending
item, conclusions that resolve tension the body never actually earned.

**Before:**
> The migration carries some risk, but with careful planning and thorough testing,
> we are confident it will go smoothly and deliver the expected benefits.

**After:**
> Two risks are unresolved. We have not tested the migration against a full-size
> production snapshot, so the 2-hour window is an estimate. And the rollback path
> assumes the old schema is still readable; if a dual-write bug corrupts it, we do
> not yet have a recovery plan. Both need to close before we schedule the cutover.

**Rule:** Preserve genuine open questions, pending items, and accepted risks. Do
not resolve tension the evidence has not resolved. An honest unknown reads as human;
a bow tied on every thread reads as machine.

### 42. Default Document Skeleton

**Problem:** AI reaches for the same shape every time: intro that restates the
prompt, three or four evenly weighted sections, a summary that recaps them. Across a
set of documents the monotony of structure is itself the tell, even when each
document is individually clean. Human documents are shaped by their specific
content: one section runs long because the problem lives there, another is two
sentences, the ordering follows the actual argument rather than a template.

**Watch for:** every section roughly the same length, a preamble that only restates
the title, a recap section that adds nothing, section ordering that could be shuffled
without loss (the document-level version of pattern 35).

**Fix:** Let the content set the structure. Put the weight where the substance is,
even if that makes one section five paragraphs and the next one line. Cut the
restating intro and the recap. If reordering the sections would not hurt the
document, the sections are not carrying an argument. Give it a spine.

---

## Detection Guidance

### What NOT to flag (false positives)

A competent human writer can hit several patterns above without any AI involvement. Before rewriting, confirm you are not gutting legitimate prose. These are NOT reliable indicators on their own:

- **Perfect grammar and consistent style.** Many writers are professionals or have been edited. Polish is not AI.
- **Formal or technical vocabulary.** AI overuses *specific* words (see §7), not all formal words. Do not flatten "idempotent," "ostensibly," or "constituent."
- **A single em dash, one transition word, or curly quotes alone.** Weak evidence in isolation.
- **One short emphatic sentence.** Humans use clipped sentences to land a point. Flag staccato drama only when several appear in a row.
- **House-style formatting.** Title-case headings, bold defined terms, bulleted requirement lists, and admonition blocks are legitimate enterprise conventions. Match the existing document; do not "fix" them into casual prose.
- **Domain terminology and required precision.** Do not strip exact terms, version numbers, or standardized phrasing to make text "flow."

When in doubt, look for **clusters** of tells, not isolated ones.

### Signs of human writing (preserve these)

When you see these, lean toward leaving the prose alone:

- **Specific, hard-to-fabricate detail.** A real metric, a named incident, an exact file path, a dated benchmark. LLMs round off specifics; humans hoard them.
- **A defensible position with stated reasoning.** "We chose X over Y because Z, and we accept the cost of W."
- **Genuine variety in sentence length.**
- **Honest acknowledgment of a real limitation or unknown** (as opposed to generic hedging).
- **Asides, parentheticals, and self-corrections** that a person would write.

### Why structure matters more than vocabulary

There is a useful idea behind how readers (and automated tools) sense "AI-ness": it
shows up in structure, not just word choice. Two properties capture most of it.

- **Predictability.** When every next word is the obvious one, prose flattens.
  Concrete, specific word choices break the monotony because they are not the
  default completion.
- **Even rhythm.** Uniform sentence length is the clearest structural tell. See
  pattern 34.

The practical takeaway is about craft, not evasion: swapping individual words does
little on its own. What changes how text reads are the structural edits (patterns
34, 35, and 39-42) and real specifics (the recurring "After" move throughout this
catalog). That is the same thing a careful human editor does. The aim is good
writing, not a score.

There is also a durability argument (the evidence is in the Discourse Patterns
group intro). Surface tells decay fast: newer models already use fewer em dashes and
less obvious vocabulary, and a single editing pass strips most of what is left. The
discourse patterns (39-42) do not wash out that way, because changing them means
changing what the document argues, names, and resolves. Spend the effort there.
