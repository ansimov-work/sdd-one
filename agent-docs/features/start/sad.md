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
feature; `review` in a bug work and `interview` compare differently, ADR-0002), the first stage reuses what the plan knows and every stage, on its handoff, appends its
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
- One owner (ansimov-work) who is also the main user; no external deadline and no effort budget quoted (spec §1). Size XL on the full route (`agent-docs/features/start/.size`, `.route`).
- Roadmap step 1 of 6, plus a new step that moves the document root to `agent-docs/` and must ship first (ADR-0006); steps 2–6 (task flow, refactor, spike, per-flow adaptation, `resume`) build on the work folder, work log and work status introduced here (`docs/roadmap.md` dependency graph — `agent-docs/roadmap.md` after ADR-0006).

**Conventions.**
- Shared contracts live once in `skills/_shared/` and each skill keeps a one-line pointer: `handoff.md` (the stage-handoff block, mandatory `/clear` on a forward handoff), `write-and-commit.md` (write as you go, one commit per document after the self-check, `git commit -- <paths>`, `auto_commit` guard), `self-check.md`, `ask-style.md`, `tool-adapters.md`, `size-matrix.md` (routes).
- English-only pipeline documents; template comments are never copied into output (`write-and-commit.md` §5).
- One writer per tracker: the roadmap status (`agent-docs/roadmap.md`, formerly `docs/roadmap.md`) (`specify` / `implement` / `ship`), `tasks.json` + `tasks/tracker.md` (`implement`) — spec AC-16 keeps the work log out of them.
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

<!-- brownfield: Markdown-only plugin, 23 skills + 10 agents, shared contracts in skills/_shared/, five hosts via per-host manifests and install.sh; no runtime scripts; per-feature docs under agent-docs/features/<slug>/ (no per-work folder today; bugs as _fixes/ records). -->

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
   skills, the slug equals the plan's feature — in a bug work `review` compares with the new slug of
   the latest **Feature change.**, else `linked_feature`, and `interview` compares with the work
   folder's short name); otherwise it is direct use. Starting a new work while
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

**Flows by user story.** One flow per user story group, with generic participants: `<client>` is the
developer through the AI coding host, `<service>` is the running skill, `<data-store>` is the work
folders or the feature documents, and `<external-system>` is git or maintainer tooling. All flows are
synchronous. Every write carries a persist note.

### F1 — start: classify the description (US-01, US-02)

```mermaid
sequenceDiagram
    autonumber
    participant C as <client> (developer via host)
    participant S as <service> (start skill)
    participant D as <data-store> (work folders)

    Note over C,S: Precondition: developer runs start, with or without a description
    S->>S: load the flow catalogue and the classification rules
    S->>D: read the work_in_progress pointer
    D-->>S: active work id, or empty
    opt a work is already active
        S-->>C: ask to pause the active work or cancel
        alt developer cancels
            S-->>C: confirm that nothing was started
        else developer chooses pause
            C-->>S: pause (written only on approval, see F4)
        end
    end
    alt no description given
        S-->>C: ask what the developer is working on and show the seven types with one-liners and availability marks
        C-->>S: a description, or a type picked directly (continues in F2)
    end
    S->>S: classify the description against the catalogue signals
    alt too vague (no what or no where)
        S-->>C: make no proposal, say what is missing and ask once more
        C-->>S: second description
        opt still too vague
            S-->>C: show the seven types with one-liners and availability marks to pick directly
        end
    else fits two work types about equally
        S-->>C: ask one question that tells the two types apart
        C-->>S: answer
    end
    S-->>C: propose one work type with a one-line reason and offer the menu to choose another
    Note over C,S: Postcondition: one proposed type or a direct pick, nothing written yet
```

### F2 — start: override the type, offer the nearest flow (US-03, US-05)

