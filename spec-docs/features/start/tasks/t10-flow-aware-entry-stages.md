---
id: T10
title: "Make roadmap, survey, scaffold and interview flow-aware (epic, new-project and spike first stages)"
layer: "wiring"
deps: ["T1", "T3"]
blocks: ["T19"]
acs: ["AC-09", "AC-13", "AC-16", "AC-17"]
files_hint: ["skills/roadmap/SKILL.md", "skills/survey/SKILL.md", "skills/scaffold/SKILL.md", "skills/interview/SKILL.md"]
owner: "ansimov-work"
estimate: "M"
context_budget: "M"
status: "done"
step: "—"
---

# T10 — Make roadmap, survey, scaffold and interview flow-aware

## Place in the sequence

- **Blocked by:** T1 — flow catalogue, T3 — work.md record half · **Blocks:** T19 — flow-aware eval pairs (other stages) · **Wave:** 4 (parallel with T8, T9, T11).
- **Lane:** own lane.
- **External prerequisite:** the `agent-docs/` move (ADR-0006).

## Why (user story)

> **As a** developer
> **I want** the first skill of the flow to reuse what the work plan already knows instead of asking again (later stages read the work plan only to find the work and its log)
> **So that** I describe my work once
>
> — `spec.md §4, US-08, verbatim` · full text: [spec.md](../spec.md)

These four skills start the epic (`roadmap`), new-project (`survey` → `scaffold`) and spike (`interview`) flows; `roadmap` and `interview` are one-step flows that finish the work.

## Inlined context

> | Work lifecycle | `active` → (`paused` when `start` begins another work) → `finished` when the flow's terminal stage records; a one-step flow (spike → `interview`, epic → `roadmap`) finishes on that step's record and its handoff no longer refers to the work | `flows.md`, AC-09 |
>
> **Hard rule:** | Trackers | The work log never writes `agent-docs/roadmap.md`, `tasks.json` or `tasks/tracker.md`; their owning skills stay the only writers | AC-16 |
>
> — `sad.md §8, Work lifecycle + Trackers rows, verbatim` · full text: [sad.md](../sad.md)

> - Skills take a positional `<slug>` plus `--key=value` flags (e.g. `--depth=easy|medium|hard`, `skills/clarify/SKILL.md:40`); `survey`, `roadmap` and `scaffold` take no slug.
>
> — `sad.md §2, Technical, verbatim` · full text: [sad.md](../sad.md)

**Fallback:** insufficient or contradicted by the code → read the named file in full
([spec.md](../spec.md) · [sad.md](../sad.md) · [data-model.md](../data-model.md) ·
[cli.md](../contracts/cli.md) · [adr/](../adr/)) and follow it. Do not guess.

## Data delta

No DB changes. `roadmap` and `interview` (one-step flows) and `scaffold` (new-project terminal per `flows.md`) set `work-status.md` `state: finished` and empty `work_in_progress` in their trailing commit.

## API contract

| Flow followed | First command after a saved plan |
|---|---|
| epic | `/sdd-one:roadmap` |
| new-project | `/sdd-one:survey` |
| interview (spike) | `/sdd-one:interview <short-name>` |

— `contracts/cli.md §4.2, first command by flow, abridged` · full text: [cli.md](../contracts/cli.md)

## Acceptance criteria

### AC-09 — domain invariant

> **Given** the task, refactor and spike flows are not available yet
> **When** the developer chooses task or refactor
> **Then** `start` says that flow is not available yet and offers the feature flow with the quick route recommended (not promised — the feature flow confirms its own route); for spike it offers the interview instead; if the developer accepts, the work plan keeps the chosen work type (task, refactor or spike) and records the flow actually followed (the feature flow, or the interview fallback — a one-step flow); if the developer declines, nothing is saved — a work plan only ever points to a flow that exists. A one-step flow ends once its step's entry is written: the work log marks the work as finished, the step's handoff passes no work identity on, and whatever it suggests next runs outside this work (direct use, or a new `start`)
>
> — `spec.md §5, AC-09, verbatim` · full text: [spec.md](../spec.md)

### AC-13 — cross-context

> **Given** a work plan with a description exists for the work
> **When** the first skill of the flow starts
> **Then** it uses the description from the work plan and asks the developer only for what the work plan does not already know
>
> — `spec.md §5, AC-13, verbatim` · full text: [spec.md](../spec.md)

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

## Checklist

- [ ] In each of the four `SKILL.md` files: entry pointer, pre-handoff pointer, one structural self-check item (same wording as T8).
- [ ] `roadmap`, `survey`, `interview`: as first stage, reuse the plan's description instead of asking for the idea again (AC-13); `roadmap` keeps writing `roadmap.md` itself (AC-16).
- [ ] `roadmap`, `interview`: one-step terminal — record without `next_step`, status `finished`, pointer emptied; the handoff's suggestion is direct use or a new `start`.
- [ ] `interview`: its no-write mode (plan mode, headless, outside git) writes no record and no stop reason (nothing writable).
- [ ] Run `python3 scripts/validate_plugin.py` — green (the settings create-step anchors in these skills stay intact).

## Edge cases

| Case | Behaviour |
|---|---|
| **Upstream gap:** `interview` takes a slug, but a spike plan has no `feature` (cli.md §6.2 `feature` iff `flow` = feature) while the first command is `/sdd-one:interview <short-name>` (cli.md §4.2) — the match rule (§3.1 step 3) cannot pass | Do **not** invent a rule. Raise to the owner before implementing (likely fix: match `interview` on the plan's short name, recorded in cli.md §3.1) |
| `survey` hands off to `roadmap` when a brief exists | Not a new-project stage — the `roadmap` run is direct use unless its own work is active |
| `scaffold` handoff → `specify <slug>` | New-project work finishes at `scaffold`; `specify` runs as direct use or via a new `start` |
| Epic child feature started from a roadmap step | New `start`; the child plan carries `parent` (ADR-0001) |

## Definition of Done

- [ ] The four skills carry the pointers + self-check item; first stages reuse the plan description; one-step flows finish the work and empty the pointer.
- [ ] The `interview` match gap is resolved by the owner (or recorded as blocked) before merge.
- [ ] `python3 scripts/validate_plugin.py` passes.
- [ ] every Hard Rule inlined above still holds
