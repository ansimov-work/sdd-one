---
status: Draft
owner: "ansimov-work"
reviewers: ["Tech Lead"]
updated_at: "2026-12-15"
feature_size: "XS"
---

# Spec — agent-docs-root

> **Glossary:** [CONTEXT](../../../CONTEXT.md) (repo root; no feature-level CONTEXT)
> **Reference module / docs / channels used:** [ADR-0006](../start/adr/0006-move-the-document-root-to-agent-docs-in-its-own-step.md), [roadmap step 0](../../roadmap.md#steps), a repo scan of every `docs/` reference in `skills/`, `agents/`, `evals/`, `scripts/` and `README.md`, and `.gitignore`.

## 1. Context

> **Scope change (2026-12-15, [ADR-0005](adr/0005-no-migration-existing-projects-move-their-documents-by-hand.md)):** no migration is
> delivered. Stages read and write only `agent-docs/`; a project started on an earlier version moves its pipeline
> documents by hand (README «Upgrading to 4.0»). **Dropped:** US-02, US-03, US-04 and AC-01b, AC-02, AC-03, AC-04,
> AC-05, AC-06, AC-07, Goal 2's «moves it on confirmation», and the §6 NFRs on migration atomicity, link integrity,
> staged renames, detection overhead and host coverage. **Kept:** AC-01, AC-08 (without the migration allowlist
> entries), AC-09, AC-10 (the README explains the manual move instead of the offer).

Every sdd-one stage writes and reads its pipeline documents under `docs/` in a developer's
project, the same folder many projects already use for their own documentation. The owner decided
(ADR-0006) that the document root becomes `agent-docs/` for the whole framework, so pipeline
documents no longer mix with the developer's own documents. Today the plugin names the old
document root 339 times across 83 files: skills, agents, evals, the README and the plugin
validator. Developers who already used sdd-one hold their roadmap, idea brief, architecture map
and feature folders under `docs/`. If the plugin simply switches roots, every stage sees their
project as empty.

Why now: the `start` feature's design (roadmap step 1) already writes every path under
`agent-docs/`, and its implementation is blocked until this step ships (ADR-0006, `start` SAD §11).

Original approach (ADR-0006, Option 1; the offer to move was later dropped, see ADR-0005): one switch to the new document root in its own step, with
no permanent dual-root read path. When a stage finds pipeline documents only under the old document
root, it offers to move them. Nothing moves without the developer's confirmation, and documents the
pipeline did not write never move. This repository's own pipeline documents move too, and the
release is versioned and documented as a layout change.

Traceability:
- ADR-0006 §Decision outcome rejected Option 2 (a legacy read path) and Option 3 (a hard switch with manual moves). ADR-0005 later chose manual moves.
- The owner removed this repository's `.gitignore` rule that ignored `agent-docs/`; before that change, pipeline documents moved there would never have been committed.
- Size: the owner classified this step XS / route quick (see `.size`, `.route`), down from the roadmap's L. The scope below is unchanged by that choice.
- Owner-accepted defaults (2026-12-15): (detection and migration defaults: Dropped (ADR-0005)) the repo-root glossary file is not a pipeline document under the root and stays where it is; the release is a major version bump.
- Clarify defaults (2026-12-15): (migration commit and unattended-run defaults: Dropped (ADR-0005)) the plugin validator scans skills, agents, evals, scripts and the README.

## 2. Goals

- Every pipeline document a stage writes or reads lives under one document root, separate from the developer's own documentation.
- A developer with an existing project keeps working after upgrading: the README tells them how to move the old layout by hand.
- The rename cannot silently regress: the plugin's own checks reject any leftover old-root pipeline path.

## 3. Non-goals

- **A permanent fallback that reads the old document root.** ADR-0006 rejected it; two roots means every stage has two code paths forever.
- **Moving or editing developer-authored documents** (e.g. a hand-written architecture doc under `docs/`). They belong to the developer; the pipeline only reads them.
- **Rewriting references to pipeline documents that live outside the document root** (e.g. links in the developer's own README). Editing the developer's files is out of scope.
- **Work-folder layout and any `start` behaviour.** That is roadmap step 1; this step only provides the root it builds on.

## 4. User stories

### US-01: Write documents under the new root

**As a** developer
**I want** every stage to write and read its pipeline documents under the new document root
**So that** they stay separate from my project's own documentation

### US-02: Notice the old layout — DROPPED (ADR-0005)

**As a** developer with a project started on an earlier sdd-one version
**I want** any stage I run to notice that my pipeline documents are still under the old document root and tell me
**So that** the stage does not treat my project as empty

### US-03: Migrate on confirmation — DROPPED (ADR-0005)

**As a** developer
**I want** to move my pipeline documents to the new document root by confirming one offer
**So that** my work continues without moving files by hand

### US-04: Keep my own documents in place — DROPPED (ADR-0005)

**As a** developer
**I want** documents the pipeline did not write to stay exactly where they are
**So that** the migration never damages my project's documentation

### US-05: Guard the rename in the plugin

**As a** plugin maintainer
**I want** every skill, agent, eval, the README and the validator to name only the new document root, and the validator to fail on a leftover old-root pipeline path
**So that** the rename cannot quietly regress in a later change

### US-06: Move this repository's own documents

**As a** plugin maintainer
**I want** sdd-one's own pipeline documents moved to the new document root with every link between them still working
**So that** the repository follows the layout it prescribes and the `start` feature can build on it

### US-07: Learn about the change on upgrade

**As a** developer
**I want** the release's version and the README to tell me the document root changed and how to move my documents
**So that** upgrading is not a surprise

## 5. Acceptance criteria

### AC-01 (US-01) — happy path

**Given** a developer's project with no pipeline documents anywhere
**When** the developer runs a stage that writes a pipeline document
**Then** the document is created under the new document root and nothing is created under the old document root

### AC-01b (US-01) — cross-context — DROPPED (ADR-0005)

**Given** the developer's project already has a folder with the new document root's name holding files that are not pipeline documents
**When** the developer runs a stage that writes a pipeline document
**Then** the stage names those files, warns once that they will share the folder with pipeline documents, and continues after the developer acknowledges, never moving or editing those files

### AC-02 (US-02) — cross-context — DROPPED (ADR-0005)

**Given** a project whose pipeline documents exist only under the old document root, written by an earlier sdd-one version
**When** the developer runs any stage that reads or writes pipeline documents
**Then** before doing its own work, the stage tells the developer it found the old layout, lists which documents would move and which would stay, and offers the migration instead of treating the project as empty

### AC-03 (US-03) — happy path — DROPPED (ADR-0005)

**Given** the stage has offered the migration and listed what would move
**When** the developer confirms
**Then** every listed pipeline document is under the new document root with its folder structure unchanged, links between moved documents still lead to the right documents, mentions of an old-root location written as plain text inside the moved documents now name the new location (documents that were not moved are never edited), folders the move left empty are removed, the stage shows a summary of what moved and what stayed and lists any references to moved documents found outside the document root without changing them, and the stage continues with its own work

### AC-04 (US-03) — authorization — DROPPED (ADR-0005)

**Given** pipeline documents exist only under the old document root
**When** the developer declines the offer, or the stage runs without anyone able to confirm (for example, an unattended run)
**Then** nothing moves, and the stage stops and explains that it needs the documents under the new document root and that running a stage where the developer can answer will offer the migration again, because only the developer may authorize moving files in their project; only a yes to the offer in the current run counts as confirmation

### AC-05 (US-04) — domain invariant — DROPPED (ADR-0005)

**Given** the old document root holds both pipeline documents and documents the developer wrote (for example, their own architecture doc)
**When** the developer confirms the migration
**Then** only pipeline documents move — a document counts as one only when it sits at a known pipeline location and has the shape the pipeline gives that document — every developer-authored document stays where it was, anything at a known pipeline location without that shape is shown to the developer as a separate choice rather than moved silently, and the developer's keep-in-place choices are remembered so later stages do not ask again (invariant: «the pipeline never moves a document it did not write»)

### AC-06 (US-03) — domain invariant — DROPPED (ADR-0005)

**Given** pipeline documents exist under both the old and the new document root, not counting items the developer chose to keep in place during an earlier migration (from then on those count as developer-authored)
**When** the developer runs any stage that reads or writes pipeline documents
**Then** each old-root document identical to its counterpart under the new document root counts as already moved, and its old copy is removed as part of the offered migration; the remaining old-root pipeline documents are offered as in AC-02, and if any same-name pair differs, AC-07 applies (invariant: «one document root per project»; this also recovers a migration that was interrupted part-way)

### AC-07 (US-03) — error — DROPPED (ADR-0005)

**Given** the developer confirmed the migration and a document with the same name but different content already exists at its destination under the new document root
**When** the migration runs
**Then** no document moves at all, existing files are not overwritten, the developer is told which documents clash and that the project is unchanged, and the stage stops as in AC-04

### AC-08 (US-05) — error

**Given** a plugin maintainer's change leaves an old-root pipeline path in a skill, agent, eval, the README or a script
**When** the maintainer runs the plugin validator
**Then** the validator fails and names each file and line holding the old path; it accepts the old root only in files on an explicit list of places that must name it (the validator itself and the README's upgrade section) and in references to developer-authored documents (for example, a project's own architecture doc), and it does not scan this repository's own pipeline documents

### AC-09 (US-06) — happy path

**Given** this step has been implemented in the sdd-one repository
**When** a plugin maintainer looks for pipeline documents and checks the links between them
**Then** the roadmap, idea brief and every feature folder are under the new document root, none remain under the old document root, and every link between them resolves

### AC-10 (US-07) — happy path

**Given** a developer upgrades from a version that used the old document root
**When** they read the release's version and the README
**Then** the major version number is higher than that of the last release using the old document root, the README names the new document root, and it explains how to move the pipeline documents by hand, that stages move nothing, and what stays in place

## 6. Non-functional requirements

| Aspect | Target | Measurement |
|---|---|---|
| Old-root pipeline paths left in plugin text | 0 (developer-authored document references excluded) | plugin validator run in CI |
| Migration atomicity — Dropped (ADR-0005) | 0 partially migrated projects after a completed or refused run: all listed documents move, or none (an interrupted run is recovered by the next stage, AC-06) | eval scenarios with an injected destination clash (AC-07) and a half-migrated project (AC-06) |
| Link integrity after migration — Dropped (ADR-0005) | 100% of links between moved documents resolve | link check over the new document root in the migration eval |
| Version-control history of moved documents — Dropped (ADR-0005) | 100% of moved tracked files appear as staged renames in the developer's working tree (moved and staged, never committed), not delete + add | eval inspects the uncommitted change set after migration |
| Old-layout detection overhead — Dropped (ADR-0005) | ≤ 1 s added to a stage start on a project with ≤ 500 pipeline documents | timed eval run |
| Host coverage — Dropped (ADR-0005) | detection + migration evals pass on all 5 supported hosts (Claude Code, Codex, Cursor, OpenCode, Copilot) | per-host eval run before release |

## 6.1 Security / privacy

> **Dropped (ADR-0005):** the permission check and the abuse cases below belong to the migration. The delivered change moves no files in a developer's project.

- **Data classification:** internal — the documents are the developer's own project files; nothing leaves the machine.
- **Personal data touched:** none.
- **AuthZ/AuthN impact:** one new permission check — files in the developer's project move only after the developer's explicit confirmation in the current session (AC-04). No unattended path moves files.
- **Abuse cases:**
  - A link inside the old document root that points outside the project: never followed; the migration moves only items inside the project.
  - A destination file that already exists: never overwritten; the whole migration is refused (AC-07).
  - A developer-authored document mistaken for a pipeline document: shown as a separate choice, never moved silently (AC-05).
- **Security review:** N/A — no new trust boundary, network access or personal data; local file moves gated by the developer's confirmation.

## 7. Metrics / KPIs

- **Old-root pipeline references in plugin text** — baseline: 339 in 83 files (2026-12-15 scan), target: 0 at release.
- **Migration eval scenarios passing** (Dropped (ADR-0005)) — baseline: 0 (none exist), target: all of pipeline-only, mixed with developer-authored documents, both roots present (half-migrated), destination clash, and new root already in use pass on every host before release.
- **Upgrade reports of "my project looks empty" or lost documents** — baseline: 0 (no release yet), target: 0 issues within 30 days of release (counted in the repository's issue tracker).
- **Pipeline documents left under the old document root in this repository** — baseline: every one (roadmap, idea brief, 2 feature folders), target: 0 when the step ships.

## 8. Open questions

- [x] Dropped (ADR-0005): no stage classifies documents. How does a stage tell a pipeline-written foundational ADR under the old root's ADR folder from an ADR the developer wrote by hand? Default now: the recognition rule in AC-05 (known location + the pipeline's ADR shape moves; anything else is a separate choice); open because a hand-written ADR can share that shape. — owner: ansimov-work, due: before sdd-one:design