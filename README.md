# zy-skills

Personal agent skills. One directory per skill under `skills/`, each with a `SKILL.md`.

## Install

With the [skills CLI](https://skills.sh):

```sh
npx skills add zheyuan-wr/skills
```

Pick one skill and install it globally without prompts:

```sh
npx skills add zheyuan-wr/skills --skill explain-changes -g -y
```

List what the repo offers without installing:

```sh
npx skills add zheyuan-wr/skills -l
```

## Skills

- **explain-changes** — explain every change on a branch to someone still learning, and flag any change that costs more than it should.
- **dry-guard** — check any change against logic that already exists in the codebase or on related branches, reuse or promote it to shared code, and raise behavioral differences for the user to decide.
- **audit-tests** — prune tests that cannot catch a regression, and find user flows the e2e suite misses for a feature or branch.
- **verify-business-logic** — check claims about system behavior against evidence traced through the code, and audit a branch for business rules and calculations it changes or breaks, with the user impact and the decision the team must make.
- **sync-pr-base** — bring a PR branch's base up to date down its whole PR ancestry, merge it in without losing the branch's own decisions, then push.
- **merge-pr-chain** — bring a set of open PRs up to date one at a time, each in its own herdr workspace and agent, optionally retiring an integration branch into main first, then approve them for human review. Uses sync-pr-base.
- **agent-roles** — turn a thread into a standing role for the current project: `spawner` files Jira tickets from review notes and launches a worktree thread per ticket; `pr-fixer` keeps those threads' branches and PRs current as siblings merge. Uses sync-pr-base.
