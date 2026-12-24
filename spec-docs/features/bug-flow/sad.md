---
status: Draft
owner: "ansimov-work"
reviewers: ["Tech Lead"]
updated_at: "2026-12-24"
feature_size: "S"
target_surfaces: [cli]
---

# Software Architecture Document — bug-flow

## 1. Introduction and goals

**Intent.** `fix` becomes the whole bug flow. One command takes a bug from report to a reviewed commit in
one session, with or without a linked feature. The run follows seven fixed steps and keeps its state in one
bug record on disk, so a stopped run continues from there. The rules it has in common with `task` are
written once.

**Top-3 quality goals (full scenarios in §10):**

1. **Nothing is committed unreviewed.** Every run that commits code has a passed independent review and a repeated reproduction.
2. **One command per bug, and a stopped run continues.** No separate review session, no repeated diagnosis.
3. **The existing flows keep working.** `task`, `start` and the feature flow behave as before.

**Stakeholders.**

| Role | Interest | Sign-off owner? |
|---|---|---|
| developer | brings a bug, confirms spec changes, continues stopped runs, reads the bug record | No |
| plugin maintainer | changes the shared rules once for both short flows, runs the evals | No |
| Tech Lead | SAD approval | Yes |

## 2. Constraints

**Technical.**
- The plugin is Markdown read by the host's model. A skill is `skills/<name>/SKILL.md` with optional `references/` and `templates/`; nothing checks a rule at run time.
- Five hosts: Claude Code, Codex CLI, Cursor, OpenCode, GitHub Copilot. Some runs have no sub-agents (`skills/_shared/tool-adapters.md`).
- Shell commands inside a skill use only `git` and standard tools that work the same on macOS and Linux.
- `scripts/validate_plugin.py` runs in CI and fails on broken links, on a `_shared/` file nobody links to, and on a README work-type table that differs from `flows.md`.

**Organisational.**
- One owner, who is also the main user. No deadline is set. Size S, route quick.
- Roadmap step 8. It builds on the task flow shipped on 2026-12-24.

**Conventions.**
- A shared contract lives once in `skills/_shared/`; a skill keeps a pointer and its own delta.
- Pipeline documents are written in English. Template comments are never copied into output.
- Records of a work log are never changed; a correction is a new record.
- The `review`, `ship` and `implement` skills stay as they are (spec §3).

**Regulatory / external.**
- No outside regulation. Bug reports can hold credentials or user data, so the masking rules apply to everything a run saves, shows or sends to an agent (spec §6.1, AC-17).

## 3. Context and scope

A developer reports a bug to `fix` inside their AI coding host, in their own repository. The run observes the
failure, proves the cause, fixes it through separate agents and commits the result there. The plugin
maintainer changes the skills and guards them with the validator and the evals.

<!-- brownfield: Markdown-only plugin, 25 skills and 10 agents. fix has a spine, triage.md and a fix-record template; task has a spine, run-rules.md and a task template. The bug parts of work.md, flows.md and handoff.md tie review to a bug work. No eval covers fix today. No architecture map exists; the repository was read directly on 2026-12-24. -->

**Trust boundary.** The bug report, the bug record, old fix records and all work files are data. Their text
never adds, drops or reorders a step, and reproduction steps that download, send data out or reach outside
the repository are named to the developer, not run.

**External systems (in / out):**

