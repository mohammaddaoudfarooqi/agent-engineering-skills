# Worked Examples

One example per flow, each at two audience levels. They show the deliverable
shape from `SKILL.md`: answer first, optional analogy with a break point,
mechanism, example, why it matters, and a Check line chosen by the Phase 6
rules (omitted for plain readers).

---

## Concept: "ELI5 what a mutex is"

### Smart outsider (default)

> A mutex is a lock that lets only one thread use a shared thing at a time.
>
> Threads in one program share memory. If two update the same counter at once,
> both can read 5, both write 6, and one update is lost.
>
> A mutex fixes this in three steps. A thread *locks* the mutex before touching
> the counter. Any other thread that tries to lock it waits. When the first
> thread finishes, it *unlocks*, and one waiting thread gets the lock next.
>
> Example: two threads each add 1 to a counter at 5. With the mutex, one gets
> the lock, writes 6, unlocks; the other then reads 6 and writes 7.
>
> The catch: if a thread never unlocks, or two threads each hold a lock the other
> needs, everything waiting stops for good. That's a *deadlock*.
>
> Next level: how a mutex differs from a semaphore.

### Plain ("ELI5 what a mutex is")

> A mutex is a lock that makes parts of a program take turns with something
> they share.
>
> Think of an office with one single-person bathroom and one key on a hook.
> Whoever takes the key goes in; anyone else who wants it waits until the key
> is back. Programs do the same thing when several parts run at once and all
> want to change the same piece of data. Without the key, two of them could
> change it at the same moment and one change would be lost. Engineers call the
> key a *mutex*.
>
> Where the picture breaks: a program can forget to hang the key back up, and
> then everything waiting for it stops for good.

---

## Code-path: "explain what production-readiness/scripts/scan.sh does"

### New hire

> When you run an audit, `scan.sh` runs every relevant scanner at once, then
> writes one report.
>
> ```
> detect stack -> install tools -> run phases in parallel -> wait -> render report
> ```
>
> 1. **Detect the stack** (`skills/production-readiness/scripts/scan.sh:72`):
>    `detect_stack.sh` writes `stack.json`, which decides which phases apply.
> 2. **Install missing tools** (`scan.sh:76`): `bootstrap_tools.sh`, skipped
>    with the no-bootstrap flag.
> 3. **Run phases in parallel** (`scan.sh:152`): each phase script under
>    `scripts/phases/` runs in the background (`run_phase ... &`) if the stack
>    says it's relevant. `--only` bypasses that check.
> 4. **Wait for all of them** (`scan.sh:167`), then record failed phases in
>    `errors.log`.
> 5. **Render the report** (`scan.sh:185`): `render_report.py` turns the raw
>    JSON into Markdown.
>
> The surprising part: a failing phase never stops the run. Each phase's exit
> code goes to a `.status` file, and the report renders anyway, so check
> `errors.log` when a section looks empty.
>
> Start reading at `run_phase` (`scan.sh:128`); every phase goes through it.
>
> So: if the `secrets` phase crashes, what still happens, and where would you
> look to notice?

### Manager

> When someone asks "is this safe to ship?", this script runs about a dozen
> free security and quality scanners at the same time and combines their
> results into one report.
>
> It first works out what the project is built with, so it only runs scanners
> that apply. If one scanner fails, the others still finish and the report
> still appears, with the failure noted. That means a report is always
> produced, but a missing section can mean "scanner failed", not "nothing
> found".
>
> Your call: before treating a clean report as a pass, ask the team to confirm
> the errors log is empty.

---

## Incident: "explain this error to my manager"

Error: `jwt.exceptions.ExpiredSignatureError` on every login since this
morning's deploy.

### Manager

> Logins failed because the new code checked token expiry in the wrong unit;
> the fix is a one-line change, deploying now.
>
> Every login creates a pass that expires after an hour. This morning's change
> compared that expiry against a clock measured in milliseconds instead of
> seconds, so every new pass looked like it had expired long ago.
>
> Impact: all logins failed from 09:10 to 09:52, about 1,400 attempts. Existing
> sessions were not affected, and no data was exposed.
>
> Prevention: we're adding a test that logs in against the real expiry check,
> which would have caught this before deploy.
>
> Ask: approve a 1-day slip on the release so the new test lands with the fix.

### New hire

> Every login failed because `auth/tokens.py:41` compared JWT `exp` (seconds)
> to `time.time() * 1000` (milliseconds); dividing fixes it.
>
> `exp` is a Unix timestamp in seconds per the JWT spec. The comparison made
> `now` about 1,000 times larger, so every token looked expired. The unit test
> mocked the clock and so passed with either unit.
>
> So: why did the existing test pass, and what would a test that catches this
> look like?

*(The file and line in this example are illustrative. In real use, cite what
you read.)*

---

## Tradeoff: "queue or direct call for sending emails?"

### Smart outsider

> Use a queue when the user doesn't need to wait for the email; call directly
> when they do.
>
> Both options get an email sent after an action, such as signup.
>
> - **Direct call:** the request sends the email before responding. Simple,
>   and you know immediately whether it worked. But the user waits on the mail
>   provider, and if the provider is down, signup fails.
> - **Queue:** the request drops a message on a queue and responds right away; a
>   worker sends the email later and retries on failure. Signup stays fast and
>   survives provider outages. But you run one more component, and failures
>   show up later, not in the response.
>
> Decision rule: does the user need the result of the send to continue? A
> password reset confirmation page doesn't; a "verify this code now" flow
> might.
>
> For signup emails, a queue is the usual choice.
>
> Next level: what "at-least-once delivery" means for duplicate emails.

---

## Next-level test catching a wrong simplification

Draft (Tradeoff, designer audience, "embed vs reference in MongoDB"):

> Referencing means the order just points at the customer's address, so if the
> customer moves, old orders show the new address.

Next-level test: would this still hold if the reader learned more? No. Most
order systems copy the shipping address into the order on purpose, so the
receipt shows where it actually went. The draft taught a design that real
systems avoid.

Fixed:

> Referencing means the order points at the customer record instead of
> holding a copy. That suits data that should stay current, like a customer's
> name. Things that must stay as they were at the time, like the address an
> order shipped to, get copied into the order instead.
