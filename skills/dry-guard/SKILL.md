---
name: dry-guard
description: Check every planned change against logic that already exists in the codebase, its feature branch, or sibling work branches, reuse it, and promote privately held copies into shared code. Use before writing or changing any logic (feature, fix, refactor, test helper), or when the user mentions DRY, reuse, duplication, or "we already did this".
---

# DRY guard

Before writing logic, find where the codebase already does the same thing. Reuse it, promote it to shared code, or ask the user about the difference. Finish the search before writing any new logic.

## 1. Search for existing logic

For each piece of logic the change needs, search by:

- The domain nouns and verbs of the logic, plus the glossary in `CONTEXT.md` if one exists.
- Its shape: the same calculation, conditional, data transform, query, or UI pattern under other names.
- The code next to the change: sibling files, modules for the same entity, the repo's shared packages and utils.

Then check the branches around the current one in this repo. Run `scripts/related-branches.sh` from the repo root. It lists every local branch with commits not in main, whether HEAD already contains it, and the files it changed. Look at two kinds:

- **Feature branch.** The parent branch that work branches are cut from and merge back into. HEAD contains it, so its logic is in the codebase but may sit in files this change doesn't touch.
- **Sibling work branches.** Other branches cut from the same feature branch or from main for related tickets. Their logic is not in HEAD yet, and it is the most likely place for a second copy of what you're about to write.

Read the diffs of branches that touch the same area with `git diff $(git merge-base main <branch>) <branch> -- <path>`. A squash-merged branch also shows as not in HEAD, so check whether its content already exists before you treat it as missing.

The step is done when every piece of planned logic either points to existing code or lists the searches that found nothing.

## 2. Classify each match

| Match | Action |
| --- | --- |
| Shared and does exactly what you need | Import it. |
| Private copy (unexported, inline in a component, local to another feature's file) | Promote it. Move it to where the repo keeps shared code for that layer, export it, switch the original caller to it, then use it. |
| Same intent, different behavior (other inputs, edge cases, constants, output shape) | Stop and report it. Go to step 3. |
| Lives only on a branch not in HEAD | Report it. Go to step 3. |

Promoting keeps behavior identical for the original caller. If the new use needs a variation, that is a difference, so report it instead of adding a parameter on your own.

Leave trivial logic alone. A one-liner a reader understands at a glance is not duplication worth removing, and it does not need to match how other files spell it. Write it the simplest, most readable way and move on. Don't rewrite it into another form, extract it into a helper, or report it as a difference. For example, in a Jenkins or shell script, use `$(seq 10)` instead of `1 2 3 4 5 6 7 8 9 10` or a counting loop, even if another file lists the numbers out.

## 3. Report differences before writing

Give the user one entry per difference:

- Where the existing logic lives (`path:line`, plus the branch if it's not in HEAD).
- What the proposed change needs.
- The exact behavioral difference, with a concrete input where the outputs diverge.
- Options, with your recommendation first. Typical options are to unify on the existing behavior, unify on the new behavior and update the old caller, parameterize the shared version, or keep them separate because the domains differ.

For logic that lives only on another branch, the options are usually to rebase or merge that branch first, to extract the shared piece on a common parent branch, or to copy it now and dedupe after both land.

Wait for the user's choice on each reported difference. Write the parts with no open differences.

## 4. Close out

In the final reply, list what you reused, what you promoted (old location, new location), and what the user chose to keep separate.