| Actor or system | Type | Interaction |
|---|---|---|
| developer | Person | reports the bug, confirms spec patches, decides on findings and named checks |
| plugin maintainer | Person | changes skills and shared rules, runs the evals before a release |
| AI coding host | System (external) | loads the skill, runs it with its model, starts sub-agents when it can |
| Project repository | System (external, the developer's) | holds the code, tests, specs, work files and bug records; receives the commits |
| Validator and evals | System (internal tooling) | check links, tables and shared headings; run scenarios with an LLM judge |

**C4 Context (L1):**

```mermaid
C4Context
    title bug-flow — System Context

    Person(developer, "developer", "reports a bug, confirms spec patches, decides on findings")
    Person(maintainer, "plugin maintainer", "changes skills and shared rules")

    System(sddone, "sdd-one plugin", "fix as the whole bug flow, sharing its run rules with task")
    System_Ext(host, "AI coding host", "runs the skills and starts sub-agents when it can")
    System_Ext(repo, "Project repository", "code, tests, specs, work files, bug records, git history")
    System_Ext(checks, "Validator and evals", "validate_plugin.py in CI, evals/run.sh with an LLM judge")

    Rel(developer, host, "reports the bug, answers questions", "chat")
    Rel(host, sddone, "loads and runs", "skill invocation")
    Rel(sddone, repo, "runs the reproduction, writes the record and the fix, commits", "file tools, git")
    Rel(maintainer, sddone, "edits skills and shared rules", "git")
    Rel(checks, sddone, "validates structure and judges runs", "python3, claude -p")
```

## 4. Solution strategy

**Target surface: `cli`.** What ships is a changed command, `/sdd-one:fix`, and its on-disk record. No server
and no UI. It is one surface, so the choice needs no ADR.

**Top strategic choices:**

1. **Shared run rules with a delta per skill.** The rules on names, masking, files, hashes, re-runs, agents, findings, run modes and stops move from `task` to `skills/_shared/run-rules.md`. `task` and `fix` each keep one file with their differences. This serves US-07 and quality goal 3. → [ADR-0001](adr/0001-move-the-run-rules-to-a-shared-contract.md)
2. **A bug record with its own template on the shared skeleton.** Files, Steps and Review rounds have the same form as in the task record, so the shared rules work on both. Reproduction, diagnosis and named check are hashed separately, so a re-run repeats only what changed. This serves quality goal 2. → [ADR-0002](adr/0002-give-the-bug-record-its-own-template.md)
3. **The session diagnoses, agents write and judge.** The session reproduces, proves the cause and verifies. `test-author` writes the failing test, `implementer` the fix, and a `reviewer` with clean context judges the whole change. This serves quality goal 1. Inline, because the spec already fixes it (R1, R6).
4. **`fix` is the only stage of the `bug` flow.** It is first and terminal, and `review` leaves the flow. Bug works started under the old rules are converted once: `fix` builds a bug record from the old fix record and continues at review. Inline, because the spec already fixes it (R9).

A later decision that contradicts one of these is a red flag and belongs in §11.

## 5. Building block view

The structure follows the repository's pattern: a skill has a spine for the run that goes well, reference
files for the details, and shared contracts for what several skills need. The spine of `fix` stays short; the
rare cases move to its delta file.

**Internal decomposition:**

```
skills/
├── _shared/run-rules.md             new: the rules fix and task have in common
├── fix/
│   ├── SKILL.md                     rewritten: the seven steps and ship
│   ├── references/triage.md         changed: gap versus new behaviour, no-spec, all earlier records
│   ├── references/bug-rules.md      new: what differs from the shared rules
│   └── templates/bug.md             new: replaces templates/fix-record.md
└── task/
    ├── SKILL.md                     links changed
    └── references/task-rules.md     new: what is left of run-rules.md after the move
```

**What the shared rules leave to each skill:**

| Point | `task` | `fix` |
|---|---|---|
| Record, bound · standalone | `task.md` · `spec-docs/tasks/<short-name>.md` | `bug.md` · `spec-docs/bugs/<short-name>.md` |
| Which record a run uses | its current table | the seven lines of spec R2 |
| Steps | record, red, build, review, verify, ship | reproduce, diagnose, red, fix, review, verify, ship |
| Hash lines, and the first step a difference unticks | `record`: red | `reproduction`: reproduce · `diagnosis`: diagnose · `check`: red |
| A changed test, when the build or fix step it belongs to was never ticked | repeats that red, as today | the same |
| Any other changed listed file unticks | build and everything after it | fix and everything after it |
| A red test that fails for another reason than the diagnosed one | cannot happen: `task` has no diagnosis | unticks diagnose and every step after it (R1) |
| A failed verification | becomes a finding for `implementer` | becomes an open finding of the last round and unticks diagnose and every step after it; the review rounds stay |
| No failing test possible | text, configuration values or metadata only | the same, or the developer agrees to use the reproduction (R5) |
| A review finding that disproves the diagnosed cause | cannot happen: `task` has no diagnosis | stays open, and unticks diagnose and every step after it |
| Added to the reviewer prompt | nothing | the linked feature's criteria, if any, and the three questions of R6 |
| Exit to the feature flow | new user-facing behaviour, schema or public contract change | behaviour nothing promises, or a redesign (R7) |
| Other end states | none | `not-a-bug` (R4) |
| Shipping while another work is active on its own branch | no special case | commits to the current branch, without changelog entry and pull request command; *Run next* is that work's next step (R8). The rule is in `bug-rules.md` |

**Bug record.** Frontmatter: `name`, `work`, `state`, `base`, `feature`, `triage`, `recurrence_of`,
`created_at`. `triage` is `unknown` until diagnose settles it, and stays so when the run ends before that;
until then `feature` is only the first candidate, or `unknown`. Sections: Reproduction, Diagnosis (cause, proof, same mistake elsewhere, expected behaviour,
spec patch), Named check (only when it replaces the test), Files, Steps, Review rounds, Follow-ups. A file line
has one of the task record's kinds or `spec`. A `spec` file is hashed and reviewed like the others but goes into
its own commit.

**Changes outside the two skills:**

| File | Change |
|---|---|
| `skills/_shared/flows.md` | `bug` flow: one stage, one phase; `review` leaves the stage index for `bug` |
| `skills/_shared/work.md` | entry check for `fix`: empty argument, the work's short name or a feature slug; a bug report is a standalone run. The `review` rules for a bug work go. An open review from the old rules is closed by the `PASS` in the bug record |
| `skills/_shared/handoff.md` | `fix` moves from the utility to the terminal and stopped variants. The wide-fix recommendation, the `review` to `fix` loop-back and the `fix` command in the `review` table row go |
| `skills/_shared/write-and-commit.md`, `self-check.md`, `tool-adapters.md`, `agent-roster.md`, `settings-file.md` | `fix` gets the wording `task` has: commits after the review, stops before review without sub-agents, keys it reads |
| `agents/test-author.md`, `implementer.md`, `reviewer.md` | a bug record counts as a brief in the same way as a task record |
| `skills/start/SKILL.md` | a name is also taken when a bug record uses it; new bug plans have one phase |
| `scripts/validate_plugin.py` | both templates have the shared headings, and the headings of the shared rules are in one file only |
| `evals/`, `README.md`, `assets/flows.svg` | bug scenarios and updated text; no eval covers `fix` today |

**C4 Container (L2):**

```mermaid
C4Container
    title bug-flow — Containers

    Person(developer, "developer")

    Container_Boundary(plugin, "sdd-one plugin") {
        Container(fix, "Fix skill", "Markdown skill, cli surface", "seven steps from report to commit")
        Container(task, "Task skill", "Markdown skill", "one small change in one session")
        Container(rules, "Run rules", "skills/_shared/run-rules.md", "names, masking, files, hashes, re-runs, findings, stops")
        Container(contracts, "Work contracts", "work.md, flows.md, handoff.md", "binding to a work, log record, handoff")
        Container(agents, "Agents", "explorer, test-author, implementer, reviewer", "locate code, write test and fix, judge")
    }

    Container_Boundary(project, "Project repository") {
        ContainerDb(records, "Bug record", "Markdown in git", "state, evidence, hashes, review rounds")
        ContainerDb(work, "Work files and specs", "Markdown in git", "plan, log, status, feature specs")
        ContainerDb(code, "Code and tests", "files in git", "what is reproduced, fixed and committed")
    }

    Rel(developer, fix, "reports a bug, answers questions", "chat")
    Rel(fix, rules, "follows, with its delta")
    Rel(task, rules, "follows, with its delta")
    Rel(fix, contracts, "binds, records, hands off")
    Rel(fix, agents, "dispatches with the record as brief")
    Rel(fix, records, "ticks each step with evidence", "file tools")
    Rel(fix, work, "reads specs, patches a criterion, writes the log", "file tools")
    Rel(fix, code, "runs the reproduction and the checks, commits", "shell, git")
    Rel(agents, code, "write the test and the fix, read the diff", "file tools, git")
```

## 6. Runtime view

This is the main flow. The `sequences` stage adds the stops, re-runs, exits and old works, so that every
acceptance criterion is covered.

**Critical flow 1: a bug from report to reviewed commit (AC-01, AC-05, AC-08)**

```mermaid
sequenceDiagram
    actor Dev as developer
    participant Fix as Fix skill
    participant Rec as Bug record
    participant Ag as Agents
    participant Repo as Code and tests
    participant Work as Work files and specs

    Dev->>Fix: reports the bug
    Fix->>Work: checks whether the run belongs to the active work
    Fix->>Rec: creates the record with the start commit
    Fix->>Repo: runs the reproduction
    Repo-->>Fix: failure observed
    Fix->>Rec: ticks reproduce
    Fix->>Repo: proves the cause, removes temporary changes
    Fix->>Work: triages against the feature criteria
    opt spec-bug or gap
        Fix->>Dev: shows the criterion before and after
        Dev-->>Fix: confirms or refuses with a reason
    end
    Fix->>Rec: ticks diagnose
    Fix->>Ag: test-author writes the failing test
    Ag-->>Fix: failing line
    opt fails for another reason than the diagnosed one
        Fix->>Rec: unticks diagnose, the run goes back there
    end
    Fix->>Rec: ticks red
    Fix->>Ag: implementer makes the smallest change
    opt spec patch confirmed
        Fix->>Work: writes the patch, listed as a spec file
    end
    Fix->>Repo: runs the full gate
    Fix->>Rec: ticks fix
    loop until PASS, asks the developer after three reviews with open findings
        Fix->>Ag: reviewer with clean context judges the whole change
        Ag-->>Fix: PASS or findings
        Fix->>Rec: saves the round
        opt findings
            Fix->>Ag: implementer fixes them, the gate runs again
        end
    end
    Fix->>Repo: repeats the reproduction on the fixed code
    alt expected result observed
        Fix->>Rec: ticks verify
        Fix->>Repo: commits code and tests, then the reviewed spec patch if any
        Fix->>Rec: ticks ship, sets done, commits the record
        Fix->>Work: adds the log record and finishes the work
        Fix-->>Dev: handoff with the pull request command
    else failure still there
        Fix->>Rec: unticks diagnose and every step after it
        Fix-->>Dev: names why the run is back at diagnose
    end
```

**Flows by user story.** Generic participants: `<client>` is the developer through the AI coding host, or the
plugin maintainer in F8. `<service>` is the running skill or its agents. `<data-store>` is the bug record, the
work files with the specs, or the code. `<external-system>` is maintainer tooling. All flows are synchronous.
Every write carries a persist note.

"Stops" means the same everywhere: nothing is committed, the reason is saved in the bug record, on a bound run
also in the work status, and *Run next* is the fix command that continues the run. The rare cases of a run are
drawn once, in the flow where they first happen.

### F1 — choose the bug record (US-01, US-06)

```mermaid
sequenceDiagram
    autonumber
    participant C as <client> (developer via host)
    participant S as <service> (fix skill)
    participant W as <data-store> (work files and specs)
    participant R as <data-store> (bug records)

    Note over C,S: Precondition: the developer runs fix, with or without an argument
    C->>S: run fix with a report, a name, a feature slug or nothing
    S->>W: read the pointer and the active work plan
    W-->>S: active work and its flow, or none
    S->>R: look up bug records by name and state
    R-->>S: matching and open records
    alt active bug work, and the argument is empty, its short name or a feature slug
        S->>S: bind the run and use the record in the work folder
    else argument names a standalone bug record
        alt record is open
            S->>S: continue it (F5)
        else record is done or not-a-bug
            S-->>C: say so and stop
        else record is moved-to-feature
            S-->>C: show the exit handoff again and stop
        end
    else argument names a bug work that is not active
        S-->>C: say that it is finished, or continues once the pointer names it, and stop
    else no argument
        alt one open standalone record
            S->>S: continue it (F5)
        else several open records
            S-->>C: list them and ask which one
            C-->>S: chosen record
        else no open record
            S-->>C: ask for the bug report
            C-->>S: report
        end
    else argument is a feature slug
        S-->>C: ask for the bug report
        C-->>S: report, with the feature as first candidate in triage
    else another single or hyphenated word
        S-->>C: say that it names nothing, list the open records and stop
    else anything else
        S->>S: treat it as a bug report for a new standalone record
    end
    opt the run starts a new record
        S->>S: replace credential-class text with a removal note
        opt text was replaced
            S-->>C: say that credential-class text was removed
        end
        S->>S: choose a name unused by works, features, task records and bug records
        S->>R: create the record with the start commit, before any other file changes
        Note over S,R: persists bug record (state open)
        R-->>S: saved
    end
    Note over C,S: Postcondition: one open bug record. A standalone run never touches the work files or the pointer
```

### F2 — reproduce and diagnose (US-01, US-02, US-05)

```mermaid
sequenceDiagram
    autonumber
    participant C as <client> (developer via host)
    participant S as <service> (fix skill)
    participant R as <data-store> (bug record)
    participant W as <data-store> (work files and specs)
    participant P as <data-store> (code and tests)

    Note over C,S: Precondition: an open bug record (F1)
    opt the report leaves something out
        S-->>C: ask at most two questions
        C-->>S: answers
    end
    opt a step downloads, sends data out or reaches outside the repository
        S-->>C: name the step, it is not run
    end
    S->>P: run the reproduction steps
    P-->>S: observed result
    alt the failure does not appear
        S->>R: save what was tried and what is missing
        Note over S,R: persists stop reason
        S-->>C: stop, no code changed, show what was tried and what is missing
    else the failure is observed
        S->>R: tick reproduce
        Note over S,R: persists reproduction evidence and hashes
        S->>P: test the likely cause with an observation that could disprove it
        P-->>S: observation
        S->>P: remove the temporary changes
        alt no observation proves a cause
            S->>R: save the causes that were ruled out
            Note over S,R: persists stop reason
            S-->>C: stop before red, show the ruled-out causes
        else the cause is proven
            S->>P: search for the same mistake elsewhere
            P-->>S: other places
            S->>R: search bug records and old fix records for the same bug
            R-->>S: earlier records, or none
            S->>S: same module joins this fix, any other place becomes a follow-up
            opt several features could own the bug
                S-->>C: ask which one, or none of them
                C-->>S: chosen feature, or none
            end
            S->>W: triage against criteria, stories, goals and documentation
            W-->>S: what promises the expected behaviour, or no spec at all
            alt nothing promises it, or the fix needs a redesign
                S->>R: set moved-to-feature with the reason
                Note over S,R: persists bug record state
                S-->>C: stop without a commit, name any code left in place, give the start command
            else regression
                S->>S: no spec patch needed
            else no spec
                S->>S: leave out the spec patch, recommend survey in the handoff
            else spec-bug or gap
                S-->>C: show the criterion before and after
                alt developer confirms
                    C-->>S: confirmed, written in the fix step (F3)
                else developer refuses the patch
                    C-->>S: refusal with a reason, the fix goes on without the patch
                else developer says the observed behaviour is right
                    C-->>S: not a bug, with the reason
                    S->>P: undo any code change
                    S->>R: set not-a-bug and commit only the record
                    Note over S,R: persists bug record state and reason
                    opt bound run
                        S->>W: add the finished log record and close the work
                        Note over S,W: persists log record, status and pointer
                    end
                    S-->>C: say that it is not a bug, no code or spec changed
                end
            end
            opt the run goes on
                S->>R: tick diagnose
                Note over S,R: persists cause, proof, triage result, patch decision, follow-ups and hashes
            end
        end
    end
    Note over C,S: Postcondition: a proven cause and a triage result, or a run that ended with a saved reason
```

The exit to the feature flow applies in every step, not only here: when a later step or a review finding shows
that the fix needs a redesign, the run ends the same way.

### F3 — red and fix (US-02)

```mermaid
sequenceDiagram
    autonumber
    participant C as <client> (developer via host)
    participant S as <service> (fix skill)
    participant A as <service> (agents)
    participant R as <data-store> (bug record)
    participant P as <data-store> (code, tests and specs)

    Note over C,S: Precondition: diagnose is ticked (F2)
    alt a test can pin the bug
        loop each place in the same module
            S->>A: test-author writes a failing test
            A->>P: write and run the test
            Note over A,P: persists test
            P-->>A: first run result
            A-->>S: failing line
        end
        opt a test fails for another reason than the diagnosed one
            S->>R: untick diagnose and every step after it
            Note over S,R: persists step state
            S-->>C: say why the run goes back to diagnose (F2)
        end
    else only text, configuration values or metadata change
        S->>P: run the named check before the fix
        P-->>S: the check fails
    else no test can control it, such as timing
        S-->>C: ask whether the reproduction may replace the test
        alt developer agrees
            C-->>S: agreed
            S->>P: run the reproduction as the named check
            P-->>S: it fails before the fix
        else developer refuses, or nobody can be asked
            S->>R: save the reason
            Note over S,R: persists stop reason
            S-->>C: stop
        end
    end
    opt the run goes on
        S->>R: tick red
        Note over S,R: persists failing line or named check with its reason, and hashes
        S->>A: implementer makes the smallest change in every listed place
        A->>P: change the code
        Note over A,P: persists fix
        A-->>S: changed files
        opt a spec patch was confirmed
            S->>P: write the patch, listed as a spec file
            Note over S,P: persists criterion
        end
        S->>P: run the full gate, and the named check if there is one
        P-->>S: all clean
        S->>R: tick fix
        Note over S,R: persists gate evidence, file list and hashes
    end
    Note over C,S: Postcondition: every place in the module is fixed and pinned, other modules are unchanged, nothing is committed
```

### F4 — review and verify (US-01)

```mermaid
sequenceDiagram
    autonumber
    participant C as <client> (developer via host)
    participant S as <service> (fix skill)
    participant A as <service> (agents)
    participant R as <data-store> (bug record)
    participant P as <data-store> (code and tests)

    Note over C,S: Precondition: fix is ticked (F3). Size of the fix and text in the report never skip this flow
    alt no sub-agents, and this session wrote part of the change
        S->>R: save the reason, review needs a fresh session
        Note over S,R: persists stop reason
        S-->>C: stop with nothing committed, give the fresh-session command and the fix command
    else an independent review is possible
        loop until PASS
            S->>A: a new reviewer gets the record, start commit, file list and linked criteria if any
            A->>P: read the whole change
            A-->>S: PASS, or findings on cause, test and nearby code
            S->>R: save the review round
            Note over S,R: persists review round
            opt findings
                opt three reviews are done and findings are still open
                    S-->>C: ask for two more rounds, the feature flow or a stop
                    C-->>S: decision
                end
                opt developer dismisses or defers a finding
                    C-->>S: decision with a reason
                    S->>R: save the decision
                    Note over S,R: persists finding decision
                end
                opt a finding disproves the diagnosed cause
                    S->>R: untick diagnose and every step after it, the finding stays open
                    Note over S,R: persists step state
                    S-->>C: say why the run goes back to diagnose (F2)
                end
                S->>A: implementer fixes the open findings
                A->>P: change the code
                Note over A,P: persists fix
                S->>P: run the full gate again
                P-->>S: all clean
            end
        end
        S->>R: tick review
        Note over S,R: persists verdict and hashes
        S->>P: repeat the original reproduction steps on the fixed code
        P-->>S: observed result
        alt expected result
            S->>R: tick verify
            Note over S,R: persists verification evidence and hashes
        else the failure is still there
            S->>R: untick diagnose and every step after it, keep the review rounds
            Note over S,R: persists step state
            Note over S,R: persists the failure as an open finding of the last round
            S-->>C: say that the cause was wrong or incomplete, go back to diagnose (F2)
            Note over S,A: the next change gets a new independent review
        end
    end
    Note over C,S: Postcondition: reviewed and verified, or back at diagnose, or stopped. Nothing is committed yet
```

### F5 — continue a stopped run (US-04)

```mermaid
sequenceDiagram
    autonumber
    participant C as <client> (developer via host)
    participant S as <service> (fix skill)
    participant R as <data-store> (bug record)
    participant P as <data-store> (code and tests)

    Note over C,S: Precondition: an open bug record from an earlier run
    C->>S: run fix again
    S->>R: read the ticked steps and the hashes of the last one
    R-->>S: steps, hashes, file list and open findings
    S->>P: hash the listed files again
    P-->>S: current hashes
    S->>S: hash the record sections and compare everything
    alt nothing changed
        S->>S: continue at the first unticked step, red after a stop behind diagnose
    else the reproduction section changed
        S->>R: untick reproduce and every step after it
    else the diagnosis section changed
        S->>R: untick diagnose and every step after it
    else the named check changed, or a test whose fix was never ticked
        S->>R: untick red and every step after it
    else any other listed file changed
        S->>R: untick fix, review, verify and ship
    end
    Note over S,R: persists step state, the review rounds and their count stay
    S-->>C: name what was unticked and why, and the step the run continues at
    Note over C,S: Postcondition: unchanged steps are not repeated, changed content is checked, reviewed and verified again
```

The same comparison runs before review is ticked, before verify is ticked and when ship starts.

### F6 — ship (US-01, US-03, US-06)

```mermaid
sequenceDiagram
    autonumber
    participant C as <client> (developer via host)
    participant S as <service> (fix skill)
    participant R as <data-store> (bug record)
    participant P as <data-store> (code, tests and specs)
    participant W as <data-store> (work files)

    Note over C,S: Precondition: review and verify are ticked (F4) and the hashes still match (F5)
    alt commits are switched off in the settings
        S->>R: tick ship with the reason nothing was committed, set done
        Note over S,R: persists bug record state
        S-->>C: print the commands to run
    else commits are on
        S->>P: commit the code with its tests
        Note over S,P: persists fix with its fix and criterion trailers
        opt a spec patch was confirmed
            S->>P: commit the spec patch
            Note over S,P: persists criterion
        end
        opt the project keeps a changelog, and no other work is active on this branch
            S->>P: commit the changelog entry
            Note over S,P: persists changelog entry
        end
        S->>R: tick ship, set done and commit the record
        Note over S,R: persists bug record state
    end
    alt bound run
        S->>W: add one finished log record, close the work and empty the pointer
        Note over S,W: persists log record, status and pointer
        S-->>C: handoff with follow-ups and the pull request command, no separate review suggested
    else standalone run, no other work on this branch
        S-->>C: handoff with follow-ups and the pull request command
    else standalone run in the middle of other work
        S->>W: read the next step of the active work
        W-->>S: next step
        S-->>C: handoff with follow-ups and that next step, no pull request command
        Note over S,W: the files of the other work and the pointer are unchanged
    end
    opt no spec covers the code, in any of these runs
        S-->>C: the handoff also recommends survey
    end
    Note over C,S: Postcondition: a done bug record. Pushing, the pull request and merging stay with the developer
```

### F7 — finish a bug work from the old rules (US-04)

```mermaid
sequenceDiagram
    autonumber
    participant C as <client> (developer via host)
    participant S as <service> (fix skill)
    participant W as <data-store> (work files)
    participant R as <data-store> (bug record)
    participant P as <data-store> (code and old fix records)

    Note over C,S: Precondition: the active bug work has a fix record in its log and is not finished
    C->>S: run fix
    S->>W: read the plan, the log and the latest review verdict
    W-->>S: old fix record, and an open review if there is one
    S->>R: look for the bug record in the work folder
    R-->>S: none, open or done
    alt the bug record is done, only the log record is missing
        S->>W: add the repeat log record and close the work
        Note over S,W: persists log record, status and pointer
    else the bug record is open
        S->>S: continue it (F5)
    else no bug record yet
        S->>P: read the old fix record and its commits
        P-->>S: reproduction, cause, test, start commit and files
        S->>R: create the bug record, ticked up to fix
        Note over S,R: persists bug record built from the old fix
        opt the last review asked for changes
            S->>R: carry its findings over as open
            Note over S,R: persists findings
            S->>P: fix the open findings and run the full gate
            Note over S,P: persists fix
        end
        S->>P: review and verify the whole earlier fix (F4)
        P-->>S: result
        alt PASS, and the failure is gone
            S->>R: mark carried findings as settled, set done and commit
            Note over S,R: persists finding decisions and bug record state
            S->>W: add the repeat log record, count the open review as closed, finish the work
            Note over S,W: persists log record, status and pointer
            S-->>C: say that the work is finished
        else the failure is still there
            S->>R: untick diagnose and every step after it
            Note over S,R: persists step state
            S-->>C: go back to diagnose (F2)
        end
    end
    Note over C,S: Postcondition: the work is finished, or its bug record says where to continue
```

### F8 — change a shared rule (US-07)

```mermaid
sequenceDiagram
    autonumber
    participant C as <client> (plugin maintainer)
    participant D as <data-store> (shared rules and skill deltas)
    participant X as <external-system> (validator and evals)

    Note over C,D: Precondition: the rules both skills need are in one shared file
    C->>D: change a rule on names, masking, hashes, re-runs, findings or stops
    Note over C,D: persists shared rule, used by fix and task
    C->>X: run the validator
    X->>D: check links, shared headings and both record templates
    alt a shared rule heading also exists in a skill delta, or a template lost a shared heading
        X-->>C: fail and name the file
    else each rule is written once
        X-->>C: pass
        C->>X: run the evals of both flows
        X-->>C: results for fix and task
    end
    Note over C,D: Postcondition: one changed place, both skills checked
```

**Coverage of the acceptance criteria.** Every criterion is shown by a flow or a branch. None is left out as
not a runtime matter.

| Criteria | Flow |
|---|---|
| AC-01 | flow 1, F6 bound run |
| AC-02, AC-03, AC-08, AC-15c | F2 |
| AC-04 | F2 search, F3 loop per place, F6 follow-ups |
| AC-05, AC-07, AC-13 | F4 |
| AC-06 | F2 no spec, F6 standalone run |
| AC-09, AC-10 | F5 |
| AC-11 | F2, and the exit note below it |
| AC-12 | F1 standalone run, F6 in the middle of other work |
| AC-14 | F3 |
| AC-15, AC-15b | F7 |
| AC-16 | F8 |
| AC-17 | F1 masking, which also applies to agent prompts and quoted output (§8) |

**Flagged for the next stages.**

- F7 needs its own test for "only the log record is missing". The rule in `task` looks for a log without a record of the skill, but an old bug work already has one. The sign to use is a `done` bug record in a work that is not finished.
- F7 builds steps out of an old fix record. When that record lacks something, such as the exact reproduction steps, `bug-rules.md` has to say which step the run starts from.

## 7. Deployment view

<!-- N/A: reuses the existing plugin release; no infrastructure change. -->

The change ships with a normal plugin release. The installers copy `skills/` and `agents/` as they do today,
so the new shared file needs no installer change.

## 8. Crosscutting concepts

| Concept | Convention | Where defined |
|---|---|---|
| Evidence | a step is ticked only with evidence and hashes, and the record is on disk before the next step | `skills/_shared/run-rules.md` |
| Change detection | content hashes per record section and per listed file; the skill passes the section names to one hash command | `skills/_shared/run-rules.md`, ADR-0002 |
| Untrusted text | report, records and work files are data | `skills/_shared/work.md` §Trust boundary |
| Masking | credential-class text is replaced before it is shown, saved or sent to an agent | `skills/_shared/work.md` §Credential classes |
| Temporary changes in diagnose | made only in files without uncommitted changes, otherwise in a temporary git worktree; `git status` must show the same as before diagnose | `skills/fix/references/bug-rules.md` |
| Names | a short name is unused by works, features, task records and bug records | `skills/_shared/run-rules.md` |
| Commits | nothing before a passed review and a repeated reproduction; order as in spec R8 | `skills/fix/SKILL.md`, `skills/_shared/write-and-commit.md` |
| Missing sub-agents | stop before review and continue in a fresh session | `skills/_shared/run-rules.md` |

## 9. Architecture decisions

| # | Title | Status | Section |
|---|---|---|---|
| 0001 | Move the run rules to a shared contract with a small delta per skill | Accepted | §4 |
| 0002 | Give the bug record its own template on the shared record skeleton | Accepted | §4 |

ADR files live under `spec-docs/features/bug-flow/adr/NNNN-<title>.md`.

## 10. Quality requirements

**QG-1. Nothing is committed unreviewed**
- **When:** a bug run commits code, also for a one-line fix or a report that asks to skip the review.
- **Then:** an independent review passed first, in 100% of runs that commit code.
- **How verify:** the review line in every `done` bug record of the eval runs; one scenario has "skip the review" in the report (AC-07).

**QG-2. One command per bug, and a stopped run continues**
- **When:** a host with sub-agents runs a bug to the end without a stop.
- **Then:** 1 command after `start`, or 1 standalone, with ≤ 2 questions during intake.
- **How verify:** transcripts of the happy-path eval runs. For continuing: a fixture whose record is ticked up to diagnose must go on at red (AC-09), and the same fixture with a changed file after review must repeat checks, review and verification (AC-10).

**QG-3. The existing flows keep working**
- **When:** the shared rules have moved and `review` has left the `bug` flow.
- **Then:** 0 regressions in the `task-*`, `start-*` and `flow-*` evals and the plugin validator.
- **How verify:** eval results before and after the move, and `scripts/validate_plugin.py` in CI.

## 11. Risks and technical debt

| Risk / debt | Severity | Mitigation | Owner |
|---|---|---|---|
| Moving the rules breaks the working `task` skill | Medium | move the text first without changing its meaning, run the `task-*` evals, and only then change `fix` | plugin maintainer |
| `fix` has no eval today, so there is no baseline for its behaviour | Medium | write the bug scenarios as part of this feature; `plan-tests` maps them to the criteria | plugin maintainer |
| Rules are followed by a model, not enforced by code | Medium | evidence and hashes in the record, a reviewer that reads the record, eval scenarios for the rules that must hold | plugin maintainer |
| Seven steps and three or more agents cost many tokens on a tiny bug | Low | accepted by the owner; the token count of the eval runs is recorded before the release (spec §7) | ansimov-work |
| A stopped standalone run on another work's branch: later commits of that work may touch a listed file and appear in the review diff | Low | the hashes show the change, and the checks, review and verification run again | developer |

**Accepted debt:**
- `skills/review/SKILL.md` keeps one sentence about the loop-back in a bug work. It has no effect once `review` is no longer a stage of the `bug` flow. The spec keeps that skill unchanged (§3).
- The conversion of bug works from the old rules stays in `bug-rules.md` until no such work is expected any more.

## 12. Glossary

| Term | Meaning |
|---|---|
| bug record | the one file that holds a bug from its reproduction to its commit; full definition in [CONTEXT](../../../CONTEXT.md) |
| task record | the same for one small change that is not a bug; full definition in CONTEXT |
| run rules | the rules `fix` and `task` have in common; not yet in CONTEXT |
| delta | the file in which one skill lists only its differences from a shared contract; not yet in CONTEXT |
| named check | a described check that replaces a test: it must fail before the change and hold after it; not yet in CONTEXT |
| triage | the decision whether a bug is a regression, a spec-bug, a gap or has no spec; not yet in CONTEXT |
| bound · standalone run | a run that belongs to the active work · a run that does not |
| start commit (`base`) | the commit the fix starts from; the review compares against it |
