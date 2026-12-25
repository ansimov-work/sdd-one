---
id: T5
title: "Add the rules for bug works that started before the new flow"
layer: "domain"
deps: ["T4", "T7"]
blocks: ["T9", "T10"]
acs: ["AC-15", "AC-15b"]
files_hint: ["skills/fix/references/bug-rules.md"]
owner: "ansimov-work"
estimate: "S"
context_budget: "M"
status: "done"
step: "COMMIT"
---

# T5 — Add the rules for bug works that started before the new flow

## Place in the sequence

- **Blocked by:** T4 — Write bug-rules.md with everything that differs from the shared run rules, T7 — Make fix the only stage of the bug flow in flows.md, work.md and start · **Blocks:** T9 — Rewrite skills/fix/SKILL.md as the seven-step bug flow, T10 — Write the bug eval scenarios and the operator script.
- **Wave:** 5, after the delta file exists (T4) and `work.md` says how an open review closes (T7).
- **Lane:** `skills/fix/references/bug-rules.md` with T4, serialized.

## Why (user story)

> As a developer, I want:
>
> - **US-04:** a stopped run to continue where it stopped, so that no diagnosis is repeated and nothing changed goes unreviewed;
>
> — `spec.md §4, US-04, verbatim` · full text: [spec.md](../spec.md)

This task lets a bug work that waits for its old review finish with one command.

## Inlined context

> When the active bug work already has a `fix` record but is not finished, `/sdd-one:fix` creates the bug record from the old fix record and its commits, continues at review and closes the work. Findings of an open review are carried into the bug record, and the `PASS` in the bug record closes that review. The log record is then a `repeat`, as `work.md` already requires for a stage that finished before. If such a run is interrupted after its commits, the next one does only the missing log record.
>
> — `spec.md §4.1 R9, verbatim` · full text: [spec.md](../spec.md)

> The sign to use is a `done` bug record in a work that is not finished.
>
> — `sad.md §6, Flagged for the next stages, verbatim` · full text: [sad.md](../sad.md)

> When that record lacks something, such as the exact reproduction steps, `bug-rules.md` has to say which step the run starts from.
>
> — `sad.md §6, Flagged for the next stages, verbatim` · full text: [sad.md](../sad.md)

> **Hard rule:** **Moving or rewriting existing fix records.** They stay where they are and are only read.
>
> — `spec.md §3, verbatim` · full text: [spec.md](../spec.md)

**Owner decision (2026-12-24, closes OQ-5 of `contracts/api-sync-report.md`):** the run starts at the first step whose content is missing in the old fix record. No exact steps: reproduce. No proven cause: diagnose. No quoted failing line and no named check: red. The old fix stays in place; the failure is shown on the start commit in a temporary worktree. Only what is missing is repeated, then the run goes on at the next unticked step.

**Fallback:** a slice is not enough, or the repository contradicts it → read the named file in full ([spec.md](../spec.md) · [sad.md](../sad.md) · [cli.md](../contracts/cli.md) · [adr/](../adr/)) and follow it. Do not guess.

## Data delta

No DB changes.

## API contract

> | Bug record in the work folder | Result |
> |---|---|
> | none | built from the old fix record and its commits, ticked up to `fix`. Findings of an open review are carried over as open and fixed first. Continues at `review` |
> | `open` | continues by §3.2 |
> | `done` | only the missing log record is added |
>
> — `contracts/cli.md §6, Works from the old rules, verbatim` · full text: [cli.md](../contracts/cli.md)

## Acceptance criteria

### AC-15 — cross-context

> **Given** an active bug work that already has a fix record from the earlier rules and still waits for a review
> **When** the developer runs the fix command
> **Then** the run continues at review over the earlier fix, and finishes the work when the review passes and the reproduction no longer fails
>
> — `spec.md §5, AC-15, verbatim` · full text: [spec.md](../spec.md)

### AC-15b — domain invariant

> **Given** an active bug work from the earlier rules whose last review asked for changes
> **When** the developer runs the fix command and the new review passes
> **Then** the earlier findings appear in the bug record as settled, the open review counts as closed, and the work is finished
>
> — `spec.md §5, AC-15b, verbatim` · full text: [spec.md](../spec.md)

## Checklist

- [x] Named check: `grep -n 'old rules' skills/fix/references/bug-rules.md` finds nothing before and the section after.
- [x] Write how such a work is recognised, and the three rows for its bug record — `skills/fix/references/bug-rules.md`.
- [x] Say where each part of the bug record comes from: symptom, root cause and pinning test of the old fix record, `commit` from its frontmatter, the start commit as the parent of the first commit with its `SDD-Fix` trailer, the files from those commits.
- [x] Write the owner decision above as a table: what is missing → the first step of the run.
- [x] Write how findings of the last `CHANGES REQUESTED` are carried over as open, fixed first and marked as settled after the `PASS`.

## Edge cases

| Case | Behaviour |
|---|---|
| the old record has a cause, but nothing that proves it | diagnose is not ticked; the run proves the cause on the start commit |
| the commits of the old fix cannot be found | there is no start commit to review against: the run stops and names what is missing |
| the settled feature was `none`, so the old record was never saved to a fixed place | nothing to build from: the run starts at reproduce with the description from the plan |
| the run was interrupted after its commits | the bug record is `done` and the work is not finished: only the log record is added |

## Definition of Done

- [x] every row of the contract table and every case of the owner decision has a rule
- [x] `python3 scripts/validate_plugin.py` passes
- [x] the scenario `bug-old-work-open-review` (T10, run in T12) is named as the test of this section
- [x] every hard rule quoted above still holds

## Evidence

- **Red:** `grep -n 'old rules' skills/fix/references/bug-rules.md` found nothing. Now it finds the section and the link to it from «Which bug record».
- **Validator:** `python3 scripts/validate_plugin.py` passes (510 checks). All 27 links and anchors of the file resolve.
- **Git recipe:** tried in a throwaway repository: the trailer search finds the old commit, its parent is the start commit, and a temporary worktree there shows the state before the fix.
- **Test of this section:** the headless scenario `bug-old-work-open-review`, written in T10 and run in T12.
- **Walk-through** (by reading):

| Criterion | Produced by |
|---|---|
| AC-15 | the bug record is built from the old record and commits, what it lacks is done on the start commit, and the run continues at review; the `repeat` record finishes the work |
| AC-15b | «Findings of an open review»: Round 0 holds every old finding, ticked when the new review passes; the `PASS` closes the open review |

- **Settled here:** the sources of the start commit also include the commits named in the work log, since a rebase or a missing old record hides the trailer; findings that the old review deferred or dismissed keep that decision; triage and the spec patch of the old record are not decided again; «same mistake elsewhere» is written as not searched.
