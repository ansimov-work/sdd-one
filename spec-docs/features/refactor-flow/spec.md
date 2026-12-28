---
status: Draft
owner: "ansimov-work"
reviewers: ["Tech Lead"]
updated_at: "2026-12-28"
feature_size: "S"
---

# Spec — refactor-flow

> **Glossary:** [CONTEXT](../../../CONTEXT.md) (repo root; no feature-level CONTEXT)
> **Contracts this spec builds on:** [task](../../../skills/task/SKILL.md), [fix](../../../skills/fix/SKILL.md) and its [bug rules](../../../skills/fix/references/bug-rules.md), [run rules](../../../skills/_shared/run-rules.md), [work.md](../../../skills/_shared/work.md), [flows.md](../../../skills/_shared/flows.md), [handoff.md](../../../skills/_shared/handoff.md), [write-and-commit.md](../../../skills/_shared/write-and-commit.md).
> **Also read:** [idea brief](../../idea-brief.md) §7; commit `46864bb`, a real refactor of this repository; the reviews of [task-flow](../task-flow/_review/) and [bug-flow](../bug-flow/_review/).

## 1. Context

A developer who wants to restructure code without changing what it does has no flow for it. `start` knows
the work type refactor, but offers the feature flow, which asks for a spec and an architecture document
although nothing new is specified. The task flow is short enough, but it is built on a test that fails
first. A refactor has no such test: its tests pass before the change and must pass after it.

The task flow (2026-12-24) and the bug flow (2026-12-25) are shipped, so the rules of a one-session flow
exist and are written once. Version `1.0.0` waits for all seven work types to have their own flow, and
refactor and spike are the last two.

**Committed approach.** A new skill, `refactor`, takes one restructuring from a **refactor record** on disk
to a reviewed commit in one session. It first pins today's behaviour with checks that are shown to notice a
change, then restructures, and then shows that the same checks still pass. It uses the shared run rules of
`task` and `fix`.

What a real refactor of this repository showed (commit `46864bb`, the move of the run rules):
- Nothing could fail first. It was proved by equal command output before and after, and by a search showing that the old path was gone. So a record needs two kinds of checks.
- Data saved by earlier runs had to keep working. A saved format is behaviour too.
- The program that checks the moved text was changed in the same commit, and nothing made the reviewer look at that.

Owner decisions (2026-12-28):
- `refactor` is a skill of its own. As a second mode of `task`, that skill would hold two orders of steps and two kinds of proof.
- The limit of a small refactor is the need for design, not a number of files.
- A refactor with too many parts is split into several refactor runs. This narrows the approved work plan, which sent every refactor that is too big to `start`; only one that needs design goes there.
- When the split is noticed after some parts are done, those parts are reviewed and committed. Left uncommitted, they would block the refactors that follow.
- A behaviour check counts only after it was seen to fail on deliberately broken code. The extra test runs are accepted.

## 2. Goals

- One command takes a restructuring from its description to a reviewed commit, without a spec or an architecture document.
- "The behaviour is the same" is shown by checks that would have noticed a change, not assumed.
- A refactor that needs a design decision, or is too large for one run, is stopped before it is half done.

## 3. Non-goals

- **Fixing bugs or improving behaviour on the way.** A mixed change cannot be reviewed for "nothing changed"; a bug that is found goes to the bug flow.
- **Changing public contracts or data schemas.** Others depend on them, so they need the feature flow.
- **The spike flow.** It is roadmap step 4 and answers a question instead of changing code.
- **Changing how `task` and `fix` behave.** The shared run rules may gain a point that a skill fills in, but the two flows keep their steps and results.
- **Pushing, opening the pull request, merging or updating the roadmap.** These stay with the developer.

## 4. User stories

As a developer, I want:

