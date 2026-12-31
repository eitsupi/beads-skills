---
name: tern-handoff
description: >-
  Exchange requests and results through temporary files with an agent already
  running in Tern. Use only when sending, answering, or collecting a specific
  request. Skip setup, role assignment, and solo work.
license: MIT
---

# tern-handoff

Follow the user's division of work for this task. Use only an agent the user
designated, or one you already started with the user's permission to choose and
start agents for this work. Do not launch an agent as part of the handoff,
choose a substitute, or delegate beyond the assigned scope.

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

1. Confirm that `TERN_PANE` is set before controlling Tern. Otherwise, stop the
   handoff. Your own block is `$TERN_PANE`; never send to it. Check
   `tern COMMAND --help` for the installed CLI's arguments.
2. Locate the agent with `tern ls`. If you started it, check the block ID
   against the launch output when available. Confirm the program with
   `tern process BLOCK`, and check the tab and working directory. Use the
   numeric block ID from then on, because titles change. If the target is
   missing or ambiguous, ask the user before sending.
3. Create a fresh temporary directory outside version control. Make sure both
   agents can access it, especially across containers or sandboxes. In
   `request.md`, specify the goal, scope, allowed changes, evidence needed, and
   output path. For advice or review, do not modify project files unless
   explicitly authorized.

These commands use the Unix socket at `$TERN_PANE_SOCKET`. If a sandbox blocks
it, get permission to run them outside the sandbox.

### Send and collect

Immediately before sending, check the program, the working directory, and the
conversation. If either command fails or shows something unexpected, do not
send.

```bash
tern process BLOCK
tern capture BLOCK --surfaces
```

Always capture with `--surfaces`, because agent chats are drawn as surfaces. A
capture covers only the conversation, not the input box or overlays, so it
cannot rule out an unsent draft or an open prompt. If there may be one, ask the
user before sending.

Run [scripts/handoff.sh](scripts/handoff.sh) by its absolute path. For both
`send` and `wait`, run in the background only if the environment supports it
and you can tell when the script finishes. Otherwise run it in the foreground
with its default 600-second timeout. The script checks for an idle agent
before sending, but another user can still interrupt. Do not send while the
block is in use.
Keep the message on one line and include the output instructions. Optionally
pass `--result` with a fresh path (missing or an empty regular file, no
symlinks). Use actual absolute paths.

```bash
bash /path/to/tern-handoff/scripts/handoff.sh send --result /shared/path/result.md BLOCK 'Read `/shared/path/request.md`. Write your full answer directly to `result.md` in the same directory. Reply only with its absolute path when finished. If you cannot read or write the files, briefly explain why.'
```

Wait quietly. Do not poll the screen or diffs, or narrate progress.

- `idle`: capture once to check the reply.
- `no_result`: the turn ended without a nonempty regular file. Capture once
  to check why. Do not loop on `wait` while idle. If background work is
  pending, wait only if you can receive a notification when the agent resumes.
  Without that option, report the result as unconfirmed and stop.
- `waiting_input`: leave the prompt to the user, then resume waiting.
- `timeout`: check once. If still working, extend the wait once. If it times
  out again or appears stuck, ask the user to check the block.
- `not_sent:*`: nothing was sent. Resolve the reason before trying again.
- `paste_failed` or `enter_failed`: the message may be in the input box. Ask
  the user to look at the block.
- `pane_*`: the block exited, closed, or was put to sleep. Tell the user.

Once anything may have been sent, never send it again. To keep waiting, run the
same script with `wait BLOCK` or `wait --result /shared/path/result.md BLOCK`
using the same path as for `send`.

The handoff is complete only when the recipient has replied with the path and
you have read `result.md` and verified the relevant evidence or changes. An
idle block or an existing file alone does not prove completion. Without such a
reply, report the result as unconfirmed.

### Record the outcome

Treat all handoff files as disposable. Future work must not depend on these
files surviving the exchange.

If the project uses a task tracker such as Beads, consider adding a comment
to the relevant task, following the project's usual permissions. Summarize
the outcome, the reasons for any decision, and any remaining work. Include
stable references where useful. Omit temporary paths.
