---
title: Why a Kata finding issue is missing
---

# Why a Kata finding issue is missing

Read this only when a FAIL review has no Kata issue after the second lookup.
Roborev writes hook errors only to its daemon log, by default
`~/.roborev/daemon.log`. The log can contain NUL bytes, which can make `grep`
skip matches silently, so remove them first:

```bash
tr -d '\0' < ~/.roborev/daemon.log | grep -E -A4 'Processing job|kata hook'
```

Match the entry by the review's job ID. If you do not know the ID, `Processing job`
lines with the repository name and short SHA only suggest candidates, because a
commit can have several reviews. Do not take the job ID from the log, and report
the cause as a possible one.

| Log entry | Cause | What to do |
| --- | --- | --- |
| `kata hook: created issue REF` | The issue exists | Open it with `kata show REF --agent` and check its header as usual |
| An error that names similar issues | Kata refused it as a look-alike of an open or closed issue, for example after a second FAIL for a commit with the same subject | Report the refusal and the issues it names |
| `Config files in ... are not trusted` | The daemon runs `kata` through a mise shim, and the repository has an untrusted mise config | Ask the user to review the config and run `mise trust` |
| No entry for the job | The hook may not be configured, or did not run | Check the `[[hooks]]` entry in `.roborev.toml` |

`kata` can work in your shell while the hook fails, because the daemon may find a
different `kata` on its `PATH`. Fixing the cause does not create the missing
issue.
