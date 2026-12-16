---
status: Accepted
owner: "ansimov-work"
reviewers: ["Tech Lead"]
updated_at: "2026-12-15"
feature_size: "XS"
ticket: "roadmap step 0 — move pipeline documents to agent-docs/"
---

# 0005 — No migration: existing projects move their documents by hand

- **Status:** Accepted
- **Date:** 2026-12-15
- **Deciders:** ansimov-work (owner), during implement

## Context

ADR-0001 to ADR-0004 designed an in-stage detection and a confirmed, all-or-nothing migration of an
old `docs/` layout. They were implemented (commits e5616a4 … 93ccf4d) and then judged too much machinery
for a rename: a shared contract run by 22 skills, a recognition catalogue that must follow every
template, a remembered-choices file, and a per-host manual test. The `start` ADR-0006 had considered
this exact option («hard switch, existing projects move the folder by hand», its Option 3) and
rejected it; this decision supersedes that part of ADR-0006 for the move itself.

## Considered options

1. **Keep the migration** (ADR-0001 to 0004).
2. **Drop the migration; document a manual move in the README** — stages read only `agent-docs/`.
3. **Drop the migration, keep a read path for `docs/`** — rejected earlier by ADR-0006 (two roots forever).

## Decision outcome

**Chosen:** Option 2. The rename stays one switch with no dual-root path, and the plugin ships no code
that moves a developer's files. The cost is on upgrading developers: a project still under `docs/` looks
empty to every stage until its owner moves the folders, and the README's «Upgrading to 4.0» section says
how. The 4.0.0 major version marks the break.

## Consequences

**Positive**
- No file-moving behaviour to get wrong; nothing can move a document the pipeline did not write.
- 22 skills carry no entry pointer; no catalogue to keep in step with the templates.

**Negative**
- Upgrading projects see «no spec / no roadmap» until moved by hand; risk of «my project looks empty» reports.
- Spec AC-01b and AC-02 to AC-07 are no longer delivered (marked dropped in the spec).

## Links

- Spec: [[../spec.md]] §1 scope change
- Superseded: [[0001-detect-the-old-root-at-every-stage-entry-through-one-shared-contract]], [[0002-recognize-pipeline-documents-by-location-and-template-signature]], [[0003-remember-keep-in-place-choices-in-agent-docs-kept-in-place]], [[0004-preflight-rewrite-then-move-so-a-rerun-finishes-an-interrupted-migration]]
- Related: `start` ADR-0006
