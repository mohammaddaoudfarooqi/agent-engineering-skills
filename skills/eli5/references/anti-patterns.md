# Anti-patterns

Simplifications that feel helpful and make the explanation worse. Check the
draft against each one in Verify.

## 1. The wrong mechanism, plausibly told

A simple story about how something works that is not how it works. "HTTPS
encrypts your password with your password" sounds simple and teaches nonsense.
This is the worst failure because the reader cannot tell. If you are unsure of
the mechanism, describe what it does, not how, and say so.

## 2. Over-general quantifiers

"All requests", "always", "every record", "the server" (implying one). Real
systems have exceptions, multiple instances, and configuration. Use the
quantifier the facts support: "most", "by default", "one of the servers".

## 3. Merging two concepts into one

"Docker is a virtual machine." "Caching makes the database faster." Two related
things stated as one thing, or one stated as causing the other when they only
often appear together. Introduce each on its own, then say how they relate.

## 4. Analogy without a break point

Every analogy stops working somewhere. Without the break point stated, the
reader extends it to the part where it is wrong. See
[analogy-guide.md](analogy-guide.md).

## 5. Analogy stacking

A kitchen, then a post office, then a library. Each picture disagrees with the
others on details. One analogy, or none.

## 6. Defining by synonym

"A mutex, also called a lock, also called a critical section guard." Define a
term once, by what it does. Synonyms add words without adding understanding.

## 7. Explaining what the reader already knows

Telling an engineer what a function is, or a manager what a deadline is. Match
the definitions to the real audience, not a hypothetical beginner.

## 8. Spelling out the obvious consequence

"The server crashed, which means it stopped working, which means users couldn't
use it." If the reader can infer the next link, cut it.

## 9. Condescending words

simply, just, obviously, clearly, easy, trivial, of course, as everyone knows.
They tell a confused reader that they should not be confused.

## 10. Hiding the risk to keep it simple

Leaving out a data-loss risk, a security warning, or a cost because it
complicates the story. Simple explanations state risk plainly. Never cut it.

## 11. The tour instead of the path

Listing every file, folder, or component. A list is not an explanation. Trace
the one path a person takes and name the rest only as "also here".

## 12. Big picture first

Opening with a 12-box diagram or a paragraph naming every part. A reader with no
context cannot hold it. Start with the answer and two parts; grow from there.

## 13. Rhetorical questions as structure

"So what happens next? Well..." State it. Questions belong only in the Check
phase.

## 14. Upgrading the claim while simplifying

Plain words drift stronger than the facts: a workflow that *reports* failures
becomes one that "blocks changes"; a default set by the caller becomes "the
default"; "can be slow" becomes "takes about a minute". The simpler sentence
feels more concrete, and it's wrong. Keep the strength of the original claim,
and never invent a number to make an example feel real.
