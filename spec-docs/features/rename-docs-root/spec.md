---
status: Draft
owner: "ansimov-work"
reviewers: ["Tech Lead"]
updated_at: "2026-12-20"
feature_size: "XS"
---

# Spec — rename-docs-root

> **Glossary:** [CONTEXT](../../../CONTEXT.md) (repo root; no feature-level CONTEXT)
> **Reference module / docs / channels used:** the precedent [agent-docs-root spec](../agent-docs-root/spec.md) and its [ADR-0005](../agent-docs-root/adr/0005-no-migration-existing-projects-move-their-documents-by-hand.md), [ADR-0006](../start/adr/0006-move-the-document-root-to-agent-docs-in-its-own-step.md), the [work plan of work 001](../../work/001__rename-docs-root/work-plan.md), [roadmap](../../roadmap.md), and a repo scan (2026-12-20) of every `agent-docs` mention in `skills/`, `agents/`, `evals/`, `scripts/`, `assets/`, `README.md`, `CONTEXT.md`, `CONTRIBUTING.md`, `.claude-plugin/` and `.gitignore`.

## 1. Context

Since roadmap step 0 (version 4.0), every sdd-one stage writes and reads its pipeline documents
under `agent-docs/` in a developer's project. The folder holds specs, designs, ADRs, task
breakdowns, the roadmap and the work folders, which are the project's specification documents,
not documents about agents. The owner wants the folder name to say what it holds: the document
root becomes `spec-docs/` (owner decision, 2026-12-20). Today the plugin names `agent-docs` 420
times in 94 files: skills, agents, evals and their fixtures, the README, the glossary, the
diagrams in `assets/`, the plugin validator, `.gitignore` and the plugin manifest. This
repository's own pipeline documents (roadmap, idea brief, three feature folders and the work
folders) also sit under `agent-docs/` and mention it 342 times.

Why now: step 0 shipped four days ago, and the folder name is cheapest to change before more
projects and more pipeline documents depend on it. The `start` feature (roadmap step 1) is
still being built, and its work folders sit under the same root.

Committed approach: one switch, with no dual-root read path, no detection and no migration.
From version 4.2.0, every stage reads and writes only under `spec-docs/`. A stage does not look
for `agent-docs/` or `docs/` and never touches either. A developer whose project already holds
pipeline documents renames the folder by hand. Only this repository's own folder is renamed as
part of the change. The release is a minor version (4.2.0), the owner's choice.

Traceability:
- Owner decisions (2026-12-20, this specify run): scope is the whole document root, not only `work/`; only this repository's folder is renamed; new runs use the new name "without any additional checking"; version 4.2.0; size XS / route quick (same as step 0).
- Owner decision on versioning: semver minor for a layout change that breaks 4.x projects. Rationale: the owner judges it a minor change. The README upgrade note (US-02) is the only warning developers get.
- Precedent: the agent-docs-root spec (step 0) made the same kind of change. Its ADR-0005 (no migration, move by hand) is reused, and this time there is no detection either.
- Owner-accepted easy-depth assumptions (2026-12-20):
  - A1: in this repository, documents that record the past (shipped specs, ADRs, review reports and earlier work-log records) keep their wording. Only links and paths that must resolve are updated. Living documents (roadmap, glossary, README) are updated in full.
  - A2: the plugin validator rejects leftover pipeline paths under both previous roots (`agent-docs/` and `docs/`); its existing `docs/` check stays.
  - A3: the README gets one short "Upgrading to 4.2" note: rename `agent-docs/` (or `docs/`) to `spec-docs/` by hand; no stage detects or moves it.
  - A4: the glossary's work-folder and work-in-progress-pointer paths are renamed during implement, with the other mentions; the document-root definition was updated by this spec.
  - A5: eval fixture folders move to the new root; names of past work (the `agent-docs-root` feature folder, ADR file names, the `agent-docs-fresh-project` scenario) stay.
  - A6: no extra channels were read beyond those listed at the top.
  - A7: the roadmap records this change as step 7.
  - A8: no open questions remain (§8).

## 2. Goals

- Every pipeline document a stage writes or reads lives under one document root whose name says it holds the project's specification documents.
- The rename cannot quietly regress: the plugin's own checks reject any leftover pipeline path under the previous root.
- This repository follows the layout it prescribes, including the work in progress, without rewriting its own history.

## 3. Non-goals

- **Detecting, warning about or migrating an existing `agent-docs/` or `docs/` folder in a developer's project.** The owner chose no checks for new runs. The developer renames the folder by hand, as the README explains.
- **A fallback that also reads the previous document root.** Two roots means every stage keeps two code paths forever (ADR-0006 rejected this for step 0).
- **Rewriting the history of this repository's pipeline documents.** Earlier work-log records are append-only by contract, and shipped specs and ADRs record decisions as they were made. Only the links in them are updated so that they still resolve.
- **Renaming past feature slugs, ADR file names or eval scenario identities only because they contain `agent-docs`** (for example the `agent-docs-root` feature folder). They are names of past work, not paths a stage writes to.

## 4. User stories

### US-01: Write documents under the renamed root

**As a** developer
**I want** every stage to write and read its pipeline documents under `spec-docs/`
**So that** the folder name tells me it holds my project's specification documents

### US-02: Learn about the rename on upgrade

