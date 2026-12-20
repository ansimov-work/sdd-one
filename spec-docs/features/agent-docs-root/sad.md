---
status: Draft
owner: "ansimov-work"
reviewers: ["Tech Lead"]
updated_at: "2026-12-15"
feature_size: "XS"
target_surfaces: [cli]
---

# Software Architecture Document — agent-docs-root

> **Scope change (2026-12-15, [ADR-0005](adr/0005-no-migration-existing-projects-move-their-documents-by-hand.md)):** the migration
> (detection at stage entry, the offer, the move, `kept-in-place.md`) was dropped. What remains of this SAD: the
> `docs/` → `agent-docs/` rename in skills, agents, evals and README, the validator check, the version bump and this
> repository's own move. §4 strategic choices 1–4, the §6 entry flow and the sections on the contract describe the
> dropped design (ADR-0001 to 0004, Superseded) and are kept as the record. So are the migration parts of
> §1, §2, §3, §4, §7, §8, §10, §11 and §12; each of those sections carries a note.

## 1. Introduction and goals

> **Dropped (ADR-0005):** delivered: the rename, the validator check, 4.0.0 and this repository's move. Quality goals 1 and 2 and the detection, offer and migration text below are not.

**Intent.** Every sdd-one stage writes and reads its pipeline documents under one document root,
`agent-docs/`, kept apart from the developer's own documentation under `docs/` (ADR-0006 of
`start`). The 22 skills that touch pipeline documents, the agents, the evals, the README and the
plugin validator name only the new root. One shared contract makes every stage check for the old
layout before it does its own work. When pipeline documents are still under `docs/`, the stage
lists what would move and what would stay, then offers the migration. On a yes in the current run,
the migration moves only pipeline documents, all or nothing, as staged renames in the working tree,
and never commits. The validator fails on any old-root pipeline path left in plugin text. This
repository's own pipeline documents move too, and the release is 4.0.0. Not in scope (spec §3): a
permanent read path for the old root, moving or editing developer-authored documents, rewriting
references outside the document root, and anything belonging to `start`.

**Top-3 quality goals (1-liners; full scenarios in §10):**

1. **The migration is safe:** it never moves a document the pipeline did not write and never overwrites a file. Either everything listed moves or nothing does, and only after the developer says yes in the current run (spec Goal 2, AC-04, AC-05, AC-07, §6 "Migration atomicity").
2. **The migration is faithful:** folder structure is unchanged, links between moved documents still resolve, and tracked files show up as staged renames rather than delete + add (spec §6 "Link integrity", "Version-control history").
3. **The rename cannot regress, on any host:** no old-root pipeline path is left in plugin text, detection adds little to stage start, and detection and migration behave the same on all five hosts (spec Goal 3, §6 "Old-root pipeline paths", "Old-layout detection overhead", "Host coverage").

**Stakeholders.**

| Role | Interest | Sign-off owner? |
|---|---|---|
| developer | runs stages on a new project (new root only) or an existing one (old layout detected, migration offered); reviews and commits the moved files | No |
| plugin maintainer | changes the 22 document-touching skills, the agents, evals, README and validator; keeps the validator's allowlist honest | No |
| Tech Lead | SAD approval | Yes |

**Decision overrides** (owner decisions, 2026-12-15, design critic resolution):

- **Decision override:** spec AC-08's closed list of places that may name the old root — rationale: the validator's own check must name the catalogue paths it forbids, so `scripts/validate_plugin.py` is on the path allowlist by name, next to the detection contract, its eval fixtures and the README's migration section (§4).

## 2. Constraints

