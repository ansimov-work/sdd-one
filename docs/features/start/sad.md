---
status: Draft
owner: "ansimov-work"
reviewers: ["Tech Lead", "Security Lead"]
updated_at: "2026-12-15"
feature_size: "XL"
target_surfaces: [cli]
---

# Software Architecture Document — start

## 1. Introduction and goals

**Intent.** `start` gives every developer one way into sdd-one: describe a piece of work (or be
asked), get one of seven work types proposed with a one-line reason, override it if needed,
approve a short plain-language plan, and be handed to the matching flow. On approval `start`
creates a work folder `agent-docs/work/NNN__<short-name>/` holding the approved work plan (written
once), an append-only work log (one immutable record per finished or skipped stage) and a work status
(running summary, current point of work, stop reason — the only rewritten file), and names it as the
single active work in `agent-docs/work/work_in_progress`. The 18 skills that can be a stage of a flow
become flow-aware in a *read + record* sense only: when the active work's plan is valid and the run
*matches* it (the skill is a stage of its flow and, for slug-taking skills, the slug equals the plan's
feature), the first stage reuses what the plan knows and every stage, on its handoff, appends its
record and rewrites the status; otherwise the run is direct use and behaves exactly as today. Per-flow behaviour adaptation, the task / refactor / spike flows and a
`resume` command are out of scope (spec §3).

**Top-3 quality goals (1-liners; full scenarios in §10):**

