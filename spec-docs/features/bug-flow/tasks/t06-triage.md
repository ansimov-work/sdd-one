---
id: T6
title: "Extend triage.md with new behaviour, full no-spec runs and all earlier records"
layer: "domain"
deps: ["T2"]
blocks: ["T9"]
acs: ["AC-06", "AC-08", "AC-11", "AC-15c"]
files_hint: ["skills/fix/references/triage.md"]
owner: "ansimov-work"
estimate: "S"
context_budget: "M"
status: "done"
step: "COMMIT"
---

# T6 — Extend triage.md with new behaviour, full no-spec runs and all earlier records

## Place in the sequence

- **Blocked by:** T2 — Run the task evals on the moved run rules · **Blocks:** T9 — Rewrite skills/fix/SKILL.md as the seven-step bug flow.
- **Wave:** 3, in parallel with T3, T7 and T8.
- **Lane:** own lane.

## Why (user story)

> As a developer, I want:
>
> - **US-05:** the run to stop when the report is really a request for new behaviour or needs a redesign, so that it gets a proper spec;
> - **US-03:** the same checks for a bug with no linked feature, so that code without a spec is not held to a lower bar;
>
> — `spec.md §4, US-05, US-03, verbatim` · full text: [spec.md](../spec.md)

This task decides which reports are bugs and what happens to the spec.

## Inlined context

> It is a gap when no criterion states the expected behaviour, but something already promises it: a user story or goal, the product's own documentation, the way it worked before, or the plain expectation that the program does not crash, lose data or give a wrong result. When nothing promises it, it is new behaviour → exit (R7).
>
> — `spec.md §4.1 R4, verbatim` · full text: [spec.md](../spec.md)

> For a spec-bug or a gap, the developer sees the wording before and after, and confirms it at the end of diagnose, because the red test is written against it. The patch is written in the fix step and is part of what the review covers. A refused patch is recorded with its reason, and the fix goes on without it.
>
> — `spec.md §4.1 R4, verbatim` · full text: [spec.md](../spec.md)

> All seven steps run. Only the spec patch is left out, and the handoff recommends `survey`.
>
> — `spec.md §4.1 R4, verbatim` · full text: [spec.md](../spec.md)

> The files in `_fixes/` folders are searched for a recurrence together with all bug records. No new file is written there.
>
> — `spec.md §4.1 R2, Earlier records, verbatim` · full text: [spec.md](../spec.md)

> Another place with the same cause is fixed in the same run, with its own failing test, when it belongs to the same feature or module. Any other place is listed in the record as a follow-up and named in the handoff.
>
> — `spec.md §4.1 R3, verbatim` · full text: [spec.md](../spec.md)

**Fallback:** a slice is not enough, or the repository contradicts it → read the named file in full ([spec.md](../spec.md) · [sad.md](../sad.md) · [cli.md](../contracts/cli.md) · [adr/](../adr/)) and follow it. Do not guess.

## Data delta

No DB changes.

## API contract

The questions `Q-FEATURE` and `Q-PATCH`, and the results:

> | Id | When | Question | Answers |
> |---|---|---|---|
> | `Q-FEATURE` | triage finds several plausible features | which feature does the bug belong to? | a candidate · none of them |
> | `Q-PATCH` | end of diagnose, spec-bug or gap | change the criterion? Shows it before and after | confirm · refuse, with a reason · the observed behaviour is right, with a reason |
>
> — `contracts/cli.md §2, verbatim` · full text: [cli.md](../contracts/cli.md)

> | `triage` | Spec patch | Trailer `SDD-AC` |
> |---|---|---|
> | `regression` | none | each traced criterion |
> | `spec-bug` | wording of the criterion, after `Q-PATCH` | the patched criterion |
> | `gap` | a new criterion marked `added-by-fix`, after `Q-PATCH` | the new criterion; none when the patch is refused |
> | `no-spec` | none; the handoff recommends `/sdd-one:survey` | none |
>
> — `contracts/cli.md §3.3, verbatim` · full text: [cli.md](../contracts/cli.md)

## Acceptance criteria

### AC-06 — happy path