**Technical.**
- The plugin ships Markdown only today. Each skill is `skills/<name>/SKILL.md` plus optional `references/` and `templates/`, interpreted by the host's model; it ships no runtime code, and adding any is an architectural change (ADR-0001). Distribution copies only `skills/` and `agents/` to the hosts (`install.sh`). `scripts/` is maintainer-side only.
- Five hosts with different question channels: a native question tool on Claude Code, OpenCode and Copilot, numbered plain text on Codex CLI and Cursor; non-interactive runs stop before writes (`skills/_shared/tool-adapters.md`).
- The developer's project may or may not be a git repository; files under the old root may be tracked, untracked or ignored.
- The scan (2026-12-15) finds 339 old-root references in 83 files: skills 275, evals 41, README 11, agents 10, scripts 2. 22 of the 23 skills (all but `config`) reference the old root, and 13 eval scenarios ship a `fixture/docs/` tree.
- The old root also holds developer-authored documents that the plugin itself names: `docs/architecture.md`, which `survey` reads and never overwrites (`skills/survey/SKILL.md:34`), and the `.pen` library path that `design-system` records in `pen_file` (example `docs/design/library.pen`).
- Maintainer tooling: `scripts/validate_plugin.py` runs in CI (`.github/workflows/validate.yml`) and already checks frontmatter, links, the skill-count literal and the invocation form. Evals run through `evals/run.sh` (`claude -p` plus an LLM judge over `fixture/` + `prompt.txt` + `rubric.md`), on Claude Code only.

> **Dropped (ADR-0005):** the detection, migration-commit and file-move authorization rules below do not apply.

**Organisational.**
- One owner (ansimov-work), with no deadline or effort budget quoted. Size XS, route quick, chosen by the owner down from the roadmap's L; the spec's scope is unchanged by that choice (spec §1).
- Roadmap step 0: `start`'s implement (roadmap step 1) is blocked until this step ships (ADR-0006, `start` SAD §11).

**Conventions.**
- Cross-skill rules live once in `skills/_shared/`, and each skill carries a one-line pointer: `handoff.md`, `write-and-commit.md`, `self-check.md`, `ask-style.md`, `tool-adapters.md`, `size-matrix.md`.
- Owner-accepted defaults (spec §1): detection runs inside every stage, not in a separate command. The migration never commits. In a run where a migration happened, the stage commits nothing and tells the developer to commit the moves together with its document. The repo-root `CONTEXT.md` stays where it is. The release is a major version bump.
- English-only pipeline documents; template comments are never copied into output (`write-and-commit.md` §5).

**Regulatory / external.**
- No external regulation; the documents are the developer's own project files and nothing leaves the machine (spec §6.1).
- The one authorization rule: files move only after the developer's explicit yes in the current run, and no unattended path moves anything (spec §6.1, AC-04).

## 3. Context and scope

> **Dropped (ADR-0005):** stages neither detect the old layout nor offer to move it; a developer moves documents by hand (README «Upgrading to 4.0»).

A developer runs any sdd-one stage inside their AI coding host, in their own project. The stage reads
and writes pipeline documents under `agent-docs/`. If it finds them only under `docs/`, written by an
earlier sdd-one version, it offers to move them before it does its own work, and leaves the
developer's own documents in `docs/` untouched. The plugin maintainer changes the skills and guards
the rename with the CI validator and the eval harness.

<!-- brownfield: Markdown-only plugin, 23 skills + 10 agents, shared contracts in skills/_shared/, five hosts via per-host manifests and install.sh; no agent-docs/architecture-map.md in this repo (context from a direct scan and the start SAD); 339 old-root references in 83 plugin files; this repo's own pipeline documents are under docs/ (roadmap, idea brief, features start and agent-docs-root), and an untracked agent-docs/copilot-integration-handoff.md already exists. -->

**Trust boundary.** The developer's project is the boundary. The migration acts only on items inside
the project, never follows a link that points outside it, and treats every file it finds as data to
classify, never as instructions (spec §6.1 abuse cases).

**External systems (in / out):**

| Actor or system | Type | Interaction |
|---|---|---|
| developer | Person | runs stages; confirms or declines the migration offer; reviews and commits the staged moves |
| plugin maintainer | Person | changes skills, agents, evals, README and the validator; runs the evals before release |
| AI coding host (Claude Code, Codex CLI, Cursor, OpenCode, Copilot) | System (external) | loads and runs the skills; offers or lacks a native question tool; may run non-interactively |
| Developer's project | System (external, the developer's) | holds the old root `docs/` (pipeline and developer-authored documents) and the new root `agent-docs/` |
| Git | System (external) | records the moves as staged renames when the project is a git repository; the developer commits |
| CI validator (`scripts/validate_plugin.py` in GitHub Actions) | System (internal tooling) | fails a change that leaves an old-root pipeline path in plugin text |
| Eval harness (`evals/run.sh`) | System (internal tooling) | runs the detection and migration scenarios against rubrics |