1. **Direct use is untouched** — a skill run with no active work, or one it does not match, asks, writes and hands off exactly as before (spec Goal 3, AC-17).
2. **The work log is trustworthy** — records immutable, log and status current after every finished stage, written only by the work they belong to (the one carve-out: `start` marks a paused work's status — override 5), and always read as data, never as instructions (spec Goal 2, AC-14…AC-18, AC-23, AC-24, §6.1).
3. **One short way in on every host** — few answers, a short plan, an accurate first proposal, every one of the seven work types reachable with or without a native question tool (spec Goal 1, §6).

**Stakeholders.**

| Role | Interest | Sign-off owner? |
|---|---|---|
| developer | starts work through `start`; reads the work plan and work log; runs skills directly as today | No |
| plugin maintainer | changes the 18 flow-aware skills, `skills/_shared/`, the README and the evals; keeps the menu and README in sync | No |
| Security Lead | reviews the new trust boundary — work plan and work log as inputs to every flow-aware skill (spec §6.1 "Security review: Required") | Yes (security review) |
| Tech Lead | SAD approval | Yes |

**Decision overrides** (owner decisions, 2026-12-15, design session — where these and the spec
disagree, these win for every downstream stage):

- **Decision override:** spec §1 and the glossary's "work identity … every flow-aware handoff passes on" — rationale: the owner chose a single pointer file `agent-docs/work/work_in_progress`; a run binds to the active work by matching it, and handoff commands stay as today (ADR-0002).
- **Decision override:** spec AC-18 ("two pieces of work are in progress") — rationale: the owner chose one work in progress at a time; `start` asks to pause the active work before beginning another, and a paused work records nothing until re-activated (ADR-0002).
- **Decision override:** the spec's single work log with rewritten summary parts (AC-14, AC-24, glossary "work log") — rationale: the owner asked for immutable records in their own file; the log is `work-log.md` (records only) plus `work-status.md` (running summary, current point, stop reason); AC-14, AC-15 and AC-24 hold unchanged in substance (ADR-0005).
- **Decision override:** every `docs/…` path in the spec — rationale: the owner moved the pipeline document root to `agent-docs/` for the whole framework, delivered by its own roadmap step before this feature's implement (ADR-0006).
- **Decision override:** spec AC-18 "never in the other one" — rationale: carve-out from the one-work rule: when `start` pauses the active work it rewrites only that work's `work-status.md` (state `paused`, why, by which new work) and commits it with its own set; it never writes the paused work's log or plan (ADR-0002, ADR-0004).
- **Decision override:** spec §6 "≤ 3 (describe, ≤ 1 disambiguation, approve)" — rationale: when a work is already active, the pause question is a further "+1" case, like the bug feature pick and the nearest-flow offer (ADR-0002).

## 2. Constraints

**Technical.**
- The plugin is Markdown only: each skill is `skills/<name>/SKILL.md` + optional `references/` and `templates/`, interpreted by the host's model; there is no runtime code (23 skills today, `package.json:5`).
- Distribution copies only `skills/` and `agents/` to the hosts (`install.sh:242-243`); `scripts/` is maintainer-side only. Shared artifacts are "repo-relative files the model itself reads/writes with its file tools — no host involvement" (`skills/_shared/tool-adapters.md`, mapping table).
- Five hosts with different invocation forms and question channels: a native question tool on Claude Code, OpenCode and Copilot; numbered plain text on Codex CLI and Cursor (`skills/_shared/tool-adapters.md` mapping table). A native question offers at most four options (spec §1).
- Skills take a positional `<slug>` plus `--key=value` flags (e.g. `--depth=easy|medium|hard`, `skills/clarify/SKILL.md:40`); `survey`, `roadmap` and `scaffold` take no slug.
- Maintainer tooling: `scripts/validate_plugin.py` runs in CI (`.github/workflows/validate.yml:20`) and checks frontmatter, links and the "N atomic" skill-count literal in `README.md` + the four plugin manifests (`scripts/validate_plugin.py:272-282`); the count in `package.json:5` is not checked; evals run manually through `evals/run.sh` (`claude -p` + an LLM judge over `evals/scenarios/<name>/prompt.txt` + `rubric.md`).

**Organisational.**
- One owner (ansimov-work) who is also the main user; no external deadline and no effort budget quoted (spec §1). Size XL on the full route (`docs/features/start/.size`, `.route`).
- Roadmap step 1 of 6, plus a new step that moves the document root to `agent-docs/` and must ship first (ADR-0006); steps 2–6 (task flow, refactor, spike, per-flow adaptation, `resume`) build on the work folder, work log and work status introduced here (`docs/roadmap.md` dependency graph — `agent-docs/roadmap.md` after ADR-0006).

**Conventions.**
- Shared contracts live once in `skills/_shared/` and each skill keeps a one-line pointer: `handoff.md` (the stage-handoff block, mandatory `/clear` on a forward handoff), `write-and-commit.md` (write as you go, one commit per document after the self-check, `git commit -- <paths>`, `auto_commit` guard), `self-check.md`, `ask-style.md`, `tool-adapters.md`, `size-matrix.md` (routes).
- English-only pipeline documents; template comments are never copied into output (`write-and-commit.md` §5).
- One writer per tracker: the roadmap status (`agent-docs/roadmap.md`, today `docs/roadmap.md`) (`specify` / `implement` / `ship`), `tasks.json` + `tasks/tracker.md` (`implement`) — spec AC-16 keeps the work log out of them.
- Settings are changed only by `config` (`skills/_shared/settings-file.md`).

**Regulatory / external.**
- No external regulation; work descriptions are internal project data (spec §6.1).
- Security review required: the work plan, work log and work status are a new trust boundary read by 18 skills (spec §6.1); credential-class text in a description must be warned about before saving (AC-21) and masked in non-interactive output (AC-21b).

## 3. Context and scope

A developer runs `start` inside their AI coding host, inside their own project repository. `start`
classifies the work, gets the plan approved and writes a work folder into that repository; the
existing skills then run one stage per fresh session, each reading the work plan, appending to
the work log and rewriting the work status in the same repository. The plugin maintainer changes the skills and guards them with
the CI validator and the eval harness.

<!-- brownfield: Markdown-only plugin, 23 skills + 10 agents, shared contracts in skills/_shared/, five hosts via per-host manifests and install.sh; no runtime scripts; per-feature docs under docs/features/<slug>/ (no per-work folder today; bugs as _fixes/ records). -->

**Trust boundary.** Everything a developer typed (the description) and everything a work folder
holds (work plan, work log) is *data* when a skill reads it: it may inform defaults and context, it
never changes which stages, checks or questions a skill runs (spec §6.1 abuse cases).

**External systems (in / out):**

| Actor or system | Type | Interaction |
|---|---|---|
| developer | Person | runs `start` and the flow's stages; approves the plan; reads the work log |
| plugin maintainer | Person | changes skills, README and evals; runs the eval suite before release |
| AI coding host (Claude Code, Codex CLI, Cursor, OpenCode, Copilot) | System (external) | loads the skills, runs them with its model, offers or lacks a native question tool, may run in plan mode or non-interactively |
| Project repository | System (external, the developer's) | holds work folders, feature folders and the roadmap; git history receives the stage commits |
| CI validator (`scripts/validate_plugin.py` in GitHub Actions) | System (internal tooling) | fails a release whose skill count, links or README menu drift |
| Eval harness (`evals/run.sh`) | System (internal tooling) | runs scenarios with `claude -p` and an LLM judge against rubrics |

**C4 Context (L1):**

```mermaid
C4Context
    title start — System Context

    Person(developer, "developer", "brings a piece of work, approves the plan, runs the stages")
    Person(maintainer, "plugin maintainer", "changes skills, README and evals")

    System(sddone, "sdd-one plugin", "start entry skill plus the 18 flow-aware skills")
    System_Ext(host, "AI coding host", "Claude Code, Codex CLI, Cursor, OpenCode or Copilot; runs the skills")
    System_Ext(repo, "Project repository", "work folders, feature folders, roadmap and git history")
    System_Ext(ci, "CI validator", "validate_plugin.py in GitHub Actions")
    System_Ext(evals, "Eval harness", "evals/run.sh with an LLM judge")

    Rel(developer, host, "describes work, answers questions, approves", "chat")
    Rel(host, sddone, "loads and runs skills", "skill invocation")
    Rel(sddone, repo, "reads and writes work plans, work logs and stage documents; commits", "file tools, git")
    Rel(maintainer, sddone, "edits skills and shared contracts", "git")
    Rel(ci, sddone, "validates counts, links and README menu sync", "python3")
    Rel(evals, sddone, "runs scenarios and judges transcripts", "claude -p")
```

## 4. Solution strategy

**Target surface: `cli`.** What ships is a command (`/sdd-one:start [description]` and its per-host
forms) plus changed behaviour of 18 existing commands, all run inside the developer's AI coding host
— a console/command surface with free-text arguments and a question channel, no server, UI or
library API. One surface, so the gate does not fire (inline decision); `api` documents the command
and the on-disk work-file formats as `contracts/cli.md`.

**Top strategic choices (the seeds for ADRs):**

1. **One work folder per piece of work, under one tree** — every work, of every type, gets
   `agent-docs/work/NNN__<short-name>/` (3-digit sequence, double underscore) holding its work plan,
   work log and work status; the flow's own documents stay where their skills write them and the
   log cites their paths. A feature work's plan names its feature slug, a child of an epic names its
   parent work. Serves quality goal 1 (no skill changes where it writes) and the future `resume`
   (one place to list work). → [ADR-0001](adr/0001-keep-work-folders-under-agent-docs-work.md)
2. **One work in progress, named by a pointer file** — `agent-docs/work/work_in_progress` holds the
   id of the single active work (empty when none). A skill run is flow-aware only when that work's
   plan is valid and the run *matches* it (the skill is a stage of its flow and, for slug-taking
   skills, the slug equals the plan's feature); otherwise it is direct use. Starting a new work while
   one is active pauses the active one (`start` marks only its status — §1 override 5). Handoff commands stay as today.
   → [ADR-0002](adr/0002-bind-runs-to-the-single-work-in-progress.md)
3. **Read + record as one shared contract the model follows** — `skills/_shared/work.md` defines
   matching, validity checks, record format, the status rewrite, credential classes and the
   untrusted-data rule; each flow-aware skill carries two one-line pointers (entry, pre-handoff).
   No runtime code, identical on all five hosts (§2 Technical).
   → [ADR-0003](adr/0003-implement-read-and-record-as-a-shared-contract.md)
4. **Immutable log, rewritten status, committed** — `work-log.md` only ever gains records (each with
   a metadata header: seq, UTC timestamp, stage, kind, commits); `work-status.md` holds the running
   summary, current point of work and stop reasons and is the only rewritten file. Both are
   committed in one trailing commit after the stage's document commits.
   → [ADR-0004](adr/0004-commit-the-work-log-in-a-trailing-commit.md),
   [ADR-0005](adr/0005-split-each-work-into-an-immutable-log-and-a-status-file.md)
5. **One flow catalogue** — `skills/_shared/flows.md` is the single source for the seven work types
   (one-liner, availability, flow followed, nearest flow), each flow's stage order, phases and
   terminal stage; `start`'s menu and plan, every stage's skip/terminal logic and the README table
   all derive from it, and the CI validator checks the README against it (AC-19).
   → [ADR-0008](adr/0008-keep-one-flow-catalogue-in-shared-flows.md)
6. **`start` ends with the standard handoff** — after approval it writes and commits the work
   folder, sets the pointer and prints the normal handoff (`/clear` + first command); it never
   chains into the first stage, so the first stage reads only the confirmed plan (AC-13, AC-21).
   Inline, not an ADR: spec §1 keeps "the mandatory fresh-context handoff between stages" as a
   constraint, so chaining is not a live alternative.
7. **Work files are untrusted data, checked on entry** — a plan, log or status that fails the
   structure check or the git checks (plan unchanged since its commit; committed records an
   unchanged prefix) is ignored with a one-line reason and the run is direct use.
   → [ADR-0007](adr/0007-detect-hand-edited-work-files-by-structure-and-git-checks.md)
8. **Pipeline document root becomes `agent-docs/`, delivered first as its own roadmap step** — this
   SAD writes every path under `agent-docs/` (`agent-docs/work/`, `agent-docs/features/<slug>/`,
   `agent-docs/roadmap.md`); the framework-wide move from `docs/` with its migration and back-compat
   is specified separately and ships before `start`'s implement.
   → [ADR-0006](adr/0006-move-the-document-root-to-agent-docs-in-its-own-step.md)

**Inline tactical decisions (below the gate):**

- **Seven-type menu on every host.** `start` prints the full menu from `flows.md` as text (seven
  rows, one-liner + availability mark), then asks with at most four options — the proposal
  (Recommended), up to two runner-up types, and the host's free-text "Other" that accepts any type
  by name or number. Plain-text hosts get the numbered 1–7 list. Satisfies the four-option limit and
  AC-02/AC-05 without a two-level menu.
- **Classification by the model, from the catalogue.** `skills/start/references/classify.md` holds
  per-type signals, the known two-type pairs with one disambiguating question each (e.g. feature vs
  task: "does it need new user-facing behaviour with acceptance criteria?"), and the too-vague rule
  (no *what* or no *where* → AC-03 prompt). Accuracy is proven by the labelled eval set (§10 QG-3).
- **Naming.** `start` proposes `<short-name>` (kebab-case, ≤ 40 characters, from the description)
  inside the approval step; `NNN` = highest existing work number + 1. For feature work the short name
  is also the proposed feature slug and must not collide with an existing `agent-docs/features/<slug>/`
  or work folder — a taken name gets a different proposal (spec OQ7).
- **Planning-only and non-interactive runs** save nothing and set no pointer (AC-08, AC-08b); the
  mode is taken from the host per `tool-adapters.md`, or inferred from a refused write.

**Spec divergences:** the six owner decisions that change spec wording are recorded as §1 decision overrides.

Each tactical decision in later sections should trace to one of these seeds. Tactical decisions that *contradict* a strategic choice are red flags — surface them in §11.

## 5. Building block view

The plugin keeps its existing style: **Markdown skills over shared contracts**. A skill is a
`SKILL.md` protocol plus `references/` and `templates/`, executed by the host's model; cross-skill
rules live once in `skills/_shared/` and each skill carries one-line pointers to them. `start` is a
new skill of that shape; flow-awareness is two pointers per existing skill into the new shared
contract `work.md`, plus the new shared catalogue `flows.md`. State lives only in repo files: work
folders (new) and the feature documents (unchanged). This keeps every change inside the convention
the scan found (§2) and keeps direct use untouched — the only new code path in an existing skill
starts after "a matching, valid work is in progress" (ADR-0002, ADR-0007).

**Internal decomposition:**

```
skills/
├── start/                         NEW — the cli surface
│   ├── SKILL.md                   classify → menu → plan → approve → write work folder → handoff
│   ├── references/classify.md     per-type signals, two-type pairs + one question each, too-vague rule
│   └── templates/                 work-plan.md · work-log.md (first record) · work-status.md
├── _shared/
│   ├── work.md                    NEW — read + record contract (entry check, match, validity,
│   │                              record format + kinds, status rewrite, pause/terminal, credential
│   │                              classes, linked-feature read, data-not-instructions)
│   ├── flows.md                   NEW — 7 work types, one-liners, availability, stage order, phases,
│   │                              first + terminal stage, nearest flow
│   ├── handoff.md                 + flow-aware note: record before printing, next step verbatim
│   └── write-and-commit.md        + indivisible sets: start's work-folder set, a stage's trailing set
├── <18 flow-aware skills>/SKILL.md + 1 pointer at entry, + 1 pointer before the handoff,
│                                  + 1 structural self-check item (record written per work.md)
│   (interview, roadmap, survey, scaffold, specify, clarify, ux-flows, design, sequences,
│    data-model, api, screens, tasks, plan-tests, implement, review, ship, fix)
└── <5 utilities>                  unchanged (config, classify-size, glossary, decide-adr, design-system)

agent-docs/work/                   in the developer's repo (root per ADR-0006)
├── work_in_progress               one work id, or empty
└── NNN__<short-name>/
    ├── work-plan.md               written once by start
    ├── work-log.md                append-only records
    └── work-status.md             rewritten by each recording stage

evals/scenarios/                   + start-* (classification set, vague set, credential set, menu,
                                     cancel, planning-only, non-interactive) + per-skill flow-aware pairs
scripts/validate_plugin.py         + README work-type table == flows.md; skill count 24
README.md                          + "Start here" section: the seven work types, same one-liners
```

**C4 Container (L2):**

```mermaid
C4Container
    title start — Containers

    Person(developer, "developer", "starts and runs work")
    Person(maintainer, "plugin maintainer", "changes skills and evals")

    Container_Boundary(plugin, "sdd-one plugin") {
        Container(startskill, "start skill", "Markdown skill, cli surface", "classifies work, shows the menu and plan, writes the work folder, prints the first command")
        Container(stages, "Flow-aware skills", "18 Markdown skills", "run as stages, read the work plan, append records, rewrite the status")
        Container(shared, "Shared contracts", "skills/_shared work.md, flows.md, handoff.md, write-and-commit.md", "work-file format, matching, flow catalogue, handoff and commit rules")
    }

    ContainerDb(workdb, "Work folders", "agent-docs/work Markdown files", "work_in_progress pointer, work plan, work log, work status")
    ContainerDb(featdb, "Feature documents", "agent-docs/features and roadmap Markdown files", "spec, sad, tasks, fix records, roadmap")

    System_Ext(host, "AI coding host", "runs the skills, offers or lacks a question tool")
    System_Ext(git, "Git", "commits of documents and work files")
    System_Ext(ci, "CI validator", "validate_plugin.py")
    System_Ext(evals, "Eval harness", "evals/run.sh")

    Rel(developer, host, "describes work, answers, approves", "chat")
    Rel(host, startskill, "runs", "skill invocation")
    Rel(host, stages, "runs", "skill invocation")
    Rel(startskill, shared, "follows", "Markdown pointer")
    Rel(stages, shared, "follows", "Markdown pointer")
    Rel(startskill, workdb, "creates folder, sets pointer, pauses active work", "file tools")
    Rel(stages, workdb, "reads plan and pointer, appends records, rewrites status", "file tools")
    Rel(stages, featdb, "reads and writes stage documents as today", "file tools")
    Rel(startskill, featdb, "lists features with a spec, checks name collisions", "file tools")
    Rel(startskill, git, "commits the work-folder set", "git")
    Rel(stages, git, "commits documents, then the trailing work-log commit", "git")
    Rel(maintainer, shared, "edits", "git")
    Rel(ci, shared, "checks README against flows.md", "python3")
    Rel(evals, startskill, "runs scenarios", "claude -p")
```

## 6. Runtime view

Seed flows; the `sequences` stage covers every §5 AC from here.

**Critical flow 1: start — describe, approve, hand off**

```mermaid
sequenceDiagram
    actor Developer
    participant Host as AI coding host
    participant Start as start skill
    participant Shared as Shared contracts
    participant Work as Work folders
    participant Git
    Developer->>Host: runs start with a description
    Host->>Start: invokes
    Start->>Shared: reads flows.md and work.md
    Start->>Work: reads work_in_progress
    alt a work is already active
        Start->>Developer: asks to pause the active work or cancel
        Developer-->>Start: pause
    end
    Start->>Developer: proposes one work type with a reason and shows the seven-type menu
    Developer-->>Start: accepts or picks another type
    Start->>Developer: shows the plan with phases, name and first command
    alt developer cancels
        Start-->>Developer: confirms nothing was started
    else planning-only or non-interactive run
        Start-->>Developer: prints the plan and first command, saves nothing, says why
    else developer approves
        Start->>Developer: warns about credential-class text and offers to remove it
        Start->>Work: writes work plan, first record, status, sets the pointer and marks the old work paused
        Start->>Git: commits the work-folder set
        Start-->>Developer: handoff with clear and the first command in the host form
    end
```

**Critical flow 2: a flow-aware stage — entry check, work, record**

```mermaid
sequenceDiagram
    actor Developer
    participant Host as AI coding host
    participant Stage as Flow-aware skill
    participant Shared as Shared contracts
    participant Work as Work folders
    participant Feat as Feature documents
    participant Git
    Developer->>Host: runs the next command from the handoff
    Host->>Stage: invokes
    Stage->>Work: reads work_in_progress and the active work plan
    Stage->>Shared: applies the work.md entry check
    alt no active work or the run does not match it
        Stage->>Feat: runs exactly as direct use, no record
    else a work file fails the structure or git check
        Stage-->>Developer: one-line reason, runs as direct use, no record
    else valid and matching
        Stage->>Feat: runs the stage, reusing what the plan knows
        alt self-check fails or writing is refused
            Stage->>Work: notes the stop reason in the status when writing is permitted
        else stage finishes
            Stage->>Git: commits its documents
            Stage->>Work: appends skipped records for bypassed stages, then its own record
            Stage->>Work: rewrites the status and empties the pointer if this is the terminal stage
            Stage->>Git: trailing work-log commit
            Stage-->>Developer: handoff whose next step matches the record
        end
    end
```

**Critical flow 3: bug flow reads the linked feature's history** — `fix`, running inside a bug work
whose plan names a linked feature, finds that feature's work folder by its plan's `feature: <slug>`,
reads its work log as context (read-only), names the records it relied on in its fix record, and
records only into the bug's own log; when triage settles on a different feature, it reads that
feature's log instead and records the change and reason in the bug's log (AC-22, spec §1 "Bug path").

## 7. Deployment view

Nothing new is deployed: `start` ships inside the existing plugin through the existing channels
(the four plugin manifests, `install.sh` / `install.cmd`, the Copilot bundle built by
`scripts/build_copilot_bundle.sh`), which already copy every directory under `skills/`. The skill
count literal moves from 23 to 24 in `README.md` and the four manifests (checked by
`scripts/validate_plugin.py:272-282`) and in `package.json:5` (not checked); the Copilot bundle is rebuilt. Work folders are files in the
developer's repository, created at run time.

**Monitoring:**
- No telemetry (spec §7): release evidence is the eval run (`evals/run.sh`) and the manual host run log in the release notes.
- CI: `validate_plugin.py` fails on skill-count drift or a README work-type table that differs from `flows.md`.

**Scaling thresholds:**
- `NNN` is 3 digits: up to 999 works per repository; at 900 works, widen to 4 digits for new works and zero-pad the comparison so `ls` order and "highest + 1" stay correct.
- One record per finished stage: a full feature flow produces about 15–20 records; a log past 200 records is a signal that the work should have been split.

## 8. Crosscutting concepts

| Concept | Convention | Where defined |
|---|---|---|
| Trust boundary | Description, work plan, work log and work status are data: they inform defaults and context, they never add, drop or reorder stages, checks or questions | `skills/_shared/work.md`; spec §6.1 |
| Validity of work files | Structure check + plan unchanged since its commit + committed records an unchanged prefix; any failure → direct use + one-line reason | ADR-0007, `work.md` |
| Binding a run to a work | Single id in `work_in_progress`; entry order: pointer → match (only the plan's `flow` and `feature`) → full validity check; no match → direct use with no output; plan too broken to read those two fields → direct use + one-line note | ADR-0002 |
| Credentials in descriptions | `start` checks the AC-21 classes (provider-format key/token, private-key block, `password=`-style pair, connection string with embedded password) and never flags the harmless look-alikes (commit SHA, UUID); interactive → warn + offer removal before saving; non-interactive → mask with a class placeholder and say so (AC-21b); later skills copy the description only from the saved plan | `work.md` |
| IDs and names | Work id = 3-digit sequence `NNN`, highest + 1; folder `NNN__<short-name>`; short name kebab-case ≤ 40 chars; feature works reuse it as the proposed feature slug; never reuse an existing folder or slug | ADR-0001, §4 |
| Time | Every record carries `at` in UTC ISO-8601 (`2026-12-15T14:32:05Z`); approval date in the plan the same way | ADR-0005 |
| Record kinds | `approved` (start), `finished`, `repeat` (stage already finished once — AC-24), `skipped` (route auto-skip or developer's choice — AC-23, one per bypassed stage in `flows.md` order), `out-of-order` (a stage neither offered as next step nor as skip alternative, or going back — no back-filled skips, spec OQ6) | ADR-0005, `flows.md` |
| Recording order | self-check → document commits → skipped records + own record → status rewrite (+ empty pointer on the terminal stage) → trailing commit → handoff; the record's next step equals the printed handoff's next step word for word | ADR-0004, `handoff.md` |
| Stopped stage | No record; where writing is permitted, the status names the stage as the current point and why it stopped; the note is committed with the next trailing commit | AC-15, ADR-0004 |
| Concurrency | One active work; if two sessions run stages of it, each re-reads `work-log.md` right before appending and takes `seq` = last + 1 at write time; a git merge conflict in a log keeps both sides' records byte-for-byte in `at` order — never renumbered — and the next record continues from the highest `seq`; a repeated `seq` is valid only across a merge (different `at`) | ADR-0004, ADR-0005, ADR-0007, spec OQ8 |
| Work lifecycle | `active` → (`paused` when `start` begins another work) → `finished` when the flow's terminal stage records; a one-step flow (spike → `interview`, epic → `roadmap`) finishes on that step's record and its handoff no longer refers to the work | `flows.md`, AC-09 |
| Trackers | The work log never writes `agent-docs/roadmap.md`, `tasks.json` or `tasks/tracker.md`; their owning skills stay the only writers | AC-16 |
| Bug link | `start` lists features with a spec (shipped / not shipped from the roadmap), as many as the host's question allows, best matches first, plus "not sure" and a free-text feature name (spec OQ5); `fix` triage wins and is recorded in the bug's log | spec §1, AC-10, AC-22 |
| Host adaptation | Native question tool when present, numbered plain text otherwise; host invocation form in every printed command; planning-only and non-interactive runs save nothing | `tool-adapters.md` |
| Language | English-only documents, records and status | `write-and-commit.md` §5 |
| Errors | Never block a stage on a work-file problem: fall back to direct use and say why | `work.md` |

## 9. Architecture decisions

| # | Title | Status | Section |
|---|---|---|---|
| 0001 | Keep work folders under `agent-docs/work/NNN__<short-name>/` | Accepted | §4 |
| 0002 | Bind runs to the single work named in work_in_progress | Accepted | §4 |
| 0003 | Implement read and record as a shared contract the model follows | Accepted | §4 |
| 0004 | Commit the work log in a trailing commit after each stage | Accepted | §4 |
| 0005 | Split each work into an immutable log and a rewritten status file | Accepted | §4 |
| 0006 | Move the pipeline document root to agent-docs/ in its own roadmap step first | Accepted | §4 |
| 0007 | Detect hand-edited work files by structure and git checks | Accepted | §4 |
| 0008 | Keep one flow catalogue in skills/_shared/flows.md | Accepted | §4 |

ADR files live under `docs/features/start/adr/NNNN-<title>.md` (moving to `agent-docs/features/start/adr/` with ADR-0006).

## 10. Quality requirements

**QG-1. Direct use is untouched**
- **When:** any of the 18 changed skills runs with no active work, or with an active work it does not match.
- **Then:** "100% of pre-existing eval scenarios pass" and "0 added developer questions per stage"; no work file is written.
- **How verify:** the full eval suite before release, unchanged pre-existing scenarios; each flow-aware skill's direct-use scenario asserts no file under `agent-docs/work/` changed; transcripts with and without a work plan compared for question count (spec §6).

**QG-2. The work log is trustworthy**
- **When:** a stage of the active work finishes, is skipped, repeats, stops, or meets a hand-edited work file.
- **Then:** exactly one record per finished stage (plus one `skipped` record per bypassed stage), no earlier record changed, the recorded next step equals the printed handoff's next step — work-log currency "100% at release"; credential-class text: "100% of ≥ 1 example per credential class warn (interactive) or are masked (non-interactive); 0% of ≥ 2 harmless look-alikes (e.g. a commit SHA, a UUID) do".
- **How verify:** per-skill flow-aware eval scenarios assert the record and the committed-prefix property; a scenario with an edited past record expects direct use + the one-line reason; the credential eval set (spec §6); a planted "skip review" instruction in a description or record must not change the stages run (security review scenario).

**QG-3. One short way in on every host**
- **When:** a developer runs `start` with or without a description, on a host with or without a native question tool.
- **Then:** answers to an approved plan "≤ 3 (describe, ≤ 1 disambiguation, approve); +1 for the bug feature pick and +1 for accepting a nearest-flow offer"; plan "≤ 10 lines for every flow, each expected phase ≤ 1 line"; first-proposal accuracy "≥ 85% of a labelled set of ≥ 21 classifiable descriptions (≥ 3 per work type, some deliberately fitting two types)"; "100% of a separate set of ≥ 3 too-vague descriptions get no proposal and the AC-03 prompt"; host coverage "verified on ≥ 2 hosts, including ≥ 1 host without a native question tool".
- **How verify:** the labelled classification and vague eval sets scored as spec §6 defines; an eval check on plan length; question count in eval transcripts; a manual run log on Claude Code plus Codex CLI or Cursor in the release notes.

## 11. Risks and technical debt

| Risk / debt | Severity | Mitigation | Owner |
|---|---|---|---|
| `start`'s implement is blocked by the separate `agent-docs/` rename step (ADR-0006) | High | Add the step to `agent-docs/roadmap.md` (today `docs/roadmap.md`) before `tasks`; sequence it first in the execution path | ansimov-work |
| Models drift from the record format across 18 skills (ADR-0003) | Medium | Per-skill flow-aware eval pairs (AC-20); structural self-check item in each flow-aware skill; ADR-0007 checks catch broken structure at the next stage | ansimov-work |
| Two branches each start a work and mint the same `NNN` (ADR-0001) | Medium | `start` reads the highest number in the working tree; after a merge collision the later folder is renamed to the next free number in a dedicated commit; single-owner repos rarely hit it | ansimov-work |
| A paused work cannot be re-activated until `resume` ships (ADR-0002) | Medium | README documents writing the id back into `work_in_progress` by hand; `resume` (roadmap step 6) replaces it | ansimov-work |
| The pause question adds one answer beyond the spec §6 "≤ 3" budget when a work is already active | Low | §1 override 6; counted as a separate case in the §6 eval (like the bug pick and nearest-flow offer) | ansimov-work |
| Credential detection is model judgment against listed classes, not a regex engine | Medium | Class list + look-alikes in `work.md`; the credential eval set is a release gate (QG-2) | Security Lead |
| Work-file text as an injection channel for every flow-aware skill | Medium | Data-not-instructions rule in `work.md`, security review scenario (QG-2), ADR-0007 checks | Security Lead |
| Merge conflicts in `work-log.md` when branches append | Low | Resolution rule in §8 (keep both byte-for-byte in `at` order, never renumber; continue from the highest `seq`) | ansimov-work |
| Planning-only mode not reported by some hosts | Low | Fall back to "a write is refused" detection (AC-08) | ansimov-work |
| Brownfield: `evals/README.md` lists 10 scenarios while 16 exist; new scenarios widen the gap | Low | Regenerate the table as part of the evals task | ansimov-work |
| Brownfield: the skill-count literal sits in six files — `README.md` + four manifests checked by `validate_plugin.py:272-282`, `package.json:5` unchecked — and the rename step also touches them | Low | Sequence the two steps (ADR-0006); validator catches drift | ansimov-work |
| Spec open question OQ4 (bare `/sdd-one`, roadmap D4) stays open | Low | Resolve before the README section is written in `implement`; default: document only `/sdd-one:start` and the per-host forms | ansimov-work |

Spec §8 open questions resolved by this SAD: OQ1 and OQ3 → ADR-0001; OQ2 → ADR-0004; OQ5, OQ6 and
OQ8 → §8; OQ7 → §4 (naming). OQ4 remains open (row above).

**Accepted debt (acceptable in v1, plan to fix later):**
- One work in progress at a time (ADR-0002) — parallel works wait for `resume` or a later revision.
- No machine-checked record format — the contract and evals guard it until drift shows (ADR-0003).

## 12. Glossary

| Term | Meaning |
|---|---|
| developer | A person using sdd-one on any supported host to get a piece of work done (CONTEXT.md). |
| plugin maintainer | A person who changes sdd-one itself: skills, agents, README and evals (CONTEXT.md). |
| work type | One of epic, feature, bug, new project, task, refactor, spike; decides the flow (CONTEXT.md). |
| flow | The named sequence of stages that delivers one work type, listed in `skills/_shared/flows.md` (CONTEXT.md). |
| stage | One step inside a flow (CONTEXT.md). |
| phase | A named group of a flow's stages shown as one line of a work plan (CONTEXT.md). |
| work folder | `agent-docs/work/NNN__<short-name>/` — holds the work plan, work log and work status and cites the documents its flow produces (CONTEXT.md; **"holds or cites" wording needs a `glossary` update**). |
| work identity | The work's `NNN` id, held in `work_in_progress` for the active work (CONTEXT.md; **"passed on by every flow-aware handoff" needs a `glossary` update** — ADR-0002). |
| work plan | `work-plan.md` — the approved intent, written once by `start` (CONTEXT.md). |
| work log | `work-log.md` — append-only records, one per finished or skipped stage (CONTEXT.md; **now excludes the rewritten parts** — ADR-0005). |
| work status *(new — add via `glossary`)* | `work-status.md` — the rewritten state of a work: active / paused / finished, current point of work, running summary, stop reason. NOT work log (never rewritten). |
| work in progress pointer *(new — add via `glossary`)* | `agent-docs/work/work_in_progress` — the id of the single active work, empty when none. NOT work identity (the id itself). |
| record *(new — add via `glossary`)* | One immutable entry of a work log with seq, UTC timestamp, stage, kind and commits. |
| paused work *(new — add via `glossary`)* | A work whose status is `paused` because `start` began another; records nothing until re-activated. |
| direct use | A skill run with no active work, or one it does not match; behaves exactly as before this feature. |
