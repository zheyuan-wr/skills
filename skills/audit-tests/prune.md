# Prune pass

Remove tests that cannot catch a regression, and keep every test that can.

## The three useless categories

1. **Tests the framework, not the code.** Asserts something the language, a library, or a UI framework already guarantees (array push works, Zod's `.max()` fires, a component renders without crashing).
2. **Tautological.** The expected value is derived from the same code path under test, so it cannot fail even if the app is broken (importing the implementation's own constant and asserting it equals itself; echoing a mock's canned return value back at itself).
3. **Over-mocked / brittle.** Tests internal getters, setters, or wiring with no behavioral consequence, and breaks on harmless refactors without ever validating a real input→output scenario.

## Carve-outs — do not flag these

- Mocking a **boundary** (an external library, the network, a filesystem) to isolate and exercise **real custom logic** is correct test hygiene, not over-mocking. Over-mocking is when the mock replaces the assertion itself (e.g. asserting a mock was called with the exact args you configured it to receive).
- A test that looks brittle (strict reference/structural equality) but is explicitly pinned to a named business or authorization rule is not useless — it's the only thing standing between "the rule exists in code" and "the rule is wired up." Keep it.
- A test with few assertions in a thin file is not automatically scaffolding — check whether it pins a documented design decision (an ADR, a code comment explaining *why*) before flagging it.

## Useful tests (never remove)

- Validates a domain rule, calculation, or edge case (dedup, state-machine transitions, money math, authorization branching).
- Would fail if real functionality broke.
- Asserts output/behavior, not implementation details — survives a rename or internal refactor.

## Mechanical smell filters

Reading every file cold and judging by eye is slow and tends to under-flag — a grep pass surfaces the easy, high-confidence wins first so the per-file read focuses judgment where it's actually needed. Run these before the full read, and hand every match to the audit pass as a must-review item, labeled with the category it's suspected of:

- **Category 1 (framework).** `toMatchSnapshot(`, `toMatchInlineSnapshot(` — a snapshot asserts "whatever the code currently outputs," not an intended behavior; nearly always a category-1 flag unless the snapshot is of a tiny, hand-reviewed value. Also grep test names for `renders without crashing`, `should render`, `smoke test` paired with a single `toBeInTheDocument()`/`toBeTruthy()` assertion.
- **Category 2 (tautological).** Grep the test file's imports against its assertions: if the "expected" side of an `expect(...)` is built by calling the same function/constant the test imported from the module under test (not a hardcoded literal), the test can't fail independently of the implementation. Also flag `.mock.calls[0][0]` (or similar) asserted to equal the literal input the test itself passed in, with no transformation in between.
- **Category 3 (over-mocked).** Grep for `it(`/`test(` blocks whose *only* assertions are `toHaveBeenCalled`, `toHaveBeenCalledWith`, or `toHaveBeenCalledTimes` — i.e. nothing asserts a return value, DOM state, or output. That's a wiring check with no behavioral consequence unless the call itself *is* the user-visible side effect (e.g. asserting a webhook or email provider was invoked with the right payload, where "it was called correctly" is the whole feature).

These patterns are fast ways to *find* the three categories, not a fourth category — a grep hit still has to be confirmed against the source before it counts as a real candidate.

## Workflow

1. **Inventory.** List every test file in scope. For a large repo, split by package/directory and fan out one read-only subagent per split — each agent runs the smell filters above, then reads every test file *and* the source it exercises, and reports candidates with file, test name, line, category, and a one-line justification. Do not let an agent edit files during this pass.
2. **Check history for PR scaffolding.** `git log --diff-filter=A --name-only -- '*.test.*'` to see which tests were added alongside a narrow ticket. A surviving test from that commit is scaffolding only if it *also* fails one of the three categories above — "added for one PR" alone is not a reason to remove it.
3. **Personally verify before deleting anything.** Read a sample of the flagged files yourself, especially the ones with heavy mocking or thin assertions. Confirm the category genuinely applies by reading the source under test, not just the test.
4. **Name the regression it would miss.** For each surviving candidate, state the specific bug that would reach production undetected if this test were deleted. If another test in the suite would already catch that same bug, or if no such bug exists, that confirms removal. If you can name a real, uniquely-caught bug, the test is not useless regardless of which filter flagged it — pull it off the list.
5. **Delete, don't comment out.** Remove the `it(...)` block (and the `describe` if it's now empty, and now-unused imports/fixtures).
6. **Re-run the full suite** for every package touched to confirm no orphaned imports or now-broken sibling tests.
7. **Report** what was removed (file:line, category, one-line reason) and what was reviewed-but-kept and why, so the decision is auditable.

## Zero candidates is a valid outcome

If nothing in scope meets the bar, say so plainly with the evidence (files read, counts reviewed/flagged). Do not delete a test just because the request implies something should be found — a well-maintained suite can legitimately have nothing to prune, and removing a real regression test to produce a result is worse than an empty diff.