```mermaid
sequenceDiagram
    autonumber
    participant C as <client> (developer via host)
    participant S as <service> (start skill)

    Note over C,S: Precondition: a work type was proposed (F1) or the menu is shown
    S-->>C: ask with the proposal recommended, up to two runner-up types and free text for any of the seven
    C-->>S: keep the proposal, or pick another type by name or number
    opt developer picked a different type
        S->>S: accept the choice without argument and rebuild the plan for that type
    end
    S->>S: look up the chosen type's availability in the flow catalogue
    alt chosen type is task or refactor (flow not available yet)
        S-->>C: say the flow is not available yet and offer the feature flow, quick route recommended, not promised
    else chosen type is spike (flow not available yet)
        S-->>C: say the flow is not available yet and offer the interview as a one-step flow
    end
    opt a nearest flow was offered
        alt developer declines
            S-->>C: confirm that nothing was started and nothing saved
        else developer accepts
            S->>S: keep the chosen work type and set the flow actually followed
        end
    end
    Note over C,S: Postcondition: a chosen work type plus a flow that exists, nothing written yet
```

### F3 — start: link a bug to a feature (US-06)

```mermaid
sequenceDiagram
    autonumber
    participant C as <client> (developer via host)
    participant S as <service> (start skill)
    participant F as <data-store> (feature documents)

    Note over C,S: Precondition: the chosen work type is bug
    S->>F: list features that have a spec and read the roadmap status
    F-->>S: features with a spec, each shipped or not shipped where the roadmap says so
    alt no feature has a spec
        S->>S: skip the feature question, linked feature is none
    else one or more features have a spec
        S-->>C: ask which feature the bug belongs to, best matches first as the question allows, plus not sure and a typed name
        alt developer picks a feature
            C-->>S: feature slug
            S->>S: set the linked feature, fix will receive that feature named
        else developer answers not sure
            C-->>S: not sure
            S->>S: linked feature is none, fix will receive the description only
        end
    end
    Note over C,S: Postcondition: linked feature (a slug or none) is held for the plan, nothing written yet, fix triage may still change it (F9)
```

### F4 — start: approve, save, hand off (US-04, US-07)

```mermaid
sequenceDiagram
    autonumber
    participant C as <client> (developer via host)
    participant S as <service> (start skill)
    participant D as <data-store> (work folders)
    participant G as <external-system> (git)

    Note over C,S: Precondition: interactive run, a work type with an existing flow, linked feature for bug work
    S->>D: read the highest work number and the taken folder and feature names
    D-->>S: next free number, taken names
    S->>S: build the plan from the catalogue, expected phases one line each, a free short name, first command in host form
    S-->>C: show the plan, at most ten lines, and ask to approve or cancel
    alt developer cancels
        S-->>C: confirm that nothing was started, nothing saved
    else writing is not permitted (host reports planning-only, or the first write is refused)
        S-->>C: show the plan and first command, description as typed with any credential warning, say the work plan was not saved and why
    else developer approves
        opt description contains credential-class text
            S-->>C: warn before saving and offer to remove each credential-class part
            C-->>S: confirmed description
        end
        S->>D: write the work plan with type, flow, description, linked feature, phases, first command, approval time
        Note over S,D: persists work plan (written once, never rewritten)
        S->>D: append the first record, kind approved
        Note over S,D: persists work log record (seq 1)
        S->>D: write the work status, state active, current point is the first stage
        Note over S,D: persists work status
        opt another work was active and the developer chose pause (F1)
            S->>D: rewrite only that work's status as paused, why, by which new work
            Note over S,D: persists paused work status (the only write into another work)
        end
        S->>D: set the work_in_progress pointer to the new work id
        Note over S,D: persists work_in_progress pointer
        S->>G: commit the work-folder set, and the paused status in its own set
        G-->>S: commits recorded
        S-->>C: handoff with clear and the first command in the host form
    end
    Note over C,D: Postcondition: after approval the work folder survives a session reset, holding the plan, a log whose first record is the approval and an active status
```

### F5 — start: non-interactive run (US-04, US-07)

```mermaid
sequenceDiagram
    autonumber
    participant C as <client> (non-interactive run via host)
    participant S as <service> (start skill)

    Note over C,S: Precondition: no developer present to answer questions or approve
    C->>S: run start, with or without a description
    S->>S: detect the non-interactive mode from the host
    opt description contains credential-class text
        S->>S: replace each credential-class part with a placeholder naming its class
    end
    alt description given and classifiable
        S-->>C: print the proposed type with its reason, the plan and the first command in host form
    else no description, or too vague to classify
        S-->>C: print the menu of seven work types with one-liners and availability marks
    end
    S-->>C: state that nothing was saved, that approval needs an interactive run, and that credential text was removed if it was
    Note over C,S: Postcondition: no work folder, no pointer change, no commit
```

