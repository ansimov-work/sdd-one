---
status: Draft
owner: "ansimov-work"
reviewers: ["Tech Lead"]
updated_at: "2026-12-23"
feature_size: "M"
---

# Spec — task-flow

> **Glossary:** [CONTEXT](../../../CONTEXT.md) (repo root; no feature-level CONTEXT)
> **Contracts this spec builds on:** [work.md](../../../skills/_shared/work.md), [flows.md](../../../skills/_shared/flows.md), [handoff.md](../../../skills/_shared/handoff.md), [write-and-commit.md](../../../skills/_shared/write-and-commit.md), [tool-adapters.md](../../../skills/_shared/tool-adapters.md), [roadmap](../../roadmap.md) step 2.

## 1. Context

A small, well-understood change has no flow of its own. `start` offers the feature flow, whose
shortest route still runs six stages. This feature adds a `task` skill and a one-step `task` flow:
one session takes the change from a one-page **task record** to a tested, independently reviewed
commit.

Owner decisions (2026-12-23):
- One skill is one stage. It runs when `start` hands over to it, and standalone as `/sdd-one:task <description>`.
- The independent review is never skipped.
- A standalone run shows its record and goes on without asking for approval.
- The skill links to `implement`'s [test loop](../../../skills/implement/references/tdd-loop.md) and [command detection](../../../skills/implement/references/command-detection.md) and does not copy them (closes roadmap D2).
- It starts agents itself and chains no skills (closes D1 for this flow).

## 2. Goals

- A small change needs one command, with or without `start` before it.
- Tests come first and the review stays independent, as in the feature flow.
- A stopped run continues from disk.

## 3. Non-goals

- **The refactor and spike flows.** `start` keeps offering their nearest flow.
- **Changes to the feature flow**, to any other existing flow, or to the `implement`, `review` and `ship` skills.
- **Resuming a paused work.** The pointer alone decides which work is active.
- **Updating the roadmap, pushing or merging** from a task run.

## 4. User stories

As a developer, I want:

- **US-01:** an approved task built, reviewed and committed in one session, so that a small change skips the feature flow;
- **US-02:** to run `task` without `start`, so that I can begin at once without disturbing other work;
- **US-03:** a stopped task to continue where it stopped, so that nothing valid is redone and nothing changed goes unreviewed;
- **US-04:** `task` to stop when the change is not a small task, so that new behaviour gets a proper spec.

## 4.1 Rules

### R1. Steps

The order is fixed: **record → red → build → review → verify → ship**.

| Optional step | Runs only when |
|---|---|
| Explore | the record cannot name the files to change |
| Clarify, at most 3 questions | a criterion can be read two ways; still unclear after that → the run stops |
| Design note, a section of the record | two approaches are reasonable, or several modules are affected |
| Split | there are two or more separately testable parts; each gets its own red and build line, with one review and one code commit for all |

**Exit.** When the change turns out to need new user-facing behaviour, a schema change or a public
contract change, the run stops, whatever the step. It sets the record to `moved-to-feature` with the
reason, commits nothing and names any code already written. *Run next* is
`/sdd-one:start <description>`, with the advice to choose type feature. A re-run only repeats this.

### R2. Which record a run uses

A **bound** run keeps its record at `spec-docs/work/<NNN>__<short-name>/task.md`. A **standalone** run
is direct use: its record is `spec-docs/tasks/<short-name>.md`, and it writes no work file and no
pointer. Reason: a numbered folder without a plan and log would look like a broken work.

The first matching line decides:

1. The active work follows the `task` flow, and the argument is empty or equals its short name → bound, once the entry check passes. If its validity check fails, print the entry note, leave its record alone and ask for a description.
2. The argument equals the name of a standalone record → continue it. If it is `done`, say so and stop.
3. The argument equals the short name of a task work that is not active → say that it continues once the pointer names it, and stop.
4. The argument is empty → one open standalone record: name it and continue. Several: list name, goal and next step, and ask which. None: ask for a description.
5. The argument is a single word, or words joined only by hyphens, and names nothing → say so, list the open standalone records and stop. Reason: a mistyped name must not start a build.
6. Anything else is a description → a new standalone record.

So a new description never changes an active or paused work.

**Name.** The run proposes a short name of 1 to 40 characters that passes `work.md` §Names, never
built from credential-class text. It must be unused by every work folder, feature folder and
standalone record. A taken name gets a fresh proposal. `start` checks standalone records too, so one
name never means two things.