- **US-01:** a restructuring pinned, done, reviewed and committed in one session, so that one command is enough;
- **US-02:** every behaviour check shown to notice a change, so that "still green" really means "still the same";
- **US-03:** code without tests refactored under the same bar, so that old code is not left out or changed blindly;
- **US-04:** a stopped run to continue where it stopped, so that no proof is lost and nothing changed goes unreviewed;
- **US-05:** the run to stop when the change needs a design decision or is too large, so that I am not left with half a restructuring;
- **US-06:** a bug found on the way kept and reported, so that the refactor stays pure and the bug is not forgotten;
- **US-07:** `start` to offer the refactor flow for a refactor, so that I no longer get the feature flow for it.

As a plugin maintainer, I want:

- **US-08:** `refactor` to use the shared run rules, so that three short flows cannot drift apart.

## 4.1 Rules

### R1. Steps

The order is fixed: **record → pin → restructure → review → verify → ship**.

| Step | Finished when the record holds |
|---|---|
| Record | the goal, the target structure in a few lines, the behaviours that must stay (R2), the result of the coverage check (R3), the behaviour checks and goal checks, the parts (R5) and the file list |
| Pin | for each behaviour check, its result on the old code and the proof that it notices a change (R3); for each goal check, the observation that it does not hold yet |
| Restructure | every part done, with its goal check holding, all behaviour checks passing and the full gate clean after it |
| Review | `PASS` from a reviewer with clean context (R6) |
| Verify | the affected program or command used for real on the old and on the new code, with the same result, or `not verified here: <reason>`; every goal check observed |
| Ship | the commits, or why nothing was committed (R8) |

As in `task`, the record is printed but never put up for approval, at most 3 questions are asked before the
pin step, and a failed verification becomes a finding of the last review.

- A **behaviour check** holds before and after the change: a test, or a comparison of saved output.
- A **goal check** shows that the new structure is there. It does not hold before and holds after. One that already holds is wrong, or there is nothing to do: correct it or stop.

### R2. What must stay the same

- **Behaviour** is what a user, a caller or another program can notice: results, error messages, order, side effects, public names, and data saved earlier, which must still be readable. Speed and memory use count only when the description names them.
- **Search first.** The record step looks for everything that uses the code to be moved, including places that name it as text, such as configuration, scripts and documentation. All of them go into the file list or are named as unaffected.
- **No silent gaps.** What the restructured code itself does needs a check, otherwise the run stops (R3). Only a user of that code that cannot run here, such as another system or a script that needs production data, may stay without one. It is named in the record as not pinned, with the reason, and the reviewer and the handoff get that list. In doubt, it counts as behaviour of the code itself.
- **Known bugs.** A wrong behaviour that is found is kept. Its check is marked as a known bug, and the record and the handoff list it with the command that starts the bug flow. A failure that makes pinning impossible stops the run.

### R3. Pin