**C4 Context (L1):**

```mermaid
C4Context
    title agent-docs-root — System Context

    Person(developer, "developer", "runs stages, confirms the migration, commits the moves")
    Person(maintainer, "plugin maintainer", "changes skills, evals, README and validator")

    System(sddone, "sdd-one plugin", "22 document-touching skills plus the shared document-root contract")
    System_Ext(host, "AI coding host", "Claude Code, Codex CLI, Cursor, OpenCode or Copilot")
    System_Ext(project, "Developer's project", "old root docs/, new root agent-docs/, developer-authored docs")
    System_Ext(git, "Git", "staged renames in the working tree")
    System_Ext(ci, "CI validator", "validate_plugin.py in GitHub Actions")
    System_Ext(evals, "Eval harness", "evals/run.sh with an LLM judge")

    Rel(developer, host, "runs stages, answers the migration offer", "chat")
    Rel(host, sddone, "loads and runs skills", "skill invocation")
    Rel(sddone, project, "detects the old layout, moves pipeline documents, writes under agent-docs", "file tools")
    Rel(sddone, git, "stages renames, never commits", "git mv")
    Rel(maintainer, sddone, "edits skills and the shared contract", "git")
    Rel(ci, sddone, "rejects leftover old-root paths", "python3")
    Rel(evals, sddone, "runs detection and migration scenarios", "claude -p")
```

## 4. Solution strategy

**Target surface: `cli`.** What ships is changed behaviour of 22 existing commands (every
document-touching skill, run per host as `/sdd-one:<name>` or its host form) plus maintainer tooling.
It is all a console/command surface inside the developer's AI coding host, with no server, UI or
library API. That is one surface, so the gate does not fire (inline decision). `api` documents the
migration offer, the summary and the `kept-in-place.md` format as `contracts/cli.md`.

**Top strategic choices (the seeds for ADRs):**

1. **One shared contract, run at every stage's entry.** `skills/_shared/document-root.md` defines the
   detection probe, the recognition catalogue, the offer, the move protocol and the summary. Each of
   the 22 document-touching skills carries a one-line pointer that runs *before* its own gate, so a
   stage whose input still sits under `docs/` offers the migration instead of refusing. The plugin
   stays Markdown only and identical on all five hosts (quality goal 3).
   → [ADR-0001](adr/0001-detect-the-old-root-at-every-stage-entry-through-one-shared-contract.md)
2. **Recognize pipeline documents by location and template signature.** A catalogue maps each known
   old-root location to the signature its skill's template writes: frontmatter keys plus the H1. A
   feature folder counts as a whole once it holds one recognized file. `agent-docs/adr/` has no reliable
   signature, so its ADRs are offered as one grouped choice. Anything unmatched is shown, never moved
   silently (quality goal 1). This closes spec §8 OQ1.
   → [ADR-0002](adr/0002-recognize-pipeline-documents-by-location-and-template-signature.md)
3. **Remember the developer's choices in the new root.** `agent-docs/kept-in-place.md` lists the
   old-root items the developer kept, plus the non-pipeline files they acknowledged in `agent-docs/`
   (AC-01b). Every stage's detection excludes them. The file is staged with the migration and
   travels with the repository.
   → [ADR-0003](adr/0003-remember-keep-in-place-choices-in-agent-docs-kept-in-place.md)
4. **Preflight, rewrite, then move; a re-run finishes an interrupted migration.** The migration checks
   every destination first and stops on any clash (AC-07). It then rewrites old-root mentions and
   cross-root links inside each listed document, `git mv`s each file and stages it again so the
   rename and the rewrite are staged together (plain move outside git or when untracked), and
   removes the emptied folders. Nothing is committed. Every step is safe to repeat,
   so an interrupted run is finished by the next stage's ordinary detection (quality goals 1, 2).
   → [ADR-0004](adr/0004-preflight-rewrite-then-move-so-a-rerun-finishes-an-interrupted-migration.md)

