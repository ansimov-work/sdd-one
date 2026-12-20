---
id: T1
title: "Write the flow catalogue skills/_shared/flows.md"
layer: "domain"
deps: []
blocks: ["T2", "T5", "T6", "T8", "T9", "T10", "T11", "T12"]
acs: ["AC-02", "AC-06", "AC-09"]
files_hint: ["skills/_shared/flows.md"]
owner: "ansimov-work"
estimate: "M"
context_budget: "M"
status: "done"
step: "—"
---

# T1 — Write the flow catalogue skills/_shared/flows.md

## Place in the sequence

- **Blocked by:** — · **Blocks:** T2 — work.md entry, T5 — classify rules, T6 — start dialogue, T8–T11 — flow-aware stages, T12 — README + CI check · **Wave:** 1 (single source every other task reads).
- **Lane:** own lane.

## Why (user story)

> **As a** developer
> **I want** to be told when the task, refactor or spike flow isn't available yet and be offered the nearest available flow
> **So that** I'm never left at a dead end
>
> — `spec.md §4, US-05, verbatim` · full text: [spec.md](../spec.md)

This task writes the one catalogue that says which work types exist, which flows are available, which flow is nearest, and what each flow's stages, phases, first and last stage are.

## Inlined context

> **Chosen:** Option 1. `flows.md` lists, per work type: the one-liner, the availability mark, the flow
> it follows (or its nearest flow and the recommended route), the ordered stages with optional ones
> marked, the phases (e.g. "Spec: specify, clarify"), the first stage and the terminal stage. The CI
> validator compares the README's work-type table with it.
>
> — `adr/0008-keep-one-flow-catalogue-in-shared-flows.md, Decision outcome, verbatim` · full text: [ADR-0008](../adr/0008-keep-one-flow-catalogue-in-shared-flows.md)

> | Work lifecycle | `active` → (`paused` when `start` begins another work) → `finished` when the flow's terminal stage records; a one-step flow (spike → `interview`, epic → `roadmap`) finishes on that step's record and its handoff no longer refers to the work | `flows.md`, AC-09 |
>
> — `sad.md §8, Work lifecycle row, verbatim` · full text: [sad.md](../sad.md)

> Every existing skill that can be a step of a flow becomes flow-aware in a *read + record* sense — these 18: `interview` (the spike fallback), `roadmap`, `survey`, `scaffold`, `specify`, `clarify`, `ux-flows`, `design`, `sequences`, `data-model`, `api`, `screens`, `tasks`, `plan-tests`, `implement`, `review`, `ship`, `fix`; the five ad-hoc utilities (`config`, `classify-size`, `glossary`, `decide-adr`, `design-system`) stay unchanged and record nothing of their own.
>
> — `spec.md §1, Committed approach, abridged` · full text: [spec.md](../spec.md)

> **Hard rule:** - The work log has no gaps when a stage is skipped (spec AC-23).
>
> — `adr/0008-keep-one-flow-catalogue-in-shared-flows.md, Decision drivers, verbatim` · full text: [ADR-0008](../adr/0008-keep-one-flow-catalogue-in-shared-flows.md)

Task note (not a quote): skip records and the terminal rule are computed from this file's stage order, so stage order and optional stages must agree with `skills/_shared/handoff.md` §Canonical sequence and `skills/_shared/size-matrix.md` §The N/A conditions.

**Fallback:** insufficient or contradicted by the code → read the named file in full
([spec.md](../spec.md) · [sad.md](../sad.md) · [data-model.md](../data-model.md) ·
[cli.md](../contracts/cli.md) · [adr/](../adr/)) and follow it. Do not guess.

## Data delta

No DB changes. `flows.md` is a plugin file, not a work file; its flow names are the allowed values of `work-plan.md` `flow` (`data-model.md §Entities, WORK_PLAN.flow`).

## API contract

```
1. epic — <one-liner>
2. feature — <one-liner>
3. bug — <one-liner>
4. new-project — <one-liner>
5. task — <one-liner> (not yet available — offers the feature flow)
6. refactor — <one-liner> (not yet available — offers the feature flow)
7. spike — <one-liner> (not yet available — offers interview)
```

- Availability mark: no suffix = available; `(not yet available — offers <nearest>)` otherwise.
- README table columns: `# | Work type | What it is for | Availability`, the last cell `available` or the same `not yet available — offers <nearest>` text.

