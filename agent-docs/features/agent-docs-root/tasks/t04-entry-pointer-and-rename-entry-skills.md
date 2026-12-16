---
id: T4
title: "Move pipeline paths to agent-docs/ in the remaining _shared files and roadmap, survey, scaffold, interview, specify, clarify, glossary, classify-size"
layer: "wiring"
deps: ["T1"]
blocks: ["T7", "T8", "T11"]
acs: ["AC-01"]
files_hint: ["skills/_shared/size-matrix.md", "skills/_shared/diagram-presentation.md", "skills/_shared/mermaid-check.md", "skills/_shared/tool-adapters.md", "skills/_shared/surfaces.md", "skills/roadmap/", "skills/survey/", "skills/scaffold/", "skills/interview/", "skills/specify/", "skills/clarify/", "skills/glossary/", "skills/classify-size/"]
owner: "ansimov-work"
estimate: "M"
context_budget: "M"
status: "done"
step: "COMMIT"
---

# T4 — Entry pointer + rename: `_shared` rest and the entry / spec skills

> **Scope change (ADR-0005):** delivered: Move pipeline paths to agent-docs/ in the remaining _shared files and roadmap, survey, scaffold, interview, specify, clarify, glossary, classify-size. The text below is the original plan.

## Place in the sequence

- **Blocked by:** T1 — the contract the pointer links to · **Blocks:** T7 — existing eval fixtures, T8 — headless scenarios (they run `specify`), T11 — validator check · **Wave:** 2, parallel with T2, T3, T5, T6.
- **Lane:** own lane. Must not touch `skills/_shared/document-root.md` (T1/T2), `write-and-commit.md` or `handoff.md` (T3).

## Why (user story)

> **As a** developer
> **I want** every stage to write and read its pipeline documents under the new document root
> **So that** they stay separate from my project's own documentation
>
> — `spec.md §4, US-01, verbatim` · full text: [spec.md](../spec.md)

This task switches the first of three skill groups (about 100 old-root mentions) to `agent-docs/` and puts the entry check in front of each skill's gate.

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

- [ ] Each of `roadmap`, `survey`, `scaffold`, `interview`, `specify`, `clarify`, `glossary`, `classify-size`: paste the pointer line from `skills/_shared/document-root.md` §Entry pointer as the **first** protocol step, before the skill's own gate / hard refuse.
- [ ] Same skills, in `SKILL.md`, `references/` and `templates/`: every pipeline path `agent-docs/roadmap.md`, `agent-docs/idea-brief.md`, `agent-docs/architecture-map.md`, `agent-docs/design-system.md`, `agent-docs/adr/`, `agent-docs/features/…` → `agent-docs/…`.
- [ ] `skills/_shared/size-matrix.md`, `diagram-presentation.md`, `mermaid-check.md`, `tool-adapters.md`, `surfaces.md`: same rename (no pointer — they are not stages).
- [ ] `survey`: keep `docs/architecture.md` (developer-authored, read and never overwritten) exactly as is.
- [ ] Check: `grep -rnE 'docs/(features|roadmap|idea-brief|architecture-map|design-system|adr)' <the files above>` returns nothing; `python3 scripts/validate_plugin.py` passes.

## Edge cases

| Case | Behaviour |
|---|---|
| `docs/architecture.md` in `survey` | Unchanged — developer-authored |
| A `docs/…` path inside a fenced example of *another* project's own docs | Unchanged when it names a developer document; renamed when it names a pipeline document |
| `CONTEXT.md` / `agent-docs/features/<slug>/CONTEXT.md` (two-level glossary) | Repo-root stays; the per-feature one becomes `agent-docs/features/<slug>/CONTEXT.md` |
| `classify-size` writing `.size` / `.route` | Paths become `agent-docs/features/<slug>/.size` / `.route` |

## Definition of Done

- [ ] All 8 skills carry the pointer before their gate; the grep above is empty for every file in `files_hint`.
- [ ] `python3 scripts/validate_plugin.py` passes.
- [ ] every Hard Rule inlined above still holds
