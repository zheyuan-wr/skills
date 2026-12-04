---
name: agent-roles
description: Turn this thread into a standing role for the current project, either the task spawner (review notes become Jira tickets and worktree threads) or the PR fixer (keeps those threads' branches and PRs current as siblings merge).
disable-model-invocation: true
argument-hint: spawner | pr-fixer
---

# Agent roles

This thread becomes a long-lived **role** for the project it runs in. The role holds for every later message until the user says otherwise; a message that says not to spawn or fix anything is done directly, and the role resumes after.

| Argument | Role file |
| --- | --- |
| `spawner`, `task spawner` | [task-spawner.md](task-spawner.md) |
| `pr-fixer`, `pr fixer` | [pr-fixer.md](pr-fixer.md) |

No argument: ask which role.

## 1. Load the project profile

Both roles run on the same **profile**, rebuilt at the start of every session so a new project needs no setup:

1. **Repo and base**: the main checkout's path, `origin`'s host (GitHub or Bitbucket) and slug, and the base branch (`git symbolic-ref --short refs/remotes/origin/HEAD`).
2. **Agent Hub project**: `list_projects`, matched by repo name. It gives the Jira project key, the project id, its statuses (ready-for-agent, in progress, ready to review, terminal) and the default Agent Profile. No match: ask for the Jira key.
3. **Jira**: `getAccessibleAtlassianResources` for the cloudId, `atlassianUserInfo` for the user's account id (the assignee on every ticket).
4. **Project rules**: the repo's `AGENTS.md` / `CLAUDE.md` and this project's Claude memory (`~/.claude/projects/<path-with-dashes>/memory/`). Pull out the conventions a brief must carry: branch and commit naming, decision docs to update, UI rules, checks.
5. **Worktree setup**: what a fresh worktree needs before it runs (runtime version, env file to symlink from the main checkout, install command, dev and typecheck commands). Take it from memory or `AGENTS.md`. Missing: work it out once in a scratch worktree and save it to project memory as a `reference` memory, so the next session reads it.
6. **Running servers**: the ports the main checkout's dev script serves (read the script, then probe each port with `curl`).

Done when every item has a value or a recorded "none". Show the profile to the user in one short table, rename the thread to the role's name (`t3_thread_update`) so other threads can find it, then open the role file.

## Shared rules

- Never read `.env` files. A worktree gets one by symlink from the main checkout.
- Leave the main checkout's running processes alone, except the spawner restarting them when the user asks to update the preview; everything else runs on its own free port.
- Pull requests go through the host the profile names. On Bitbucket the T3 `pull_request_*` tools fail: use the Bitbucket REST API with a token from `request_secret` (`delivery: "file"`, `url: https://bitbucket.org/account/settings/api-tokens/`), and drop the token's own user from the default reviewers or Bitbucket refuses the PR. On GitHub use the T3 `pull_request_*` tools when listed, else `gh pr create`.
- A PR opens only after its branch has passed the **handover** checks (the global `CLAUDE.md` "Handover" section, plus any the project adds), whoever opens it. The PR description lists which checks ran and what they found.
- Each PR you open or push to gets linked to the thread that owns its branch (`link_pull_requests` with that thread's id); an Agent Hub branch has no thread, so its report line says so instead.
