# Drift audit

Compare the branch against the system it was cut from. **Drift** is any business rule, calculation, or invariant the base enforced that the branch changes, drops, or stops honoring, including in modules the diff never touches.

## 1. Pin the base

- Work branch: compare against its parent feature branch. Feature branch: compare against main. The dev names the base when they can.
- Otherwise run `../dry-guard/scripts/related-branches.sh` from the repo root if that skill is installed, or read `git log --oneline --decorate --graph -30` and the upstream (`git rev-parse --abbrev-ref @{u}`). If two bases are plausible, ask.
- The diff is `git diff <base>...HEAD`, commits `git log <base>..HEAD`. When the dev asks about the whole feature, also audit `<feature>` against main.
- Note sibling work branches that change the same files (`git diff $(git merge-base <base> <sibling>) <sibling> -- <path>`). Two branches changing one rule differently is a finding.

## 2. Inventory every hunk

Read every changed file; `git diff --stat <base>...HEAD` is the checklist. Classify each hunk as business logic or not. Business logic includes, and is not limited to:

- eligibility, permissions, approvals, limits, quotas, validation
- state transitions and lifecycle (what can move from which status to which)
- calculations: money, tax, discounts, rounding mode and precision, units, currency, proration
- dates: timezones, cutoffs, periods, inclusive versus exclusive bounds
- defaults, fallbacks, null handling
- query filters, sort order, pagination, dedup: what the user sees and in what order
- data mapping, serialization, field names, enum values, API and event contracts
- side effects: notifications, emails, ledger or audit writes, idempotency, retries

Mechanical-looking hunks get the same scrutiny: `>=` to `>`, reordered conditions, a changed default, a swapped sort key, a removed `?? 0`, an error turned into a silent return, a renamed serialized field.

## 3. State old versus new

For each logic hunk, read the base version (`git show <base>:<path>`) and write what it did and what it does now. Give one concrete input where the outputs diverge; for calculations, compute both numbers.

## 4. Map the blast radius

For every changed function, field, column, enum, event, endpoint, or response shape, grep every consumer: other modules, reports, exports, background jobs, data pipelines and processing packages, caches, clients, tests. For each, decide whether it still gets what it assumed. Check persisted data: rows written under the old rule read under the new one, and whether a migration or backfill covers the gap.

## 5. Check compliance

What the base relied on that the branch weakens: deleted or loosened test assertions, removed guards, validation moved behind a path that can skip it, constants or flags changed, error handling swallowed.

## 6. Judge user impact

Who hits it, during which business operation, and what they experience: a wrong number, a blocked or extra step, totals that disagree between screens, lost or corrupted data, a notification that fires twice or never, a state they cannot get out of.

Severity:
- **Critical**: money, data loss or corruption, permissions or security, legal or compliance, anything irreversible.
- **High**: a wrong result users act on, or a blocked workflow.
- **Medium**: friction, extra steps, inconsistent display.
- **Low**: visible but harmless.

Done when every changed file appears in a finding or in the no-business-logic list, and every changed symbol has its consumers listed.

## Report

Findings first, most severe first. One block each:

```
### [Severity] <rule that drifted>
- Base behavior: <what it did> (<path:line> on <base>)
- Branch behavior: <what it does> (<path:line>)
- Not complied: <the rule, invariant, or contract no longer honored>
- Diverging example: <input> → before <x>, after <y>
- Affected modules: <consumers, with path:line>
- User impact: <who, during what operation, what they experience>
- Team decision: <the question to settle, with options; cite the ticket or commit if it claims intent>
```

Flag a drift even when a commit or ticket says it is intended; note that source and keep it as a team decision.

Then:
- **No business logic**: changed files or hunks judged non-logic, one line each with why.
- **Checked, unchanged**: rules near the diff you verified still hold.
- **Sibling branch conflicts**: if any.
