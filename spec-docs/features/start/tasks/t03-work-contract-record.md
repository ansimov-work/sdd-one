---
id: T3
title: "Write the record half of skills/_shared/work.md and the flow-aware notes in handoff.md and write-and-commit.md"
layer: "domain"
deps: ["T2"]
blocks: ["T7", "T8", "T9", "T10", "T11"]
acs: ["AC-14", "AC-15", "AC-16", "AC-18", "AC-23", "AC-24"]
files_hint: ["skills/_shared/work.md", "skills/_shared/handoff.md", "skills/_shared/write-and-commit.md"]
owner: "ansimov-work"
estimate: "M"
context_budget: "M"
status: "done"
step: "—"
---

# T3 — Write the record half of work.md and the flow-aware notes in handoff.md and write-and-commit.md

## Place in the sequence

- **Blocked by:** T2 — work.md entry half · **Blocks:** T7 — start save path, T8–T11 — flow-aware stages · **Wave:** 3.
- **Lane:** shares `skills/_shared/work.md` with T2 (serialized after it) and `skills/_shared/handoff.md` with T7 (serialized before it).
- **External prerequisite:** the `agent-docs/` move (ADR-0006).

## Why (user story)

> **As a** developer
> **I want** each skill, on its handoff, to append to the work log what it did — a short summary, the files, the commits, the decisions or open items and the next step — and keep a running summary of the work so far
> **So that** I can see at any time where the work stands and how it got there
>
> — `spec.md §4, US-09, verbatim` · full text: [spec.md](../spec.md)

This task writes the finish-side contract: what a bound stage appends, how it rewrites the status, and how it commits — before it prints its handoff.

## Inlined context

> **Chosen:** Option 1. `start` commits the work plan, the first log record, the initial status, the
> pointer and — when it paused an active work — that work's `work-status.md` as one indivisible set:
> `start: <NNN__short-name> work plan`. Each later stage, after its
> self-check and its own document commits, appends its record (listing those SHAs), rewrites
> `work-status.md` (and empties the pointer when it is the terminal stage), then commits these files
> together: `<stage>: <NNN__short-name> work-log`. A stop note written by a stage that did not finish
> (AC-15) stays uncommitted and rides in the next trailing commit. `auto_commit: off` prints the
> commands instead, as for every document.
>
> — `adr/0004-commit-the-work-log-in-a-trailing-commit.md, Decision outcome, abridged` · full text: [ADR-0004](../adr/0004-commit-the-work-log-in-a-trailing-commit.md)

> | Recording order | self-check → document commits → skipped records + own record → status rewrite (+ empty pointer on the terminal stage) → trailing commit → handoff; the record's next step equals the printed handoff's next step word for word | ADR-0004, `handoff.md` |
> | Concurrency | One active work; if two sessions run stages of it, each re-reads `work-log.md` right before appending and takes `seq` = last + 1 at write time; a git merge conflict in a log keeps both sides' records byte-for-byte in `at` order — never renumbered — and the next record continues from the highest `seq`; a repeated `seq` is valid only across a merge (different `at`) | ADR-0004, ADR-0005, ADR-0007, spec OQ8 |
>
> **Hard rule:** | Trackers | The work log never writes `agent-docs/roadmap.md`, `tasks.json` or `tasks/tracker.md`; their owning skills stay the only writers | AC-16 |
>
> — `sad.md §8, Recording order + Concurrency + Trackers rows, verbatim` · full text: [sad.md](../sad.md)

> **Skipped records (owner decision, data-model session 2026-12-15):** every bypassed stage gets its own
> `skipped` record — both a route auto-skip (`skip_reason: route-auto-skip`) and a skip alternative
> the developer chose (`skip_reason: developer-choice`, AC-23) — appended in `flows.md` order **before**
> the finishing stage's own record. The finishing stage's record does not repeat them.
>
> — `data-model.md §Entities, WORK_LOG_RECORD, abridged` · full text: [data-model.md](../data-model.md)

Note: api-sync-report OQ-2 (AC-14 says auto-skips go "in this stage's own entry") is still open; follow the data-model / cli.md separate-record rule above.

**Fallback:** insufficient or contradicted by the code → read the named file in full
([spec.md](../spec.md) · [sad.md](../sad.md) · [data-model.md](../data-model.md) ·
[cli.md](../contracts/cli.md) · [adr/](../adr/)) and follow it. Do not guess.

## Data delta

No DB changes. Work-file formats this task's rules **write** — record layout (cli.md §6.3):

| Field | Rule |
|---|---|
| heading | `<seq> · <stage> · <kind>` equal to the metadata values |
| `seq` | last `seq` + 1, read right before appending; first = `001`; no gaps; a repeat only across a git merge (different `at`); never renumbered |
| `kind` | `approved` only for `001` by `start`; `repeat` wins over `out-of-order` |
| `commits` | the stage's document commits; `- commits: []` for `skipped`; never the trailing commit (it does not exist yet — ADR-0004) |
| `skip_reason` | required iff `kind` = `skipped`, absent otherwise |
| **Files.** | required; `- none` when empty (always for `skipped`) |
| **Next step.** | required on every record except the terminal stage's; omitted entirely there |

`work-status.md` (§6.4): frontmatter `state` (`active` · `paused` · `finished`), `current_point`, `paused_by` iff paused; sections `## Running summary` (required), `## Stop reason` (only after a stopped stage; removed by the next recording stage), `## Pause reason` iff paused.

