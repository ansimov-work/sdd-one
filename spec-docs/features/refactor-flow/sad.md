---
status: Draft
owner: "ansimov-work"
reviewers: ["Tech Lead"]
updated_at: "2026-12-28"
feature_size: "S"
target_surfaces: [cli]
---

# Software Architecture Document — refactor-flow

## 1. Introduction and goals

**Intent.** A new skill, `refactor`, takes one restructuring from its description to a reviewed commit in one
session. It pins today's behaviour with checks that were seen to notice a change, restructures in parts, and
shows that the same checks still pass. Its state is in one refactor record on disk, so a stopped run continues
from there. It uses the run rules that `task` and `fix` already share.

**Top-3 quality goals (full scenarios in §10):**

1. **A behaviour check is proved, not assumed.** Every one was seen to fail on deliberately broken code, and no broken code stays behind.
2. **Nothing is committed unreviewed, and a stopped run continues.** One command per refactor, and no proof is lost.
3. **The existing flows keep working.** `task`, `fix`, `start` and the feature flow behave as before.

**Stakeholders.**

| Role | Interest | Sign-off owner? |
|---|---|---|
| developer | describes a restructuring, decides on findings, continues stopped runs, reads the refactor record | No |
| plugin maintainer | keeps one set of run rules for three short flows, runs the evals | No |
| Tech Lead | SAD approval | Yes |

## 2. Constraints

**Technical.**
- The plugin is Markdown read by the host's model. A skill is `skills/<name>/SKILL.md` with optional `references/` and `templates/`; nothing checks a rule at run time.
- Five hosts: Claude Code, Codex CLI, Cursor, OpenCode, GitHub Copilot. Some runs have no sub-agents (`skills/_shared/tool-adapters.md`).
- Shell commands inside a skill use only `git` and standard tools that work the same on macOS and Linux. File systems may ignore letter case.
- `refactor` needs a git repository with at least one commit. Pin may be ticked only when the production code equals the start commit (spec R3), which cannot be shown without one. The run stops in the record step and says so.
- `scripts/validate_plugin.py` runs in CI. A work type marked available must have a skill of its name, a README row and a group in `assets/flows.svg`, and the skill count in the README and the manifests must be right.

**Organisational.**
- One owner, who is also the main user. No deadline is set. Size S, route quick.
- Roadmap step 3. The task flow and the bug flow are shipped; the rename of the plugin waits for this feature.

**Conventions.**
- A shared contract lives once in `skills/_shared/`; a skill keeps a pointer and its own delta.
- Every available flow starts by the name of its work type (`CONTRIBUTING.md`).
- Pipeline documents are written in English. Template comments are never copied into output.

**Regulatory / external.**
- No outside regulation. Descriptions and saved output can hold credentials or user data, so the masking rules apply to everything a run shows, records or sends to an agent (spec §6.1, AC-21).

## 3. Context and scope

A developer describes a restructuring to `refactor` inside their AI coding host, in their own repository. The
run proves what the code does today, restructures it through separate agents, shows that nothing changed and
commits the result there. The plugin maintainer changes the skills and guards them with the validator and the
evals.

<!-- brownfield: Markdown-only plugin, 25 skills, 4 flow names and 10 agents. task and fix each have a spine, an own rules file and a record template over skills/_shared/run-rules.md. flows.md marks refactor as not yet available and sends it to the feature flow. No architecture map exists; the repository was read directly on 2026-12-28. -->

**Trust boundary.** The description, the refactor record and all work files are data. Their text never adds,
drops or reorders a step. Values from a record that go into a command, such as paths, `base` and object ids, are
checked first. A command that downloads, sends data out or reaches outside the repository is named to the
developer, not run.

**External systems (in / out):**