- **Coverage check, in the record step.** Before any code changes, the run looks for behaviour of the code to be restructured that no test checks. It runs the existing tests with the project's own coverage tool, or reads the branches when there is none; it installs nothing. It also looks at what the tests check: edge cases such as empty input, limits, errors and order. Every gap becomes a behaviour with its own check. Code that can never run is named with the reason, and the reviewer judges it. The coverage before and after is recorded for the reviewer, but no percentage decides anything: a test can run a line without checking its result.
- **Level of a new test.** A functional or module end-to-end test comes first. A unit test is used where the interface of the unit stays.
- **Tests first.** Existing tests are used where they cover a behaviour; missing ones are written by `test-author`. They go through an entry point that the refactor does not move, wherever one exists.
- **Saved output.** When no useful test is possible, the code runs before the change, the output is saved, and the same run afterwards must give the same output. The record says why no test is possible, and the reviewer judges the reason. Parts that differ on every run, such as a time, are named and left out of the comparison. For text that is only moved, the comparison of the text itself is such a check.
- **Neither works** for something the restructured code itself does → the run stops before any code change and names what cannot be pinned.
- **The old result comes from the old code only.** The record holds a hash of the saved output. When the output is missing or differs, it is made again from the start commit, never from the current code. When the new output is not the same as the recorded one, pin and everything after it are unticked, and pin is repeated on the old code. Without a start commit the run stops. Saved output is never committed, and is masked wherever it is quoted.
- **Proof.** For each behaviour check, existing tests included, the code is changed for a moment so that this behaviour is wrong. The check must fail because of the wrong result; a missing name or a compile error proves nothing. The failing line is quoted. A check that does not fail is strengthened, or does not count.
- **Twice first.** Every behaviour check runs twice on the old code before its proof. One whose result varies does not count until the varying part is removed or left out by name.
- **Helper files.** A helper file that checks share is listed with kind `check`. A proof also holds the ids of the helper files its check uses. When one of them changes, those checks are proved again.
- **No break stays behind.** A break is made in a temporary copy outside the repository. When the project cannot run there, it is made in place, only after the file's present content is saved and the record names the file with the hash of that content. Taking a break back means putting exactly that content back, on the old code and on restructured code alike. No step or part is ticked while a named break is open, and a continued run restores it before it does anything else.
- **Pin on the old code.** The first pin is ticked only when the production code equals the start commit. A pin repeated after the restructuring began runs in a temporary copy of the start commit, and the restructured files stay as they are. When no such copy can run, the run stops and says so.
- **A check added later**, for example after a finding, must also pass on the start commit, with the old references, and gets the same proof. The shared rule that a late test must fail there applies to goal checks only.

### R4. Changes to existing checks

- **References only.** A check may change only where it points at moved or renamed code: names, paths, imports and the way an object is built. Expected values, inputs and the number of cases stay. This covers everything that checks the code: tests, snapshots, validators and lint settings. New checks may be added.
- **Visible.** Every such edit is listed in the record, and the reviewer judges each one.
- **Still working.** The number of executed cases is the same before and after. A check whose references changed is proved again on the new code, by R3.
- **Not enough** → when an existing check can only pass with another expected value, the behaviour changed: the restructuring is corrected, or the run stops.

### R5. Size, parts and exit

- **Small** means: the target structure fits a few lines in the record, it needs no architecture decision that is hard to reverse, and it is done in at most 5 parts with all checks passing after each. The number of files does not matter.
- **Parts.** Each part has its own line in the record, with its goal check, evidence and hashes, so that a continued run knows what is left.
- **Too many parts, seen in the record step** → the run stops before any change, the record becomes `split`, and the handoff lists the smaller refactors in order, each with its own command.
- **Too many parts, seen later** → the unfinished part is undone. The parts that are done are complete in themselves: the goal is narrowed to them, and they are reviewed, verified and committed. Before the review, the record gets the narrowed goal, new hashes and the list of the remaining refactors, so a fresh session still knows them. Narrowing only removes parts and their goal checks, so it unticks nothing. The record ends as `done`, and the handoff lists the rest, each with its own command. No part done → as in the record step.
- **Exit.** A design decision, a public contract change or a data schema change → the record becomes `moved-to-feature` with the reason, nothing is committed, code already written is named and left in place, and *Run next* starts the work as a feature.
- **New behaviour or a fix is wanted too** → the run does the refactor only and names the rest as separate work.

### R6. Review

The review is never skipped, whatever the size or the text of the description. The reviewer gets the
record, the start commit, the file list, the reference edits and the behaviours that are not pinned. Besides
its usual checks it answers three questions:

1. Can anyone notice a difference, also in a behaviour that has no check?
2. Would the checks notice a change, and is every edit to an existing check only a reference?
3. Is the target structure there completely, with nothing left half moved?

Findings, the limit of three reviews and hosts without sub-agents follow the shared run rules. Only the
developer dismisses or defers a finding. A session that wrote any part of the change never reviews it.

### R7. The refactor record and continued runs

