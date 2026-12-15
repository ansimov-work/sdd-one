---
status: Superseded
owner: "ansimov-work"
reviewers: ["Tech Lead"]
updated_at: "2026-12-15"
feature_size: "XS"
ticket: "roadmap step 0 — move pipeline documents to agent-docs/"
---

# 0003 — Remember keep-in-place choices in agent-docs/kept-in-place.md

- **Status:** Superseded by [[0005-no-migration-existing-projects-move-their-documents-by-hand]]
- **Date:** 2026-12-15
- **Deciders:** ansimov-work (owner), design session

## Context

When the developer chooses to keep an item under the old root (a separate-choice item from ADR-0002),
later stages must not ask again, and from then on that item counts as developer-authored (spec AC-05,
AC-06). Every stage's detection step reads this memory, so its location and format are shared by all
22 document-touching skills and by every project that has migrated. The local settings file
`.claude/sdd-one.local.md` is not an option: by convention only `config` changes it
(`skills/_shared/settings-file.md`), and it is gitignored.

## Decision drivers

- AC-05: keep-in-place choices are remembered so later stages do not ask again.
- AC-06: kept items are excluded when deciding whether both roots hold pipeline documents.
- The glossary: the old root is the developer's documentation folder, which the pipeline never writes to.
- The developer can read, review and undo a choice by hand.

## Considered options

1. **A committed Markdown list under the new root**: `agent-docs/kept-in-place.md`, one line per kept old-root path with the date and the stage that asked, staged with the migration and committed by the developer.
2. **A hidden machine-readable file under the new root**: `agent-docs/.sdd-one/kept.json`, a JSON list of kept and acknowledged paths, committed with the migration.

## Decision outcome

**Chosen:** Option 1. It travels with the repository, so teammates and fresh clones inherit the choices. It lives inside the document root the pipeline owns, and the developer can undo a choice by deleting a line. Option 2 parses more exactly, but it is hidden from the developer, awkward to edit by hand, and adds a dot-folder to a root that otherwise holds only readable Markdown documents.

## Consequences

**Positive**
- Visible, reviewable and versioned with the migration it belongs to; teammates and fresh clones inherit the choices.
- Undo is a one-line edit; the next stage then offers that item again.

**Negative**
- One more pipeline file under the root, and one more row in the recognition catalogue.

**Neutral**
- The file exists only in projects where something was kept or acknowledged; detection treats its absence as "nothing kept".
- The same file holds a second list: files already in `agent-docs/` that are not pipeline documents and that the developer acknowledged sharing the folder with (AC-01b), so the warning is given once per project, not once per stage.

## Links

- Spec: [[../spec.md]] AC-05, AC-06
- SAD: [[../sad.md]] §4, §8
- Related ADR: [[0002-recognize-pipeline-documents-by-location-and-template-signature]]