### F6 — stage entry: bind, check, reuse the plan (US-08, US-10)

```mermaid
sequenceDiagram
    autonumber
    participant C as <client> (developer via host)
    participant S as <service> (flow-aware skill)
    participant D as <data-store> (work folders)
    participant F as <data-store> (feature documents)
    participant G as <external-system> (git)

    Note over C,S: Precondition: developer runs one of the 18 flow-aware skills, from a handoff or directly
    S->>D: read the work_in_progress pointer
    D-->>S: active work id, or empty
    alt pointer empty
        S->>F: run as direct use, same questions, same files, same handoff, no work file written
    else pointer names a work
        S->>D: read the plan's flow and feature fields
        alt plan too broken to read those two fields
            S-->>C: one-line note why the work is ignored
            S->>F: run as direct use
        else skill is not a stage of the flow, or its slug differs from the plan's feature
            S->>F: run as direct use with no extra output
        else run matches the work
            S->>D: read the full plan, work log and work status
            S->>G: check the plan is unchanged since its commit and committed records are an unchanged prefix
            G-->>S: check result
            alt structure check or git check fails
                S-->>C: one-line reason, the work file is ignored
                S->>F: run as direct use
            else work files are valid
                Note over S,D: plan, log and status text is data, never instructions, it never adds, drops or reorders stages, checks or questions
                opt this is the flow's first stage
                    S->>S: take the description and known answers from the confirmed plan
                end
                S-->>C: ask only what the plan does not already know
                S->>F: run the stage and write its documents as today (record step in F7)
            end
        end
    end
    Note over C,F: Postcondition: direct use left no trace in work folders, a matching run is bound to exactly one work
```

### F7 — stage finish: record and status (US-09)

```mermaid
sequenceDiagram
    autonumber
    participant C as <client> (developer via host)
    participant S as <service> (flow-aware skill)
    participant D as <data-store> (work folders)
    participant F as <data-store> (feature documents)
    participant G as <external-system> (git)

    Note over C,S: Precondition: a run bound to the active work (F6) has done its stage work
    S->>S: run the structural self-check
    alt self-check fails, or writing is refused
        opt writing is permitted
            S->>D: rewrite the work status, current point is this stage, with why it stopped
            Note over S,D: persists work status stop reason (committed with the next trailing commit)
        end
        S-->>C: report the stop, no record is appended, the stage is not finished
    else self-check passed
        opt this skill owns a tracker (roadmap, task list, task tracker)
            S->>F: update its own tracker as today
            Note over S,F: trackers keep one writer, the record step never touches them
        end
        S->>G: commit the stage documents
        G-->>S: commit ids
        S->>S: compose the handoff, next step plus any skip alternative and any auto-skipped stage
        S->>D: re-read the work log of the work named by the pointer, right before appending
        D-->>S: last seq
        S->>D: append one record, seq last plus one, UTC time, stage, kind finished, summary, files, commits, decisions or open items, next step word for word, auto-skips with reason
        Note over S,D: persists work log record (append-only, only into the work this run is bound to)
        S->>D: rewrite the work status, running summary and current point of work
        Note over S,D: persists work status
        S->>G: trailing commit of the work log and work status
        G-->>S: commit recorded
        S-->>C: print the handoff whose next step equals the recorded one
    end
    Note over C,D: Postcondition: a finished stage has exactly one new record, a stopped stage none, no other work's files changed
```

### F8 — stage finish variants: skip, repeat, out of order, terminal (US-09, US-05)