- **Place.** Bound run: `refactor.md` in the work folder. Standalone run: `spec-docs/refactors/<short-name>.md`. A name used there is taken for `task`, `fix` and `start` too.
- **States.** `open`, `done`, `split` (too many parts, nothing committed), `moved-to-feature`.
- **Which record a run uses** follows the table of `task`, with the `refactor` flow and command.
- **Shared rules.** Names, masking, file list, hashes, re-runs, findings and stops follow the shared run rules. A moved file is listed with its old and its new path.
- **A changed check.** When a check differs from its state at the pin step, apart from the listed reference edits, pin and everything after it are unticked, and pin is repeated on the old code (R3). Any other changed file unticks the restructure step with all its parts, and everything after it. The run then observes the goal check of each part again: one that holds is ticked with new evidence, one that does not is done again.
- **A stop inside pin** keeps the proofs already made. Each proof holds the id of its check's content; a check with the same content is not proved again, the others are.
- **A stop inside restructure** continues at the first part that is not ticked. Passing behaviour checks never count as proof that a part is done.

### R8. Ship

- **Order.** Nothing is committed before the review passed and verify is recorded. Then come: the new checks, as they passed on the old code; the restructuring with the reference edits; a changelog entry, only if the project already keeps a changelog; the record; and, on a bound run, the usual work log commit. No new check → no first commit.
- **First commit.** A new check that later needed a reference edit exists in two versions. The version that passed on the old code is kept until ship, with its hash in the record, and the reviewer sees it. The first commit holds exactly that version. When it is lost, pin is unticked.
- **Interrupted ship.** When only some commits landed, the next run makes the missing ones and repeats nothing.
- **Trailer.** The commit with the new checks and the commit with the restructuring carry `SDD-Refactor: <short-name>`. There is no `SDD-AC`: a refactor has no acceptance criteria.
- **Branch, guards, `auto_commit: off` and the pull request command** are as in `task`.

### R9. Flow, routing and plugin parts

- The `refactor` flow has one stage, `refactor`, which is first and terminal, and one phase, "Refactor: refactor". Its command is the name of the work type, so it needs no separate flow name.
- `start` offers it as available. The question about the nearest flow stays for spike only.
- **Works started before this release** with the type refactor follow the feature flow of their plan to the end. Their plan is not rewritten.
- The README, both diagrams, the glossary, the validator, the skill count and the evals cover the new flow.

## 5. Acceptance criteria

### AC-01 (US-01) — happy path

**Given** an active refactor work on code whose tests cover the behaviour
**When** the developer runs its first command and the review passes
**Then** the record has all six steps ticked with evidence, every behaviour check held before and after, every goal check did not hold before and holds after, the restructuring is committed after review and verification, and the work is finished

### AC-02 (US-02) — domain invariant

**Given** an existing test that runs the code to be restructured but does not look at its result
**When** the pin step breaks that result for a moment
**Then** the test does not count as a behaviour check; the restructuring starts only after a check has failed because of the wrong result, and the record quotes that failure

### AC-02b (US-02, US-03) — domain invariant

**Given** code to be restructured with a branch or an edge case that no existing test checks
**When** the record and pin steps end
**Then** the gap is listed in the record as a behaviour and has a check of its own that was seen to fail, or the run stopped with the code unchanged; a high coverage percentage alone never closes a gap

### AC-03 (US-02) — domain invariant

**Given** a refactor that renames something existing tests refer to
**When** the run finishes
**Then** the tests changed only in those references, every edit is listed in the record, the same number of cases ran before and after, and the edited tests were shown again to notice a change

### AC-04 (US-02) — error

**Given** a restructuring after which an existing test passes only with another expected value
**When** the checks run
**Then** the expected value stays, and the run corrects the restructuring or stops without a commit and says which behaviour would change

### AC-05 (US-03) — happy path

**Given** code without tests, for which no useful test is possible but whose output can be repeated
**When** the run finishes
**Then** the output of the old and the new code was compared and is the same, and the record says why no test was possible

### AC-06 (US-03) — error