| Flow followed | First command after a saved plan | When nothing is saved (§1.3) |
|---|---|---|
| epic | `/sdd-one:roadmap` | same |
| feature (feature, task, refactor) | `/sdd-one:specify <short-name>` | same |
| bug | `/sdd-one:fix <linked_feature>`, or `/sdd-one:fix` when `none` | the same, followed by the description (masked when non-interactive) |
| new-project | `/sdd-one:survey` | same |
| interview (spike) | `/sdd-one:interview <short-name>` | same |

— `contracts/cli.md §4.1 + §4.2, menu + first command by flow, abridged` · full text: [cli.md](../contracts/cli.md)

## Acceptance criteria

### AC-02 — happy path

> **Given** a developer runs `start` with no description
> **When** `start` begins
> **Then** it asks what the developer is working on and shows all seven work types, each with its one-liner, marking the ones not available yet
>
> — `spec.md §5, AC-02, verbatim` · full text: [spec.md](../spec.md)

### AC-06 — happy path

> **Given** a work type has been chosen
> **When** `start` presents the plan
> **Then** the developer sees, in plain language, the work type, the expected phases one line each — a phase is a named group of the flow's stages (for example "Spec: specify, clarify"), the same whichever route the flow later confirms — marked as expected, because each stage's own handoff decides skips, and the first command in the invocation form of the developer's host
>
> — `spec.md §5, AC-06, verbatim` · full text: [spec.md](../spec.md)

### AC-09 — domain invariant

> **Given** the task, refactor and spike flows are not available yet
> **When** the developer chooses task or refactor
> **Then** `start` says that flow is not available yet and offers the feature flow with the quick route recommended (not promised — the feature flow confirms its own route); for spike it offers the interview instead; if the developer accepts, the work plan keeps the chosen work type (task, refactor or spike) and records the flow actually followed (the feature flow, or the interview fallback — a one-step flow); if the developer declines, nothing is saved — a work plan only ever points to a flow that exists. A one-step flow ends once its step's entry is written: the work log marks the work as finished, the step's handoff passes no work identity on, and whatever it suggests next runs outside this work (direct use, or a new `start`)
>
> — `spec.md §5, AC-09, verbatim` · full text: [spec.md](../spec.md)

## Checklist

- [ ] Create `skills/_shared/flows.md` with the reference-only banner used by the other `_shared/` files (not a skill, no `SKILL.md`).
- [ ] Work-type table: the seven rows in cli.md §4.1 order and numbering, columns `# | Work type | What it is for | Availability` (the exact README columns T12 will compare), plus flow followed and, for task/refactor/spike, the nearest flow and recommended route (`quick` for the feature flow).
- [ ] One section per available flow (epic, feature, bug, new-project) and the interview fallback: ordered stages with optional ones marked (from `size-matrix.md` N/A table), phases one line each, first stage, first command (cli.md §4.2), terminal stage.
- [ ] A stage → flows index listing which of the 18 skills are stages of which flow (read by matching in `work.md`, T2); state that the five utilities are in no flow.
- [ ] Run `python3 scripts/validate_plugin.py` — green.

## Edge cases

| Case | Behaviour |
|---|---|
| Bug flow's terminal stage is not fixed upstream (SAD §8 names only spike → `interview` and epic → `roadmap` as one-step flows) | Derive it from `handoff.md` §Canonical sequence (`fix` is a utility handoff with an optional `review`); state the choice in the PR and flag it to the owner, do not invent a new stage |
| New-project flow: `scaffold` hands off to `specify <slug>` | The catalogue marks `scaffold` terminal unless the owner says otherwise; the follow-on `specify` is a new work (via `start`) |
| A stage belongs to more than one flow (`review` after `fix`, `implement` in feature flow) | The index lists every flow the stage belongs to; matching uses the plan's `flow` |
| Phase text longer than one line | Not allowed — plans must stay ≤ 10 lines (spec §6) |

## Definition of Done

- [ ] `skills/_shared/flows.md` lists all seven work types with one-liner, availability mark, flow/nearest flow, and every available flow's stages, phases, first + terminal stage.
- [ ] The menu rows and the first-command table match cli.md §4.1/§4.2 character for character in format.
- [ ] `python3 scripts/validate_plugin.py` passes.
- [ ] every Hard Rule inlined above still holds
