---
status: Accepted
owner: "ansimov-work"
reviewers: ["Tech Lead"]
updated_at: "2026-12-15"
feature_size: "XL"
ticket: "roadmap step 1 — start entry point + work folders"
---

# 0001 — Keep work folders under `agent-docs/work/NNN__<short-name>/`

- **Status:** Accepted
- **Date:** 2026-12-15
- **Deciders:** ansimov-work (owner), design session

## Context

`start` creates a work folder for every approved piece of work — epic, feature, bug, new project,
task, refactor or spike (spec §1, AC-12). Today only features have a folder
(`agent-docs/features/<slug>/`); bugs exist only as `_fixes/` records inside a feature, and epics, spikes
and new projects have no per-work home. Spec open questions OQ1 (epic children) and OQ3 (where the
folder lives, whether a linked bug lives inside its feature) were due before design.

## Decision drivers

- Direct use unchanged — no existing skill may change where it writes (spec Goal 3, AC-17).
- Intent and history survive and are findable later, including by the future `resume` (spec Goal 2, §3).
- `fix` triage may move a bug to a different feature; the work plan is never rewritten (spec §1 "Bug path").
- Owner direction: the pipeline document root is `agent-docs/` (ADR-0006); work ids are 3-digit sequence numbers followed by a double underscore.

## Considered options

1. **One tree `agent-docs/work/NNN__<short-name>/` for every work** — plan, log and status live there; flow documents stay in their skills' homes and are cited by path.
2. **Inside the feature folder where one exists** — feature work in `<features>/<slug>/work/`, linked bugs in `<features>/<slug>/_work/<bug-id>/`, the rest in a separate work tree.

## Decision outcome

**Chosen:** Option 1, with the owner's naming: `agent-docs/work/NNN__<short-name>/` where `NNN` is a
zero-padded sequence (`001`, `002`, …, next = highest existing + 1) and `<short-name>` is kebab-case
from the description (e.g. `agent-docs/work/007__start-entry/`). It keeps every existing write path
unchanged and gives one place to list all work; option 2 splits work across two trees and strands a
re-triaged bug's folder under the wrong feature. A feature work's plan records `feature: <slug>`; a
child feature started from an epic records `parent: <epic work id>` in its own plan only (spec OQ1).

## Consequences

**Positive**
- No existing skill changes where it writes its documents; direct use stays as it is.
- One folder lists every piece of work, which is the input `resume` (roadmap step 6) needs.
- Bugs, spikes, epics and new projects get a home without inventing new folders inside features.

**Negative**
- A feature's documents and its history live in two places (`agent-docs/features/<slug>/` and its work folder); the work log cites the paths.
- The glossary's "work folder — holds everything for one piece of work: the documents its flow produces" becomes "holds or cites" — a `glossary` follow-up (SAD §12).
- Sequence numbers can collide when two branches each start a work (SAD §11 risk).

**Neutral**
- Finding a feature's work log from its slug is one search over `agent-docs/work/*/work-plan.md` for `feature: <slug>`.

## Links

- Spec: [[../spec.md]] §1, AC-12, §8 OQ1/OQ3
- SAD: [[../sad.md]] §4, §5
- Related ADR: [[0002-bind-runs-to-the-single-work-in-progress]], [[0006-move-the-document-root-to-agent-docs-in-its-own-step]]