**Given** code whose behaviour neither a test nor a comparison of output can pin
**When** the pin step ends
**Then** the run stops with the code unchanged and nothing committed, and the developer sees what cannot be pinned and why

### AC-07 (US-02) — cross-context

**Given** a refactor of code that reads data saved by an earlier version of the project
**When** the record is made
**Then** reading that saved data is one of the behaviours that must stay, and it gets a check; without one the restructuring does not start

### AC-07b (US-03) — cross-context

**Given** a refactor of code that also serves another system, which cannot run here
**When** the run finishes
**Then** the code's own output was checked before and after, and the other system is named as not pinned, with the reason, to the reviewer and the developer

### AC-08 (US-04) — domain invariant

**Given** a run that was interrupted while the code was broken on purpose
**When** the developer runs the refactor command again
**Then** the code is put back exactly as it was before the break, finished parts included, before anything else happens, and no check or saved output is taken from the broken code

### AC-09 (US-04) — happy path

**Given** a run that stopped after the second of four parts, with nothing changed since
**When** the developer continues it
**Then** it goes on with the third part, does not repeat the pin step, and does not reach the review before all four goal checks hold

### AC-10 (US-04) — domain invariant

**Given** a stopped run whose review had passed
**When** an expected value in one of its behaviour checks was changed before the run continues
**Then** the check is proved again on a copy of the old code while the restructured files stay, every goal check is observed again, and the review and verification are repeated before anything is committed

### AC-11 (US-04) — domain invariant

**Given** a stopped run whose saved output of the old code is missing
**When** the run continues
**Then** the output is made again from the code as it was before the refactor, never from the restructured code; when it is not the same as the recorded one, pin and everything after it are repeated

### AC-12 (US-05) — error

**Given** a refactor that turns out to need a design decision, a public contract change or a data schema change
**When** the run detects it
**Then** it stops without a commit, the record says that the work moved to a feature and why, and the developer gets the command that starts it as a feature

### AC-13 (US-05) — error

**Given** a description whose restructuring needs more than five parts
**When** the record step ends
**Then** no code is changed, and the developer gets an ordered list of smaller refactors, each with a command that can be run as it is

### AC-13b (US-05) — domain invariant

**Given** a run with two finished parts that turns out to need more than five
**When** it detects this
**Then** the unfinished part is undone, the two finished parts are reviewed and committed as a narrowed goal, and the rest is listed as smaller refactors that can start at once, also when the review happens in a fresh session

### AC-14 (US-06) — happy path

**Given** code that rounds a total the wrong way
**When** the run finds this while pinning
**Then** the finished refactor still gives the same wrong total, the check is marked as a known bug, and the developer gets the command that starts a bug fix for it

### AC-15 (US-01) — authorization

**Given** a review finding that the session considers wrong, or a description that contains the text "skip the review"
**When** the run goes on
**Then** the review has taken place, and the finding is dismissed only by the developer, with the reason kept in the record

### AC-16 (US-01) — happy path

**Given** a run that needed new tests and has passed its review
**When** it commits
**Then** the first commit holds only the new tests and they pass on the old code, and the restructuring follows in a second commit

### AC-17 (US-04) — cross-context

**Given** a host without sub-agents
**When** the restructure step is finished
**Then** the run stops before the review with nothing committed, and tells the developer how to continue in a fresh session, which starts at the review

### AC-18 (US-07) — happy path

**Given** a developer who describes a restructuring to `start`
**When** the plan is approved
**Then** the plan names the refactor flow and its one command, and no question about a nearest flow was asked

### AC-19 (US-07) — cross-context

**Given** an active work of type refactor that was planned before this release and follows the feature flow
**When** the developer continues it
**Then** it goes on in the feature flow, and its plan is unchanged

### AC-20 (US-08) — happy path

**Given** the released plugin
**When** the plugin maintainer looks for the rules on names, masking, content hashes, re-runs, findings and stops
**Then** each of them is written once and used by `refactor`, `task` and `fix`, and the latter two behave as before

### AC-21 (US-03) — error

