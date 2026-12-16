---
id: T3
title: "[Dropped, ADR-0005] Add the «migration happened → commit nothing» guard to write-and-commit.md and the migration line to handoff.md, and move handoff.md to agent-docs/ paths"
layer: "domain"
deps: ["T1"]
blocks: ["T11"]
acs: []
files_hint: ["skills/_shared/write-and-commit.md", "skills/_shared/handoff.md"]
owner: "ansimov-work"
estimate: "S"
context_budget: "S"
status: "done"
step: "superseded by ADR-0005 (migration dropped)"
---

# T3 — Add the commit guard and the handoff migration line

> **Dropped (ADR-0005):** this work is not part of the delivered change. The text below is the original plan.

## Place in the sequence

- **Blocked by:** T1 — detection half of the contract (the guard links `document-root.md`; the CI link check fails without it) · **Blocks:** T11 — validator check (must find `handoff.md` already on `agent-docs/`) · **Wave:** 2, parallel with T2 and T4–T6.
- **Lane:** own lane. T4 renames the other `_shared/` files and must not touch these two.

## Why (user story)

> **As a** developer
> **I want** to move my pipeline documents to the new document root by confirming one offer
> **So that** my work continues without moving files by hand
>
> — `spec.md §4, US-03, verbatim` · full text: [spec.md](../spec.md)

This task makes the stage behave correctly *after* a migration: it continues its work but commits nothing, and the handoff tells the developer what to review and commit.

## Inlined context

> Clarify defaults (2026-12-15): in a run where a migration happened, the stage commits nothing and tells the developer to review and commit the migration together with the stage's document
>
> — `spec.md §1, Traceability, abridged` · full text: [spec.md](../spec.md)

> │   ├── write-and-commit.md   + guard row: a migration happened in this run → no commits, print the
> │   │                         commands for the moves + the stage's document together
> │   └── handoff.md            + "migration happened" line in What I did / Review
>
> — `sad.md §5, Internal decomposition, two lines, verbatim` · full text: [sad.md](../sad.md)

> | Commit behaviour | A run where a migration happened commits nothing and prints the commands to commit the moves together with the stage's document; otherwise unchanged |
>
> — `sad.md §8, Commit behaviour, abridged` · full text: [sad.md](../sad.md)

**Fallback:** insufficient or contradicted by the code → read the named file in full
([spec.md](../spec.md) · [sad.md](../sad.md)) and follow it. Do not guess.

## Data delta

No DB changes.

## API contract

Internal — no API surface.

## Acceptance criteria

### AC-03 — happy path

> **Given** the stage has offered the migration and listed what would move
> **When** the developer confirms
> **Then** every listed pipeline document is under the new document root with its folder structure unchanged, links between moved documents still lead to the right documents, mentions of an old-root location written as plain text inside the moved documents now name the new location (documents that were not moved are never edited), folders the move left empty are removed, the stage shows a summary of what moved and what stayed and lists any references to moved documents found outside the document root without changing them, and the stage continues with its own work
>
> — `spec.md §5, AC-03, verbatim` · full text: [spec.md](../spec.md)

## Checklist

- [ ] `skills/_shared/write-and-commit.md` §3 Guards: new row «a migration happened in this run (`document-root.md` (removed, ADR-0005)) | don't commit; print the ready-to-run commands that commit the staged moves together with this stage's document; say so in *What I did*».
- [ ] `skills/_shared/handoff.md`: one rule under *What I did* — «a migration happened → say so, name the summary, state that nothing was committed»; and under *Review* — list `agent-docs/` + `kept-in-place.md` when written.
- [ ] `skills/_shared/handoff.md`: every pipeline path `docs/…` → `agent-docs/…` (16 occurrences: canonical-sequence table, review paths, examples).
- [ ] `python3 scripts/validate_plugin.py` — links still resolve, including the new `document-root.md` link.

## Edge cases

| Case | Behaviour |
|---|---|
| Migration happened and `auto_commit: off` | Same outcome: no commit, commands printed once (no duplicate block) |
| Migration declined (AC-04) | Stage stopped; guard not reached; handoff says nothing moved |
| No migration in this run | Commit behaviour unchanged |

## Definition of Done

- [ ] The guard row is in `write-and-commit.md` §3 and the migration rules are in `handoff.md`.
- [ ] `grep -nE 'docs/(features|roadmap|idea-brief|architecture-map|design-system|adr)' skills/_shared/handoff.md` returns nothing.
- [ ] `python3 scripts/validate_plugin.py` passes.
- [ ] every Hard Rule inlined above still holds