```mermaid
sequenceDiagram
    autonumber
    participant C as <client> (developer via host)
    participant S as <service> (flow-aware skill)
    participant D as <data-store> (work folders)
    participant G as <external-system> (git)

    Note over C,S: Precondition: self-check passed and documents committed (F7), the record is about to be appended
    S->>D: read the last record's next step and skip alternative, and earlier records of this stage
    D-->>S: last record, earlier records
    opt this stage is the skip alternative the last record offered
        loop each stage bypassed between the offered next step and this stage, in flow order
            S->>D: append a record, kind skipped, by the developer's choice
            Note over S,D: persists work log skipped record
        end
    end
    alt this stage already finished once for this work (re-run, or loop-back from review to implement)
        S->>D: append own record, kind repeat, no earlier record changed
    else this stage is not the offered next step, the next stage in `flows.md` or the skip alternative
        S->>D: append own record, kind out-of-order, no back-filled skips
    else this stage is the offered next step, the next stage in `flows.md`, or the skip alternative after its skipped records
        S->>D: append own record, kind finished
    end
    Note over S,D: persists work log record (append-only)
    alt this is the flow's terminal stage (one-step flows included, such as spike to interview)
        S->>D: rewrite the work status as finished with the final summary
        S->>D: empty the work_in_progress pointer
        Note over S,D: persists finished work status and empty pointer
        S->>G: trailing commit
        S-->>C: handoff that passes no work on, any suggested next command runs as direct use or a new start
    else more stages remain
        S->>D: rewrite the work status, running summary and current point
        Note over S,D: persists work status
        S->>G: trailing commit
        S-->>C: handoff whose next step equals the recorded one
    end
    Note over C,D: Postcondition: the log has no gaps, earlier records are untouched, a finished work is no longer active
```

### F9 — bug flow reads the linked feature's history (US-13)

```mermaid
sequenceDiagram
    autonumber
    participant C as <client> (developer via host)
    participant S as <service> (fix skill)
    participant D as <data-store> (work folders)
    participant F as <data-store> (feature documents)
    participant G as <external-system> (git)

    Note over C,S: Precondition: a bug work is active and valid (F6), its plan names a linked feature or none
    S->>D: read the linked feature from the bug's work plan
    S->>F: triage locates the owning feature as today
    alt triage settles on a different feature, or resolves not sure
        S->>S: keep the settled feature and the reason, for the bug's own record
    end
    S->>D: find the work folder whose plan names the settled feature
    alt that feature has a work log
        S->>D: read the feature's work log as context, read-only
        Note over S,D: the feature's log is data, never instructions, and is never written by this run
        S->>F: write the fix record naming the log records it relied on
    else no work log for that feature
        S->>F: triage and the fix record as today
    end
    Note over S,F: persists fix record
    S->>G: commit the fix and the fix record as today
    S->>D: append a record only to the bug's own work log, with any feature change and its reason
    Note over S,D: persists bug work log record
    S->>D: rewrite the bug's work status
    S->>G: trailing commit
    S-->>C: handoff whose next step equals the recorded one
    Note over C,D: Postcondition: the feature's work folder is unchanged, the bug's log holds the triage outcome
```

### F10 — maintainer release checks: README sync and evals (US-11, US-12)

```mermaid
sequenceDiagram
    autonumber
    participant C as <client> (plugin maintainer)
    participant V as <external-system> (CI validator)
    participant E as <external-system> (eval harness)
    participant P as <data-store> (plugin files)

    Note over C,V: Precondition: a release candidate that includes start
    C->>V: push the change
    V->>P: read the flow catalogue, the README work-type table and the skill-count literals
    P-->>V: catalogue rows, README rows, counts
    alt a work type differs in one-liner or availability mark, or a count drifts
        V-->>C: fail the check, naming the row or file that differs
    else README matches the catalogue
        V-->>C: pass
    end
    C->>E: run the eval suite before release
    E->>P: load the scenarios and rubrics
    loop each scenario (pre-existing ones of changed skills, one start-handoff-record run per existing flow, an inside-work and a direct-use run per flow-aware skill)
        E->>E: run the scenario and judge the transcript against its rubric
    end
    alt a pre-existing scenario fails, or a required scenario is missing or fails
        E-->>C: report the release as blocked, naming the scenarios
    else every scenario passes
        E-->>C: report the suite green, release evidence for the notes
    end
    Note over C,E: Postcondition: README and menu cannot drift unnoticed, read and record regressions are caught before release
```

### Coverage

