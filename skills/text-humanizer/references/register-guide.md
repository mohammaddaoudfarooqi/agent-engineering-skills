# Register and Voice Guide

"Human voice" does not mean "casual voice." It means the register a competent
person in that role would actually use. For high-stakes reference material,
neutral and plain *is* the human default. Personality is appropriate only where
the reader expects a person behind the words.

The most common failure when humanizing enterprise text is over-correction:
turning a precise API reference into chatty prose, or injecting first-person
opinions into a legal document. Match the register to the document type first,
then remove AI tells within that register.

## Register by Document Type

| Document type | Register | Voice / person | Where personality helps |
|---------------|----------|----------------|-------------------------|
| **Technical design doc** | Neutral, precise; state assumptions, trade-offs, rejected alternatives | Mostly "we" for team decisions | Opinionated trade-off reasoning ("we chose X over Y because Z"). Confidence reads as human. |
| **API / reference docs** | Strictly neutral, imperative, present tense | Second person / imperative ("Send a request...") | None. Personality here is noise; consistency is the virtue. |
| **Architecture / explanation** | Neutral, explanatory; the "why" matters | Third person or "we" | A clear stance on design decisions; honest naming of limitations. |
| **Executive summary** | Formal but plain; BLUF; quantified outcomes | Third person or "we" | Minimal. A clear recommendation, not flourish. |
| **Status report** | Plain, scannable, factual; what changed, what is blocked, what is next | "we" / "I" | Honest framing of risk. Humans name problems; AI hedges. |
| **Internal email** | Conversational, direct; contractions fine | "I" / "we" / "you" | Yes. Brevity and a real voice. Skip the throat-clearing. |
| **Customer-facing email** | Warm but professional; specific empathy | "we" / "you" | Yes, but specific ("sorry your deploy failed at 2am") beats generic ("we value your business"). |
| **Blog post / thought leadership** | Conversational, opinionated, narrative | "I" / "we" / "you" | Most of all. A stance, concrete anecdotes, varied rhythm. |
| **Legal / compliance / policy** | Formal, exact, conservative | Impersonal | None. Do not alter standardized phrasing or inject voice. |

## When Personality Helps vs. When Neutral Is Correct

**Add voice (opinions, varied rhythm, first person, mild wit)** for blog posts,
internal and customer emails, status updates, and the rationale sections of design
docs. Sterile, voiceless prose is as obvious a tell as AI slop. Good writing has a
person behind it.

**Stay neutral and plain** for API and reference docs, legal and compliance text,
formal specifications, and audit material. Here, plain *is* the human voice.
Injecting opinions or a chatty tone damages credibility and violates genre
expectations.

The dividing question: does the reader expect a named human behind these words, or
do they expect an authoritative, impersonal source? Answer that before deciding how
much voice to add.

## Tone Flexes Within a Constant Voice

Following the Microsoft model: the underlying voice stays simple and human, while
tone shifts with context. Serious for troubleshooting and incident writeups.
Direct and warm for announcements. Specific and empathetic for error and outage
communications. The voice does not change; the tone does.

## Voice Calibration (Optional)

If the user provides a writing sample of their own work, analyze it before
rewriting and match it, rather than producing generic clean output.

From the sample, note:

- Sentence-length patterns (short and punchy, long and flowing, or mixed)
- Word-choice level (plain, formal, somewhere between)
- How paragraphs open (jump in, or set context first)
- Punctuation habits
- Recurring phrases or verbal tics
- How transitions are handled (explicit connectors, or just the next point)

Then match these in the rewrite. If they write short sentences, do not produce
long ones. If they use plain words, do not upgrade to fancy ones. Replace AI
patterns with patterns drawn from the sample.

When no sample is provided, default to the register table above for the document
type, and the neutral-but-specific enterprise standard.

### How a user provides a sample

- Inline: "Humanize this. Here is a sample of my writing for voice matching: [sample]"
- File: "Humanize this. Match my style from [file path]."
