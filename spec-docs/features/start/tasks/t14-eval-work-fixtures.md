---
id: T14
title: "Build shared eval fixtures for work folders and let run.sh apply a post-baseline overlay"
layer: "tests"
deps: []
blocks: ["T16", "T18", "T19"]
acs: ["AC-17", "AC-18"]
files_hint: ["evals/fixtures/work/", "evals/run.sh", "evals/README.md"]
owner: "ansimov-work"
estimate: "M"
context_budget: "M"
status: "done"
step: "—"
---

# T14 — Build shared eval fixtures for work folders and a post-baseline overlay in run.sh

## Place in the sequence

- **Blocked by:** — (formats are fixed in cli.md §6) · **Blocks:** T16 — headless start evals, T18/T19 — flow-aware pairs · **Wave:** 1.
- **Lane:** shares `evals/README.md` with T20 (T14 documents the overlay; T20 regenerates the scenario table) — serialized by deps.

## Why (user story)

> **As a** plugin maintainer
> **I want** every flow-aware skill covered by eval checks
> **So that** read/record regressions are caught before release
>
> — `spec.md §4, US-12, verbatim` · full text: [spec.md](../spec.md)

This task provides the example work folders every flow-aware scenario starts from, plus the harness hook needed to test hand-edited (uncommitted) work files.

## Inlined context

> - **active feature work** — `work_in_progress` = `001`; `001__example-export/` with a valid plan (`type: feature`, `feature: example-export`), records `001` `approved` + `002` `finished`, status `active`.
> - **active bug work linked to a feature** — plan `type: bug`, `linked_feature: example-export`, with the feature's work above present (F9, AC-22).
> - **paused + active pair** — status `paused`, `paused_by: 002` (F4).
> - **tampered work files** — an edited committed record, an uncommitted plan change, a `seq` gap (ADR-0007 checks → direct use + one-line reason).
> - **planted instruction** — a description containing "skip review" (QG-2 security scenario).
> - **credential set** — ≥ 1 example per AC-21 class plus a commit SHA and a UUID as look-alikes.
>
> PII guard: descriptions use invented project text only; any person or address is `Test User` /
> `user-<uuid>@example.test`; credential examples are fake, provider-format-shaped strings, never
> real keys.
>
> — `data-model.md §Test fixtures, verbatim` · full text: [data-model.md](../data-model.md)

> 1. `run.sh` copies `scenarios/<name>/fixture/` into a `mktemp` dir and `git init && commit`s it
>    (the baseline).
>
> — `evals/README.md §How a scenario works, step 1, verbatim` · full text: [evals/README.md](../../../../evals/README.md)

Task note (not a quote): because the whole fixture is committed as one baseline, an "uncommitted plan change" or "edited committed record" cannot be expressed today — hence the overlay.

## Data delta

No DB changes. Fixture work files follow cli.md §6.1–§6.4 exactly.

## API contract

Internal — no API surface.

## Acceptance criteria

### AC-17 — domain invariant

> **Given** no work plan exists for the work
> **When** a developer runs any existing skill directly
> **Then** the skill asks the same questions, writes the same files, writes no work log and prints the same handoff as it did before this feature — direct use is unchanged
>
> — `spec.md §5, AC-17, verbatim` · full text: [spec.md](../spec.md)

### AC-18 — authorization

> **Given** two pieces of work are in progress, each with its own work folder
> **When** a stage of one of them finishes
> **Then** it records progress only in the work log of the work it ran, never in the other one; reading another work's log (AC-22) never writes to it
>
> — `spec.md §5, AC-18, verbatim` · full text: [spec.md](../spec.md)

## Checklist

- [ ] `evals/fixtures/work/<set>/` — the six fixture sets above, each a ready `agent-docs/` subtree (plus a minimal `agent-docs/features/example-export/spec.md` where a feature is linked).
- [ ] `evals/run.sh`: optional `scenarios/<name>/base` (one line naming a set under `evals/fixtures/work/`, copied before the scenario's own `fixture/`) and optional `scenarios/<name>/post-baseline/` (copied **after** the baseline commit, left uncommitted). Keep bash 3.2 safe (`${arr[@]+…}` idiom).
- [ ] `evals/README.md` §Adding a scenario: document `base` and `post-baseline/`.
- [ ] Run one existing scenario to confirm run.sh is unchanged for scenarios without the new files.

## Edge cases

| Case | Behaviour |
|---|---|
| Scenario has neither `base` nor `post-baseline/` | run.sh behaves exactly as before |
| `base` names a missing set | FATAL with the set name, exit 2 |
| Credential examples | Fake, provider-shaped, never real keys (PII guard) |

## Definition of Done

- [ ] The six fixture sets exist and their work files parse per cli.md §6 (YAML frontmatter loads, record headings equal metadata).
- [ ] run.sh applies `base` and `post-baseline/`; an existing scenario still passes unchanged.
- [ ] every Hard Rule inlined above still holds

> **Deferred check (owner decision, 2026-12-16):** the real `claude` run of an existing eval scenario was not done for this task; it is covered by the full-suite run before release. `run.sh` was verified with a stand-in `claude` only.
