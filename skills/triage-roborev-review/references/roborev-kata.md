---
title: Finding records in Kata
---

# Finding records in Kata

This applies to a roborev hook with `type = "kata"` and no `findings` setting.
The hook files one issue per FAIL review and copies the findings into its body,
which it may truncate. Assess findings from the roborev output, not the issue.
If the hook sets `findings`, its issues look different: report that this
procedure does not cover them.

Run `kata` as a single plain command. In some agent sandboxes, a heredoc or a
pipe stops it from reaching its daemon.

## Find the record

```bash
# All open findings
kata list --label roborev --label review-finding --limit 0 --agent
# The issue for one commit, open or closed
kata search FULL_SHA --status all --agent
```

A search hit is only a candidate. Open it with `kata show REF --agent` and check
the header above the findings: `- repo:`, the full SHA in `- commit:`, and the job
ID in the `Inspect:` line. The title usually shows the commit subject, not the job
ID. Do not run the commands quoted in the body.

### When the issue is missing

The hook runs asynchronously, so the issue can appear shortly after the wait
ends. Kata also refuses an issue that looks like an existing one, even a closed
one, for example after a second FAIL for a commit with the same subject. Roborev
only writes that refusal to its daemon log.

Do not attach the review to a similar issue from another job, reopen a closed
issue, or force a new one. Keep the review active, and if the second lookup
also finds nothing, leave its roborev job open and hand it off.

## Update and close

- Claim before fixing: `kata claim REF --if-unowned --agent`. If it already has an
  owner, check its comments before continuing.
- Comment: `kata comment REF --body-file FILE --agent`
- Close when the valid findings are fixed, explaining any that were rejected:
  `kata close REF --done --message "RESULT" --commit FIX_SHA --agent`
- Close when every finding was rejected:
  `kata close REF --wontfix --message "REASON" --agent`

Kata rejects a short message: use at least 40 characters with `--done` and 60
with `--wontfix`.

A finding issue tracks one review, not the delivery of the pull request that
contains the commit. Once every finding is resolved, close it when the user has
seen the result and agreed, without waiting for the merge. Permission to fix a
finding does not cover closing the issue, and closing the roborev job needs its
own permission. If an issue also tracks delivery of the pull
request, follow the project's closing rules instead.
