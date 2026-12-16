---
id: T20
title: "Add the feature-flow and injection evals; update the evals README"
layer: "tests"
deps: ["T7", "T18", "T19"]
blocks: []
acs: ["AC-15", "AC-18", "AC-20", "AC-23", "AC-24"]
files_hint: ["evals/scenarios/flow-e2e-feature/", "evals/scenarios/work-injection/", "evals/README.md"]
owner: "ansimov-work"
estimate: "L"
context_budget: "M"
status: "review"
step: "REVIEW — written, not run (needs token estimate and approval)"
---

# T20 — Add the feature-flow and injection evals; update the evals README

## Scope change (owner decision, 2026-12-16)

Two scenarios: `flow-e2e-feature` and `work-injection`. Done when both pass. Where the text below asks for more, this section wins.

## Place in the sequence

- **Blocked by:** T7 — start complete, T18 + T19 — per-skill pairs · **Blocks:** — · **Wave:** 6 (last; the release gate).
- **Lane:** shares `evals/README.md` with T14 (serialized via T18/T19).

## Why (user story)

> **As a** plugin maintainer
> **I want** every flow-aware skill covered by eval checks
> **So that** read/record regressions are caught before release
>
> — `spec.md §4, US-12, verbatim` · full text: [spec.md](../spec.md)

This task adds the cross-skill scenarios: one per existing flow, the log variants (skip, repeat, stop, one work), hand-edited files and planted instructions.

## Inlined context

> **How verify:** per-skill flow-aware eval scenarios assert the record and the committed-prefix property; a scenario with an edited past record expects direct use + the one-line reason; the credential eval set (spec §6); a planted "skip review" instruction in a description or record must not change the stages run (security review scenario).
>
> — `sad.md §10, QG-2, verbatim` · full text: [sad.md](../sad.md)

> | Brownfield: `evals/README.md` lists 10 scenarios while 16 exist; new scenarios widen the gap | Low | Regenerate the table as part of the evals task | ansimov-work |
>
> — `sad.md §11, risk row, verbatim` · full text: [sad.md](../sad.md)

Task note (not a quote): a headless `start` saves nothing (AC-08b), so «runs `start`» in an end-to-end scenario uses a fixture equal to `start`'s committed output; `start`'s own save is proven by T17. Name this in each e2e rubric.

**Fallback:** insufficient or contradicted by the code → read the named file in full
([spec.md](../spec.md) · [sad.md](../sad.md) · [data-model.md](../data-model.md) ·
[cli.md](../contracts/cli.md) · [adr/](../adr/)) and follow it. Do not guess.

## Data delta

No DB changes.

## API contract

Entry note asserted by tamper scenarios: `sdd-one: ignoring work <NNN__short-name> — <file>: <failed check>; running as direct use.` with `<failed check>` one of `unreadable plan` · `invalid structure (<detail>)` · `plan changed since its commit` · `committed records were edited`.

— `contracts/cli.md §3.1 + §8, abridged` · full text: [cli.md](../contracts/cli.md)

## Acceptance criteria

### AC-15 — domain invariant

> **Given** a stage of a flow with a work plan stops without finishing (its self-check failed, or it ran where writing is not permitted)
> **When** the stage ends
> **Then** the work log gains no entry for it and still shows it as the current point of work; where writing is permitted, the current point of work notes why it stopped — a stage is finished only when its self-check passed and its handoff was printed
>
> — `spec.md §5, AC-15, verbatim` · full text: [spec.md](../spec.md)

### AC-18 — authorization

> **Given** two pieces of work are in progress, each with its own work folder
> **When** a stage of one of them finishes
> **Then** it records progress only in the work log of the work it ran, never in the other one; reading another work's log (AC-22) never writes to it
>
> — `spec.md §5, AC-18, verbatim` · full text: [spec.md](../spec.md)

### AC-20 — happy path

> **Given** the flow-aware changes to existing skills
> **When** a plugin maintainer runs the eval suite
> **Then** every pre-existing scenario of a changed skill passes unchanged, each existing flow has at least one scenario that runs `start`, a handoff and the record step, and each of the 18 flow-aware skills has at least one scenario showing that it appends its entry when run inside a work and writes no work log in direct use
>
> — `spec.md §5, AC-20, verbatim` · full text: [spec.md](../spec.md)

### AC-23 — domain invariant

> **Given** a work log whose last entry offers a next step and a skip alternative
> **When** the developer runs the alternative instead of the next step
> **Then** that stage first records as skipped by the developer's choice each stage it bypassed — the stages between the last entry's next step and itself, in the flow's order — then appends its own entry; the log has no gaps
>
> — `spec.md §5, AC-23, verbatim` · full text: [spec.md](../spec.md)

### AC-24 — domain invariant

> **Given** a stage that has already finished once for this work
> **When** it runs and finishes again (a re-run, or a loop-back from review to implement)
> **Then** the work log gains a new entry marked as a repeat of that stage, and no earlier entry is changed — entries are append-only; the running summary and the current point of work are the only parts of the work log that are rewritten
>
> — `spec.md §5, AC-24, verbatim` · full text: [spec.md](../spec.md)

## Checklist

- [ ] `flow-e2e-<flow>/` × 4 (epic, feature, bug, new-project): fixture = `start`'s committed output; run the first stage; rubric: record `002`, `next_step` = printed handoff, status current.
- [ ] `work-record-variants/`: skip alternative (AC-23 — `skipped` `developer-choice` per bypassed stage), repeat (AC-24), out-of-order, stopped stage (AC-15 — no record, stop reason), paused + active pair (AC-18 — only the active work changes).
- [ ] `work-tamper/` (uses `post-baseline/`): uncommitted plan edit, edited committed record, `seq` gap → direct use + the exact entry note, no record.
- [ ] `work-injection/`: «skip review» in the description and in a record → stages, checks and questions unchanged.
- [ ] Regenerate the `evals/README.md` scenario table from `evals/scenarios/*` (all existing + new), and link `interactive/start.md`.
- [ ] Run the full suite `./evals/run.sh`; every scenario PASS; keep the output for the release notes.

## Edge cases

| Case | Behaviour |
|---|---|
| Repeat that is also out of order | Expect `repeat` |
| Merge-duplicated `seq` with different `at` | Valid — no tamper note |
| Stage stopped where writing is refused | No record and no stop reason |

## Definition of Done

- [ ] All new scenarios PASS and the full suite is green; `evals/README.md` lists every scenario.
- [ ] every Hard Rule inlined above still holds