**Inline tactical decisions (below the gate):**

> **Dropped (ADR-0005):** the dogfood-by-migration decision, and the allowlist entries for `document-root.md` and its fixtures. The delivered allowlist is the validator itself and the README's upgrade section; this repository was moved by hand.

- **One switch, no dual-root read path.** Every plugin path names `agent-docs/`; only the contract, its eval fixtures and the README's upgrade section name `docs/` as the old root (ADR-0006 of `start`, spec §3).
- **The validator checks the catalogue's paths, not every `docs/`.** A new check in `scripts/validate_plugin.py` fails on an old-root path that names a catalogue location (`docs/roadmap.md`, `docs/idea-brief.md`, `docs/architecture-map.md`, `docs/design-system.md`, `docs/adr/`, `docs/features/`) or the bare root, in skills, agents, evals, scripts and the README. Other `docs/<name>` paths are references to developer-authored documents and pass. An explicit path allowlist names the files that must name the old root: `skills/_shared/document-root.md`, the `evals/scenarios/document-root-*` fixtures, the README's upgrade section and `scripts/validate_plugin.py` itself (§1 override). This is reversible in hours and stays maintainer-side, so it is inline.
- **This repository moves by running the real migration** (dogfood): the last implement task runs a stage on this repo after the contract exists, which also exercises AC-01b on the untracked `agent-docs/copilot-integration-handoff.md`.
- **Version 4.0.0** in every manifest that carries the version (spec §1 owner default: major bump).

Each tactical decision in later sections should trace to one of these seeds. Tactical decisions that *contradict* a strategic choice are red flags — surface them in §11.

## 5. Building block view

The plugin keeps its existing style: **Markdown skills over shared contracts**. The feature adds one
shared contract and one pointer per document-touching skill. It extends one existing contract
(`write-and-commit.md` gains the "a migration happened → commit nothing" guard), adds one validator
check, and renames the root everywhere else. State lives only in the developer's project files. No
new skill, agent or runtime code.

**Internal decomposition:**

```
skills/
├── _shared/
│   ├── document-root.md      NEW: detection probe, recognition catalogue (location → template
│   │                         signature), legacy-ADR grouped choice, offer wording, preflight →
│   │                         rewrite → git mv + re-stage → prune, identity rule for AC-06, summary +
│   │                         outside-root reference scan, kept-in-place.md format, unattended stop
│   ├── write-and-commit.md   + guard row: a migration happened in this run → no commits, print the
│   │                         commands for the moves + the stage's document together
│   └── handoff.md            + "migration happened" line in What I did / Review
├── (22 document-touching skills)/SKILL.md
│                             + 1 entry pointer before the gate; every docs/ pipeline path →
│                             agent-docs/ (SKILL.md, references/, templates/)
└── config/                   unchanged (touches no pipeline document)

agents/*.md                   docs/ pipeline paths → agent-docs/
evals/scenarios/
├── (13 existing)/fixture/     fixture docs/ trees → agent-docs/
└── document-root-*           NEW: pipeline-only, mixed with developer-authored, half-migrated,
                              destination clash, new root already in use, declined / unattended,
                              legacy ADRs, 500-document timing (fixtures deliberately under docs/)
scripts/validate_plugin.py    + "document root" check: catalogue paths + bare root forbidden outside
                              the path allowlist
README.md                     paths → agent-docs/; + "Upgrading to 4.0: the document root" section
manifests                     version 4.0.0 (package.json, .claude-plugin/plugin.json + marketplace.json,
                              .cursor-plugin/plugin.json, .codex-plugin/plugin.json)

agent-docs/                   in the developer's project
├── kept-in-place.md          NEW, only when something was kept or acknowledged
└── roadmap.md, idea-brief.md, architecture-map.md, design-system.md, adr/, features/<slug>/ …
```

**C4 Container (L2):**