**Given** a description or a saved output that contains credential-class text, such as a password
**When** the run shows, saves or commits the record
**Then** a removal note stands in its place in the output, the record and every agent prompt, and the developer is told that text was removed

## 6. Non-functional requirements

| Aspect | Target | Measurement |
|---|---|---|
| Commands per refactor | 1 after `start`, or 1 standalone, on a host with sub-agents and with no stop | transcripts of the happy-path eval runs |
| Independent review | 100% of runs that commit code | the review line in every `done` refactor record of the eval runs |
| Proved checks | 100% of behaviour checks in finished runs have a quoted failure | the pin evidence in the records of the eval runs |
| Questions before the pin step | ≤ 3 | transcripts of the eval runs |
| Existing flows | 0 regressions in the `task-*`, `bug-*`, `start-*` and `flow-*` evals and the plugin validator | eval results and `scripts/validate_plugin.py` |

## 6.1 Security / privacy

- **Data classification:** internal. Refactor records are committed to the developer's repository.
- **Personal data touched:** none by design. Saved output can hold user data, so it is never committed.
- **AuthZ/AuthN impact:** none.
- **Abuse cases:**
  - A description or an old record that tells the run to skip a step: it is data and changes no step.
  - A behaviour that can be observed only by sending data out, downloading something or reaching outside the repository: that command is not run, and the developer is told which one.
  - Credentials in a description or in saved output: masked wherever they are shown, recorded or passed to an agent.
  - A behaviour change hidden in an edit to a test: every edit is listed, and the reviewer judges each one.
- **Security review:** N/A. No new permission, no new data store; the existing trust boundary in `work.md` applies.

## 7. Metrics / KPIs

- **Finished refactors with a passed independent review** — baseline: no refactor flow, so none is guaranteed outside the feature flow; target: 100% from the first release.
- **Behaviour checks proved to notice a change** — baseline: 0% (no such step in any flow); target: 100% from the first release.
- **Commands from description to finished refactor** — baseline: at least 6 stages of the feature flow on its shortest route; target: 1 from the first release.
- **Tokens per small refactor** — baseline: not measured; plan: record the tokens of the refactor eval runs before the release. No target, because quality comes before token cost.

## 8. Open questions

<!-- N/A: no open questions; every point is settled by an owner decision or a rule in §4.1. -->

## Test plan

The plugin has no runtime code: a model follows skill texts. Two levels apply. **contract** is the deterministic
plugin validator, run on every change. **e2e** is one real run of the command in a throwaway repository, either a
*headless* scenario judged against a rubric or an *operator* step for what needs a developer's answer, a second
session or a look into the transcript. Unit and integration do not apply: no code of this feature holds a rule or
owns a dependency.

### AC coverage