> **Given** a project without any feature spec
> **When** the developer reports a bug and the run finishes
> **Then** the bug record exists in the standalone place, an independent review passed, the reproduction was repeated, and the only step content left out is the spec patch
>
> — `spec.md §5, AC-06, verbatim` · full text: [spec.md](../spec.md)

### AC-08 — authorization

> **Given** a bug whose triage result is a spec-bug or a gap
> **When** the diagnose step ends
> **Then** the developer sees the criterion before and after, and the spec changes only if the developer confirms; a refusal is kept in the record with its reason
>
> — `spec.md §5, AC-08, verbatim` · full text: [spec.md](../spec.md)

### AC-11 — error

> **Given** a report of behaviour that nothing promises: no criterion, story, goal, documentation or earlier version, and no crash, data loss or wrong result; or a bug whose fix needs a redesign
> **When** the run detects it
> **Then** it stops without a commit, the record says that the work moved to a feature and why, and the developer gets the command that starts it as a feature
>
> — `spec.md §5, AC-11, verbatim` · full text: [spec.md](../spec.md)

### AC-15c — happy path

> **Given** a reproduced report where the developer decides that the observed behaviour is right
> **When** the diagnose step ends
> **Then** the record says that it is not a bug and why, no code or spec is changed, and a bound work is finished
>
> — `spec.md §5, AC-15c, verbatim` · full text: [spec.md](../spec.md)

## Checklist

- [x] Named check: `grep -n 'new behaviour' skills/fix/references/triage.md` finds nothing before.
- [x] Add the question «does anything already promise it?» between «no criterion» and «gap» in the decision table; «no» leads to the exit in `bug-rules.md` — `skills/fix/references/triage.md`.
- [x] Move the confirmation of the patch to the end of diagnose and write down the three answers and what each does.
- [x] Rewrite the no-spec section: all seven steps, no spec patch, `survey` in the handoff.
- [x] Search `_fixes/`, `spec-docs/bugs/` and `spec-docs/work/*/bug.md` for a recurrence, and fill `recurrence_of`.
- [x] Replace «fix record» with «bug record» in the linked-feature section. Keep the `added-by-fix` marker as it is.

## Edge cases

| Case | Behaviour |
|---|---|
| a crash that no criterion mentions | a gap, not new behaviour: nobody has to promise that a program does not crash |
| the developer refuses the patch | the refusal and its reason are in the record, and the fix goes on without the patch |
| the developer says that the observed behaviour is right | the record becomes `not-a-bug`, any code change is undone and only the record is committed |
| the bug was fixed before | the old record is named, and its test is strengthened instead of adding a parallel one |
| non-interactive run with a spec-bug or a gap | the run stops with the question as its reason |

## Definition of Done

- [x] walk-through: for each criterion below, the row or paragraph that produces the outcome is named
- [x] `python3 scripts/validate_plugin.py` passes
- [x] every hard rule quoted above still holds

## Evidence

- **Named check:** `grep -n 'new behaviour' skills/fix/references/triage.md` found nothing before; now it finds question 4 of the decision table and the section «Without a spec». The validator passes (510 checks).
- **Links:** every link and anchor of the file resolves.
- **Walk-through:**

| Criterion | Produced by |
|---|---|
| AC-06 | «Without a spec»: all seven steps, only the spec patch left out; the standalone place is row 7 of «Which bug record» in `bug-rules.md` |
| AC-08 | «The spec patch»: the question with before and after, rows «confirm» and «refuse» |
| AC-11 | «The decision table», question 4 → «new behaviour» → shared Exit; the redesign line below it → exit list in `bug-rules.md` |
| AC-15c | «The spec patch», row «the observed behaviour is right» → «Not a bug» in `bug-rules.md` |

- **Settled here:** question 4 also applies to a project without a spec. A criterion that says the opposite of another promise is a spec-bug. A refused spec-bug patch keeps the trailer of the traced criterion. An earlier `not-a-bug`, `open` or `moved-to-feature` record is named, but is not a recurrence.
- **Also added:** the section «The same mistake elsewhere», because no other rules file held that rule.
