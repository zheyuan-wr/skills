# Coverage pass

Find the user flows a feature or branch changed that no e2e test protects, and propose tests that drive the real app the way a user does.

## Steps

1. **Scope the change.** List every user-visible behavior the feature or branch adds or changes: screens, controls, panels, empty and fallback states, live updates. Read the diff against the main branch and the components it touches. Done when each behavior is one line naming what a user does and what they see.
2. **Inventory existing e2e coverage.** Find the e2e tests that reach those screens. Search the e2e directory for the visible labels, routes, and action names from step 1. For each test, write its flow as user steps followed by the outcomes it checks. Done when every e2e test touching the scope is summarized. Zero tests is a valid finding.
3. **Check the branch against existing tests.** Trace each existing test's selectors and assertions through the changed code: accessible names, roles, counts, element nesting. Report each test the branch likely breaks, with the selector, the changed code, and the value the test would now see. Label each finding as inferred from the code or confirmed by a run.
4. **Map gaps.** Match each behavior from step 1 to a test from step 2, a proposed test, or a skip with its reason. A valid skip names the existing test that already exercises the same shared code path.
5. **Check data feasibility.** For each proposed test, confirm the seed data, fixtures, and test-only endpoints can produce its scenario. Name the dataset that can produce it when the default one cannot. Look for server behavior the test does not control, such as random generation, background ticks, or timers. Where it exists, write the assertions against stable ids instead of counts.
6. **Propose tests.** Write each test as setup, the user's actions, and the observable outcomes. Order them by how real the use case is: the flow the feature exists for first, then multi-user and live-update flows, then fallbacks. Cheap layout guards come last, such as bounding-box overlap or a panel not resizing its container. Put fixing any broken existing test ahead of all new tests.
7. **Recommend.** Give the order you would build them in, the infrastructure each needs (a new seed endpoint, another country's data, a second browser context), and how to run the suite. Write the tests only after the user asks.

## Completion criterion

Every behavior from step 1 maps to an existing test, a proposed test with a feasible data path, or a named skip. Every existing test that touches the scope has a verdict: still passes, or likely broken with evidence.

## Test shape

- Drive the app through roles and accessible names. When a selector needs DOM structure, explain why in a short comment.
- Assert what the user sees: visible text, an element's pressed or selected state, a panel opening or closing, a row appearing.
- Follow the repo's e2e conventions for seeding, day or clock advancement, and cleanup. Its e2e `README` or `AGENTS.md` usually states them.
