---
name: kata-task-lifecycle
description: >-
  Use in a workspace bound to Kata (.kata.toml) to start, record, pause, hand
  off, or finish tracked work, or to check an existing Kata issue's status or
  scope. Skip Beads repositories, general questions, and reviews that require
  no changes.
license: MIT
---

# kata-task-lifecycle

Kata's own contract (`kata quickstart --format contract`) covers the basic
commands. This skill explains when to use them. Where the two differ, follow
this skill, and follow the project's instructions over both. Add `--agent` to
routine reads and writes.

## How an issue shows its state

An issue is only open or closed. Use the owner, metadata, and labels to
distinguish the stages below.

| Stage | Record |
| --- | --- |
| Available | open, no owner; earlier work may exist, so read the comments |
| In progress | open with an owner; `work.branch` once a branch exists |
| Waiting on a PR or review | also `work.pr_url`, `work.pr_state`, and the `needs-review` label |
| Needs a decision | `work.attention=needs-human` and `work.attention_msg` |
| Stuck | `work.attention=stuck` and `work.attention_msg` |
| Deferred to a date | `kata schedule REF DATE`; clear with `kata schedule REF -` |
| Deferred with no date | `kata meta set REF someday true --json-value`; clear with `kata meta unset REF someday` |
| Finished | closed |

Priority only sets the order: lower numbers come first.

## Read before acting

1. Search for the same work and earlier findings, including closed issues:
   `kata search "KEYWORDS" --status all`. Every word must match, so use one or
   two distinctive words.
2. Read the whole issue with `kata show REF`, including its comments. Follow
   the latest decision that applies, even if the body says otherwise. If it is
   unclear who made a decision, or it conflicts with the user's instructions,
   ask.

Do this before reporting an issue's status or scope as well. For a read-only
request, report any discrepancies and stop. When you are working on the issue,
update an outdated body and comment on which decision you followed.

To pick new work, run `kata ready --unowned --sort priority`. Without
`--unowned`, the list includes issues already in progress.

## Create

- Reuse a matching open issue. Otherwise, create one with an idempotency key.
- Give each issue one outcome. Do not prefix the title with a type such as
  `[bug]`.
- State the background, the work, and what must be true to close it.
- Split large work into children with `--parent`. Use `--blocked-by` only when
  the order matters.
- File a separate issue for an unrelated problem found along the way. Link it
  with `--related` and say in the body where it was found.
- Do not defer a problem that blocks the current goal. Ask the user before
  narrowing the agreed scope.

If asked only to record something, stop after recording it.

## Claim

Run `kata claim REF --if-unowned`, then record the branch with
`kata meta set REF work.branch BRANCH`.

Do not use `--ttl` for work that will go through a PR. A timed claim can expire
during review, and the issue then looks available. To make an existing timed
claim permanent, run `kata edit REF --owner ACTOR`.

If the issue already has an owner, check its comments and `work.*` before
continuing. Agents often share one actor name, so seeing your own name does not
prove that the work is yours. Ask the user if it is still unclear.

## Record

