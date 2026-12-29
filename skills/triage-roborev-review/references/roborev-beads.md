---
title: Finding records in Beads
---

# Finding records in Beads

## Find the record

After a FAIL, the integration may create a new review task asynchronously. Use:

```bash
bd list --status=open,in_progress --title-contains="Review findings" --limit=0
```

Inspect each candidate with `bd show`. The title contains the roborev job ID and
a commit prefix. The prefix is valid only when it is a prefix of the known full
SHA; do not assume a particular short-SHA length. A task can be delayed or
missing immediately after the follow-up.

## Update and close

- Claim: `bd update TASK_ID --claim`
- Comment: `bd comments add TASK_ID -f FILE`
- Close: `bd close TASK_ID --reason="RESULT"`
