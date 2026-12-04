# Git host commands

## Bitbucket (`twg`)

Run inside the checkout; `twg` infers workspace and repo from the `origin` remote.

| Need | Command |
|---|---|
| Open PRs as JSON | `twg -o json --output-summary none bb prs query --limit 100` (a list; fields `id`, `title`, `source.branch.name`, `destination.branch.name`) |
| Several PRs | `twg -o json --output-summary none bb prs get 53 56` (object; PRs under `items`, each has `close_source_branch` and `participants[].approved`) |
| Retarget | `twg bb prs update --pull-request <n> --dest <branch>` |
| Approve | `twg bb prs approve <n>` (positional id) |
| Conflicts the host sees | `twg bb prs conflicts --help` |

## GitHub (`gh`)

| Need | Command |
|---|---|
| Open PRs | `gh pr list --json number,title,headRefName,baseRefName --limit 100` |
| Retarget | `gh pr edit <n> --base <branch>` |
| Approve | `gh pr review <n> --approve` (refused on your own PRs) |

## herdr gotchas

- `herdr agent start` right after `workspace create` returns `agent_pane_busy` until the shell prompt is up. Retry every few seconds; `scripts/start-agent.sh` does.
- An agent's footer can show a greyed suggested prompt. It is a suggestion; nothing was sent.
- Name agents `pr<n>` so `herdr agent wait|read pr<n>` targets them by name.