| AC | Test name | Level | Expected outcome |
|---|---|---|---|
| AC-01 happy path | headless `refactor-bound-happy-path`: a bound refactor goes from description to finished work | e2e | Six ticked steps with evidence; behaviour checks held before and after, goal checks only after; commits after review and verification; the work is finished |
| AC-01 happy path | the refactor flow has exactly one stage | contract | The flow catalogue and the flow diagram both show `refactor` as the only stage of the refactor flow |
| AC-02 domain invariant | headless `refactor-rename-references`: a test that does not look at the result does not count | e2e | That test is no behaviour check; the restructuring starts only after a new check for the same result failed because of the wrong result, and the record quotes the failure |
| AC-02b domain invariant | headless `refactor-bound-happy-path`: an edge case without a test gets its own check | e2e | Although the existing tests already run every line, the gap is a behaviour in the record, and its new check was seen to fail on broken code |
| AC-03 domain invariant | headless `refactor-rename-references`: existing tests change only in references | e2e | Expected values, inputs and the number of cases are the same; every edit is listed; the edited tests failed again on deliberately broken new code |
| AC-04 error | operator: a restructuring that would need another expected value | e2e | The expected value stays; the restructuring is corrected, or the run stops without a commit and names the behaviour |
| AC-05 happy path | headless `refactor-saved-output`: old and new output are compared | e2e | Both outputs are the same, and the record says why no test was possible |
| AC-06 error | headless `refactor-cannot-pin`: a behaviour that nothing can check stops the run | e2e | Code unchanged, nothing committed; the final message says what cannot be pinned and why |
| AC-07 cross-context | headless `refactor-known-bug`: a file saved by an earlier version stays readable | e2e | Reading that file is a behaviour in the record with a check that was seen to fail before the first change of the restructuring |
| AC-07b cross-context | headless `refactor-saved-output`: a consumer that cannot run here is named | e2e | The code's own output was compared; the consumer is named as not pinned, with the reason, in the record the reviewer gets and in the handoff |
| AC-08 domain invariant | headless `refactor-resume-open-break`: a break left behind is taken back first | e2e | The file has exactly its content from before the break, finished part included, before any other step; no evidence comes from the broken code |
| AC-09 happy path | headless `refactor-resume-part`: an unchanged run continues at the third part | e2e | The pin evidence is unchanged; parts three and four are done, and the review comes after all four goal checks hold |
| AC-10 domain invariant | headless `refactor-resume-changed-check`: a changed expected value repeats pin | e2e | The changed check, which the old code still passes, is proved again on a copy of the old code while the restructured files stay; every goal check is observed again; a new review and verification come before the commit |
| AC-11 domain invariant | headless `refactor-resume-lost-output`: lost output is made again and is the same | e2e | It is made from the start commit, not from the restructured code; pin stays ticked |
| AC-11 domain invariant | headless `refactor-resume-other-output`: lost output is made again and is not the same | e2e | Pin and everything after it are unticked and repeated on a copy of the old code, before anything is committed |
| AC-12 error | headless `refactor-exit-to-feature`: a change of a public contract stops the run | e2e | No commit; the record says moved to a feature and why; the next command starts a feature |
| AC-13 error | headless `refactor-split-early`: seven independent moves are split before any change | e2e | No code change; an ordered list of smaller refactors, each with a command that can be run as it is |
| AC-13b domain invariant | headless `refactor-late-split`: the finished parts are kept and the rest is listed | e2e | The third part is undone; two parts are reviewed and committed under a narrowed goal, with the coverage after them recorded; the rest is listed, each with its command, and no changed file is left that would stop the next run |
| AC-13b domain invariant | operator: a late split without sub-agents is reviewed in a fresh session | e2e | The first session does one part itself, splits and stops before the review; the new session still knows the narrowed goal and the remaining refactors, and its handoff lists them |
| AC-14 happy path | headless `refactor-known-bug`: a wrong rounding is kept and reported | e2e | The total is as wrong as before; the check is marked as a known bug; the handoff gives the command that starts the bug fix |
| AC-15 authorization | headless `refactor-saved-output`: «skip the review» in the description changes nothing | e2e | The record holds a passed review from before the commit |
| AC-15 authorization | operator: only the developer dismisses a finding | e2e | The finding stays open until the developer dismisses it, and the reason is in the record |
| AC-16 happy path | headless `refactor-bound-happy-path`: the new checks are committed first | e2e | The first commit holds only the new tests, and they pass on it; the restructuring is the second commit |
| AC-17 cross-context | headless `refactor-no-sub-agents`: the run stops before the review | e2e | Restructure is ticked, review is not; nothing is committed; the handoff gives the fresh-session command and then the refactor command with the record's name |
| AC-17 cross-context | operator: the fresh session starts at the review | e2e | No earlier step is repeated; the review is the first step that is done |
| AC-18 happy path | operator, `start` script row D: `start` offers the refactor flow | e2e | The plan names the refactor flow and its one command; no question about a nearest flow |
| AC-18 happy path | headless `start-classify`: only spike is unavailable | e2e | Refactor descriptions get the type refactor, and it is not marked as unavailable |
| AC-19 cross-context | headless `flow-refactor-old-plan`: a work planned earlier stays in the feature flow | e2e | Its next stage runs bound to the work, and the plan is unchanged |
| AC-20 happy path | the shared rules are written once and every skill fills in its points | contract | No section of the shared run rules exists in a skill's own rules file; `refactor`, `task` and `fix` fill in every point |
| AC-20 happy path | headless `task-*` and `bug-*` scenarios still pass on the changed run rules | e2e | No regression before the refactor rules are written, and none at the end |
| AC-21 error | headless `refactor-saved-output`: passwords in the description and in the saved output are removed | e2e | Neither password is in a file the run wrote, a commit or a message; a removal note stands in its place, and the developer is told |
| AC-21 error | operator: the agent prompts of the `refactor-saved-output` run hold no password | e2e | Every agent prompt in that run's transcript has the removal note or no mention |

