# Word and Phrase Lists

Flat, grep-able lists for the Detect phase. Presence of these words is not proof
of AI authorship; density and clustering are. Use these to scan quickly, then
judge in context. For the reasoning behind each, see `pattern-catalog.md`.

To scan a document fast:

```
grep -inE "leverage|utilize|delve|seamless|robust|tapestry|testament|underscore|pivotal|vibrant|showcase|foster|garner|crucial|enduring|intricate" <file>
```

---

## AI-Vocabulary Words (high-density red flags)

These appear far more often in post-2023 text and tend to co-occur. Replace with
plain alternatives.

| AI word | Plain replacement |
|---------|-------------------|
| additionally | also, and |
| align with | match, fit |
| crucial / pivotal / vital | important, or name the actual stake |
| delve (into) | look at, examine |
| emphasize | stress, point out |
| enduring | lasting, or cut |
| enhance | improve, add to |
| ensure | make sure, guarantee |
| foster / cultivate | encourage, build, support |
| garner | get, collect, earn |
| highlight (verb) | show, point out |
| interplay | interaction |
| intricate / intricacies | complex, detailed, the details |
| key (adjective) | main, or cut |
| landscape (abstract) | field, area, market |
| leverage | use, build on |
| meticulous(ly) | careful(ly), thorough |
| robust | stable, fault-tolerant (be specific) |
| seamless(ly) | smooth, or cut |
| showcase | show, demonstrate |
| streamline | simplify, speed up |
| tapestry | (cut; usually pure decoration) |
| testament (to) | shows, proves |
| underscore (verb) | stress, confirm |
| utilize | use |
| valuable | useful, or name the value |
| vibrant | lively, active, or cut |

## Corporate Jargon and Marketing-Speak → Plain

| Jargon | Plain meaning |
|--------|---------------|
| best-in-class / best-of-breed | (name the actual advantage) |
| cutting-edge / state-of-the-art / next-generation | new, recent (or name the capability) |
| world-class / enterprise-grade | (cut, or list the concrete capability) |
| synergy / synergize | combined effect, work together |
| move the needle | make measurable progress |
| circle back / touch base | follow up |
| take this offline | discuss separately |
| low-hanging fruit | easy wins |
| think outside the box | think creatively |
| boil the ocean | take on too much |
| bandwidth | time, capacity |
| buy-in | support, agreement |
| deep dive / drill down | analyze in detail |
| game changer | major improvement (say why) |
| pain point | problem, frustration |
| unlock value / drive innovation | (name the concrete outcome) |
| empower / enable (users) | lets you, you can |
| mission-critical | required, essential (or say what breaks without it) |
| holistic / turnkey / paradigm shift | (almost always cut) |
| at the end of the day | (usually cut) |

## Filler Phrases → Tight

| Filler | Tight |
|--------|-------|
| in order to | to |
| due to the fact that | because |
| at this point in time | now |
| in the event that | if |
| has the ability to | can |
| for the purpose of | for, to |
| a large number of / a number of | many, some, or a count |
| it is important to note that | (cut; state the fact) |
| with regard to / in terms of | about, for |
| in the process of | (cut) |

## Transition Words (only flag when piled up)

A single one is fine. Stacked, they signal AI additive flow with no real argument.

however, moreover, furthermore, additionally, consequently, subsequently,
notably, arguably, ultimately, that being said, in addition, on the other hand

Prefer connectives that signal real logical dependence: "because of that," "which
is why," "the result is."

## Artificial-Certainty Markers (cut; let evidence carry the claim)

clearly, obviously, of course, undeniably, undoubtedly, without a doubt, needless
to say, it goes without saying, everyone knows

See pattern 24, which pairs this with its opposite, excessive hedging.

## Opening Clichés (delete and start with content)

- In today's fast-paced world / digital age / landscape
- In the ever-evolving landscape of
- In an era of
- As technology continues to advance
- Now more than ever
- When it comes to

## Over-Determination Markers (state the point once; cut the gloss)

These introduce a restatement, takeaway, or moralizing generalization that the
preceding fact already earned. Grep for them, then delete the clause they open. See
pattern 39.

- The key takeaway is
- This demonstrates / shows / underscores the importance of
- What this really means / shows is
- In essence / ultimately / at the end of the day
- This highlights the need for
- a principle that applies broadly / more generally
- serves as a reminder that

## Significance / Promotional Phrases (rewrite to concrete fact)

- stands as a testament to
- serves as a reminder of
- plays a vital / pivotal / crucial role in
- underscores / highlights the importance of
- marks a pivotal moment in the evolution of
- reflects a broader shift toward
- Despite its challenges, [X] continues to

## Chatbot Artifacts (remove entirely)

- I hope this helps
- Certainly! / Of course! / Great question!
- You're absolutely right
- Here is a / Here's a quick overview
- Would you like me to / Want me to
- Let me know if / Feel free to ask
- as of my last update / based on available information

## Markup and Citation Leakage (remove entirely)

- `contentReference`
- `oaicite` / `oai_citation`
- `:contentReference[oaicite:...]`
- `turn0search0` and similar tool-trace tokens
- stray `+1`
- `utm_source=` and tracking parameters in pasted URLs
- `[insert X here]` and other placeholder text

## Em Dash and En Dash Final Scan

Before delivering, scan for these characters. Any hit means the rewrite is not done.

```
grep -nE "—|–| -- " <file>
```
