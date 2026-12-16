---
status: Superseded
owner: "ansimov-work"
reviewers: ["Tech Lead"]
updated_at: "2026-12-15"
feature_size: "XS"
ticket: "roadmap step 0 — move pipeline documents to agent-docs/"
---

# 0002 — Recognize pipeline documents by location and template signature, and ask once about legacy ADRs

- **Status:** Superseded by [[0005-no-migration-existing-projects-move-their-documents-by-hand]]
- **Date:** 2026-12-15
- **Deciders:** ansimov-work (owner), design session

## Context

The old root `docs/` holds both pipeline documents and documents the developer wrote. The migration
must move only the former (spec AC-05, invariant "the pipeline never moves a document it did not
write"). A document counts as a pipeline document only when it sits at a known pipeline location
and has the shape the pipeline gives that document. Spec §8 left open how foundational ADRs under
`agent-docs/adr/` are told apart from hand-written ones. `survey` writes them without a fixed template
(`skills/survey/references/foundation.md`), so a hand-written ADR can look identical.

## Decision drivers

- The AC-05 invariant: never move a document the pipeline did not write.
- No silent moves: a known location without the expected shape is a separate choice (AC-05).
- Works without git history, on uncommitted files and with `auto_commit: off` (SAD §2: the project may not be a git repository).
- Few extra questions on the common path (spec Goal 2: no manual file shuffling).

## Considered options

1. **Location + template signature catalogue, and `agent-docs/adr/` as one grouped choice**: each known location has a signature taken from the template its skill writes (frontmatter keys + H1). `agent-docs/adr/` has no reliable signature, so all its ADRs are offered as one grouped choice (move all / keep all / choose per file), and the answer is remembered.
2. **Same catalogue, with git history as proof for ADRs**: an ADR moves automatically when the commit that added it has the pipeline's message form (e.g. `survey: …`); otherwise it falls back to the grouped choice.
3. **Same catalogue, with MADR shape as proof for ADRs (the spec default)**: any MADR-shaped file in `agent-docs/adr/` moves.

## Decision outcome

**Chosen:** Option 1. It is the only option that cannot move a hand-written ADR, it needs no git history, and it costs one answer per legacy project, which is remembered (ADR-0003). Option 2 adds a git dependency that still falls back to the same question on squashed or uncommitted histories. Option 3 is the silent move the open question warned about. New projects write foundational ADRs straight under `agent-docs/adr/`, so the question never comes up for them. This closes spec §8 OQ1.

## Consequences

**Positive**
- The invariant holds by construction: anything not matched by the catalogue is shown, never moved silently.
- The catalogue is data in one contract (ADR-0001); a new pipeline document type adds one row.

**Negative**
- A project whose only ADRs are `survey`'s still gets asked once.
- The catalogue must follow template changes: a template that changes its frontmatter keys must update its signature row in the same change.

**Neutral**
- A feature folder counts as a pipeline document as a whole once it holds at least one recognized file (glossary: "everything in a feature folder"); a feature folder with no recognized file is a separate choice.

## Links

- Spec: [[../spec.md]] AC-05, §8 OQ1
- SAD: [[../sad.md]] §4, §8
- Related ADR: [[0001-detect-the-old-root-at-every-stage-entry-through-one-shared-contract]], [[0003-remember-keep-in-place-choices-in-agent-docs-kept-in-place]]