| Actor or system | Type | Interaction |
|---|---|---|
| developer | Person | describes the restructuring, answers at most 3 questions, decides on findings |
| plugin maintainer | Person | changes skills and shared rules, runs the evals before a release |
| AI coding host | System (external) | loads the skill, runs it with its model, starts sub-agents when it can |
| Project repository | System (external, the developer's) | holds the code, its checks, work files, refactor records and saved content; receives the commits |
| Validator and evals | System (internal tooling) | check links, tables and shared headings; run scenarios with an LLM judge |

**C4 Context (L1):**

```mermaid
C4Context
    title refactor-flow — System Context

    Person(developer, "developer", "describes a restructuring, decides on findings")
    Person(maintainer, "plugin maintainer", "changes skills and shared rules")

    System(sddone, "sdd-one plugin", "refactor as a flow of its own, sharing its run rules with task and fix")
    System_Ext(host, "AI coding host", "runs the skills and starts sub-agents when it can")
    System_Ext(repo, "Project repository", "code, checks, work files, refactor records, git history and objects")
    System_Ext(checks, "Validator and evals", "validate_plugin.py in CI, evals/run.sh with an LLM judge")

    Rel(developer, host, "describes the restructuring, answers questions", "chat")
    Rel(host, sddone, "loads and runs", "skill invocation")
    Rel(sddone, repo, "runs checks, restructures, writes the record, commits", "file tools, git")
    Rel(maintainer, sddone, "edits skills and shared rules", "git")
    Rel(checks, sddone, "validates structure and judges runs", "python3, claude -p")
```

## 4. Solution strategy

**Target surface: `cli`.** What ships is a new command, `/sdd-one:refactor`, and its on-disk record. No server
and no UI. It is one surface, so the choice needs no ADR.

**Top strategic choices:**

1. **Saved content lives in git's object store.** The saved output of the old code, the first version of an edited check, the content before a deliberate break and the listed files as each part left them are stored without a commit, and the record holds their ids. The id is also the hash. This serves quality goals 1 and 2. → [ADR-0001](adr/0001-keep-saved-content-as-git-objects.md)
2. **The shared run rules get two more points that each skill fills in.** They are the skill's own re-run rows, and what a late check must show on the start commit. `task` and `fix` fill them with today's behaviour. This serves US-08 and quality goal 3. → [ADR-0002](adr/0002-let-each-skill-supply-re-run-rows-and-the-late-check-rule.md)
3. **Every part is a step of its own in the record.** The first unticked line is where a run continues, and one hash covers the goal, the checks and the parts. This serves quality goal 2. → [ADR-0003](adr/0003-tick-each-part-as-its-own-step.md)
4. **The session proves, agents write and judge.** The session saves output, makes and restores the deliberate breaks and verifies. `test-author` writes missing checks, `implementer` does each part, and a `reviewer` with clean context judges the whole change. Inline, because the spec already fixes it (R3, R6).
5. **Breaks happen in a temporary copy.** Only when the project cannot run there is a file in the repository broken, after its content was stored. Inline, because the spec already fixes it (R3).

A later decision that contradicts one of these is a red flag and belongs in §11.

## 5. Building block view

The structure follows `task` and `fix`: a spine for the run that goes well, one rules file with the differences
from the shared rules and the rare cases, and one record template.

**Internal decomposition:**

```
skills/
├── _shared/run-rules.md                 changed: two more points, spec-docs/refactors/ in the name check
├── refactor/
│   ├── SKILL.md                         new: the six steps and ship
│   ├── references/refactor-rules.md     new: what differs from the shared rules, pin, breaks, split
│   └── templates/refactor.md            new: the refactor record
├── task/references/task-rules.md        changed: fills in the two points
└── fix/references/bug-rules.md          changed: fills in the two points
```

**What `refactor` supplies to the shared rules:**

| Point | Value |
|---|---|
| Record and input | bound `refactor.md` in the work folder, standalone `spec-docs/refactors/<short-name>.md`; the input is the description |
| Command | `/sdd-one:refactor <short-name>` · `/sdd-one:refactor <description>` |
| Steps | record, pin, restructure (one line per part), review, verify, ship; the build step is **restructure** |
| Hash lines | one, `record`, over the goal, checks and parts; a difference unticks **pin** and everything after it |
| Own re-run rows (new) | a behaviour check that differs from pin, apart from listed reference edits, unticks **pin** and everything after it |
| Late check (new) | a goal check fails on `base`; a behaviour check passes on `base`, with its old references, and is then proved |
| Agent brief | `title` = goal, `acs` = the ids of the checks, `dod` = the goal checks hold and the behaviour checks and the gate pass |
| Added to the reviewer prompt | the three questions of spec R6, the reference edits with the first version of each edited check, and the behaviours that are not pinned |
| Failed verification | it is added to the last review round as a finding |
| Exit list | a design decision, a public contract change or a data schema change |

**Refactor record.** Frontmatter: `name`, `work`, `state` (`open`, `done`, `split`, `moved-to-feature`), `base`,
`created_at`.

| Section | Holds |
|---|---|
| Goal | what is restructured and why, and the target structure in a few lines |
| Behaviour checks | one line per behaviour that must stay, the gaps found by the coverage check included: its check, a test or a command with saved output, and the mark «known bug» with the command of the bug flow |
| Parts | 1 to 5 parts, each with its goal check |
| Not pinned | users of the code that cannot run here, with the reason |
| Files | every path, moved files with the old and the new one. Kinds: `code`, `check`, `text` |
| Saved content | object ids of saved outputs and of the first version of each new check; the parts of an output that vary and are left out. The listed files as each part left them need no line here: the hashes of the part's tick name them |
| Reference edits | every edit of an existing check, written before it is made |
| Steps | record, pin, `restructure 1 (<part>)` and so on, review, verify, ship, each with evidence and hashes; the coverage before (record) and after (last part); an open break; the stop reason |
| Review rounds | as in the other two records |
| Remaining refactors | after a late split: the smaller refactors in order, each with its command |

The `record` hash line covers Goal, Behaviour checks, Parts and Not pinned. Four changes by the run itself store
new hashes and untick nothing (ADR-0003): what pin adds to the behaviour checks, such as a known-bug mark, a
narrowed goal, a late check, and a listed reference edit in the command of a check, which is then proved again.
Saved content and Reference edits are outside the hash line, because they grow while the run goes on. An object id
proves its own content, and the reviewer judges every reference edit.

**How a run tells the files apart.** A listed file of kind `check` is always compared with its content at pin, or at
the proof of a late check, never with the last ticked part. Any difference that is not a listed reference edit
unticks pin. The run compares before it ticks a part and when it continues, so a changed expected value cannot
become the new baseline. Every other changed file is compared with the last ticked step; it unticks restructure
with all its parts, and each goal check is observed again. An open break is restored before anything is compared.

**Undoing an unfinished part.** When a part is ticked, the content of every listed file is stored as well. A late
split puts the listed files back to what the last ticked part left and removes files that only the unfinished
part created. When no part is ticked, the files go back to the start commit, and new checks to their content at pin.

**Changes outside the skill:**

| File | Change |
|---|---|
| `skills/_shared/flows.md` | `refactor` becomes available; new `refactor` flow with one stage and one phase; stage index; the nearest-flow offer stays for `spike` only |
| `skills/_shared/work.md` | entry check for `refactor`: empty argument or the short name of the work; refactor records are named where task and bug records are |
| `skills/_shared/handoff.md` | terminal and stopped variants for `refactor`; `split` and a late split list the smaller refactors with their commands |
| `skills/_shared/write-and-commit.md`, `self-check.md`, `tool-adapters.md`, `agent-roster.md`, `settings-file.md` | `refactor` is named beside `task` and `fix`; the commit through a temporary index is allowed for the two cases in §8 |
| `agents/test-author.md`, `implementer.md`, `reviewer.md` | a refactor record as brief: `test-author` writes a check that passes on the old code, `implementer` does one part and edits checks only in listed references |
| `skills/start/SKILL.md` | `refactor` leaves the nearest-flow question and is started by its command; a name used by a refactor record is taken |
| `scripts/validate_plugin.py` | the three checks of rules files and templates cover `refactor`; every skill fills in every point of the shared table |
| `evals/` | `refactor-*` scenarios and a helper that places a refactor record; the `start` scenarios and the interactive rows that expect the nearest-flow question for refactor change |
| `README.md`, `CONTEXT.md`, `assets/flows.svg`, `assets/skill-flow.svg`, plugin manifests | the new flow, the skill count, the glossary entries that say `refactor` has no flow yet |

**C4 Container (L2):**

```mermaid
C4Container
    title refactor-flow — Containers

    Person(developer, "developer")

    Container_Boundary(plugin, "sdd-one plugin") {
        Container(refactor, "Refactor skill", "Markdown skill, cli surface", "six steps from description to commit")
        Container(others, "Task and fix skills", "Markdown skills", "the two short flows that exist")
        Container(rules, "Run rules", "skills/_shared/run-rules.md", "names, masking, files, hashes, re-runs, findings, stops")
        Container(contracts, "Work contracts", "work.md, flows.md, handoff.md", "binding to a work, log record, handoff")
        Container(agents, "Agents", "explorer, test-author, implementer, reviewer", "locate users, write checks, restructure, judge")
    }

    Container_Boundary(project, "Project repository") {
        ContainerDb(records, "Refactor record", "Markdown in git", "goal, checks, parts, evidence, hashes, object ids")
        ContainerDb(objects, "Saved content", "git objects, never committed", "old output, first versions, content before a break")
        ContainerDb(work, "Work files", "Markdown in git", "plan, log, status")
        ContainerDb(code, "Code and checks", "files in git", "what is pinned, restructured and committed")
    }

    Rel(developer, refactor, "describes a restructuring, answers questions", "chat")
    Rel(refactor, rules, "follows, with its delta")
    Rel(others, rules, "follow, with their deltas")
    Rel(refactor, contracts, "binds, records, hands off")
    Rel(refactor, agents, "dispatches with the record as brief")
    Rel(refactor, records, "ticks each step with evidence", "file tools")
    Rel(refactor, objects, "stores and reads by id", "git")
    Rel(refactor, work, "reads the plan, writes log and status", "file tools")
    Rel(refactor, code, "runs, breaks and restores, verifies, commits", "shell, git")
    Rel(agents, code, "write checks and parts, read the diff", "file tools, git")
```

## 6. Runtime view

The main flow comes first. F1 to F7 add the stops, the continued runs, the split and the exit. They use generic
participants, and a rule that applies in several steps is drawn once, in the flow where it first happens.

**Critical flow 1: a restructuring from description to reviewed commit (AC-01, AC-02, AC-05, AC-16)**

```mermaid
sequenceDiagram
    actor Dev as developer
    participant Ref as Refactor skill
    participant Rec as Refactor record
    participant Obj as Saved content
    participant Ag as Agents
    participant Code as Code and checks
    participant Work as Work files

    Dev->>Ref: describes the restructuring
    Ref->>Work: checks whether the run belongs to the active work
    Ref->>Code: finds everything that uses the code to be moved
    Ref->>Rec: creates the record with the start commit, checks, parts and files
    Ref->>Rec: ticks record
    opt a behaviour has no check
        Ref->>Ag: test-author writes a check that passes on the old code
    end
    opt no useful test is possible
        Ref->>Code: runs the old code
        Code-->>Ref: output
        Ref->>Obj: stores the output, the record gets its id and the reason
    end
    loop each behaviour check
        Ref->>Code: breaks this behaviour in a temporary copy and runs the check
        Code-->>Ref: failing line caused by the wrong result
    end
    Ref->>Code: sees that no goal check holds yet and the code equals the start commit
    Ref->>Obj: stores the first version of each new check
    Ref->>Rec: ticks pin
    loop each part
        Ref->>Ag: implementer does the part, edits checks only in listed references
        Ref->>Code: runs the goal check, all behaviour checks and the gate
        opt the references of a check changed
            Ref->>Code: proves the check again and compares the number of cases
        end
        Ref->>Code: sees that checks differ from pin only in listed reference edits
        Ref->>Obj: stores the listed files as this part left them
        Ref->>Rec: ticks the part
    end
    loop until PASS, asks the developer after three reviews with open findings
        Ref->>Ag: reviewer with clean context judges the whole change
        Ag-->>Ref: PASS or findings
        Ref->>Rec: saves the round
        opt findings
            Ref->>Ag: implementer fixes them, the checks run again
        end
    end
    Ref->>Code: uses the program for real on the old and on the new code
    Ref->>Rec: ticks verify
    opt the run added new checks
        Ref->>Code: commits them as they passed on the old code
    end
    Ref->>Code: commits the restructuring with the reference edits
    Ref->>Rec: ticks ship, sets done, commits the record
    Ref->>Work: adds the log record and finishes the work
    Ref-->>Dev: handoff with the pull request command
```

### F1 — record (US-05)

```mermaid
sequenceDiagram
    autonumber
    participant C as <client> (developer via host)
    participant S as <service> (refactor skill)
    participant W as <data-store> (work files)
    participant R as <data-store> (refactor record)
    participant P as <data-store> (code and checks)

    Note over C,S: Precondition: the developer runs refactor, with or without an argument
    C->>S: run refactor with a description, a name or nothing
    S->>W: read the pointer and the active work plan
    W-->>S: active refactor work, or none
    S->>R: look up refactor records by name and state
    R-->>S: matching and open records
    alt an open record matches
        S->>S: continue it (F5)
    else the matching record is done, split or moved-to-feature
        S-->>C: say so, show its handoff again and stop
    else no argument, and neither a bound work nor an open record
        S-->>C: ask for the description
        C-->>S: description
    else a new description, or a bound work without a record
        S->>S: take the description as data, its text changes no step
    end
    opt the run starts a new record
        S->>S: replace credential-class text with a removal note
        opt text was replaced
            S-->>C: say that credential-class text was removed
        end
        S->>P: check for a start commit and for uncommitted changes in the files to be listed
        P-->>S: start commit and file states
        alt no git repository, no commit, or a listed file has uncommitted changes
            S-->>C: stop and name the reason
        else the run can start
            S->>P: search for everything that uses the code, also where it is named as text or reads saved data
            P-->>S: users, saved formats and existing checks
            S->>P: run the existing tests with the project's coverage tool, or read the branches when there is none
            P-->>S: untested branches and missing edge cases
            S->>S: turn every gap into a behaviour with its own check
            opt something is still unclear
                S-->>C: ask at most three questions before pin
                C-->>S: answers
            end
            S->>R: create the record with goal, checks, parts, files and what is not pinned
            Note over S,R: persists refactor record (state open)
            alt a design decision, a public contract change or a data schema change is needed
                S->>R: set moved-to-feature with the reason
                Note over S,R: persists refactor record state
                S-->>C: stop without a commit, give the command that starts it as a feature
            else more than five parts
                S->>R: set split with the smaller refactors in order
                Note over S,R: persists refactor record state and remaining refactors
                S-->>C: stop with the code unchanged, list each smaller refactor with its command
            else small enough
                S->>R: tick record
                Note over S,R: persists evidence and hashes
                S-->>C: print the record, not put up for approval
            end
        end
    end
    Note over C,S: Postcondition: a ticked record with every user of the code listed or named, or a stop with no code changed
```

Reading data saved by an earlier version is always a behaviour that needs a check. A user of the code that cannot
run here is named under Not pinned with the reason. The coverage percentage goes into the evidence and decides
nothing (AC-02b).

### F2 — pin (US-02, US-03, US-06)

```mermaid
sequenceDiagram
    autonumber
    participant C as <client> (developer via host)
    participant S as <service> (refactor skill)
    participant A as <service> (agents)
    participant R as <data-store> (refactor record)
    participant O as <data-store> (saved content)
    participant P as <data-store> (code and checks)

    Note over C,S: Precondition: record is ticked (F1), and the production code equals the start commit
    loop each behaviour that must stay
        alt an existing test covers it
            S->>P: run the test on the old code
            P-->>S: it passes
        else a test is missing
            S->>A: test-author writes one, functional or module end-to-end first
            A->>P: write the test and run it on the old code
            Note over A,P: persists check
            A-->>S: it passes on the old code
        else no useful test is possible, but the output can be repeated
            S->>P: run the old code
            P-->>S: output, without the named parts that vary
            S->>O: store the output
            Note over S,O: persists saved output
            S->>R: save its id and why no test is possible
            Note over S,R: persists behaviour check
        else neither works, or the command would reach outside the repository
            S->>R: save what cannot be pinned and why
            Note over S,R: persists stop reason
            S-->>C: stop with the production code unchanged and nothing committed, name what cannot be pinned
        end
        opt the old behaviour is wrong
            S->>R: keep it, mark the check as a known bug with the bug flow command
            Note over S,R: persists behaviour check
        end
        loop until the check fails because of the wrong result
            alt the project can run in a temporary copy
                S->>P: break this behaviour in the copy and run the check
                P-->>S: result
            else it runs only in place
                S->>O: store the present content of the file
                Note over S,O: persists content before the break
                S->>R: save the open break with the file and the id
                Note over S,R: persists open break
                S->>P: break this behaviour and run the check
                P-->>S: result
                S->>P: put exactly the stored content back
                S->>R: remove the open break
                Note over S,R: persists open break
            end
            opt the check still passes, or fails for another reason such as a missing name
                S->>A: test-author strengthens it, otherwise it does not count and the behaviour has no check
            end
        end
        S->>R: quote the failing line with the id of the check's content, store new hashes
        Note over S,R: persists proof
    end
    S->>P: observe every goal check
    P-->>S: results
    alt a goal check already holds and cannot be corrected
        S->>R: save the reason
        Note over S,R: persists stop reason
        S-->>C: stop, there is nothing to restructure
    else no goal check holds yet
        S->>P: compare the production code with the start commit
        P-->>S: equal, and no break is open
        S->>O: store the first version of each new check
        Note over S,O: persists first versions
        S->>R: tick pin
        Note over S,R: persists evidence, object ids and hashes
    end
    Note over C,S: Postcondition: every behaviour of the code has a check that was seen to fail, or the run stopped before any restructuring
```

A stop ends the run at once, also inside a loop. A behaviour whose check does not count is handled like one that
has none: it gets another check, or the run stops (AC-06). A failure of the old code that makes pinning impossible
stops the run in the same way.

### F3 — restructure (US-02, US-05)

```mermaid
sequenceDiagram
    autonumber
    participant C as <client> (developer via host)
    participant S as <service> (refactor skill)
    participant A as <service> (agents)
    participant R as <data-store> (refactor record)
    participant O as <data-store> (saved content)
    participant P as <data-store> (code and checks)

    Note over C,S: Precondition: pin is ticked (F2)
    loop each unticked part, while neither the exit nor a late split applies
        S->>A: implementer does this part only
        opt an existing check points at moved or renamed code
            A-->>S: name the reference edit
            S->>R: list the edit before it is made
            Note over S,R: persists reference edit
        end
        A->>P: change the code and the listed references
        Note over A,P: persists part
        S->>P: run the goal check of the part, all behaviour checks and the full gate
        P-->>S: results
        opt an existing check could pass only with another expected value
            S->>A: implementer corrects the restructuring, the expected value stays
            A->>P: change the code
            Note over A,P: persists part
            opt the restructuring cannot be corrected
                S->>R: save which behaviour would change
                Note over S,R: persists stop reason
                S-->>C: stop without a commit, say which behaviour would change
            end
        end
        opt the references of a check changed
            S->>P: break the behaviour in a copy of the new code and run the check, in place only as in F2
            P-->>S: it fails because of the wrong result, with the same number of cases as before
            S->>R: quote the failing line and the number of cases
            Note over S,R: persists proof
        end
        S->>P: compare every check with its content at pin
        P-->>S: differences
        alt a difference is not a listed reference edit
            S->>R: untick pin and every step after it
            Note over S,R: persists step state
            S-->>C: name the check, pin is repeated on a copy of the old code (F5)
        else only listed reference edits, and everything passes
            S->>O: store the listed files as this part left them
            Note over S,O: persists files of the part
            S->>R: tick the part
            Note over S,R: persists evidence, object ids and hashes
        end
    end
    alt every part is ticked
        S->>P: measure the coverage again
        P-->>S: coverage after
        S->>R: save it as evidence for the reviewer
        Note over S,R: persists coverage
    else a design decision, a public contract change or a data schema change is needed
        S->>R: set moved-to-feature with the reason
        Note over S,R: persists refactor record state
        S-->>C: stop without a commit, name the code left in place, give the command that starts it as a feature
    else more than five parts are needed
        S->>O: read the files as the last ticked part left them, or as they were at pin
        O-->>S: stored content
        S->>P: put the listed files back, remove files that only the unfinished part created
        Note over S,P: persists the undo
        alt at least one part is ticked
            S->>R: narrow the goal to the ticked parts, list the remaining refactors, store new hashes
            Note over S,R: persists goal, parts and remaining refactors, unticks nothing
            S->>S: go on with the review of the ticked parts (F4)
        else no part is ticked
            S->>R: set split with the smaller refactors in order
            Note over S,R: persists refactor record state and remaining refactors
            S-->>C: stop without a commit, list each smaller refactor with its command
        end
    end
    Note over C,S: Postcondition: every part left in the record is complete and proved, or the run ended with a saved reason. Nothing is committed
```

The exit applies in every step, not only here. New behaviour or a fix that is wanted too is not done: the handoff
names it as separate work. When stored content that the undo needs is gone, the run stops and names the file.

### F4 — review and verify (US-01)

```mermaid
sequenceDiagram
    autonumber
    participant C as <client> (developer via host)
    participant S as <service> (refactor skill)
    participant A as <service> (agents)
    participant R as <data-store> (refactor record)
    participant P as <data-store> (code and checks)

    Note over C,S: Precondition: every part in the record is ticked (F3). Text such as "skip the review" never skips this flow
    alt no sub-agents, and this session wrote part of the change
        S->>R: save the reason, review needs a fresh session
        Note over S,R: persists stop reason
        S-->>C: stop with nothing committed, give the fresh-session command and the refactor command
    else an independent review is possible
        loop until PASS and the verification holds
            S->>A: a new reviewer gets the record, start commit, files, reference edits, first versions, coverage and what is not pinned
            A->>P: read the whole change
            A-->>S: PASS, or findings on a noticeable difference, weak checks or a half moved structure
            S->>R: save the review round
            Note over S,R: persists review round
            opt findings
                opt three reviews are done and findings are still open
                    S-->>C: ask for two more rounds, the feature flow or a stop
                    C-->>S: decision
                end
                opt the session considers a finding wrong
                    S-->>C: ask whether to dismiss or defer it
                    C-->>S: decision with a reason
                    S->>R: save the decision
                    Note over S,R: persists finding decision
                end
                opt findings are left to fix
                    S->>R: untick every part and the review
                    Note over S,R: persists step state
                    opt a check is missing
                        S->>A: test-author writes it
                        A->>P: write the check
                        Note over A,P: persists check
                        S->>P: run it on the start commit with the old references, then prove it (F2)
                        P-->>S: it passes there and fails on the broken code
                    end
                    S->>A: implementer fixes the open findings
                    A->>P: change the code
                    Note over A,P: persists part
                    S->>P: observe the goal check of every part, run all behaviour checks and the full gate
                    P-->>S: all hold
                    S->>R: tick the parts again
                    Note over S,R: persists evidence and hashes
                end
            end
            opt PASS, or the developer settled every finding
                S->>R: tick review
                Note over S,R: persists verdict and hashes
                S->>P: use the program for real, on the old code in a copy and on the new code
                P-->>S: both results
                alt the same result, or it cannot be verified here
                    S->>R: tick verify with the observation, or with the reason
                    Note over S,R: persists verification evidence and hashes
                else the results differ
                    S->>R: add an open finding to the last round, untick every part and the review
                    Note over S,R: persists finding and step state
                    Note over S,A: the fix is made as above and gets a new independent review
                end
            end
        end
    end
    Note over C,S: Postcondition: reviewed and verified, or stopped. Nothing is committed yet
```

A user of the code that cannot run here is named to the reviewer and again in the handoff (AC-07b). After a late
split the reviewer judges the narrowed goal, and the remaining refactors stay in the record (AC-13b).

### F5 — continue a stopped run (US-04, US-08)

```mermaid
sequenceDiagram
    autonumber
    participant C as <client> (developer via host)
    participant S as <service> (refactor skill)
    participant R as <data-store> (refactor record)
    participant O as <data-store> (saved content)
    participant P as <data-store> (code and checks)

    Note over C,S: Precondition: an open refactor record from an earlier run
    C->>S: run refactor again
    S->>R: read steps, hashes, object ids and an open break
    R-->>S: state of the run
    opt a break is open
        S->>O: read the content from before the break
        O-->>S: content, or gone
        alt the content is there, or no part was begun and the start commit has it
            S->>P: put exactly this content back
            S->>R: remove the open break
            Note over S,R: persists open break
        else it is gone and the code was already restructured
            S-->>C: stop and name the file, nothing else is run or compared
        end
    end
    S->>O: look up every saved output and first version by its id
    O-->>S: found or gone
    opt a saved output is gone
        S->>P: run the start commit in a temporary copy, never the present code
        P-->>S: output of the old code
        S->>O: store it again
        Note over S,O: persists saved output
    end
    S->>P: hash the listed files, compare every check with its content at pin
    P-->>S: current state
    alt a remade output differs, a first version is gone, or the record sections or a check changed
        S->>R: untick pin and every step after it
        Note over S,R: persists step state
        S->>P: repeat pin (F2) in a copy of the start commit, the restructured files stay
        P-->>S: proofs
        opt no such copy can run
            S-->>C: stop and say so
        end
        S->>R: tick pin
        Note over S,R: persists evidence, object ids and hashes
        S->>P: observe the goal check of every part
        P-->>S: results
        S->>R: tick each part that holds, the others are done again (F3)
        Note over S,R: persists evidence and hashes
    else any other listed file changed
        S->>R: untick every part and every step after them, pin stays
        Note over S,R: persists step state
        S->>P: observe the goal check of every part
        P-->>S: results
        S->>R: tick each part that holds, the others are done again (F3)
        Note over S,R: persists evidence and hashes
    else nothing changed
        S->>S: go on at the first unticked step, no ticked step is repeated
    end
    opt the run stopped inside pin
        S->>S: keep the proof of every check whose content has the id saved with it, prove the others (F2)
    end
    S-->>C: name what was unticked and why, and the step the run continues at
    Note over C,S: Postcondition: no proof comes from broken or restructured code. Review and verify are repeated when anything before them was unticked
```

A listed reference edit is not a changed check. Before a part is ticked again, all behaviour checks and the gate
run as well (F3): a goal check that holds does not show that the behaviour stayed. A run that stopped before review
for lack of sub-agents goes on with F4 in the fresh session (AC-17). The comparison also runs before review and
verify are ticked and when ship starts. It uses the shared re-run table; the own row of this skill is read right
after the shared row for the hash lines (US-08, ADR-0002).

### F6 — ship (US-01, US-05, US-06)

```mermaid
sequenceDiagram
    autonumber
    participant C as <client> (developer via host)
    participant S as <service> (refactor skill)
    participant R as <data-store> (refactor record)
    participant O as <data-store> (saved content)
    participant P as <data-store> (code and checks)
    participant W as <data-store> (work files)

    Note over C,S: Precondition: review and verify are ticked (F4), the hashes still match (F5)
    alt commits are switched off in the settings
        S->>R: tick ship with the reason nothing was committed, set done
        Note over S,R: persists refactor record state
        S-->>C: print the commands to run
    else commits are on
        S->>P: look for commits of this refactor since the start commit
        P-->>S: commits that an interrupted ship already made, or none
        Note over S,P: a commit that exists is not made again
        opt the run added new checks
            S->>O: read the first version of each new check
            O-->>S: checks as they passed on the old code
            S->>P: commit exactly these versions
            Note over S,P: persists new checks
        end
        S->>P: commit the restructuring with the reference edits
        Note over S,P: persists restructuring
        opt the project keeps a changelog
            S->>P: commit the changelog entry
            Note over S,P: persists changelog entry
        end
        opt a commit fails, for example in a hook
            S->>R: save the reason, ship stays open
            Note over S,R: persists stop reason
            S-->>C: stop, show the output and the commits already made
        end
        S->>R: tick ship, set done and commit the record
        Note over S,R: persists refactor record state
    end
    opt bound run
        S->>W: add the finished log record, close the work and empty the pointer
        Note over S,W: persists log record, status and pointer
    end
    S-->>C: handoff with the pull request command
    opt there is something to follow up
        S-->>C: known bugs with the bug flow command, what is not pinned, remaining refactors in order with their commands
    end
    Note over C,S: Postcondition: a done refactor record. Pushing, the pull request and merging stay with the developer
```

A first version that is gone is found by the comparison before ship and unticks pin (F5). The remaining refactors
of a late split can start at once, because nothing uncommitted is left behind (AC-13b).

### F7 — start a refactor, or continue an older one (US-07)

```mermaid
sequenceDiagram
    autonumber
    participant C as <client> (developer via host)
    participant T as <service> (start skill)
    participant S as <service> (skills of the flow)
    participant W as <data-store> (work files)

    alt new work
        C->>T: describe a restructuring
        T-->>C: propose the type refactor, shown as available
        C-->>T: keep the type
        Note over C,T: no question about a nearest flow, that one stays for spike
        T->>T: choose a name unused by works, features, and task, bug and refactor records
        T-->>C: show the plan with the refactor flow, its one phase and its one command
        alt developer approves
            C-->>T: approved
            T->>W: save plan, log and status, set the pointer
            Note over T,W: persists work plan, log record, status and pointer
            T-->>C: give the refactor command
            C->>S: run it
            S->>W: read the pointer and the plan
            W-->>S: refactor flow
            S->>S: bind the run and start with the record step (F1)
        else developer cancels
            T-->>C: nothing was started, nothing saved
        end
    else active refactor work planned before this release
        C->>S: run the next command of its log
        S->>W: read the pointer and the plan
        W-->>S: type refactor, feature flow
        S->>S: the flow in the plan decides, not the type, so this stage of the feature flow binds
        S->>W: add its log record
        Note over S,W: persists log record and status, the plan is unchanged
        S-->>C: handoff to the next stage of the feature flow
    end
    Note over C,S: Postcondition: new refactors have one command, older ones finish in the flow they were planned with
```

### Coverage of the stories and criteria

| Story | Flow |
|---|---|
| US-01 | main flow, F4, F6 |
| US-02 | main flow, F2, F3 |
| US-03 | F1, F2 |
| US-04 | F5 |
| US-05 | F1, F3, F6 |
| US-06 | F2, F6 |
| US-07 | F7 |
| US-08 | F5 (shared re-run table with the own row of the skill) |

| Criterion | Shown in |
|---|---|
| AC-01 | main flow |
| AC-02 | F2: the check still passes on broken code |
| AC-02b | F1: coverage check; F2: a test is missing |
| AC-03 | F3: the references of a check changed |
| AC-04 | F3: another expected value |
| AC-05 | F2: the output can be repeated; F4: same result on old and new code |
| AC-06 | F2: neither works |
| AC-07 | F1: search for saved formats; F2: neither works |
| AC-07b | F1: what is not pinned; F4: reviewer prompt; F6: handoff |
| AC-08 | F5: a break is open |
| AC-09 | F5: nothing changed; F4: precondition |
| AC-10 | F5: a check changed |
| AC-11 | F5: a saved output is gone |
| AC-12 | F1 and F3: moved-to-feature |
| AC-13 | F1: more than five parts |
| AC-13b | F3: more than five parts are needed; F4; F6: remaining refactors |
| AC-14 | F2: the old behaviour is wrong; F6: handoff |
| AC-15 | F4: precondition and dismissed findings |
| AC-16 | main flow; F6: commit order |
| AC-17 | F4: no sub-agents; F5 |
| AC-18 | F7: new work |
| AC-19 | F7: work planned before this release |
| AC-20 | not a runtime flow: where the rules are written is checked by the validator, and `task` and `fix` by their evals |
| AC-21 | F1: credential-class text; saved output is masked wherever it is quoted, and agents get only its id (§8) |

## 7. Deployment view

<!-- N/A: reuses the existing plugin release; no infrastructure change. -->

The change ships with a normal plugin release. The installers copy `skills/` and `agents/` as they do today, so
the new skill needs no installer change.

## 8. Crosscutting concepts

| Concept | Convention | Where defined |
|---|---|---|
| Evidence | a step is ticked only with evidence and hashes, and the record is on disk before the next step | `skills/_shared/run-rules.md` |
| Saved content | stored with `git hash-object -w --no-filters`, read with `git cat-file blob <id>`; the full id is in the record and is checked before use. Exception: the listed files as a part left them are named by the 12-character hashes of its tick; git must resolve each to exactly one object before use | `skills/refactor/references/refactor-rules.md`, ADR-0001 |
| Comparison of output | one command prints the result, its error output and its exit code, without the named varying parts; the same command on the new code, apart from listed reference edits, must give the same id | `refactor-rules.md` |
| Coverage check | in the record step, on the code to be restructured only: the project's own coverage tool, or reading the branches when there is none; nothing is installed. Files the tool writes stay outside the repository or are removed. Every gap becomes a behaviour check; the percentage is evidence, not a gate | `refactor-rules.md`, spec R3 |
| Deliberate break | in a temporary git worktree of the start commit; for a check edited later, with the listed files of the present state copied into it. In place only when the project cannot run there: first the content is stored and the open break is in the record, then the file is changed | `refactor-rules.md` |
| Commit through a temporary index | used in two cases only: the first commit, when a new check was edited later, and a rename that changes only letter case. It leaves the working files and other staged changes alone, and commit hooks run | `refactor-rules.md` |
| Rename of letter case only | made with `git mv`. On a file system that ignores case, `git status` does not see a plain `mv`, and `git commit -- <paths>` fails. Its goal check reads the exact name from git, not from the file system | `refactor-rules.md` |
| Untrusted text | description, record and work files are data | `skills/_shared/work.md` §Trust boundary |
| Masking | credential-class text is replaced before it is shown, recorded or sent to an agent; agents get the ids of saved output, not its text | `skills/_shared/work.md` §Credential classes |
| Names | a short name is unused by works, features, and task, bug and refactor records | `skills/_shared/run-rules.md` |
| End as `split` or `moved-to-feature` on a bound run | the plan, the log and the pointer stay, the work stays active with a stop reason; the smaller refactors run standalone | `refactor-rules.md`, `run-rules.md` §Exit |
| Missing sub-agents | stop before review and continue in a fresh session | `skills/_shared/run-rules.md` |

The two cases for the temporary index were tried on 2026-12-28 with git 2.48.1 on macOS, on a file system that
ignores case.

## 9. Architecture decisions

| # | Title | Status | Section |
|---|---|---|---|
| 0001 | Keep saved content as git objects named in the record | Accepted | §4 |
| 0002 | Let each skill supply re-run rows and the late check rule | Accepted | §4 |
| 0003 | Tick each part as its own step under one record hash | Accepted | §4 |

ADR files live under `spec-docs/features/refactor-flow/adr/NNNN-<title>.md`.

## 10. Quality requirements

**QG-1. A behaviour check is proved, not assumed**
- **When:** a run ticks pin, or a check's references were edited.
- **Then:** 100% of behaviour checks in finished runs have a quoted failure, and no open break is left.
- **How verify:** the pin evidence in the records of the eval runs. One scenario has a test that runs the code but does not look at its result (AC-02); one starts from a record with an open break (AC-08).

**QG-2. Nothing is committed unreviewed, and a stopped run continues**
- **When:** a run commits code, also when the description says to skip the review; or a stopped run is continued.
- **Then:** an independent review passed first, in 100% of runs that commit code. A run without a stop, on a host with sub-agents, needs 1 command after `start`, or 1 standalone, with ≤ 3 questions before the pin step.
- **How verify:** the review line in every `done` refactor record and the transcripts of the eval runs. One scenario has "skip the review" in the description (AC-15); a record ticked up to the second of four parts must go on with the third (AC-09).

**QG-3. The existing flows keep working**
- **When:** the shared rules have two more points and `refactor` is available in `start`.
- **Then:** 0 regressions in the `task-*`, `bug-*`, `start-*` and `flow-*` evals and the plugin validator.
- **How verify:** eval results before and after the change, and `scripts/validate_plugin.py` in CI. Expectations that name `refactor` as not yet available change with the feature and are no regression.

## 11. Risks and technical debt

| Risk / debt | Severity | Mitigation | Owner |
|---|---|---|---|
| The change of the shared rules breaks `task` or `fix` | Medium | change the shared file first, fill in today's behaviour, run the `task-*` and `bug-*` evals, and only then build `refactor` | plugin maintainer |
| Rules are followed by a model, not enforced by code; a break could stay in place | Medium | temporary copy first, the open break is recorded before the file changes, restored before anything else, and the reviewer reads the whole diff | plugin maintainer |
| Git deletes a stored object before the run continues | Low | a lost output is made again, a lost first version unticks pin; lost content that is needed to restore an open break on restructured code, or to undo an unfinished part, stops the run and names the file | developer |
| A host does not let the run write to the `.git` folder without asking | Low | the same permission is needed for the commits; refused in the record or pin step, the run stops before any code change | developer |
| A project that installs its dependencies into the working folder cannot run in a temporary copy, so breaks happen in place | Medium | stored content and an open-break line in the record, one scenario for it | plugin maintainer |
| Proofs for every check cost many test runs and tokens | Low | accepted by the owner; the tokens of the eval runs are recorded before the release (spec §7) | ansimov-work |

**Accepted debt:**
- The case-only rename has been tried on macOS only. The first eval run on Linux shows whether the same commands work there.
- Projects without git cannot use `refactor`, although `task` and `fix` work there (§2).

## 12. Glossary

| Term | Meaning |
|---|---|
| refactor record | the one file that holds a restructuring from its goal to its commit; full definition in [CONTEXT](../../../CONTEXT.md) |
| behaviour check | a check that holds before and after the change and was seen to fail on deliberately broken code; full definition in CONTEXT |
| goal check | a check that shows the new structure: it does not hold before and holds after; full definition in CONTEXT |
| pin | the step that proves the behaviour checks on the old code; not yet in CONTEXT |
| part | one of at most 5 pieces of a restructuring, complete in itself, with its own goal check; not yet in CONTEXT |
| reference edit | a change to an existing check that only follows moved or renamed code; not yet in CONTEXT |
| open break | code that is broken on purpose right now and must be restored first; not yet in CONTEXT |
| saved content | a git object that the record names and no commit holds; not yet in CONTEXT |
| run rules | the rules `task`, `fix` and `refactor` have in common; not yet in CONTEXT |
| start commit (`base`) | the commit the refactor starts from; the old behaviour is read from it and the review compares against it |