**As a** developer with a project started on an earlier sdd-one version
**I want** the README and the release version to tell me the document root changed and how to rename my folder by hand
**So that** my existing documents are not left behind without notice

### US-03: Guard the rename in the plugin

**As a** plugin maintainer
**I want** every skill, agent, eval, diagram, the README and the validator to name only the new document root, and the validator to fail on a leftover pipeline path under the previous root
**So that** the rename cannot quietly regress in a later change

### US-04: Move this repository's own documents

**As a** plugin maintainer
**I want** sdd-one's own pipeline documents moved to the new document root with every link between them still resolving
**So that** the repository follows the layout it prescribes

### US-05: Keep this repository's work in progress bound

**As a** plugin maintainer
**I want** this repository's work in progress, started before the rename, to keep binding to its work folder at the new location, with its log history intact
**So that** the next stage of its flow continues instead of seeing no work

## 5. Acceptance criteria

### AC-01 (US-01) — happy path

**Given** a developer's project with no pipeline documents anywhere
**When** the developer runs any stage that writes a pipeline document
**Then** the document is created under the new document root, and no folder with the previous root's name is created

### AC-02 (US-01) — domain invariant

**Given** a developer's project where one stage has written a pipeline document under the new document root
**When** the developer runs a later stage that needs that document
**Then** the later stage finds and reads it under the new document root; no stage reads from or writes to any other root (invariant: «one document root per release, shared by every reader and writer»)

### AC-03 (US-01) — authorization

**Given** a developer's project that still holds pipeline documents under the previous document root from an earlier version
**When** the developer, or an unattended run, starts any stage
**Then** the stage works only under the new document root and never moves, renames, edits or deletes anything under the previous root, because only the developer may change their project's folder layout; the stage does not check for or mention the previous root

### AC-04 (US-02) — happy path

**Given** a developer upgrades from a release that used the previous document root
**When** they read the release's version and the README
**Then** the version is higher than the last release that used the previous root, the README names the new document root wherever it shows pipeline document locations, and it states in one short upgrade note that the developer renames the previous folder by hand and that no stage detects or moves it

### AC-05 (US-03) — error

**Given** a plugin maintainer's change leaves a pipeline path under the previous document root in a skill, agent, eval, diagram, the README, the glossary or a script
**When** the maintainer runs the plugin validator
**Then** the validator fails and names each file and line holding the old path, for either previous root; it accepts the previous root only in files on an explicit list of places that must name it (the validator itself, the README upgrade note and the glossary's definition of the document root) and in references to developer-authored documents, and it does not scan this repository's own pipeline documents

### AC-06 (US-04) — happy path

**Given** this change has been implemented in the sdd-one repository
**When** a plugin maintainer looks for pipeline documents and checks the links between them
**Then** the roadmap, idea brief, every feature folder and every work folder are under the new document root, none remain under the previous root, and every link between them resolves

### AC-07 (US-05) — cross-context

**Given** this repository's work 001 is in progress when its folder moves to the new document root, with its work plan and earlier work-log records already committed
**When** the plugin maintainer runs the next stage of that work's flow
**Then** the run binds to work 001 at the new location, the work plan is unchanged, every earlier log record keeps its original wording (paths included, since records are never rewritten), and the stage appends its own record after them

## 6. Non-functional requirements

| Aspect | Target | Measurement |
|---|---|---|
| Previous-root pipeline paths left in plugin text | 0 (allowlisted files and developer-authored document references excluded) | plugin validator run locally and in CI |
| Link integrity in this repository's pipeline documents | 100% of links between pipeline documents resolve after the move | the validator's existing link check over the new document root |
| Eval regression | every eval scenario that passed before the rename still passes after it (fixtures moved to the new root) | full eval run before and after, results compared |

## 6.1 Security / privacy

- **Data classification:** internal. The documents are project files on the developer's machine; nothing leaves it.
- **Personal data touched:** none.
- **AuthZ/AuthN impact:** none added. The change only renames the folder stages write to. No stage moves or edits files outside the new root (AC-03).
- **Abuse cases:**
  - A stage silently moving or deleting a developer's previous-root folder: excluded by design. Stages never touch it (AC-03).
  - A developer-authored folder that happens to be named like the new root: stages write pipeline documents into it next to the developer's files. Accepted risk, same as step 0 (its AC-01b was dropped with the migration).
- **Security review:** N/A. There is no new trust boundary, network access or personal data, only a different folder name.

## 7. Metrics / KPIs

- **Previous-root pipeline paths in plugin text**: baseline ≤ 420 (2026-12-20 scan found 420 `agent-docs` mentions in 94 files; that count also holds non-path names of past work, which §3 keeps); target 0 pipeline paths outside the allowlist at release, as counted by the validator.
- **Pipeline documents left under the previous root in this repository**: baseline all of them (roadmap, idea brief, 3 feature folders, 1 work folder plus the work in progress pointer); target 0 when the change ships.
- **Eval scenarios passing**: baseline = the pass count of a full eval run on 4.1.0, measured before `implement` starts; target the same count or higher on 4.2.0.
- **Upgrade reports of "my project looks empty" after 4.2.0**: baseline 0 (no release yet); target 0 issues within 30 days of release that the README upgrade note does not already answer (counted in the repository's issue tracker).

## 8. Open questions

<!-- N/A: no open questions; every decision is settled by the owner (2026-12-20) or recorded as an owner-accepted easy-depth assumption in §1 Traceability. -->
