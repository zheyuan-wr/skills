---
name: audit-tests
description: Audit tests in two passes, pruning tests that cannot catch a regression and finding user flows the e2e suite misses. Use when the user asks to clean up or prune tests, whether a PR's tests earn their place, what the current e2e tests cover, or what else to test for a feature or branch.
---

# Audit tests

A test earns its place when it fails on a real bug a user would notice. Both passes apply that bar from opposite sides: the prune pass removes tests that cannot fail that way, and the coverage pass finds user flows no test protects.

## Pick the pass

- **Prune pass.** The request is about removing, cleaning up, or judging existing tests. Read [`prune.md`](prune.md).
- **Coverage pass.** The request asks what the e2e tests cover, what else to test, or which tests a feature or branch needs. Read [`coverage.md`](coverage.md).
- **Both.** A request to review a PR's or a branch's tests runs the prune pass first, then the coverage pass. Each reported gap then points at the tests that survived.

The audit is done when the chosen pass's completion criterion holds.