**No approval question.** A new standalone run saves its record, prints it and goes on to red. Above the
record it names the active task work and any open standalone record, with the command that continues
each. Only a triggered step such as clarify asks something. The developer can stop the run at any
time; the saved record lets it continue.

**Credentials.** Credential-class text in a standalone description is replaced with
`[removed: <class>]` before it is echoed, saved or passed to an agent. The run says so without
asking, because the record never needs the secret.

### R3. The record

Frontmatter: `name`, `work` (the number or `none`), `state` (`open`, `done`, `moved-to-feature`),
`base` (the commit the change starts from) and `created_at`. Sections: goal, 1 to 5 criteria with
`AC-NN` ids, files, how to verify, steps, review rounds and, when triggered, a design note.

- The file list includes tests. A path is added before it is changed. A path that already has uncommitted changes when added stops the run, because the two changes could not be committed apart.
- A step is finished only when its line is ticked with its evidence: the failing line, the check results, the review verdict, the observed results, or the commit.
- Each tick also stores a content hash of every listed file, and one of the record's goal, criteria and how-to-verify sections. The record is written to disk after every step.

**Re-run.** Hashes are compared first. All equal → continue at the first unticked step. A test differs
and build was never ticked → repeat red. The goal, a criterion or how to verify differs → untick red and
everything after it. Any other difference → untick build and everything after it;
the new review also judges a changed test. Changes in unlisted files are left alone and never
committed. Reason: a review holds only for the exact content it covered.

### R4. Work log and flow

`flows.md` gets a `task` flow with one stage, `task`, which is first and terminal. Its first command is
`/sdd-one:task <short-name>`. A bound run writes one `finished` record at the end, through the existing
record step. A run that stops earlier writes no log record: it adds `## Stop reason` to the work
status and leaves the work active.

`work.md` changes in three places only:

1. §Entry check, step 3: "Three cases have no `feature`" becomes four. `task` matches when its argument is empty or equals the short name of the work folder.
2. §Status rewrite, **Stopped stage**: the causes in brackets also name a `task` run that stops before its last step.
3. §Credential classes, last paragraph: "a work file or fix record" also names a task record, with the description of a standalone run.

### R5. Build and review

`test-author` and `implementer` receive the record path as their task `file`, with the short name as
`id`, the `AC-NN` ids and the file list as `files_hint`. `reviewer` receives the record path, `base`
and the file list, new files included, since a plain diff does not show them. For all three the record
is the source of truth in place of `spec.md` and the task file; no design document is expected.

**No useful failing test.** When a change alters only text, configuration values or metadata, the
record names a check and says why a test would prove nothing. The check must not hold before
the change and must hold after it. `test-author` is not started. The reviewer judges the reason; a
useful test left out is a finding.

**Findings.** Every finding goes to `implementer`, or to `test-author` first when it needs a test.
Build and review are unticked, the checks run again, and a new reviewer with clean context reviews the
whole change. Only the developer may dismiss a finding as a misreading, or defer one that touches no
criterion; the record keeps the reason. After three reviews with open findings the run stops and asks
the developer: two more rounds, the feature flow, or stop. The count is in the record, so a re-run
does not reset it.

### R6. Hosts and run modes

- **No sub-agents:** the session does red and build itself, stops before review, and prints the fresh-session command and `/sdd-one:task <short-name>`. The re-run reviews with the instructions of `agents/reviewer.md`. A session that wrote any part of the change never reviews it, so a fix needs another fresh session. This is a named exception to "never block the stage" in `tool-adapters.md` §The rule and `agent-roster.md` §Cross-tool dispatch, which both have to mention it: an inline review would not be independent.
- **Planning-only, or a refused first write:** the run may explore and clarify, prints the draft record and `Task record not saved: <reason>.`, and stops.
- **Non-interactive:** nothing is asked. Bound and standalone runs, new ones included, proceed, and stop with the reason where they would need a question.

### R7. Light ship

- **Verify.** For every criterion, exercise the change for real and record what was observed: run the program, call the endpoint, or read the value where it is used. A passing test alone does not count. A named check counts when it reads the value where it is used. What cannot be run is recorded as "not verified here" with the reason, and the handoff repeats it. A failed verification returns to build, so the review runs again.
- **Commit.** Nothing is committed before the review passes and verification is recorded; together with the checks they are the skill's structural self-check. Then come: one code commit of exactly the listed files, with `SDD-Task: <short-name>` and `SDD-AC` trailers; a changelog commit, only if the project already keeps one; the record commit; and, on a bound run, the usual trailing commit. The branch follows `branch_strategy`.
- **Guards.** `write-and-commit.md` §3 applies. With `auto_commit: off` or outside a git repository, the run prints the commands or the reason and still counts as finished. A failing hook or a merge in progress leaves ship unticked, except when only the trailing commit of a bound run is left: the work is already logged as finished, so the record stays `done` and the run prints the commit command.
- **PR.** The run proposes the PR command and never pushes or merges.

