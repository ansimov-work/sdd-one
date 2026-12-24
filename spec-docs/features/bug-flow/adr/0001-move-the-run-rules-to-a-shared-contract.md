---
status: Accepted
owner: "ansimov-work"
reviewers: ["Tech Lead"]
updated_at: "2026-12-24"
feature_size: "S"
ticket: "roadmap step 8 — bug flow"
---

# 0001 — Move the run rules to a shared contract with a small delta per skill

- **Status:** Accepted
- **Date:** 2026-12-24
- **Deciders:** ansimov-work (owner), design session

## Context

`fix` takes over the `task` rules for names, masking, the file list, content hashes, re-runs, findings
and stops (spec R2, R6). Today these rules are in `skills/task/references/run-rules.md`, mixed with rules
that only `task` needs. AC-16 requires each rule to be written once and used by both skills, so the place
has to be settled before either skill changes.

## Decision drivers

- AC-16 and US-07: one text for each rule, so the two flows cannot drift apart.
- Spec §6: 0 regressions in the `task-*` evals.
- Repo convention: shared contracts live once in `skills/_shared/`, and each skill keeps a delta (SAD §2).
- The refactor and spike flows on the roadmap may need the same rules.

## Considered options

1. **Move to `skills/_shared/run-rules.md`** — the common rules move there, and `task` and `fix` each keep a file with only their differences.
2. **Keep them in `skills/task/references/run-rules.md`** — `fix` links to that file, as it already links into `implement`, and lists its differences.

## Decision outcome

**Chosen:** Option 1. `skills/_shared/run-rules.md` holds the common rules and names what a skill must
supply: the record paths, the step names, the hash lines, the exit list, what a failed verification does,
and additions to the reviewer prompt. The differences go to `skills/task/references/task-rules.md` and
`skills/fix/references/bug-rules.md`, and `skills/task/references/run-rules.md` is removed. A file owned by
`task` would otherwise control `fix`, and an edit made for one could break the other without notice.

## Consequences

**Positive**
- AC-16 can be checked: the headings of the common rules may appear in one file only.
- A third short flow adds a delta, not a copy.

**Negative**
- Every link in the working `task` skill and one in `tool-adapters.md` changes, so the `task-*` evals must run again.
- A run reads two rule files instead of one.

**Neutral**
- The files ship to every host without an installer change, because `skills/_shared/` is already copied.

## Links

- Spec: [[../spec.md]] US-07, R2, R6, AC-16
- SAD: [[../sad.md]] §4, §5
- Related ADR: [[0002-give-the-bug-record-its-own-template]]
