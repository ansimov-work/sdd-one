---
status: Accepted
owner: "ansimov-work"
reviewers: ["Tech Lead"]
updated_at: "2026-12-28"
feature_size: "S"
ticket: "roadmap step 3 — refactor flow"
---

# 0003 — Tick each part as its own step under one record hash

- **Status:** Accepted
- **Date:** 2026-12-28
- **Deciders:** ansimov-work (owner), design session

## Context

A stopped refactor continues at the first part that is not done (AC-09), and passing checks do not show which
part that is. The record also has to notice when its goal or its checks were changed by hand. It is committed
to the developer's repository, so later versions must keep reading its form.

## Decision drivers

- AC-09: a run that stopped after the second of four parts goes on with the third and does not repeat pin.
- Spec R5: narrowing the goal in a late split unticks nothing.
- The shared rules read the Files, Steps and Review rounds sections of every record.
- A split task record already has one red and one build line per part.

## Considered options

1. **One step line per part, one hash line** — Steps holds `restructure 1 (<part>)`, `restructure 2 (<part>)` and so on; the hash line `record` covers the goal, the checks and the parts.
2. **One step line per part, two hash lines** — the checks and the goal are hashed apart, as the bug record does with its sections.

## Decision outcome

**Chosen:** Option 1. The form is known from split tasks, and the shared rules read it unchanged. A difference
in the `record` line unticks pin and everything after it. The run's own changes to these sections are not a
difference: when pin adds to the behaviour checks, or when the run narrows the goal, adds a check or makes a
listed reference edit in the command of a check, it stores new hashes and unticks nothing. An edited check is proved again on the new code (spec R4). A second hash
line would repeat less after a manual edit of the goal, but would cut pin into two halves for a rare case.

## Consequences

**Positive**
- The first unticked line in Steps is always the place to continue.
- A late check costs one proof, not all of them.

**Negative**
- A small manual edit of the goal repeats every proof, after the restructuring in a copy of the start commit.

**Neutral**
- `refactor` has its own template. The validator checks the three shared headings, as it does for the other two.

## Links

- Spec: [[../spec.md]] R1, R5, R7, AC-09, AC-10, AC-13b
- SAD: [[../sad.md]] §4, §5
- Related ADR: [[0001-keep-saved-content-as-git-objects]], [[0002-let-each-skill-supply-re-run-rows-and-the-late-check-rule]]
