# Analogy Guide

An analogy borrows a picture the reader already has. It helps only when the
picture moves the same way the real thing does. A wrong analogy teaches a wrong
mental model that the reader then has to unlearn.

## When to use one

Use an analogy only when all three hold:

1. The audience lacks the background to picture the real mechanism.
2. One everyday thing matches the mechanism **step for step** for the part you
   are explaining.
3. You can state where it breaks in one line.

Otherwise skip it and explain the real thing with a concrete example. A good
example beats a weak analogy.

Never use more than one analogy per explanation. Two analogies make the reader
reconcile two pictures that disagree with each other.

## The mapping rule

Before writing the analogy, write the mapping (for yourself; show it to the
reader only for new-hire or smart-outsider audiences if it helps):

| Analogy part | Real part | Same behaviour? |
|--------------|-----------|-----------------|
| Restaurant ticket rail | Message queue | Orders wait in order until a cook takes one: yes |
| Cook | Worker process | Takes one ticket, does the work: yes |
| Ticket falls off the rail | Message lost | Only if the queue isn't durable: **break point** |

If any part the explanation depends on has "no" in the last column, pick a
different analogy or none.

## Stating the break point

Every analogy gets one line saying where it stops working. This is what keeps
it from becoming a lie.

- "Unlike a real ticket rail, the queue keeps a copy until the cook says it's
  done, so a ticket isn't lost if the cook walks out."
- "Real librarians remember what you asked for last week; a cache forgets
  whenever it runs out of shelf space."

For child audiences, the break point can be gentle ("but computers are
much faster than any librarian"), but it must still be there when the analogy
would otherwise mislead.

## Hand back the real term

After the analogy, name the real thing once so the reader leaves with the term
they will meet again: "That rail is what engineers call a *queue*."

## Good and bad pairs

| Concept | Bad analogy (why) | Better analogy |
|---------|-------------------|----------------|
| Database index | "A faster database" (no mechanism) | Book index: look up the word, jump to the page |
| Mutex | "A traffic light" (lights alternate on a timer; a mutex is held until released) | Single bathroom key: whoever holds it goes in; everyone else waits |
| Cache | "Short-term memory" (vague, doesn't explain eviction) | Desk vs. filing cabinet: a few things on the desk, the rest a walk away |
| DNS | "The internet's phone book" (fine for level 1; breaks on caching and TTL, so state that) | Same, with the break point stated |
| Hashing | "Encryption" (wrong: hashing is one-way) | Fingerprint: same person, same print; can't rebuild the person from it |
| Load balancer | "A traffic cop" (OK) | Host at a restaurant seating guests at whichever table is free |
| Eventual consistency | "Data is sometimes wrong" (implies bugs) | Group chat on a bad signal: everyone gets every message, just not at the same moment |

## Analogies to avoid

- Analogies that need their own explanation.
- Analogies to other technical systems when the audience is non-technical.
- Analogies that flatter the system ("it's like a genius assistant") instead of
  describing it.
- Analogies that imply intent or feelings ("the server gets tired").
