# Story Shapes

Each flow has a shape: the order in which the reader meets the parts. The shape
is what makes the explanation feel like it builds instead of piling up facts.

Rule for all shapes: introduce parts in the order things happen, a few at a
time, and connect each new part to one already named. The full picture comes
last, not first.

## Concept: intuition -> mechanism -> limits

1. **Answer:** what it is for, in one sentence.
2. **Intuition:** the problem it solves, as a situation the reader can picture
   (optionally the analogy).
3. **Mechanism:** the 3 to 5 parts that make it work, in order.
4. **Example:** one run-through with real values.
5. **Limits:** where it stops working or what it costs (the honest edge; this is
   often what the reader will hit first).

Template:

```
<X> is a way to <goal> so that <benefit>.

Without it, <the problem as a concrete situation>.

It works in <n> steps: <part 1> ... then <part 2> ... then <part 3>.

For example, <run-through with real values>.

The catch: <limit or cost>.
```

## Code-path: who touches it -> one path -> output

1. **Answer:** "When you ___, this code ___."
2. **Who starts it:** the person or system that triggers the path, and the entry
   point (`file:line`).
3. **The path:** 3 to 7 hops from input to output, each with what it does in
   three words or fewer and its `file:line`. Use an ASCII path for 3 or more hops.
4. **The non-obvious part:** the one thing a reader would get wrong from the
   names alone (a retry, a cache, a background job, a side effect).
5. **Where to start reading** (new-hire audience) or **what it means for users**
   (non-engineer audience).

For a whole repo: open with the 3 to 5 things a person does with it, one line
each, then trace only the main one. Name the others so the reader knows they
exist.

Template:

```
When you <action>, this code <result>.

You start it from <entry point> (path/to/file.py:12).

  <step A> -> <step B> -> <step C> -> <output>

1. <Step A> (file:line): <what it does>.
2. <Step B> (file:line): <what it does>.
3. ...

The surprising part: <non-obvious behaviour>.

<Where to start reading | what it means for users>.
```

## Incident: normal -> break -> fix

1. **Answer:** "It broke because ___; the fix is ___."
2. **Normal path:** how it is supposed to work, in 2 or 3 steps.
3. **The break:** which step went wrong, and why (root cause, not the line that
   threw). Cite `file:line`.
4. **Blast radius:** who saw what, in concrete terms.
5. **Fix and prevention:** what changes, and what stops it happening again.

Do not soften the cause or the impact. Plain is not the same as reassuring.

## Tradeoff: shared goal -> options -> decision rule

1. **Answer:** "Pick X when ___, Y when ___." If one side usually wins for
   this reader, say so instead: "Use X here because ___."
2. **Shared goal:** what both options are trying to do.
3. **Options:** each option's one real strength and one real cost. Same
   structure for each so they are comparable.
4. **Decision rule:** the question that decides it for this reader's situation.
5. **Recommendation** if the context gives enough to make one. If it doesn't,
   say what information would decide it.

Avoid false balance. If one option is clearly better for the reader's case, say
so.
