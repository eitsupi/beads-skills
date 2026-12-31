---
name: triage-roborev-review
description: Track an enqueued roborev review, triage its findings, and reconcile resolved FAIL reviews and their Beads tasks or Kata issues.
license: MIT
---

# triage-roborev-review

Use this skill to follow an already-enqueued roborev review, or to resume work
from an existing finding record. Assess each finding, make authorized fixes,
verify the result, and reconcile resolved FAIL reviews with their records. Do
not enqueue a new review, except to recover one that the commit hook failed to
enqueue. This skill does not prescribe the repository's
development, testing, formatting, or commit workflow.

Read [references/roborev.md](references/roborev.md) before the first roborev
command.

## Choose the tracker

A finding record is the Beads task or Kata issue that roborev's hook created
for a FAIL review. Read the matching reference before the first tracker command:

- The repository has a `.kata.toml`: use Kata, even if a Beads directory
  remains. Read [references/roborev-kata.md](references/roborev-kata.md).
- Otherwise, if the repository uses Beads: read
  [references/roborev-beads.md](references/roborev-beads.md).
- Neither applies: skip the tracker steps and work from the review output. After
  a FAIL, report that no tracker is configured.

A clean post-commit PASS needs no tracker reference.

## Usage

```text
/triage-roborev-review [record_id...]
```

Keep these identifiers paired throughout the work:

| Record | Identifier | Authority |
| --- | --- | --- |
| Finding record | Beads task or Kata issue ID | `bd show` or `kata show` |
| Review result | numeric job ID | `roborev job show --all --job` |
| Reviewed code state | full commit SHA | git |
| Follow-up target | HEAD at reviewed commit | `roborev job wait --all HEAD` |

A FAIL review is active from the moment you see it until it is reconciled, even
if it has no finding record yet.

## Workflow

### When committing

Run every authorized `git commit` as a single plain command, with a long message
in a file (`git commit -F FILE`), so that its hook can reach the daemon. Check
the output for `commit not queued for review`.

### Entry: Post-commit

After a project-authorized commit that requires roborev confirmation, retain
its full SHA and proceed to **Wait for the current commit**. No finding record
is required for this entry.

### Entry: Existing findings

Read the supplied records, or the relevant open ones in the tracker, and confirm
repository and commit relevance. Extract each record's exact roborev job ID and
pair it with the record ID as an active FAIL review. A missing or ambiguous job
ID is an inconsistency: report it without guessing or substituting a new review.
Run `roborev job show --all --job JOB_ID` once for each known job, then proceed
to **Inspect and decide**. If completed findings cannot be retrieved, report the
mismatch or operational error.

### Inspect and decide

Read the cited code and tests, and classify every finding as valid, already
fixed, out of scope, or a reasoned false positive. Ask for the missing design
decision when validity, compatibility, scope, or authorization is unclear.
A false-positive rejection that requires no change does not need a new commit
or follow-up PASS.

Before dismissing a finding as a false positive, look for inputs that reach
the reported code path. Success in normal use alone is insufficient.

On the second finding in the same area, revisit the design and specification
before fixing it. Consult the user before changing the specification.

### Resolve and verify

If a finding record exists, claim it before fixing. Apply only authorized fixes
and verify them using the repository's own instructions. Do not invoke
`roborev fix`; keep the assessment and fix context together. After an authorized
fix commit, retain its full SHA and return to **Wait for the current commit**.
If commit authority is unavailable, hand off the fix and state that follow-up
review and reconciliation remain incomplete.

### Wait for the current commit

Keep `HEAD` at the reviewed commit from starting the wait through processing
its result. When the harness provides a resumable or background facility,
prefer it; otherwise, run the wait in the foreground. In either case, run the
following command once per commit:

```bash
roborev job wait --all HEAD
```

Process the output directly as PASS, FAIL, or operational error:

- **PASS with no active FAIL reviews** is clean. Report it and finish
  immediately. Do not run tracker commands, and do not modify or close the
  passing job.
- **PASS after fixing active FAIL reviews** leaves the passing job untouched and
  proceeds to **Reconcile and close**.
- **FAIL** adds an active review, as described below.
- **No job found**: follow **Recover a missing review**.
- Any other **operational error** is reported as incomplete.

Do not search for a follow-up job ID, use another roborev list/show command, or
enqueue a replacement for a review that already has a job.

For a FAIL, retain the full SHA, the findings, and the job ID if the wait output
shows it. Look for its record with the tracker reference's lookup command,
inspect each candidate, and match its commit as that reference describes. Keep
every confirmed pair of record ID and job ID. If a match stays ambiguous, leave
the job and the candidate records untouched and report it. Then return to
**Inspect and decide**.

If no record is present yet, continue from the wait output; the lookup is
repeated once in **Reconcile and close**. Do not poll, create a substitute
record, infer a job ID, or use a roborev queue lookup. After another authorized
fix commit, return to **Wait for the current commit** for one new wait.

### Recover a missing review

Continue only if the commit output says that an error kept the review from being
queued, and the wait reached the daemon but found no job. If you have committed
or pushed since that wait, run it again first, because roborev may have retried.
If roborev skipped the commit on purpose, or the cause is unknown, report that
and stop.

Enqueue each commit at most once, with a single plain command that can reach the
daemon (outside the sandbox if necessary):

```bash
roborev review FULL_SHA
```

Then run `roborev job wait --all --job JOB_ID` once with the job ID it printed,
and process the output as in **Wait for the current commit**. If enqueueing
fails or its outcome is uncertain, report the review as incomplete and stop.

### Reconcile and close

Before closing any job, repeat the lookup once for each active FAIL review that
has no record. If there is still no match, leave its roborev job open and skip
its closure steps. Hand it off with the commit, the job ID if known, the
findings, and how each was handled.

A PASS is verification evidence, not automatic closure. For every other active
FAIL review, require all findings to be fixed or supported by a documented
rejection, required verification to be complete, and closure authorization.
Then comment on and close each resolved FAIL review, and record the result on
its finding record before closing it. Use the project's available tooling for
the comment input. Never modify or close the passing follow-up job.

If authorization, verification, record recovery, or a finding is outstanding,
leave the affected records open and report the exact handoff. If a step fails
partway, report the last step that succeeded, and check what was already
recorded before repeating it. Finish only when all active reviews are reconciled
or handed off.
