---
id: T9
title: "Make the build/release stages flow-aware (tasks, plan-tests, implement, review, ship)"
layer: "wiring"
deps: ["T1", "T3"]
blocks: ["T19"]
acs: ["AC-14", "AC-16", "AC-17", "AC-24"]
files_hint: ["skills/tasks/SKILL.md", "skills/plan-tests/SKILL.md", "skills/implement/SKILL.md", "skills/review/SKILL.md", "skills/ship/SKILL.md"]
owner: "ansimov-work"
estimate: "M"
context_budget: "M"
status: "todo"
step: ""
---

# T9 — Make the build/release stages flow-aware

## Place in the sequence

- **Blocked by:** T1 — flow catalogue, T3 — work.md record half · **Blocks:** T19 — flow-aware eval pairs (other stages) · **Wave:** 4 (parallel with T8, T10, T11).
- **Lane:** own lane.
- **External prerequisite:** the `agent-docs/` move (ADR-0006).

## Why (user story)

> **As a** developer
> **I want** each skill, on its handoff, to append to the work log what it did — a short summary, the files, the commits, the decisions or open items and the next step — and keep a running summary of the work so far
> **So that** I can see at any time where the work stands and how it got there
>
> — `spec.md §4, US-09, verbatim` · full text: [spec.md](../spec.md)

This task wires the five stages that own trackers (`tasks`, `implement`, `ship`) or loop (`review` → `implement`), and the feature flow's terminal stage (`ship`).

## Inlined context

> - One writer per tracker: the roadmap status (`agent-docs/roadmap.md`, today `agent-docs/roadmap.md`) (`specify` / `implement` / `ship`), `tasks.json` + `tasks/tracker.md` (`implement`) — spec AC-16 keeps the work log out of them.
>
> — `sad.md §2, Conventions, verbatim` · full text: [sad.md](../sad.md)

> | terminal stage of the flow (one-step flows included) | own record, `next_step` omitted | `finished`, final summary | emptied |
>
> — `contracts/cli.md §3.2, terminal row, verbatim` · full text: [cli.md](../contracts/cli.md)

> - **Loop-back** (`review → implement` on `CHANGES REQUESTED`): **no `/clear`** — you stay in context
>   to iterate; *Run next* = `/sdd-one:implement <slug>` (fix), then re-review the changed surface.
>
> — `skills/_shared/handoff.md §Variants, Loop-back, verbatim` · full text: [handoff.md](../../../../skills/_shared/handoff.md)

> **Hard rule:** | Record-step overhead | 0 added developer questions per stage | eval transcripts with and without a work plan |
>
> — `spec.md §6, NFR row, verbatim` · full text: [spec.md](../spec.md)

**Fallback:** insufficient or contradicted by the code → read the named file in full
([spec.md](../spec.md) · [sad.md](../sad.md) · [data-model.md](../data-model.md) ·
[cli.md](../contracts/cli.md) · [adr/](../adr/)) and follow it. Do not guess.

## Data delta

No DB changes. `ship` (terminal stage) also writes `work-status.md` `state: finished` and empties `agent-docs/work/work_in_progress` in its trailing commit (cli.md §7: «+ `work_in_progress` on the terminal stage»).

## API contract

Invocations unchanged (cli.md §1.4). Terminal handoff: *What I did* gains `- work <NNN__short-name> finished`; the terminal handoff's suggestion runs outside the work (direct use or a new `start`, AC-09).

— `contracts/cli.md §3.2, Handoff on a bound run, abridged` · full text: [cli.md](../contracts/cli.md)

## Acceptance criteria

### AC-14 — cross-context

> **Given** a stage of a flow with a work plan finishes
> **When** the stage prints its handoff
> **Then** the work log gains one entry for that stage — a short summary of what it did, the files it created or changed, its commits, its decisions or open items, and a next step that repeats the handoff's next step word for word, including any skip alternative it offers (a stage the handoff skips automatically is recorded as skipped, with the reason, in this stage's own entry) — and the log's running summary and current point of work are brought up to date
>
> — `spec.md §5, AC-14, verbatim` · full text: [spec.md](../spec.md)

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

### AC-24 — domain invariant

> **Given** a stage that has already finished once for this work
> **When** it runs and finishes again (a re-run, or a loop-back from review to implement)
> **Then** the work log gains a new entry marked as a repeat of that stage, and no earlier entry is changed — entries are append-only; the running summary and the current point of work are the only parts of the work log that are rewritten
>
> — `spec.md §5, AC-24, verbatim` · full text: [spec.md](../spec.md)

## Checklist

- [ ] In each of the five `SKILL.md` files: entry pointer, pre-handoff pointer, one structural self-check item (same wording as T8).
- [ ] `implement`: state that `tasks.json`, `tasks/tracker.md` and the roadmap status stay its own writes; the record step lists their commits but never writes them. Per-task commits are listed in the stage's one record.
- [ ] `review`: on `CHANGES REQUESTED` the loop-back `implement` run records `repeat`.
- [ ] `ship`: terminal stage per `flows.md` — record without `next_step`, status `finished`, pointer emptied in the trailing commit.
- [ ] Run `python3 scripts/validate_plugin.py` — green.

## Edge cases

| Case | Behaviour |
|---|---|
| `implement` run across several sessions | One record per finished `implement` run; a stopped session writes only a stop reason (AC-15) |
| `plan-tests` auto-skipped on `quick` | `tasks` appends a `skipped` (`route-auto-skip`) record for it |
| `ship` run directly with no active work | Direct use; no pointer change |
| `review` → `implement` → `review` again | Both repeats recorded as `repeat` |

## Definition of Done

- [ ] The five skills carry the pointers + self-check item; `ship` finishes the work and empties the pointer; trackers keep their single writer.
- [ ] Direct-use text unchanged (diff shows only added lines).
- [ ] `python3 scripts/validate_plugin.py` passes.
- [ ] every Hard Rule inlined above still holds
