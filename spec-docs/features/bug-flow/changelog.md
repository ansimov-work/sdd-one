# Changelog — bug-flow

## bug-flow — one command takes a bug from report to reviewed commit (0.3.0)

**What:** `fix` is now the whole bug flow in one session: reproduce → diagnose → red → fix → review → verify → ship. The cause has to be proven, an independent review always runs before anything is committed, and the original failure is repeated on the fixed code. It works with or without a linked feature, and a stopped run continues from its bug record.

**Why:** a bug got less checking than a small task: the review was only a recommendation, nothing repeated the original failure, and a stopped run started over ([spec](spec.md) §1–§2). The rules `fix` shares with `task` are now written once ([ADR-0001](adr/0001-move-the-run-rules-to-a-shared-contract.md)), and a bug has its own record template ([ADR-0002](adr/0002-give-the-bug-record-its-own-template.md)).

**How to use:** `/sdd-one:fix the order total loses the cents`, or choose type bug in `/sdd-one:start`. To continue a stopped fix, run `/sdd-one:fix <short-name>`. When nothing ever promised the expected behaviour, or the fix needs a redesign, the run stops and points to the feature flow.

**Operational notes:**
- Migration: none. New bug records are `bug.md` in the work folder or `spec-docs/bugs/<short-name>.md`. Old records in `_fixes/` stay where they are and are still searched for recurrences. `/sdd-one:fix` also finishes a bug work that began under the old rules.
- Changed behaviour: `fix` commits only after the review passed and the failure is gone. The `bug` flow no longer has a separate `review` stage.
- Feature flag / config: no new settings.
- Cost: a small bug took 1.7–6.3M tokens from report to commit in the test runs, cached re-reads included. There is no lighter variant.
- Hosts without sub-agents: the run stops before the review and continues in a fresh session.
- Rollback: install the previous version. Bug records are plain files and can stay, but the old `fix` does not continue them.

**Acceptance criteria delivered:** AC-01 to AC-17, with AC-15b and AC-15c ([spec §5](spec.md#5-acceptance-criteria)). Evidence: [headless evals](../../../evals/results/2026-12-24-bug-flow.md), [operator runs](../../../evals/results/2026-12-25-bug-flow-operator.md), [review](_review/review-2026-12-25.md).