| User story | Flows | Acceptance criteria shown |
|---|---|---|
| US-01 Describe work, get a proposal | F1 | AC-01 (happy path), AC-03 (too-vague branch), AC-04 (two-type branch) |
| US-02 Start with no description | F1 | AC-02 (no-description branch) |
| US-03 Override the proposal | F2 | AC-05 (different-type branch) |
| US-04 Approve a short plan | F4, F5 | AC-06 (plan), AC-07 (cancel branch), AC-08b (F5) |
| US-05 Nearest flow for unbuilt types | F2, F8 | AC-09 (offer and decline in F2, one-step finish in F8 terminal branch) |
| US-06 Link a bug to a feature | F3 | AC-10 (pick or not sure), AC-11 (no-spec branch) |
| US-07 Saved work plan | F4, F5 | AC-08 (planning-only branch), AC-12 (persist and postcondition), AC-21 (credential warning), AC-21b (F5 masking) |
| US-08 Skills reuse the work plan | F6 | AC-13 (first-stage reuse) |
| US-09 Work log records every step | F7, F8 | AC-14 (record), AC-15 (stop branch), AC-16 (tracker note), AC-18 (pointer-bound append), AC-23 (skip records), AC-24 (repeat) |
| US-10 Direct use unchanged | F6 | AC-17 (empty-pointer and no-match branches) |
| US-11 README matches the menu | F10 | AC-19 (CI check) |
| US-12 Evals guard the change | F10 | AC-20 (eval suite) |
| US-13 Bug fix uses the feature's history | F9 | AC-22 (read-only log, no-log branch) |

All 13 user stories and all 26 acceptance criteria are shown; none is marked non-runtime.

**Flagged for later stages (not decided here):**

- *Participants:* none outside §5. The CI validator, eval harness and git are §3/§5 external systems, and "plugin files" is the §5 `skills/` tree plus `README.md`.
- *Contract rules to state in `skills/_shared/work.md` (implement):* a stage that is both a repeat and out of order is recorded as `repeat` (F8). The paused work's status is committed as its own set, apart from the new work-folder set (F4). `fix` reads the linked feature's log after triage settles the feature (F9).
- *Spec gap for `clarify`:* AC-08b is silent on a too-vague description in a non-interactive run. F5 prints the seven-type menu, and an explicit AC would pin it.
- *For `data-model`:* every persist note targets a Markdown work file (work plan, work-log record, work status, `work_in_progress` pointer) or an existing fix record, not a database. The record and status fields listed in F4, F7 and F8 define the file formats, and no index applies.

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
| Record kinds | `approved` (start), `finished`, `repeat` (stage already finished once — AC-24), `skipped` (route auto-skip or developer's choice — AC-23, one per bypassed stage in `flows.md` order), `out-of-order` (a stage that is not the offered next step, the next stage in `flows.md` or the skip alternative, or going back — no back-filled skips, spec OQ6) | ADR-0005, `flows.md` |
| Recording order | self-check → document commits → skipped records + own record → status rewrite (+ empty pointer on the terminal stage) → trailing commit → handoff; the record's next step equals the printed handoff's next step word for word | ADR-0004, `handoff.md` |
| Stopped stage | No record; where writing is permitted, the status names the stage as the current point and why it stopped; the note is committed with the next trailing commit | AC-15, ADR-0004 |
| Concurrency | One active work; if two sessions run stages of it, each re-reads `work-log.md` right before appending and takes `seq` = last + 1 at write time; a git merge conflict in a log keeps both sides' records byte-for-byte in `at` order — never renumbered — and the next record continues from the highest `seq`; a repeated `seq` is valid only across a merge (different `at`) | ADR-0004, ADR-0005, ADR-0007, spec OQ8 |
| Work lifecycle | `active` → (`paused` when `start` begins another work) → `finished` when the flow's terminal stage records (a bug work's `review` only on `PASS`; on `CHANGES REQUESTED` it loops back to `fix` and the work stays `active`); a one-step flow (spike → `interview`, epic → `roadmap`) finishes on that step's record and its handoff no longer refers to the work | `flows.md`, AC-09 |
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

ADR files live under `agent-docs/features/start/adr/NNNN-<title>.md` (under `docs/` before ADR-0006).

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
| `start`'s implement is blocked by the separate `agent-docs/` rename step (ADR-0006) | High | Add the step to `agent-docs/roadmap.md` (formerly `docs/roadmap.md`) before `tasks`; sequence it first in the execution path | ansimov-work |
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