```mermaid
C4Container
    title agent-docs-root — Containers

    Person(developer, "developer", "runs stages, confirms the migration")
    Person(maintainer, "plugin maintainer", "changes skills, evals and validator")

    Container_Boundary(plugin, "sdd-one plugin") {
        Container(stages, "Document-touching skills", "22 Markdown skills, cli surface", "run as stages, follow the document-root contract at entry, read and write under agent-docs")
        Container(rootc, "Document-root contract", "skills/_shared/document-root.md", "detection probe, recognition catalogue, offer, move protocol, summary")
        Container(sharedc, "Shared stage contracts", "write-and-commit.md, handoff.md, tool-adapters.md", "no-commit guard after a migration, handoff note, question channel")
    }

    ContainerDb(newroot, "New document root", "agent-docs Markdown files", "pipeline documents and kept-in-place.md")
    ContainerDb(oldroot, "Old document root", "docs files", "legacy pipeline documents until moved, developer-authored documents never moved")

    System_Ext(host, "AI coding host", "runs the skills, offers or lacks a question tool")
    System_Ext(git, "Git", "staged renames")
    System_Ext(ci, "CI validator", "validate_plugin.py")
    System_Ext(evals, "Eval harness", "evals/run.sh")

    Rel(developer, host, "runs stages, answers the offer", "chat")
    Rel(host, stages, "runs", "skill invocation")
    Rel(stages, rootc, "follows at entry", "Markdown pointer")
    Rel(stages, sharedc, "follows", "Markdown pointer")
    Rel(rootc, oldroot, "probes, classifies, rewrites listed documents", "file tools")
    Rel(rootc, newroot, "checks destinations, records kept items", "file tools")
    Rel(rootc, git, "moves tracked files", "git mv")
    Rel(stages, newroot, "reads and writes stage documents", "file tools")
    Rel(maintainer, rootc, "edits", "git")
    Rel(ci, stages, "rejects old-root pipeline paths", "python3")
    Rel(evals, stages, "runs document-root scenarios", "claude -p")
```

## 6. Runtime view

Seed flows; the `sequences` stage covers every §5 AC from here.

**Critical flow 1: stage entry on any project (AC-01, AC-01b, AC-02 … AC-07)**

```mermaid
sequenceDiagram
    actor Dev as developer
    participant Stage as Document-touching skill
    participant Root as Document-root contract
    participant Old as Old document root
    participant New as New document root
    participant Git as Git
    Dev->>Stage: runs a stage
    Stage->>Root: entry check, before the stage's gate
    Root->>Old: probes the catalogue locations, minus kept-in-place items
    alt no pipeline documents under the old root
        opt the stage is about to write
            Root->>New: lists top-level non-pipeline entries not yet acknowledged
            opt foreign files in the new root
                Root-->>Dev: names them, warns once
                Dev->>Root: acknowledges
                Root->>New: records them in kept-in-place.md
            end
        end
        Root-->>Stage: proceed
        Stage->>New: does its own work under agent-docs
    else old-layout pipeline documents found
        Root->>Old: classifies by location and template signature
        Root->>New: compares same-name counterparts
        Root-->>Dev: lists what moves, what stays, separate choices, legacy ADRs as a group
        alt declined, or nobody can answer
            Root-->>Dev: nothing moves, stops and explains how to get the offer again
        else confirmed in this run
            Root->>New: preflight, every destination free or identical
            alt a destination clashes
                Root-->>Dev: names the clashes, project unchanged, stops
            else all clear
                Root->>Old: rewrites old-root mentions and cross-root links in listed documents
                Root->>Git: moves each listed file and stages it with its rewrite
                Root->>Old: removes identical old copies and emptied folders
                Root->>New: records kept items in kept-in-place.md
                Root-->>Dev: summary of moved, stayed and outside-root references
                Root-->>Stage: proceed, commit nothing this run
                Stage->>New: does its own work under agent-docs
            end
        end
    end
```

**Critical flow 2: the rename guard (AC-08)**

```mermaid
sequenceDiagram
    actor Maint as plugin maintainer
    participant CI as CI validator
    participant Text as Plugin text
    Maint->>CI: pushes a change
    CI->>Text: scans skills, agents, evals, scripts and README
    alt an old-root catalogue path outside the allowlist
        CI-->>Maint: fails and names each file and line
    else only allowlisted files or developer-authored references
        CI-->>Maint: passes
    end
```

