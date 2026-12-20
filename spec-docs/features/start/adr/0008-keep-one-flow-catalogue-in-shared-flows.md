---
status: Accepted
owner: "ansimov-work"
reviewers: ["Tech Lead"]
updated_at: "2026-12-16"
feature_size: "XL"
ticket: "roadmap step 1 — start entry point + work folders"
---

# 0008 — Keep one flow catalogue in skills/_shared/flows.md

- **Status:** Accepted
- **Date:** 2026-12-15
- **Deciders:** design session (decided at easy depth; listed in the assumptions ledger for owner veto)

## Context

Several consumers need the same facts about the seven work types and their flows: `start` (menu
one-liners, availability marks, phases, first command, nearest flow), every flow-aware stage (stage
order to fill skipped stages — AC-23 — and to know whether it is the terminal stage), the README
(AC-19) and the CI validator. Today the stage order exists only implicitly in `handoff.md`'s
canonical sequence table.

## Decision drivers

- README and menu cannot drift (spec US-11, AC-19).
- The work log has no gaps when a stage is skipped (spec AC-23).
- Shared contracts live once in `skills/_shared/` (SAD §2 Conventions).

## Considered options

1. **One catalogue in `skills/_shared/flows.md`** — read by `start`, every flow-aware stage, the README sync check.
2. **Catalogue private to `skills/start/`; stages keep using `handoff.md`'s sequence table** — no new shared file.

## Decision outcome

**Chosen:** Option 1. `flows.md` lists, per work type: the one-liner, the availability mark, the flow
it follows (or its nearest flow and the recommended route), the ordered stages with optional ones
marked, the phases (e.g. "Spec: specify, clarify"), the first stage and the terminal stage. The CI
validator compares the README's work-type table with it. Option 2 leaves the stage order for AC-23
and the terminal rule without a single source and makes README sync a manual check.

**Amendment, 2026-12-16 (owner).** The bug flow's `review` finishes the work only on `PASS`. On
`CHANGES REQUESTED` it loops back to `fix`, and from then on only a `PASS` finishes the work, so a
later small fix hands back to `review` instead of being terminal.

## Consequences

**Positive**
- One place to add the task, refactor and spike flows (roadmap steps 2–4).
- README drift fails CI instead of a release review.

**Negative**
- `handoff.md`'s canonical sequence table and `flows.md` overlap; `flows.md` names `handoff.md` as the source for next-command wording and owns only order, phases and work types.

**Neutral**
- `validate_plugin.py` gains one check.

## Links

- Spec: [[../spec.md]] AC-06, AC-19, AC-23
- SAD: [[../sad.md]] §4, §5
- Related ADR: [[0003-implement-read-and-record-as-a-shared-contract]]
