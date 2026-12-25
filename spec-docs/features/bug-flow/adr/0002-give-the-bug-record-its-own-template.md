---
status: Accepted
owner: "ansimov-work"
reviewers: ["Tech Lead"]
updated_at: "2026-12-24"
feature_size: "S"
ticket: "roadmap step 8 — bug flow"
---

# 0002 — Give the bug record its own template on the shared record skeleton

- **Status:** Accepted
- **Date:** 2026-12-24
- **Deciders:** ansimov-work (owner), design session

## Context

A bug run is continued from its record (US-04), and the record is committed to the developer's
repository. It shares the file list, the ticked steps and the review rounds with the task record, but it
also holds the reproduction, the proven cause and the triage result, and it is filled in over two steps
instead of one (spec R1, R2). Its form has to be settled before the shared rules can be written.

## Decision drivers

- AC-09: a run that stopped after diagnose continues at red without repeating the reproduction or the diagnosis.
- AC-10: a changed file brings back the checks, the review and the verification.
- Spec §6: 0 regressions in the `task-*` evals. Task records that are open today must keep working.
- Records stay in developers' repositories, so a later change of form means supporting old files.

## Considered options

1. **Own template with the shared skeleton** — `skills/fix/templates/bug.md` has its own sections and the same Files, Steps and Review rounds sections as the task record.
2. **One template for both** — the task template gains optional bug sections and a second list of steps.

## Decision outcome

**Chosen:** Option 1. The hash command in the shared rules takes the sections to hash from the skill:

- `task` keeps one line, `record`, over Goal, Criteria and How to verify. Its hashes stay the same.
- `fix` has three lines: `reproduction`, `diagnosis` and `check`. A difference unticks the step that owns the section (reproduce, diagnose, red) and everything after it.

Separate lines are needed because diagnose adds to the record after reproduce was ticked. With a single
line, a run that stopped during diagnose would look like a changed reproduction and start over.

## Consequences

**Positive**
- Each record shows only what its run needs.
- A changed diagnosis does not repeat a reproduction that is still valid.

**Negative**
- Two templates must keep the three shared sections in the same form. The plugin validator checks their headings.

**Neutral**
- Old fix records in `_fixes/` keep their form and are only read. Their template is removed.

## Links

- Spec: [[../spec.md]] R1, R2, AC-09, AC-10
- SAD: [[../sad.md]] §4, §5, §8
- Related ADR: [[0001-move-the-run-rules-to-a-shared-contract]]