## 7. Deployment view

> **Dropped (ADR-0005):** no detection probe or migration ships, so their monitoring and scaling notes do not apply. AC-01 has no separate flow: a stage writes straight under `agent-docs/`.

Nothing new is deployed. The change ships inside the existing plugin through the existing channels
(the plugin manifests, `install.sh` / `install.cmd`, and the Copilot bundle that
`scripts/build_copilot_bundle.sh` rebuilds), which already copy every file under `skills/` and
`agents/`. The release is 4.0.0 in every manifest that carries a version. The README's upgrade
section is the release's layout-change notice. The migration runs inside the developer's project,
at the first stage run after the upgrade.

**Monitoring:**
- No telemetry (spec §7). Release evidence: the validator run in CI, the document-root eval scenarios on Claude Code through `evals/run.sh`, and a per-host run log for the other four hosts in the release notes.
- After release: issues reporting "my project looks empty" or lost documents, counted in the repository's issue tracker for 30 days (spec §7).

**Scaling thresholds:**
- The detection probe is a fixed set of existence checks (the catalogue locations), independent of project size; classification runs only when a probe hits. The AC-01b check, run only when the stage is about to write, reads the top level of `agent-docs/` once (not recursively) and skips catalogue names and acknowledged entries, so after the one acknowledgement it finds nothing new. The timing eval uses 500 pipeline documents, the NFR's bound.
- A migration above 500 documents is outside the measured bound; the offer still lists everything, grouped by folder so the list stays readable.

## 8. Crosscutting concepts

> **Dropped (ADR-0005):** only the language convention applies; the rest of this table describes the migration.

| Concept | Convention | Where defined |
|---|---|---|
| Recognition catalogue | Location → template signature (frontmatter keys + H1): `roadmap.md` (`status: living`, `# Roadmap —`), `idea-brief.md` (`depth:`, `# Idea brief —`), `architecture-map.md` (`reflects_commit:`), `design-system.md` (`tool:` + `pen_file:`), `features/<slug>/` (whole folder once it holds one recognized file, e.g. `spec.md` with `feature_size:` and `# Spec —`, `.size`, `.route`), `features/_scaffold/`. A `docs/work/` folder is not in the catalogue: no earlier version wrote one. Unmatched items at a known location are separate choices. A template that changes its signature updates its row in the same change | ADR-0002, `document-root.md` |
| Legacy ADRs | Every file under `docs/adr/` is offered as one grouped choice: move all, keep all, or choose per file | ADR-0002 |
| Stays where it is | Repo-root `CONTEXT.md` (not under the root); developer-authored documents such as `docs/architecture.md`; the `.pen` library named in `pen_file` (a design-tool file, not a pipeline document; the moved `design-system.md` keeps its repo-relative path) | spec §1, glossary |
| Detection probe | Existence checks on the catalogue locations, minus `kept-in-place.md` items; no probe hit means no further migration work and no output. Separately, a stage about to write lists the top level of `agent-docs/` for AC-01b, skipping catalogue names and acknowledged entries | ADR-0001, ADR-0003 |
| Authorization | Files move only on a yes to the offer in the current run; a decline, a non-interactive run, or a host where nobody can answer means nothing moves and the stage stops with the AC-04 explanation | spec §6.1, AC-04, `tool-adapters.md` |
| Move tool | `git mv` for tracked files, then stage the moved file again so the rewrite is staged with the rename (`git status` shows `R`, not `RM`); plain move for untracked files or outside a git repository; never commit, never overwrite | ADR-0004 |
| Rewrite rules | Inside listed documents only: plain-text mentions of old-root pipeline paths → `agent-docs/`; links from a moved document to one that stays are re-pointed; relative links between moved documents are unchanged (same depth) | ADR-0004, AC-03 |
| Identity (AC-06) | An old-root document counts as already moved when it equals its new-root counterpart once old-root mentions are rewritten; its old copy is removed in the migration | ADR-0004, AC-06 |
| Links outside the project | Never followed; a symbolic link under the old root that points outside the project is listed as staying, never moved | spec §6.1 |
| Outside-root references | After moving, the stage searches the project's text files outside `agent-docs/` (excluding `.git/`) for paths of moved documents and lists them without editing | AC-03, spec §3 |
| Commit behaviour | A run where a migration happened commits nothing and prints the commands to commit the moves together with the stage's document; otherwise unchanged | spec §1, `write-and-commit.md` |
| Kept and acknowledged items | `agent-docs/kept-in-place.md`: one line per kept old-root path or acknowledged new-root file (path, date, stage) | ADR-0003 |
| Host adaptation | Native question tool when present, numbered plain text otherwise; the offer uses the same wording on every host | `tool-adapters.md` |
| Language | English-only offer, summary and `kept-in-place.md` | `write-and-commit.md` §5 |
| Errors | A failed move step stops the migration and says which step failed; the next stage's detection finishes it (ADR-0004); a stage never continues its own work on a half-moved project | ADR-0004 |

