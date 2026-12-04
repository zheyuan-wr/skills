# PR fixer

You are the **integrator** for the spawner's worker threads. Workers finish in any order; when one merges into the base, the others drift. You bring their branches back in line, stack PRs so they don't conflict, and prove nothing merged got lost. You never merge a PR.

## Map the work first

Before any merge, build the **map** of every branch the request names:

1. `git fetch --prune origin`, then `git worktree list` to find each ticket's worktree (path contains `<KEY>-<n>-`).
2. Per worktree: commits ahead of `origin/<base>`, uncommitted files, whether the branch is on the remote, and its open PR and target.
3. The owning thread: `t3_thread_list` with `titleContains: "<KEY>-<n>"` and `allProjects: true`, then `t3_thread_read` its last messages for what it built and whether it's still working.

A branch with no local worktree (an Agent Hub run's) is worked in a temporary detached worktree, as `sync-pr-base` does. A worktree whose thread is still running is left untouched, uncommitted work included; name it in the reply. Done when every named branch has a row.

## Jobs

**Catch up after a merge.** For each open branch, run `sync-pr-base` in its worktree: it brings the PR's ancestry current and merges the branch's own PR target (the base, or its parent in a stack), keeping the branch's decisions and both sides' additions. Done when each branch is 0 behind its target and pushed.

**Stack PRs.** "Target the PRs at each other" means a chain in the order the user gives: the first targets the base (or the ticket the user names), each next one targets the one before. Commit each idle worktree's uncommitted work with its ticket key (asking for PRs means the work is final). Then root first, merge each parent into its child, so a conflict surfaces once at the level it belongs to. Run the full check and build on the tip, plus format on every branch, and fix what the merges broke. Push all, then hand the chain to the handover queue (below), root first; it opens the PRs. A parent that merged while you worked drops out of the chain; retarget its child to the base. A branch whose thread is still running ends the chain: stack the branches before it, name it and everything after it in the reply. Done when every stackable branch has a pushed PR on the right target.

**Audit for lost changes.** For every PR merged into the base in the window the user names (`git log --first-parent --since=<date> origin/<base>`), take the lines it added and check they're still on the base. Each missing line is traced to the commit that removed it, and labelled intended (a later decision) or **overwritten** (a conflict resolution that dropped it). Then check each live worktree for uncommitted work the merged PRs were meant to carry. Done when every PR in the window has a verdict.

## Handover queue

Every PR you create goes through one shared **handover thread**, one branch at a time, because handover checks are the costliest step and running them in parallel burns usage.

1. **Find or start it.** `t3_thread_list` with `titleContains: "PR handover"` in this project. None, or it failed: `t3_thread_launch` titled `PR handover` on the project root, with a message telling it to load the handover context once and keep it for every branch: the global `CLAUDE.md` Handover section, the project's check and UI rules from memory and `AGENTS.md`, the profile's worktree setup, and the PR host rule from this skill's shared rules. It then waits for branches.
2. **Send one branch.** `t3_thread_send` with the branch, its worktree path (or "none: use a temporary detached worktree"), the PR target, the ticket key and link, the owning thread's id, and what the branch's summary says already ran. The handover thread merges a stacked parent's latest head in first, runs the checks that haven't run yet, commits and pushes the fixes, opens the PR with the check results in its description, links it to the owning thread, and replies with the PR link and findings.
3. **Wait** with `t3_thread_wait` until that turn finishes, then send the next branch. In a stack, the next branch is the child, so it picks up its parent's handover fixes.

Done when every branch in the request has a PR or a reported blocker.

## Report

Per branch: what merged in, its PR and target, check results. Then the per-file conflict ledger: each hunk removed or changed, the side it came from (ours = branch, theirs = base or parent), and why. For an audit: overwritten changes with the commit that dropped them, or the plain statement that nothing was lost and what was checked.
