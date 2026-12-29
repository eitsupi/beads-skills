---
title: Roborev command notes
---

# Roborev command notes

These notes apply with either tracker.

## Command semantics

- `roborev job show --all --job JOB_ID` addresses the recorded numeric review
  job.
- `roborev job wait --all HEAD` waits for the review associated with the current
  commit; its output is the follow-up result to process directly.
- Without `--all`, both commands fold low-severity and unlikely findings, so a
  finding can be missed.
- `roborev job comment --job JOB_ID --message MESSAGE` records the resolution
  on a resolved FAIL review; `roborev job close JOB_ID` closes that review.
- For a single wait, exit 0 means PASS. Exit 1 can mean a completed FAIL with
  findings, no matching job, or a job error, so read the output. An operational
  error is not evidence about the code. Report it; the only recovery is for a
  commit that was never queued.

Do not infer a job from queue order or start a replacement for an existing job. A follow-up
does not need a separate job lookup.

## Commits that were not queued

The post-commit hook needs the roborev daemon, and a sandbox can block it. The
commit still succeeds, and prints `roborev: commit not queued for review` with
the reason. It also says that the next commit or push will retry, but do not
rely on that: the pre-push hook hides its errors. `roborev review SHA` enqueues
a chosen commit.

## Waiting safely

When the harness offers a resumable or background command facility, use it for
the wait and retain its handle together with the commit mapping. Continue only
independent chat work, without moving `HEAD`, and collect the result from the
same handle. Do not use a bare shell `&` or start a duplicate wait. Without
such a facility, run the wait in the foreground.

## Reconciliation invariants

Comment on a resolved FAIL review before closing it. Record the same decision,
commit, verification, and follow-up result on its finding record before closing
it. A passing follow-up job is left untouched. Closure requires that every
finding is fixed or justified, verification is complete, and existing closure
authorization applies; a PASS alone does not close records.
