---
name: merge-pr-chain
description: Bring a set of open PRs up to date with their base one at a time, each in its own herdr workspace and agent, optionally retiring an integration branch into main first, then approve them for human review.
disable-model-invocation: true
---

# Merge a PR chain

You orchestrate. Each PR's conflicts are resolved by its own agent in its own herdr workspace, strictly in order, so each one builds on the PR before it. You select, retarget, verify and approve. You never merge a PR.

Inputs from the user: a **pattern** that picks the PRs (e.g. "Web" in the title), the **base** (usually `main`), and optionally an **integration branch** to retire (e.g. `feature/event-landing-site`). Ask only for what the prompt leaves out.

Tools: the repo's git host CLI (for Bitbucket, `twg bb prs ...`; see [REFERENCE.md](REFERENCE.md)), `herdr`, and the scripts in `scripts/`. Load the `herdr` skill before the first herdr command. Keep prompts, ledgers and notes in the session scratchpad (`$S` below).

## 1. Select

1. `git fetch --prune origin` and list every open PR with id, source, destination and title.
2. Match each one against the pattern by title and branch name. Show the user two tables: matched (in order) and not matched, each with its PR id and branch. The order is the task number in the title (e.g. "Web 09"), else the Jira key number.
3. List remote branches that look like they match but have no open PR. They stay out of the chain; name them so the user can see it.

Done when the user has seen both tables. Continue unless the prompt asked you to wait for confirmation.

## 2. Retire the integration branch (only if asked)

1. `git rev-list --count origin/<integration>..origin/<base>`. At 0, the integration branch already contains the base: push it as a fast-forward with `git push origin <integration-sha>:refs/heads/<base>`. Otherwise run step 4 for a pseudo-PR that merges the base into the integration branch, then fast-forward.
2. Leave existing local worktrees and their unpushed commits alone. Report any you find.
3. Do step 3 (retarget) **before** deleting the branch. Bitbucket and GitHub close or decline open PRs whose destination branch disappears.
4. Then `git push origin --delete <integration>`.

## 3. Retarget

Chain mode (default): the first PR targets the base, and each later PR targets the previous PR's source branch. Flat mode, when the user asks: every PR targets the base, and the PRs can then run in parallel. Retarget every PR, then list them again and check each destination.

Write the chain to `$S/chain.tsv`: `pr<TAB>jira-key<TAB>source<TAB>destination`, in order.

## 4. Resolve, one PR at a time

For each row of `chain.tsv`, in order:

1. Create a fresh detached worktree: `git worktree add --detach ../<repo>-merge/PR<n> origin/<source>`. Detached means a branch checked out elsewhere is no obstacle, and someone's uncommitted work in an existing worktree is never touched.
2. Write `$S/prompt-<n>.md` from [PROMPT.md](PROMPT.md). Append the **carried notes**: setup facts and known base failures that earlier agents reported (Node version, database state, port clashes, checks that already fail on the base).
3. `scripts/start-agent.sh <n> <label> <worktree> $S/prompt-<n>.md` creates the workspace, starts a Claude agent in auto mode and sends the prompt.
4. Run `sleep 20; herdr agent wait pr<n> --timeout 3600000` in the background and end the turn. The task notification wakes you; a scheduled wakeup is unnecessary.
5. When it settles, read the agent with `herdr agent read pr<n> --source recent-unwrapped --lines 80`. If it is `blocked` or asking a question, read it, answer it or ask the user.
6. `scripts/verify.sh <source> <destination>` must print `behind 0` and `NO_CONFLICT`, and `$S/ledger-<n>.md` must exist.
7. Approve the PR (`twg bb prs approve <n>`). Approve even when checks fail on failures the agent shows are unchanged from the base, and say so in the report. Do not approve if the merge caused a failure or the agent stopped on an unclear conflict; report it instead.
8. Tell the user in a few lines: pushed, approved, the check results, and anything a person must decide. Then start the next PR.

## 5. Report

One table: PR, task, destination, approved, check result. Then:

- Risks for whoever merges, especially a parent PR with `close_source_branch` set (merging it deletes the branch the next PR targets). Check it with the PR's JSON.
- Questions for a person and pre-existing gaps the agents found, kept apart from merge results.
- What is left running: herdr workspaces, worktrees, databases or containers an agent started, stale PR titles or descriptions.
- Where the ledgers are: `$S/ledger-<n>.md`.