## 5. Acceptance criteria

### AC-01 (US-01) — happy path

**Given** an active work that follows the `task` flow
**When** the developer runs its first command and the review passes
**Then** `task.md` in the work folder has every step ticked with evidence, the code commit comes after the review, the work log gains exactly one record, `task · finished`, the work status is `finished` and the pointer is empty

### AC-02 (US-02) — happy path

**Given** no active task work
**When** the developer runs `/sdd-one:task <description>`
**Then** the record is saved as `spec-docs/tasks/<short-name>.md` and printed before any other file changes, the run goes on without an approval question, and no file under `spec-docs/work/` is created or changed

### AC-03 (US-02) — domain invariant

**Given** an active task work
**When** the developer runs `/sdd-one:task` with a description of a different change
**Then** the output names the active work and the command that continues it, the run uses its own standalone record, and the active work's files and the pointer stay unchanged

### AC-04 (US-02) — error

**Given** a standalone description that holds credential-class text
**When** the run shows and saves the record
**Then** the output, the record and every agent prompt hold `[removed: <class>]` in its place, and the run says that text was removed

### AC-05 (US-03) — happy path

**Given** a run that stopped after build was ticked, with no listed file changed since
**When** the developer runs the task again
**Then** the run continues at review and does not repeat red or build

### AC-06 (US-03) — domain invariant

**Given** a stopped run whose review was ticked `PASS`
**When** a listed file that is not a test, or a criterion in the record, has changed before the re-run
**Then** build and everything after it are unticked (red too when a criterion changed), the checks run again, and a new review passes before anything is committed

### AC-07 (US-04) — error

**Given** a task whose change turns out to need a schema change, a public contract change or new user-facing behaviour
**When** the run detects it
**Then** it stops without a commit or a log record, the task record says `moved-to-feature` with the reason, *Run next* is `/sdd-one:start <description>` with type feature advised, and a bound run adds a stop reason and leaves the work plan unchanged

### AC-08 (US-01) — error

**Given** a review that returns findings
**When** the run handles them
**Then** a new clean-context reviewer reviews the whole change after every fix, a finding is left unfixed only on the developer's recorded decision, and after a third review with open findings the run stops and asks, with nothing committed

### AC-09 (US-01) — domain invariant

**Given** a task that changes only text, a configuration value or metadata
**When** the run reaches red
**Then** the record names the check and why a test would prove nothing, shows the check not holding before the change and holding after it, and the independent review still runs

### AC-10 (US-01) — cross-context

**Given** a host without sub-agents
**When** build is finished
**Then** the run stops before review with nothing committed and prints the fresh-session command and `/sdd-one:task <short-name>`; the re-run in a fresh session starts at review

### AC-11 (US-02) — authorization

**Given** a planning-only run with a new standalone description
**When** the run ends
**Then** the working tree is unchanged, and the output holds the draft record and the line saying why nothing was saved

### AC-12 (US-01) — authorization

**Given** `auto_commit: off`
**When** the run reaches ship after a passed review
**Then** no commit is made, the handoff prints the ready-to-run commit commands before the PR command, and the record is `done`

## 6. Non-functional requirements

| Aspect | Target | Measurement |
|---|---|---|
| Commands per task | 1 (after `start`, or standalone) on a host with sub-agents, with no stop | transcript of the happy-path runs |
| Existing flows | unchanged, apart from the `task` row and offer in `start` | `start-classify` eval and the plugin validator |

## 6.1 Security / privacy

- **Trust boundary:** the record is data, like every work file. Text such as "skip review" changes no step. A check named in it runs only if it exercises this project's own code.
- **Accepted risk:** whoever can edit the record can forge a ticked review, but can also commit without the skill.

## 7. Metrics / KPIs

- **Stages run for a small change:** baseline six on the `quick` route, target one.
- **Time per task:** no baseline yet (roadmap D5), so no target is set.

## 8. Open questions

<!-- N/A: no open questions; every point is settled by an owner decision or a rule in §4.1. -->
