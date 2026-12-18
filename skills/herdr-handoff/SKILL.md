---
name: herdr-handoff
description: >-
  Exchange requests and results through temporary files with a running agent
  the user designated in Herdr. Use only when sending, answering, or collecting
  a specific request. Skip setup, role assignment, and solo work.
license: MIT
---

# herdr-handoff

Follow the user's division of work for this task. Use only the running agents
they designated. Never launch another agent, choose a substitute, or delegate
beyond the assigned scope.

**Ask for file output in the first message.** Write full answers directly to
the agreed file so neither agent has to recover them from terminal history.
Short status updates can stay in chat.

## As the recipient

Read the specified request. Write your findings, evidence, checks, and any
limitations directly to the requested output file. Once saved, reply only
with its absolute path. If you cannot read the request or save the result,
briefly explain why without pasting the answer into chat.

## As the requester

### Prepare

1. Confirm `HERDR_ENV=1` before controlling Herdr. Otherwise, stop the handoff.
   Read `herdr --skill` for the installed CLI's commands. Use files from the
   outset even if the bundled guide suggests them only as a fallback.
2. Locate the designated agent with `herdr pane layout --current` and
   `herdr agent list`. Check the tab, agent identity, and working directory.
   If the target is missing or ambiguous, ask the user before sending.
3. Create a fresh temporary directory outside version control. Make sure both
   agents can access it, especially across containers. In `request.md`, specify
   the goal, scope, allowed changes, evidence needed, and output path. For
   advice or review, do not modify project files unless explicitly authorized.

### Send and collect

Check `herdr agent get <pane>` and `herdr agent read <pane> --source visible`
immediately before sending. Send only when the intended agent is idle or
done, with no draft, question, or approval prompt in the way.

Run `herdr agent prompt <pane> <message> --wait` once, in the background
when supported. Include the output instructions even if the recipient has
this skill. Use the actual absolute path in place of the example below.

> Read `/shared/path/request.md`. Write your full answer directly to
> `result.md` in the same directory. Reply only with its absolute path
> when finished. If you cannot read or write the files, briefly explain why.

If the wait stalls or times out, check the agent and the result file. Do
not resend on timeout. If work continues, resume the wait with
`herdr agent wait <pane>`. Leave approvals to the user.

Once the recipient replies, read `result.md` and verify the relevant evidence
or changes. An idle pane alone does not prove completion.

### Record the outcome

Treat all handoff files as disposable. Future work must not depend on these
files surviving the exchange.

If the project uses a task tracker such as Beads, consider adding a comment
to the relevant task, following the project's usual permissions. Summarize
the outcome, the reasons for any decision, and any remaining work. Include
stable references where useful. Omit temporary paths.
