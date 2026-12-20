---
id: T12
title: "[Dropped, ADR-0005] Add the four document-root terms to CONTEXT.md: developer-authored document, recognition catalogue, template signature, kept-in-place list"
layer: "docs"
deps: []
blocks: ["T13"]
acs: []
files_hint: ["CONTEXT.md"]
owner: "ansimov-work"
estimate: "S"
context_budget: "S"
status: "done"
step: "superseded by ADR-0005 (migration dropped)"
---

# T12 — Add the document-root terms to `CONTEXT.md`

> **Dropped (ADR-0005):** this work is not part of the delivered change. The text below is the original plan.

## Place in the sequence

- **Blocked by:** — · **Blocks:** T13 — dogfood move (the repo-root glossary is final before the move) · **Wave:** 1, parallel with T1.
- **Lane:** own lane.

## Why (user story)

> **As a** developer
> **I want** documents the pipeline did not write to stay exactly where they are
> **So that** the migration never damages my project's documentation
>
> — `spec.md §4, US-04, verbatim` · full text: [spec.md](../spec.md)

This task gives «developer-authored document» and the recognition vocabulary one canonical definition, so the contract, the evals and the README use the same words.

## Inlined context

> | developer-authored document | A document under the old root that the pipeline did not write; it is read, never moved or edited (spec AC-05). *(New; add via `glossary`.)* |
> | recognition catalogue | The table in `skills/_shared/document-root.md` mapping each known pipeline location to its template signature (ADR-0002). *(New; add via `glossary`.)* |
> | template signature | The frontmatter keys and H1 a pipeline document's template writes, used to recognize it (ADR-0002). *(New; add via `glossary`.)* |
> | kept-in-place list | `agent-docs/kept-in-place.md`: old-root items the developer kept and new-root files they acknowledged; detection skips both (ADR-0003). *(New; add via `glossary`.)* |
>
> — `sad.md §12, four rows, verbatim` · full text: [sad.md](../sad.md)

> - pipeline document — a document an sdd-one stage writes and later reads back: the roadmap, idea brief, architecture map, design system, foundational ADRs and everything in a feature folder or work folder. NOT a developer-authored document (e.g. a hand-written architecture doc), which the pipeline only reads and never moves.
>
> — `CONTEXT.md, Glossary, pipeline document, verbatim` (format precedent: `- term — definition. NOT <confused-with>.`) · full text: [CONTEXT.md](../../../../CONTEXT.md)

**Fallback:** insufficient or contradicted by the code → read the named file in full
([sad.md](../sad.md) · [CONTEXT.md](../../../../CONTEXT.md)) and follow it. Do not guess.

## Data delta

No DB changes.

## API contract

Internal — no API surface.

## Acceptance criteria

### AC-05 — domain invariant

> **Given** the old document root holds both pipeline documents and documents the developer wrote (for example, their own architecture doc)
> **When** the developer confirms the migration
> **Then** only pipeline documents move — a document counts as one only when it sits at a known pipeline location and has the shape the pipeline gives that document — every developer-authored document stays where it was, anything at a known pipeline location without that shape is shown to the developer as a separate choice rather than moved silently, and the developer's keep-in-place choices are remembered so later stages do not ask again (invariant: «the pipeline never moves a document it did not write»)
>
> — `spec.md §5, AC-05, verbatim` · full text: [spec.md](../spec.md)

## Checklist

- [ ] `CONTEXT.md` `## Glossary`: four lines in the existing `- term — definition. NOT …` form, each with a NOT-reference (e.g. developer-authored document NOT a pipeline document; template signature NOT the whole template; kept-in-place list NOT the gitignored settings file).
- [ ] Check no existing entry conflicts (the `glossary` skill's both-levels rule; no feature-level CONTEXT exists).

## Edge cases

| Case | Behaviour |
|---|---|
| A term already defined differently | Stop and ask the owner; do not overwrite |
| `CONTEXT.md` itself | Stays at repo root — it is not a pipeline document under the root (spec §1) |

## Definition of Done

- [ ] The four terms exist in `CONTEXT.md` with a NOT-reference each, worded consistently with SAD §12.
- [ ] every Hard Rule inlined above still holds
