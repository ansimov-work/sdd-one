---
id: T19
title: "Add inside-work + direct-use eval pairs for the other ten stages (tasks, plan-tests, implement, review, ship, roadmap, survey, scaffold, interview, fix)"
layer: "tests"
deps: ["T9", "T10", "T11", "T14"]
blocks: ["T20"]
acs: ["AC-16", "AC-17", "AC-20", "AC-22"]
files_hint: ["evals/scenarios/flow-aware-tasks/", "evals/scenarios/flow-aware-plan-tests/", "evals/scenarios/flow-aware-implement/", "evals/scenarios/flow-aware-review/", "evals/scenarios/flow-aware-ship/", "evals/scenarios/flow-aware-roadmap/", "evals/scenarios/flow-aware-survey/", "evals/scenarios/flow-aware-scaffold/", "evals/scenarios/flow-aware-interview/", "evals/scenarios/flow-aware-fix/"]
owner: "ansimov-work"
estimate: "L"
context_budget: "M"
status: "todo"
step: ""
---

# T19 — Add flow-aware eval pairs for the other ten stages

## Place in the sequence

- **Blocked by:** T9, T10, T11 — the ten skills wired, T14 — fixtures + overlay · **Blocks:** T20 — end-to-end + guards · **Wave:** 5.
- **Lane:** own lane (one new scenario dir per skill).

## Why (user story)

> **As a** plugin maintainer
> **I want** every flow-aware skill covered by eval checks
> **So that** read/record regressions are caught before release
>
> — `spec.md §4, US-12, verbatim` · full text: [spec.md](../spec.md)

This task completes the per-skill pairs for the remaining ten skills, including the tracker owners, terminal stages and `fix`'s linked-feature read.

## Inlined context

> **How verify:** the full eval suite before release, unchanged pre-existing scenarios; each flow-aware skill's direct-use scenario asserts no file under `agent-docs/work/` changed; transcripts with and without a work plan compared for question count (spec §6).
>
> — `sad.md §10, QG-1, abridged` · full text: [sad.md](../sad.md)

> **Hard rule:** | Trackers | The work log never writes `agent-docs/roadmap.md`, `tasks.json` or `tasks/tracker.md`; their owning skills stay the only writers | AC-16 |
>
> — `sad.md §8, Trackers row, verbatim` · full text: [sad.md](../sad.md)

**Fallback:** insufficient or contradicted by the code → read the named file in full
([spec.md](../spec.md) · [sad.md](../sad.md) · [data-model.md](../data-model.md) ·
[cli.md](../contracts/cli.md) · [adr/](../adr/)) and follow it. Do not guess.

## Data delta

No DB changes. Terminal-stage rubrics (`ship`, `roadmap`, `interview`, `scaffold`/bug terminal per `flows.md`) assert status `finished`, no `next_step`, pointer emptied in the trailing commit.

## API contract

Internal — no API surface.

## Acceptance criteria

### AC-16 — domain invariant

> **Given** a flow whose stages keep their own trackers (the roadmap, the task list, the task tracker)
> **When** a stage records its progress
> **Then** only the work log changes through the record step, and each tracker is still written only by its owning skill — the work log is never a second writer
>
> — `spec.md §5, AC-16, verbatim` · full text: [spec.md](../spec.md)

### AC-17 — domain invariant

> **Given** no work plan exists for the work
> **When** a developer runs any existing skill directly
> **Then** the skill asks the same questions, writes the same files, writes no work log and prints the same handoff as it did before this feature — direct use is unchanged
>
> — `spec.md §5, AC-17, verbatim` · full text: [spec.md](../spec.md)

### AC-20 — happy path

> **Given** the flow-aware changes to existing skills
> **When** a plugin maintainer runs the eval suite
> **Then** every pre-existing scenario of a changed skill passes unchanged, each existing flow has at least one scenario that runs `start`, a handoff and the record step, and each of the 18 flow-aware skills has at least one scenario showing that it appends its entry when run inside a work and writes no work log in direct use
>
> — `spec.md §5, AC-20, verbatim` · full text: [spec.md](../spec.md)

### AC-22 — cross-context

> **Given** a bug with a work plan, linked to a feature whose work folder has a work log
> **When** the bug flow triages the bug
> **Then** it reads that feature's work log as context, names the log entries it relied on in its fix record, and writes only to the bug's own work log; when the linked feature has no work log, triage runs as today
>
> — `spec.md §5, AC-22, verbatim` · full text: [spec.md](../spec.md)

## Checklist

- [ ] Per skill, `evals/scenarios/flow-aware-<skill>/` with an inside-work and a direct-use run (same rubric shape as T18).
- [ ] `implement`/`tasks`/`roadmap`: rubric checks the tracker diff comes only from the skill's own write and the record step touched only `work-log.md` + `work-status.md`.
- [ ] `ship`, `roadmap`, `interview`: terminal assertions (status `finished`, pointer empty, handoff passes no work on).
- [ ] `fix`: `base` = bug work linked to `example-export`; rubric: feature's `work-log.md` unchanged, fix record cites `<NNN__short-name> #<seq>`, record only in the bug's log; a second run with no feature work → triage as today.
- [ ] Re-run the pre-existing scenarios of these skills (`tasks-*`, `roadmap-*`, `interview-*`, `specify-brief-reuse`) — all PASS unchanged.

## Edge cases

| Case | Behaviour |
|---|---|
| `interview` headless no-write mode | Writes no record — the inside-work run must use a mode where writing is allowed, or assert the AC-15 stop path instead |
| `implement` on a fixture without code | Keep the fixture's `tasks.json` to one trivial task |
| Bug linked feature's log fails ADR-0007 checks | Read as data only; covered in T20's tamper scenarios |

- [ ] Bug work: a `review` with `CHANGES REQUESTED` leaves the work `active` with next step `fix`; the following `fix` hands back to `review` (ADR-0008 amendment).

## Definition of Done

- [ ] 10 skills × (inside-work + direct-use) scenarios PASS; pre-existing scenarios of these skills PASS unchanged.
- [ ] every Hard Rule inlined above still holds