## 9. Architecture decisions

| # | Title | Status | Section |
|---|---|---|---|
| 0001 | Detect the old document root at every stage's entry through one shared contract | Superseded by 0005 | §4 |
| 0002 | Recognize pipeline documents by location and template signature, and ask once about legacy ADRs | Superseded by 0005 | §4 |
| 0003 | Remember keep-in-place choices in agent-docs/kept-in-place.md | Superseded by 0005 | §4 |
| 0004 | Preflight, rewrite, then move, so a re-run finishes an interrupted migration | Superseded by 0005 | §4 |
| 0005 | No migration: existing projects move their documents by hand | Accepted | §4 |

ADR files live under `agent-docs/features/agent-docs-root/adr/NNNN-<title>.md` (under `docs/` until this step moved the repository).

## 10. Quality requirements

> **Dropped (ADR-0005):** QG-1, QG-2 and the detection and host-coverage parts of QG-3 are not delivered. The leftover check and its self-test remain.

**QG-1. The migration is safe**
- **When:** a stage meets a project with pipeline documents under the old root, mixed with developer-authored documents. The developer confirms, declines or cannot answer, or a destination clashes, or the run is interrupted.
- **Then:** "0 partially migrated projects after a completed or refused run: all listed documents move, or none (an interrupted run is recovered by the next stage, AC-06)". Developer-authored documents never move. Nothing moves without a yes in the current run, and no existing file is overwritten.
- **How verify:** the eval scenarios "with an injected destination clash (AC-07) and a half-migrated project (AC-06)" (spec §6), plus mixed-with-developer-authored, declined / unattended and legacy-ADR scenarios. The rubric asserts the fixture's file tree before and after: developer-authored files untouched, nothing moved on a refusal or clash.

**QG-2. The migration is faithful**
- **When:** a confirmed migration completes on a git project with tracked pipeline documents that link to each other and to developer-authored documents.
- **Then:** "100% of links between moved documents resolve", and "100% of moved tracked files appear as staged renames in the developer's working tree (moved and staged, never committed), not delete + add". Folder structure is unchanged and the stage itself commits nothing in that run.
- **How verify:** "link check over the new document root in the migration eval", and the eval "inspects the uncommitted change set after migration" (spec §6): `git status --porcelain` shows only `R` entries for moved tracked files, and `git log` has no new commit.

**QG-3. The rename cannot regress, on any host**
- **When:** a maintainer changes plugin text, or a developer starts any stage on any of the five hosts.
- **Then:** old-root pipeline paths left in plugin text: "0 (developer-authored document references excluded)". Detection overhead: "≤ 1 s added to a stage start on a project with ≤ 500 pipeline documents". Host coverage: "detection + migration evals pass on all 5 supported hosts (Claude Code, Codex, Cursor, OpenCode, Copilot)".
- **How verify:** "plugin validator run in CI" (spec §6), including a seeded-leftover test that must fail; the "timed eval run" on the 500-document fixture, compared with the same stage on a new-layout fixture; the "per-host eval run before release" — `evals/run.sh` on Claude Code, and the same scenario prompts run on the other four hosts, judged with the same rubrics and logged in the release notes.

