# Changelog — task-flow

## task-flow — a small change gets its own one-session flow (0.2.0)

**What:** the new `task` skill takes one small, well-understood change from a one-page task record to a tested, independently reviewed commit in a single session. `start` now hands work of type task to it instead of offering the feature flow.

**Why:** even the shortest route of the feature flow runs six stages, too many for a small change ([spec](spec.md) §1–§2). The independent review is never skipped, and a stopped run continues from its record.

**How to use:** `/sdd-one:task show the order total with two decimals`, or choose type task in `/sdd-one:start`. To continue a stopped task, run `/sdd-one:task <short-name>`. When the change needs new user-facing behaviour, a schema change or a public contract change, the run stops and points to the feature flow.

**Operational notes:**
- Migration: none. A task work approved before this version follows the feature flow and stays valid there.
- Feature flag / config: no new settings. `task` uses the existing engine settings, but ignores `tdd: false`.
- Hosts without sub-agents: the run stops before the review and continues in a fresh session.
- Rollback: install the previous version. Task records in `spec-docs/tasks/` and `spec-docs/work/` are plain files and can stay.

**Acceptance criteria delivered:** AC-01 to AC-12 ([spec §5](spec.md#5-acceptance-criteria)). The [review record](_review/review-2026-12-23.md) lists which were exercised by an eval and which were checked by reading only.