Before your first commit, find out whether the repository runs
[automatic commit reviews](#check-automatic-commit-reviews).

Comment when you learn something a later session needs: findings and their
evidence, decisions, checks and their results, and changes made in review.

- Make each comment understandable on its own. Do not narrate routine steps.
- Separate verified facts from guesses.
- Mark decisions made by the user as such, with the date. The author name does
  not show whether a person or an agent wrote a comment.
- Do not rely on a temporary path alone. Include the URL, commit, command, or
  result.
- For private sources, record only a link and the conclusion.

### Long text

Write long text to a temporary file and pass it with `--body-file`, which
`create`, `comment`, and `edit` accept:

```bash
kata comment REF --body-file /path/to/comment.md
```

Kata's own guide uses heredocs. Some agent sandboxes only let `kata` reach its
daemon when it runs as a single plain command, so a heredoc, a pipe, or `&&`
can make it fail. If the sandbox still blocks the daemon, follow the
environment's approval process. For any other error, find the cause before
retrying.

## Check automatic commit reviews

If the repository reviews each commit automatically, keep the full SHA of every
commit you make, including fixes. Check the project's instructions and Git
hooks to find out. A `.roborev.toml` file suggests that it uses roborev.

When you commit, run `git commit` as a single plain command, with a long
message in a file (`git commit -F FILE`). In some agent sandboxes, `&&`, a pipe,
or a heredoc keeps the commit hook from reaching the review daemon. Read the
commit output for a message that the review was not queued.

Look through your available skills for one that handles the review tool, such
as `triage-roborev-review` for roborev, and follow it. If there is none, use
the tool directly. For roborev, run `roborev job wait --all SHA` for each
commit and read the output: a missing job or a job error exits with the same
code as a failed review.

Without such a skill, queue a missing roborev review yourself only if the commit
output says that an error kept it from being queued, and a wait that reached the
daemon found no job for that SHA. Run `roborev review SHA` once, outside the
sandbox if necessary, then wait for the result. Do not queue a commit that
roborev skipped on purpose. If queueing fails, treat the result as unavailable.

You may push or open a PR while reviews are running. Before you report the work
as complete, close the issue, hand it off, or end the session, get every result
and handle each finding. If a result is unavailable or a finding is unresolved,
leave the issue open and record the commits, what you checked, and what remains.

## Open a pull request

Opening a PR does not finish the issue. Keep it open and owned, and run:

```bash
kata meta set REF work.pr_url URL
kata meta set REF work.pr_state open
kata label add REF needs-review
```

Before replacing an existing URL, clear the old state with
`kata meta unset REF work.pr_state`. If you stop while the PR is open, also set
`work.attention` to `needs-human` and say what remains in `work.attention_msg`.

Kata does not detect merges. When you return to the issue, check the PR itself
and set `work.pr_state` to `open`, `merged`, or `closed` (closed without
merging).

## Close

| Work | Close when |
| --- | --- |
| Has a PR | You have verified that the change was merged into the default branch |
| Has no PR | The user has seen the result and agreed to close it |
| Small child issue you delegated, no PR | You have checked the result against its closing conditions |

For a stacked PR, merging into the branch below it is not enough.

Before closing, [check automatic commit reviews](#check-automatic-commit-reviews).

```bash
kata meta set REF work.pr_state merged
kata close REF --done --message "Fixed duplicate submissions; the regression test passes." --pr URL
```

- Replace the example message with what changed and how it was verified. Kata
  rejects messages that are too short. Closing removes `needs-review`.
- Without a PR, give `--commit SHA` or `--test "COMMAND"` as evidence.
- For work that will not be done, use `--wontfix`, `--duplicate-of REF`, or
  `--superseded-by REF`, and say who decided and why.
- "Skip it" or "not relevant" from the user is not permission to close.
- After closing the last child, check whether its parent can be closed too.

## Pause or hand off

[Check automatic commit reviews](#check-automatic-commit-reviews), and leave
the issue open. Comment with the current state, the decisions made, the
next step, and what must be true to close it.

Keep the owner while a PR is open. Otherwise, if the work is stopping, confirm
with `kata status REF` that the assignment is yours, then release it:

```bash
kata unassign REF --expect-owner ACTOR
```

A plain `kata unassign` also removes another owner's assignment.

## Keep issue data private

- Do not mention issue IDs or the tracker in commits, code, branch names, PRs,
  or public issues.
- Before posting to an external service, show the user the exact text and get
  permission.
- Keep issue data out of repositories and external services.

## Delegate

By default, the delegating agent handles the issue, pushes, and PRs. Tell the
other agent not to change them, and verify its result before recording it.

If the user gives another agent responsibility for a piece of work, let that
agent find or create the issue, claim it, and keep it up to date. Do not update
the issue while that agent is responsible for it. Agree on who handles any push
or PR, and verify the result before relying on it. Being responsible for the
work does not by itself authorize anyone to push, open or merge a PR, or close
the issue.