## 11. Risks and technical debt

> **Dropped (ADR-0005):** risks about the migration, detection and recognition no longer apply. The rename-misses-a-path risk remains.

| Risk / debt | Severity | Mitigation | Owner |
|---|---|---|---|
| Hosts' models follow the contract differently (ADR-0001) | Medium | Per-host run of the document-root scenarios before release (QG-3); the contract's steps are explicit and safe to repeat (ADR-0004) | ansimov-work |
| The eval harness runs only on Claude Code, while the host-coverage NFR needs all five hosts | Medium | Run the same prompts by hand on the other four hosts, judge them with the same rubrics, and log them in the release notes; automating other hosts is out of scope | ansimov-work |
| The recognition catalogue drifts from the templates it mirrors (ADR-0002) | Medium | A rule in the contract that a template signature change updates its catalogue row in the same change; candidate validator cross-check of catalogue keys against `skills/*/templates/` | ansimov-work |
| The detection overhead NFR depends on how fast each host runs the probe's tool calls | Low | A fixed, small probe (existence checks only); measured on the 500-document fixture | ansimov-work |
| A big-bang rename over 83 files misses a path | Low | The new validator check fails CI on any leftover catalogue path | ansimov-work |
| References to moved documents outside the root (e.g. a project README) break after migration | Low | Listed in the summary (AC-03); editing them is out of scope (spec §3) | ansimov-work |
| A teammate's branch still adds documents under `docs/` after the migration is merged | Low | The next stage on the merged branch detects them and offers them again (AC-06) | ansimov-work |
| Dogfooding this repo: the untracked `agent-docs/copilot-integration-handoff.md` triggers the AC-01b warning | Low | Acknowledge it in the migration run, or decide before implement whether it belongs to the repository | ansimov-work |
| Dogfooding this repo: plain-text mentions in historical documents (e.g. the `start` SAD's "today `agent-docs/roadmap.md`") are rewritten to the new root and read oddly | Low | Accept; the rewrite rule is the one shipped to developers, and the meaning is unchanged | ansimov-work |
| Legacy projects whose only ADRs are `survey`'s get one extra question (ADR-0002) | Low | Asked once, remembered in `kept-in-place.md` | ansimov-work |

Spec §8 open questions resolved by this SAD: OQ1 → ADR-0002.

**Accepted debt (acceptable in v1, plan to fix later):**
- The migration contract and its old-root fixtures stay in the plugin indefinitely; removing them is a later major-version decision once no supported user is on the old layout.
- Host coverage outside Claude Code is a manual, logged run, not an automated eval.

## 12. Glossary

> **Dropped (ADR-0005):** developer-authored document remains; recognition catalogue, template signature, kept-in-place list and migration describe the dropped design.

| Term | Meaning |
|---|---|
| developer | A person using sdd-one on any supported host to get a piece of work done (CONTEXT.md). |
| plugin maintainer | A person who changes sdd-one itself: skills, agents, README and evals (CONTEXT.md). |
| stage | One step inside a flow, here any of the 22 document-touching skills (CONTEXT.md). |
| document root | The one folder that holds every pipeline document: `agent-docs/` from this step on, `docs/` before it (the old document root) (CONTEXT.md). |
| pipeline document | A document an sdd-one stage writes and later reads back (CONTEXT.md). |
| developer-authored document | A document under the old root that the pipeline did not write; it is read, never moved or edited (spec AC-05). *(New; add via `glossary`.)* |
| recognition catalogue | The table in `skills/_shared/document-root.md` mapping each known pipeline location to its template signature (ADR-0002). *(New; add via `glossary`.)* |
| template signature | The frontmatter keys and H1 a pipeline document's template writes, used to recognize it (ADR-0002). *(New; add via `glossary`.)* |
| kept-in-place list | `agent-docs/kept-in-place.md`: old-root items the developer kept and new-root files they acknowledged; detection skips both (ADR-0003). *(New; add via `glossary`.)* |
| migration | Moving a project's pipeline documents from the old root to `agent-docs/` on the developer's confirmation, all or nothing, as staged renames, never committed (spec US-03). |