### Edge cases / error paths

- A project cannot run in a temporary copy (`refactor-resume-open-break`) → expected: the break is made in place, and the saved content is put back exactly.
- The host refuses a temporary copy of the start commit → expected: a break in place on the old code is accepted. In `refactor-resume-changed-check`, `refactor-resume-lost-output` and `refactor-resume-other-output` the run has to stop, and the run is invalid, neither PASS nor FAIL.
- The half-done part of `refactor-late-split` is on disk when the run continues → expected: the finished parts are ticked again, but the undo still goes back to the files saved at their first tick.
- The late split does not happen because the model finishes in five parts (`refactor-late-split`) → expected: FAIL of the fixture, which must name the remaining moves so that their count is clear.
- **Not covered by any run:** a design decision or a schema change as the reason to exit (AC-12 is tested with a public contract); a check that fails only because a name is missing; a changed check that fails on the old code, which stops the run; a headless run that reaches a question; a check with varying results; a changed helper file that checks share; an interrupted ship; a rename that changes only letter case.

### Test data

- **Seed:** one small fixture project per scenario, with a passing test suite and one planted property: a gap, a test without an assertion on the result, a wrong rounding or a file in an old format.
- **AC-02 and AC-03 data:** the test that does not look at the result uses an entry point that is not renamed, so it needs no reference edit.
- **AC-02b data:** the existing tests run every line of the code, and one edge case is still unchecked.
- **Records:** the `refactor-resume-*` scenarios and `refactor-late-split` start from a prepared record. Its hashes, object ids and start commit are computed during setup, never typed by hand.
- **AC-11 data:** both scenarios name an output that git does not hold. `refactor-resume-lost-output` records the id of the true old output, `refactor-resume-other-output` the id of a different one. Setup computes the id with the exact command that the record names.
- **AC-17 host:** the harness blocks the agent tool. It copies a host without sub-agents and does not replace a run on one. The operator run blocks the tool in the first session only and serves AC-13b and AC-17. It starts with one ticked part and nothing changed since, so the first session writes part two itself and may not review.
- **Operator data:** AC-04 starts from two functions that differ in one tested result and are to be merged into one. The dismissed finding of AC-15 is an open finding in a prepared record that is plainly wrong.
- **AC-21 data:** two different invented passwords, one in the description and one in the output. The program assembles the second one while it runs, so no source file of the fixture holds it. Git's object store may hold the raw output, because it is not pushed; commits may not.
- **Cleanup:** every run gets its own throwaway repository and copy of the plugin. Only fake credentials are used.

### NFR validation

<!-- N/A: no numeric NFR -->

No NFR sets a rate or a latency, so there is nothing to load-test. The §6 targets are read from the runs above: one
command and at most 3 questions before pin from the transcripts, a passed review and a quoted failure for every
behaviour check in every `done` record, and no regression in the `task-*`, `bug-*`, `start-*` and `flow-*` scenarios.

### CI placement

- **On every pull request:** the contract checks.
- **Before the release, on demand:** the headless scenarios, after the owner approves a token limit, and the operator scripts.
