# Changelog — agent-docs-root

## agent-docs-root — pipeline documents move to `agent-docs/` (4.0.0, breaking)

**What:** every sdd-one stage now reads and writes its pipeline documents under `agent-docs/`, not `docs/`.

**Why:** pipeline documents no longer mix with a project's own documentation ([spec](spec.md) §1–§2). Stages do not offer a migration; existing projects move their documents by hand ([ADR-0005](adr/0005-no-migration-existing-projects-move-their-documents-by-hand.md)).

**How to use:** new projects need nothing. Existing projects follow [README «Upgrading to 4.0»](../../../README.md#upgrading-to-40-the-document-root) once, before running a stage.

**Operational notes:**
- Migration: manual and one-time. Until the documents are moved, a stage sees the project as having none.
- Feature flag / config: none.
- Rollback: reinstall 3.1.0 and move the documents back under `docs/`.

**Acceptance criteria delivered:** AC-01 (documents are written under the new root), AC-08 (the validator rejects leftover old-root paths), AC-09 (this repository's documents moved), AC-10 (major version and upgrade instructions).
