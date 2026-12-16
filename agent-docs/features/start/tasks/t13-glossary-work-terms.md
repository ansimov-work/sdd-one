---
id: T13
title: "Update CONTEXT.md: add work status, work-in-progress pointer, record, paused work; reword work folder, work identity, work log"
layer: "docs"
deps: []
blocks: []
acs: ["AC-12"]
files_hint: ["CONTEXT.md"]
owner: "ansimov-work"
estimate: "S"
context_budget: "S"
status: "done"
step: "—"
---

# T13 — Update CONTEXT.md with the work-file terms

## Place in the sequence

- **Blocked by:** — · **Blocks:** — · **Wave:** 1 (no code depends on it; can run any time).
- **Lane:** own lane.

## Why (user story)

> **As a** developer
> **I want** the approved plan saved as a work plan in a work folder of its own, next to a work log that starts with the approval
> **So that** the work and its history survive a session reset
>
> — `spec.md §4, US-07, verbatim` · full text: [spec.md](../spec.md)

This task brings the canonical glossary in line with the design, so every skill names the work files the same way.

## Inlined context

> | work folder | `agent-docs/work/NNN__<short-name>/` — holds the work plan, work log and work status and cites the documents its flow produces (CONTEXT.md; **"holds or cites" wording needs a `glossary` update**). |
> | work identity | The work's `NNN` id, held in `work_in_progress` for the active work (CONTEXT.md; **"passed on by every flow-aware handoff" needs a `glossary` update** — ADR-0002). |
> | work log | `work-log.md` — append-only records, one per finished or skipped stage (CONTEXT.md; **now excludes the rewritten parts** — ADR-0005). |
> | work status *(new — add via `glossary`)* | `work-status.md` — the rewritten state of a work: active / paused / finished, current point of work, running summary, stop reason. NOT work log (never rewritten). |
> | work in progress pointer *(new — add via `glossary`)* | `agent-docs/work/work_in_progress` — the id of the single active work, empty when none. NOT work identity (the id itself). |
> | record *(new — add via `glossary`)* | One immutable entry of a work log with seq, UTC timestamp, stage, kind and commits. |
> | paused work *(new — add via `glossary`)* | A work whose status is `paused` because `start` began another; records nothing until re-activated. |
>
> — `sad.md §12, Glossary, abridged` · full text: [sad.md](../sad.md)

**Fallback:** insufficient or contradicted by the code → read the named file in full
([spec.md](../spec.md) · [sad.md](../sad.md) · [data-model.md](../data-model.md) ·
[cli.md](../contracts/cli.md) · [adr/](../adr/)) and follow it. Do not guess.

## Data delta

No DB changes.

## API contract

Internal — no API surface.

## Acceptance criteria

### AC-12 — happy path

> **Given** the developer has approved a plan
> **When** the developer resets the session
> **Then** the work folder for that piece of work is still in the project, holding the work plan — work type, flow, description, linked feature (bug work only; a feature or none), expected phases, first command and approval date — and a work log whose first entry records the approval
>
> — `spec.md §5, AC-12, verbatim` · full text: [spec.md](../spec.md)

## Checklist

- [ ] Follow `skills/glossary/SKILL.md` conventions: one line per term in `## Glossary` of the repo-root `CONTEXT.md`, each with its NOT-reference.
- [ ] Add: work status, work in progress pointer, record, paused work.
- [ ] Reword: work folder («holds» the three files, «cites» flow documents), work identity (held in `work_in_progress`, not passed by handoffs), work log (records only).
- [ ] Check no existing entry conflicts (both levels — no feature-scoped CONTEXT.md exists).

## Edge cases

| Case | Behaviour |
|---|---|
| An existing term's wording is used verbatim in spec.md | Spec text is not edited here; the SAD §1 overrides already record the divergence |
| Term already present with a different meaning | Update in place, do not add a duplicate |

## Definition of Done

- [ ] `CONTEXT.md` has the four new terms and the three reworded ones, each with a NOT-reference, no duplicates.
- [ ] `python3 scripts/validate_plugin.py` passes.
- [ ] every Hard Rule inlined above still holds
