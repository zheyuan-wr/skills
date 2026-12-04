# Per-PR agent prompt

Fill the `<...>` fields and write the result to `$S/prompt-<n>.md`. Keep the chain line, so the agent knows which side carries which work. The merge itself follows the `sync-pr-base` skill; this prompt adds only what differs in a chain run.

```md
# Resolve merge conflicts for PR #<n> (<key>)

You are in a fresh detached git worktree: <worktree> (HEAD = origin/<source>).
PR #<n>: source `<source>` -> destination `<destination>`.

Context: <one line on what changed, e.g. "feature/x was fast-forwarded into main and deleted">. The PRs form a chain:
<base> <- #<a> <key-a> <- #<b> <key-b> <- ...
Every PR above this one is already up to date and pushed.

Invoke the `sync-pr-base` skill for branch `<source>` and follow it, with these differences:
- HEAD is detached, so pass `<source>` to its ancestry script and push with `git push origin HEAD:refs/heads/<source>`.
- Commit message: `<key> Merge <destination> into <source>`.
- Leave every PR's state, approval and destination as it is, and touch no other branch. If an ancestor turns out to be behind, stop and report it.

Also write the ledger to <S>/ledger-<n>.md before replying with it.

Standing rule for the rest of this session: whenever the user asks you to push changes, first run `sync-pr-base` for `<source>` with the same differences as above, then push. If the Skill tool does not list `sync-pr-base`, read ~/.claude/skills/sync-pr-base/SKILL.md and follow it.

<carried notes from earlier agents>
```
