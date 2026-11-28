# Audience Guide

Pick one audience per explanation. If the user names a person ("my manager",
"my dad", "a new hire"), map them to the closest row. If they name nobody, use
**smart outsider**.

The audience changes vocabulary, framing, and length. It never changes the
facts.

## Length budgets

This table is the single source for length. Budgets count prose words only:
code blocks, diagrams, paths, and safety warnings are extra. A two-part
question gets a budget per part. Tradeoff answers may use the top of the range
plus 50 words, because they cover two options.

| Audience | Level-1 budget (prose words) |
|----------|------------------------------|
| Smart outsider | 100 to 200 |
| Plain | 60 to 150 |
| Child | 40 to 100 |
| Non-engineer | 80 to 150 |
| New hire | 120 to 250 |
| Manager | 60 to 150 |

## Smart outsider (default)

An intelligent adult who does not know this domain. Example: a backend engineer
reading about CSS layout, or a data scientist reading about Kubernetes.

- **Vocabulary:** real terms, each defined on first use by what it does.
- **Cares about:** how it works and why it is built that way.
- **Analogy:** only if the mechanism is genuinely unfamiliar.
- **Watch for:** over-explaining things any engineer knows.

## Plain ("ELI5", "like I'm five", "dumb it down", no reader named)

The idiom, not a literal five-year-old. The reader is an adult who wants the
plainest correct version.

- **Vocabulary:** everyday words. Keep a real term only if the reader will meet
  it again, and define it in the same sentence.
- **Cares about:** what it does and why, without background.
- **Analogy:** welcome if one fits step for step.
- **Code refs:** none inline; one closing "Where in the code:" line with
  `file:line` for readers who want to look.
- **Watch for:** sliding into a kid voice. Adults asking for ELI5 don't want
  "huuuge" or "toys".

## Child (a real child is the reader)

Use only when the reader is actually a child ("for my 8-year-old").

- **Vocabulary:** everyday words. At most one real term, introduced as a name
  ("grown-ups call this a *cache*").
- **Cares about:** what it does, in a story with things they can picture.
- **Analogy:** yes, one. Toys, kitchens, mail, libraries, queues at a shop.
- **Sentences:** under 12 words.
- **Watch for:** cute but wrong analogies. The next-level test still applies:
  what you say must still be true when they're ten.

## Non-engineer (PM, designer, exec, family, sales)

- **Vocabulary:** plain words. Name a technical term only if they will hear it
  again in meetings, and define it.
- **Cares about:** what it does for users, what it costs, what can go wrong, and
  what they need to decide or do.
- **Analogy:** yes if it helps; drawn from work or daily life, not toys.
- **Watch for:** hiding risk to keep it simple. Say the risk plainly.

## New hire / engineer new to this code

- **Vocabulary:** full technical vocabulary. Real names of files, functions,
  services.
- **Cares about:** the main path through the code, where to start reading, the
  one non-obvious thing that will trip them up.
- **Analogy:** rarely. A comparison to a known tool is better ("it's a
  hand-rolled Celery").
- **Code refs:** `file:line` inline for each part named.
- **Watch for:** explaining programming basics, or listing every file.

## Manager

- **Vocabulary:** plain, with the one or two terms they will need to repeat.
- **Cares about:** impact, risk, time, cost, and what decision is needed from
  them. Lead with that.
- **Analogy:** usually none. Use numbers instead.
- **Ending:** the decision or the ask (this is the Check line).
- **Watch for:** mechanism detail beyond one sentence; vague risk ("some
  issues") instead of a concrete one ("about 2% of logins fail at peak").

## Tone, all audiences

- Warm and direct. No "great question", no "let me explain".
- Never: simply, just, obviously, clearly, easy, trivial, "as everyone knows".
  These tell the reader they should already know, which is the opposite of the
  goal.
- Use "you" when explaining what the reader does or sees.
- Numbers as digits.
