---
id: T5
title: "Move pipeline paths to agent-docs/ in design, sequences, data-model, api, screens, ux-flows, design-system, decide-adr"
layer: "wiring"
deps: ["T1"]
blocks: ["T7", "T11"]
acs: ["AC-01"]
files_hint: ["skills/design/", "skills/sequences/", "skills/data-model/", "skills/api/", "skills/screens/", "skills/ux-flows/", "skills/design-system/", "skills/decide-adr/"]
owner: "ansimov-work"
estimate: "M"
context_budget: "M"
status: "done"
step: "COMMIT"
---

# T5 — Entry pointer + rename: design-side skills

> **Scope change (ADR-0005):** delivered: Move pipeline paths to agent-docs/ in design, sequences, data-model, api, screens, ux-flows, design-system, decide-adr. The text below is the original plan.

## Place in the sequence

- **Blocked by:** T1 — the contract the pointer links to · **Blocks:** T7 — existing eval fixtures, T11 — validator check · **Wave:** 2, parallel with T2, T3, T4, T6.
- **Lane:** own lane (no file shared with T4 / T6).

## Why (user story)

> **As a** developer
> **I want** every stage to write and read its pipeline documents under the new document root
> **So that** they stay separate from my project's own documentation
>
> — `spec.md §4, US-01, verbatim` · full text: [spec.md](../spec.md)

This task switches the second skill group (about 95 old-root mentions) to `agent-docs/` and puts the entry check in front of each skill's gate.

## Inlined context

> Each of the 22 document-touching skills carries a one-line pointer that runs *before* its own gate, so a stage whose input still sits under `docs/` offers the migration instead of refusing.
>
> — `sad.md §4, strategic choice 1, abridged` · full text: [sad.md](../sad.md)

> **One switch, no dual-root read path.** Every plugin path names `agent-docs/`; only the contract, its eval fixtures and the README's upgrade section name `docs/` as the old root (ADR-0006 of `start`, spec §3).
>
> — `sad.md §4, inline tactical decisions, verbatim` · full text: [sad.md](../sad.md)

> ├── (22 document-touching skills)/SKILL.md
> │                             + 1 entry pointer before the gate; every docs/ pipeline path →
> │                             agent-docs/ (SKILL.md, references/, templates/)
> └── config/                   unchanged (touches no pipeline document)
>
> — `sad.md §5, Internal decomposition, verbatim` · full text: [sad.md](../sad.md)

> **Hard rule:** | Stays where it is | Repo-root `CONTEXT.md` (not under the root); developer-authored documents such as `docs/architecture.md`; the `.pen` library named in `pen_file` (a design-tool file, not a pipeline document; the moved `design-system.md` keeps its repo-relative path) |
>
> — `sad.md §8, Stays where it is, abridged` · full text: [sad.md](../sad.md)

**Fallback:** insufficient or contradicted by the code → read the named file in full
([spec.md](../spec.md) · [sad.md](../sad.md) · [adr/](../adr/)) and follow it. Do not guess.

## Data delta

No DB changes.

## API contract

Internal — no API surface.

## Acceptance criteria

### AC-01 — happy path

> **Given** a developer's project with no pipeline documents anywhere
> **When** the developer runs a stage that writes a pipeline document
> **Then** the document is created under the new document root and nothing is created under the old document root
>
> — `spec.md §5, AC-01, verbatim` · full text: [spec.md](../spec.md)

### AC-02 — cross-context

> **Given** a project whose pipeline documents exist only under the old document root, written by an earlier sdd-one version
> **When** the developer runs any stage that reads or writes pipeline documents
> **Then** before doing its own work, the stage tells the developer it found the old layout, lists which documents would move and which would stay, and offers the migration instead of treating the project as empty
>
> — `spec.md §5, AC-02, verbatim` · full text: [spec.md](../spec.md)

## Checklist

- [ ] Each of `design`, `sequences`, `data-model`, `api`, `screens`, `ux-flows`, `design-system`, `decide-adr`: paste the pointer line from `skills/_shared/document-root.md` §Entry pointer as the **first** protocol step, before the skill's own gate / hard refuse.
- [ ] Same skills, in `SKILL.md`, `references/` and `templates/`: every pipeline path (`agent-docs/features/…`, `agent-docs/architecture-map.md`, `agent-docs/design-system.md`, `agent-docs/adr/`, `agent-docs/roadmap.md`) → `agent-docs/…`.
- [ ] `data-model`: the staged migrations path becomes `agent-docs/features/<slug>/migrations/`; the live `migrations/` tree is not a pipeline path and is unchanged.
- [ ] `design-system`: `docs/design-system.md` → `agent-docs/design-system.md`; the `pen_file` example (`docs/design/library.pen`) stays — it is the developer's design-tool file.
- [ ] Check: `grep -rnE 'docs/(features|roadmap|idea-brief|architecture-map|design-system|adr)' skills/{design,sequences,data-model,api,screens,ux-flows,design-system,decide-adr}` returns nothing; `python3 scripts/validate_plugin.py` passes.

## Edge cases

| Case | Behaviour |
|---|---|
| `pen_file: docs/design/library.pen` | Unchanged — not a pipeline document |
| Live `migrations/` directory named in `data-model` | Unchanged — only the staged copy under the feature folder moves |
| `design` brownfield note naming `docs/architecture-map.md` | Renamed to `agent-docs/architecture-map.md` |
| `decide-adr` writing feature ADRs | `agent-docs/features/<slug>/adr/` |

## Definition of Done

- [ ] All 8 skills carry the pointer before their gate; the grep above is empty.
- [ ] `python3 scripts/validate_plugin.py` passes.
- [ ] every Hard Rule inlined above still holds
