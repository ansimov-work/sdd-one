---
status: Accepted
owner: "ansimov-work"
reviewers: ["Tech Lead"]
updated_at: "2026-12-28"
feature_size: "S"
ticket: "roadmap step 3 — refactor flow"
---

# 0002 — Let each skill supply re-run rows and the late check rule

- **Status:** Accepted
- **Date:** 2026-12-28
- **Deciders:** ansimov-work (owner), design session

## Context

`refactor` uses `skills/_shared/run-rules.md`, as `task` and `fix` do (US-08). Two shared rules are wrong for
it. A test added late must fail on the start commit, but a behaviour check must pass there (spec R3). A changed
test unticks the build step, but a changed behaviour check unticks pin (R7). The shared file already has a
table of points that each skill fills in.

## Decision drivers

- AC-20: each rule is written once, and `task` and `fix` behave as before.
- Spec §3: the shared rules may gain a point that a skill fills in.
- The rules are followed by a model. Two texts that contradict each other are easily followed wrongly.
- The spike flow may need the same rules next.

## Considered options

1. **Two more points in the shared table** — «own re-run rows» and «late check», filled in by all three skills.
2. **Overrides in `refactor`** — the shared file stays, and the rules of `refactor` list which shared rules do not apply.

## Decision outcome

**Chosen:** Option 1.

| New point | `task` and `fix` | `refactor` |
|---|---|---|
| Own re-run rows, read after the row of the hash lines | none | a behaviour check that differs from its content at pin, apart from listed reference edits, unticks pin and everything after it |
| Late check: what a check added when the code exists must show on `base` | it fails there | a goal check fails there; a behaviour check passes there and is then proved |

The values of `task` and `fix` are the rules they follow today, so their runs do not change. With option 2 the
shared file would state a rule that one of its three users must ignore.

## Consequences

**Positive**
- The shared text stays true for every skill that uses it.
- The validator can check that every skill fills in every point.

**Negative**
- The shared file and the rules of two working skills change, so the `task-*` and `bug-*` evals must run again.

**Neutral**
- The name check in the shared file also covers `spec-docs/refactors/`.

## Links

- Spec: [[../spec.md]] US-08, R3, R7, AC-10, AC-20
- SAD: [[../sad.md]] §4, §5
- Earlier decision this one extends: bug-flow ADR 0001, move the run rules to a shared contract
