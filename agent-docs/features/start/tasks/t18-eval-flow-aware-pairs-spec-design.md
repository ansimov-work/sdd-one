---
id: T18
title: "Add inside-work + direct-use eval pairs for the eight spec/design stages"
layer: "tests"
deps: ["T8", "T14"]
blocks: ["T20"]
acs: ["AC-14", "AC-17", "AC-20"]
files_hint: ["evals/scenarios/flow-aware-specify/", "evals/scenarios/flow-aware-clarify/", "evals/scenarios/flow-aware-ux-flows/", "evals/scenarios/flow-aware-design/", "evals/scenarios/flow-aware-sequences/", "evals/scenarios/flow-aware-data-model/", "evals/scenarios/flow-aware-api/", "evals/scenarios/flow-aware-screens/"]
owner: "ansimov-work"
estimate: "L"
context_budget: "S"
status: "todo"
step: ""
---

# T18 — Add flow-aware eval pairs for the spec/design stages

## Place in the sequence

- **Blocked by:** T8 — spec/design stages wired, T14 — fixtures + overlay · **Blocks:** T20 — end-to-end + guards · **Wave:** 5 (parallel with T16, T17, T19).
- **Lane:** own lane (one new scenario dir per skill).

## Why (user story)

> **As a** plugin maintainer
> **I want** every flow-aware skill covered by eval checks
> **So that** read/record regressions are caught before release
>
> — `spec.md §4, US-12, verbatim` · full text: [spec.md](../spec.md)

This task adds, for each of `specify`, `clarify`, `ux-flows`, `design`, `sequences`, `data-model`, `api`, `screens`, one run inside a work and one direct-use run.

## Inlined context

> **How verify:** the full eval suite before release, unchanged pre-existing scenarios; each flow-aware skill's direct-use scenario asserts no file under `agent-docs/work/` changed; transcripts with and without a work plan compared for question count (spec §6).
>
> — `sad.md §10, QG-1, abridged` · full text: [sad.md](../sad.md)

> **How verify:** per-skill flow-aware eval scenarios assert the record and the committed-prefix property
>
> — `sad.md §10, QG-2, abridged` · full text: [sad.md](../sad.md)

**Fallback:** insufficient or contradicted by the code → read the named file in full
([spec.md](../spec.md) · [sad.md](../sad.md) · [data-model.md](../data-model.md) ·
[cli.md](../contracts/cli.md) · [adr/](../adr/)) and follow it. Do not guess.

## Data delta

No DB changes. Rubrics assert the cli.md §6.3 record layout (heading = metadata, `seq` = last + 1, `commits` = the stage's document commits) and the trailing commit `<stage>: <NNN>__<short-name> work-log`.

## API contract

Internal — no API surface.

## Acceptance criteria

### AC-14 — cross-context

> **Given** a stage of a flow with a work plan finishes
> **When** the stage prints its handoff
> **Then** the work log gains one entry for that stage — a short summary of what it did, the files it created or changed, its commits, its decisions or open items, and a next step that repeats the handoff's next step word for word, including any skip alternative it offers (a stage the handoff skips automatically is recorded as skipped, with the reason, in this stage's own entry) — and the log's running summary and current point of work are brought up to date
>
> — `spec.md §5, AC-14, verbatim` · full text: [spec.md](../spec.md)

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

## Checklist

- [ ] Per skill, `evals/scenarios/flow-aware-<skill>/`: `base` = active feature work positioned so `<skill>` is the next step; prompt runs the skill headless (`--depth=easy`); rubric: exactly one new record for that stage, `next_step` equals the printed *Run next*, status rewritten, trailing commit present, no other work touched.
- [ ] Per skill, a direct-use variant (same dir, second prompt, or `-direct` dir): no pointer in the fixture; rubric: no file under `agent-docs/work/` created or changed, handoff unchanged.
- [ ] `specify` inside-work rubric also checks AC-13 (description taken from the plan, not re-asked).
- [ ] Re-run the pre-existing scenarios of these skills (`specify-happy-path`, `design-*`, `api-*`, `clarify-*`, `ux-flows-*`) — all PASS unchanged.

## Edge cases

| Case | Behaviour |
|---|---|
| Route `quick` auto-skips the next optional stage | Rubric expects the `skipped` (`route-auto-skip`) record before the stage's own |
| Skill run with a slug other than the plan's `feature` | Direct use, no output — include once (e.g. in `design`) |
| Headless run of a stage whose protocol asks questions | Pin `--depth=easy` and state headless framing, as existing scenarios do |

## Definition of Done

- [ ] 8 skills × (inside-work + direct-use) scenarios PASS; pre-existing scenarios of these skills PASS unchanged.
- [ ] every Hard Rule inlined above still holds