— `contracts/cli.md §6.3 + §6.4, abridged` · full text: [cli.md](../contracts/cli.md)

## API contract

| Situation | Records appended | Status rewrite | Pointer |
|---|---|---|---|
| stage is the offered next step | own `finished` | `active`, `current_point` = next stage | unchanged |
| a route auto-skip happened in this handoff | `skipped` (`route-auto-skip`) per skipped stage, then own | as above | unchanged |
| stage is the offered skip alternative (AC-23) | `skipped` (`developer-choice`) per bypassed stage, then own `finished` | as above | unchanged |
| stage already finished once for this work (AC-24) | own `repeat` (wins over out-of-order) | as above | unchanged |
| stage is neither next step nor skip alternative | own `out-of-order`, no back-filled skips | as above | unchanged |
| terminal stage of the flow (one-step flows included) | own record, `next_step` omitted | `finished`, final summary | emptied |
| self-check failed or writing refused (AC-15) | **none** | where writable: `current_point` = this stage + `stop_reason` (uncommitted; rides in the next trailing commit) | unchanged |

**Handoff on a bound run.** The block format is unchanged (`handoff.md`). *Run next* is printed exactly as recorded in `next_step`. *What I did* gains one line per trailing commit (`- committed <sha> <stage>: <NNN__short-name> work-log`) and, on the terminal stage, `- work <NNN__short-name> finished`.

— `contracts/cli.md §3.2, abridged` · full text: [cli.md](../contracts/cli.md)

## Acceptance criteria

### AC-14 — cross-context

> **Given** a stage of a flow with a work plan finishes
> **When** the stage prints its handoff
> **Then** the work log gains one entry for that stage — a short summary of what it did, the files it created or changed, its commits, its decisions or open items, and a next step that repeats the handoff's next step word for word, including any skip alternative it offers (a stage the handoff skips automatically is recorded as skipped, with the reason, in this stage's own entry) — and the log's running summary and current point of work are brought up to date
>
> — `spec.md §5, AC-14, verbatim` · full text: [spec.md](../spec.md)

### AC-15 — domain invariant

> **Given** a stage of a flow with a work plan stops without finishing (its self-check failed, or it ran where writing is not permitted)
> **When** the stage ends
> **Then** the work log gains no entry for it and still shows it as the current point of work; where writing is permitted, the current point of work notes why it stopped — a stage is finished only when its self-check passed and its handoff was printed
>
> — `spec.md §5, AC-15, verbatim` · full text: [spec.md](../spec.md)

### AC-16 — domain invariant

> **Given** a flow whose stages keep their own trackers (the roadmap, the task list, the task tracker)
> **When** a stage records its progress
> **Then** only the work log changes through the record step, and each tracker is still written only by its owning skill — the work log is never a second writer
>
> — `spec.md §5, AC-16, verbatim` · full text: [spec.md](../spec.md)

### AC-18 — authorization

> **Given** two pieces of work are in progress, each with its own work folder
> **When** a stage of one of them finishes
> **Then** it records progress only in the work log of the work it ran, never in the other one; reading another work's log (AC-22) never writes to it
>
> — `spec.md §5, AC-18, verbatim` · full text: [spec.md](../spec.md)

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

- [ ] Fill T2's placeholders in `skills/_shared/work.md`: **Record step** (order, kinds, the situation table, `seq` re-read rule, merge rule), **Record layout** (cli.md §6.3 incl. the markdown template), **Status rewrite** (cli.md §6.4, stop reason, pointer-wins tolerance), **Terminal + pause** (empty pointer; only `start` writes a paused status), **Trackers** (never written by the record step), **One-work rule** (append only into the work named by the pointer at write time).
- [ ] `skills/_shared/handoff.md`: add a short «Flow-aware handoff» note — on a bound run, record before printing; *Run next* printed verbatim from `next_step`; the extra *What I did* lines. Do not change the block format.
- [ ] `skills/_shared/write-and-commit.md`: add the two indivisible sets (cli.md §7 table — start's work-folder set, a stage's trailing set) and that guards apply unchanged.
- [ ] Run `python3 scripts/validate_plugin.py` — green.

## Edge cases

| Case | Behaviour |
|---|---|
| Stage both a repeat and out of order | Recorded as `repeat` (SAD §6 "Flagged for later stages") |
| Second session appended meanwhile | Re-read log right before appending; `seq` = last + 1 at write time |
| Merge conflict in `work-log.md` | Keep both sides byte-for-byte in `at` order, never renumber; next record continues from the highest `seq` |
| `auto_commit: off` / not a git repo / merge in progress | Print the commands instead, per `write-and-commit.md` §3 guards |
| Stage stopped where writing is refused | No record, no status note (nothing writable) |
| Status says `active` but pointer names another work | Tolerated, never repaired by another work (cli.md §6.4) |

## Definition of Done

- [ ] `work.md` defines record layout, kinds, situation table, status rewrite, terminal/pause, trackers and one-work rules matching cli.md §3.2/§6.3/§6.4/§7.
- [ ] `handoff.md` and `write-and-commit.md` carry the flow-aware notes without changing direct-use wording.
- [ ] `python3 scripts/validate_plugin.py` passes.
- [ ] every Hard Rule inlined above still holds
