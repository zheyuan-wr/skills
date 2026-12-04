---
name: sync-pr-base
description: Bring a PR branch's base up to date down its whole PR ancestry, merge it into the branch, resolve conflicts without losing the branch's own decisions, then push. Use before pushing to a branch that has an open PR, or when asked to update a PR, sync it with its base, or fix its merge conflicts.
---

# Sync a PR with its base

The branch's own work wins every tie it is entitled to win. The base side brings everything merged since, and the result keeps both.

## 1. Find the ancestry

1. Commit the branch's own work first, so the merge sits on top of what you are about to push.
2. `git fetch --prune origin`.
3. `scripts/pr-ancestry.sh [branch]` prints the branch, its PR's destination, that branch's PR destination, and so on up to the first branch with no open PR (the root, usually `main`). If the branch has no open PR, its base is the remote's default branch.

Work against `origin/<branch>` refs throughout. A local branch may be stale or checked out in another worktree.

## 2. Bring each ancestor up to date, root first

For each adjacent pair from the root down, until the current branch's direct base:

1. `git rev-list --count origin/<child>..origin/<parent>`. At 0 the child is current; move down.
2. Otherwise the ancestor PR is behind its own base. Merge it in a detached worktree (`git worktree add --detach <tmp> origin/<child>`), resolve with step 3's rules, run the checks, and push with `git push origin HEAD:refs/heads/<child>`. Remove the worktree after.
3. Push to an ancestor PR that someone else authored only after the user says so. Without that, stop and report which ancestor is behind.

Done when every pair prints 0. The current branch then merges one base that already holds every change above it, so one merge surfaces every conflict.

## 3. Merge and resolve

`git merge origin/<base>`, commit message per the repo's convention (e.g. `<JIRA-KEY> Merge <base> into <branch>`).

For each conflict:

- Both sides add entries (registries, lists, exports, imports, fixtures, switch cases, schema fields): take the union, in the file's existing order.
- The base renamed or moved something the branch uses: adopt the base's name and update the branch's callers.
- The two sides truly contradict: keep the branch's decision unless the base's change is a later decision recorded in the repo's docs. Still unclear: stop and ask.

Read the repo's `AGENTS.md` / `CLAUDE.md` before resolving; its decision docs settle contradictions.

## 4. Prove it

1. Install dependencies and run the repo's check and build commands. Fix only breakage the merge caused.
2. For each failure, check whether it also fails on `origin/<base>`. A failure the base already has is reported, not fixed.
3. Have a subagent review the merge with fresh context (`git diff HEAD^1 HEAD` and the conflicted files) for anything either side lost; resolve what it finds.

## 5. Push

`git push origin HEAD:refs/heads/<branch>`, never forced. Then reply with the per-file ledger: each conflicted hunk removed or changed, the side it came from (ours = branch, theirs = base), and why; the check results; and any ancestor you updated or found behind.
