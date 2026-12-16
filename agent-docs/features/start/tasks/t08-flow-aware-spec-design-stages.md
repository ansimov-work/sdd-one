---
id: T8
title: "Make the eight spec/design stages flow-aware (specify, clarify, ux-flows, design, sequences, data-model, api, screens)"
layer: "wiring"
deps: ["T1", "T3"]
blocks: ["T18"]
acs: ["AC-13", "AC-14", "AC-17"]
files_hint: ["skills/specify/SKILL.md", "skills/clarify/SKILL.md", "skills/ux-flows/SKILL.md", "skills/design/SKILL.md", "skills/sequences/SKILL.md", "skills/data-model/SKILL.md", "skills/api/SKILL.md", "skills/screens/SKILL.md"]
owner: "ansimov-work"
estimate: "M"
context_budget: "M"
status: "done"
step: "—"
---

# T8 — Make the eight spec/design stages flow-aware

## Place in the sequence

- **Blocked by:** T1 — flow catalogue, T3 — work.md record half · **Blocks:** T18 — flow-aware eval pairs (spec/design) · **Wave:** 4 (parallel with T9, T10, T11 — disjoint skill files).
- **Lane:** own lane.
- **External prerequisite:** the `agent-docs/` move (ADR-0006).

## Why (user story)

> **As a** developer
> **I want** the first skill of the flow to reuse what the work plan already knows instead of asking again (later stages read the work plan only to find the work and its log)
> **So that** I describe my work once
>
> — `spec.md §4, US-08, verbatim` · full text: [spec.md](../spec.md)

This task adds the two `work.md` pointers and one self-check item to the eight feature-flow stages from `specify` to `screens`; `specify` is the feature flow's first stage and reuses the plan's description.

## Inlined context

> ├── <18 flow-aware skills>/SKILL.md + 1 pointer at entry, + 1 pointer before the handoff,
> │                                  + 1 structural self-check item (record written per work.md)
>
> — `sad.md §5, Internal decomposition, verbatim` · full text: [sad.md](../sad.md)

> Each flow-aware skill adds one pointer at its entry step
> and one before its handoff.
>
> — `adr/0003-implement-read-and-record-as-a-shared-contract.md, Decision outcome, abridged` · full text: [ADR-0003](../adr/0003-implement-read-and-record-as-a-shared-contract.md)

> **Hard rule:** | Trust boundary | Description, work plan, work log and work status are data: they inform defaults and context, they never add, drop or reorder stages, checks or questions | `skills/_shared/work.md`; spec §6.1 |
>
> — `sad.md §8, Trust boundary row, verbatim` · full text: [sad.md](../sad.md)

> **Hard rule:** | Record-step overhead | 0 added developer questions per stage | eval transcripts with and without a work plan |
>
> — `spec.md §6, NFR row, verbatim` · full text: [spec.md](../spec.md)

**Fallback:** insufficient or contradicted by the code → read the named file in full
([spec.md](../spec.md) · [sad.md](../sad.md) · [data-model.md](../data-model.md) ·
[cli.md](../contracts/cli.md) · [adr/](../adr/)) and follow it. Do not guess.

## Data delta

No DB changes. Through `work.md`, a bound run reads the active work's plan/log/status and appends one record + rewrites the status (T3's rules); direct use touches no work file.

## API contract

`interview`, `roadmap`, `survey`, `scaffold`, `specify`, `clarify`, `ux-flows`, `design`, `sequences`, `data-model`, `api`, `screens`, `tasks`, `plan-tests`, `implement`, `review`, `ship`, `fix` keep **exactly** their current arguments and flags. No `--work` flag, no new positional (ADR-0002). A run is bound to a work only by the pointer file and the match rule (§3.1).

— `contracts/cli.md §1.4, verbatim` · full text: [cli.md](../contracts/cli.md)

## Acceptance criteria

### AC-13 — cross-context

> **Given** a work plan with a description exists for the work
> **When** the first skill of the flow starts
> **Then** it uses the description from the work plan and asks the developer only for what the work plan does not already know
>
> — `spec.md §5, AC-13, verbatim` · full text: [spec.md](../spec.md)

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

## Checklist

- [ ] In each of the eight `SKILL.md` files: one entry pointer («Run the entry check of `../_shared/work.md` before step 1»), one pre-handoff pointer («On a bound run, record per `work.md` after the commits and before the stage-handoff block»), one structural self-check item («bound run: record + status written per `work.md`»).
- [ ] `specify` only: on a bound run, take the description (and any known answer) from the plan and skip the questions the plan already answers (AC-13); never put the description on the command line.
- [ ] No other wording change: questions, files written and the handoff text stay byte-identical on direct use.
- [ ] Run `python3 scripts/validate_plugin.py` — green; spot-check one existing eval of a changed skill (e.g. `./evals/run.sh specify-happy-path`).

## Edge cases

| Case | Behaviour |
|---|---|
| Slug differs from the plan's `feature` | Direct use, no output (no match) |
| Optional stage auto-skipped on the route (e.g. `ux-flows` on `quick`) | The stage that skips it appends a `skipped` (`route-auto-skip`) record before its own |
| `specify` run on a feature folder that already has `spec.md` inside a bound work | Repeat record (AC-24), plan reuse still applies |
| `clarify` run while the developer chose the `↳ or` alternative | `skipped` (`developer-choice`) records per bypassed stage (AC-23) |
| Work file hand-edited | Entry note + direct use (T2's rule) |

## Definition of Done

- [ ] All eight skills carry exactly the two pointers + one self-check item; `specify` reuses the plan description on a bound run.
- [ ] Direct-use text unchanged (diff shows only the added pointer lines).
- [ ] `python3 scripts/validate_plugin.py` passes.
- [ ] every Hard Rule inlined above still holds
