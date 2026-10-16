---
name: verify-business-logic
description: Check the developer's claims about system behavior against evidence traced through the code, and audit a branch for business rules, calculations, and invariants it changes or stops honoring. Use when asked whether the code really does X, to verify an assumption or expected feature behavior, or to check whether a branch's changes alter business logic or break other modules users depend on.
---

# Verify business logic

The dev's expectation is the **hypothesis**. The code is the **evidence**. Every verdict rests on a cited trace, never on names, comments, commit messages, or what the code probably does.

Two modes. One request can use both.

- **Claim check**: the dev states how the system behaves ("orders over $500 need manager approval"). Prove or disprove it. Steps below.
- **Drift audit**: the dev has a branch. Find every business rule the base system enforced that the branch changes, drops, or no longer honors, and what that does to users. Follow [DRIFT.md](DRIFT.md).

A change to business logic is a **team decision**. Report it with the evidence and the question the team must answer. Leave the code and the call to the dev: edit nothing unless asked, and never pick which behavior is correct.

## Claim check

1. **Make each claim testable.** Rewrite it as actor + input + state → expected outcome. Split compound claims. If a claim names nothing you can locate, ask which feature or screen it means.
2. **Trace from the user's entry point.** Start where a user triggers the behavior (route, handler, UI action, job, webhook) and follow the real call path to where the outcome is decided: guards, branches, calculations, writes, side effects. Behavior also lives in config, feature flags, env-driven constants, DB constraints, triggers, and defaults; read those too.
3. **Hunt the counter-evidence.** Find every other path that reaches the same data or outcome (admin tools, imports, batch jobs, APIs, retries) and check that each enforces the rule. Probe the edges: zero, negative, null, empty, boundaries, rounding, currency, timezone and date rollover, concurrent requests, partial failure.
4. **Weigh the tests.** A test proves exactly what it asserts. Run the relevant ones when cheap, and say whether they cover the claim or only something near it.
5. **Rule on it.** One verdict per claim:
   - **Holds**: every path enforces it.
   - **Holds with conditions**: true only under a flag, config, role, or input range. Name the condition.
   - **Fails**: give the concrete input, the expected outcome, and the actual outcome.
   - **Unverifiable from code**: depends on runtime config, data, or an external service. Name what would settle it.

Done when every claim has a verdict, each verdict cites a `path:line` chain from entry point to outcome, and every alternate path found in step 3 is accounted for.

## Report

Lead with the verdict table: claim, verdict, one-line reason. Then one section per claim with the trace as a numbered `path:line` chain and any edge-case findings. Mark inference as inference. Close with the open questions the team needs to answer, if any.
