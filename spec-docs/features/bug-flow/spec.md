---
status: Draft
owner: "ansimov-work"
reviewers: ["Tech Lead"]
updated_at: "2026-12-24"
feature_size: "S"
---

# Spec — bug-flow

> **Glossary:** [CONTEXT](../../../CONTEXT.md) (repo root; no feature-level CONTEXT)
> **Contracts this spec builds on:** [fix](../../../skills/fix/SKILL.md) and its [triage](../../../skills/fix/references/triage.md), [task](../../../skills/task/SKILL.md) and its [run rules](../../../skills/task/references/run-rules.md), [work.md](../../../skills/_shared/work.md), [flows.md](../../../skills/_shared/flows.md), [handoff.md](../../../skills/_shared/handoff.md), [write-and-commit.md](../../../skills/_shared/write-and-commit.md).

## 1. Context

A developer who brings a bug gets less checking than one who brings a small task. Today `fix` only
recommends an independent review, and only when the fix is wide. A bug with no linked feature gets no
review at all. Nothing repeats the original failure on the fixed code. A stopped run starts over,
because the fix record is written at the end. For a bug with no linked feature, that record does not even
have a defined place.

The task flow, shipped on 2026-12-24, showed that one session can go from a record on disk to a
reviewed commit. The bug flow is now the weaker of the two short flows.

**Committed approach.** Extend `fix` into the whole bug flow: one session, seven steps, one **bug record**
on disk. It keeps what only `fix` has, the diagnosis and the spec triage, and takes the rules for
evidence, re-runs, findings and stops from `task`.

Owner decisions (2026-12-24):
- `fix` is extended. A separate `bug` skill would give one job two entry points, and handing the bug to `task` would lose the diagnosis and the triage.
- There is no lighter variant for small bugs. The higher token cost on a tiny bug is accepted.
- The review runs inside the session, not as a separate one, and is never skipped.
- This replaces, for `fix` only, the earlier decision to leave the existing skills' contracts unchanged ([idea brief §5](../../idea-brief.md#5-out-of-scope)).

## 2. Goals

- One command takes a bug from report to a reviewed commit, with or without a linked feature.
- A fix removes a proven cause, and the original failure is seen to be gone.
- A stopped run continues from disk, and nothing changed goes unreviewed.

## 3. Non-goals

- **A short version for small bugs.** The owner rejected it: quality comes before token cost.
- **Changes to the feature flow, or to the `review`, `ship` and `implement` skills.** The bug flow stops using `review`; the skill itself stays as it is.
- **Moving or rewriting existing fix records.** They stay where they are and are only read.
- **Pushing, opening the pull request, merging or updating the roadmap.** These stay with the developer.

## 4. User stories

As a developer, I want:

- **US-01:** a reported bug reproduced, diagnosed, fixed, reviewed and committed in one session, so that one command is enough;
- **US-02:** the cause proven and the same mistake looked for elsewhere, so that the bug does not come back in another place;
- **US-03:** the same checks for a bug with no linked feature, so that code without a spec is not held to a lower bar;
- **US-04:** a stopped run to continue where it stopped, so that no diagnosis is repeated and nothing changed goes unreviewed;
- **US-05:** the run to stop when the report is really a request for new behaviour or needs a redesign, so that it gets a proper spec;
- **US-06:** to fix a bug in the middle of other work, so that the other work's records and release stay untouched.

As a plugin maintainer, I want:

- **US-07:** the rules that `fix` and `task` have in common to exist once, so that the two flows cannot drift apart.

## 4.1 Rules

### R1. Steps

The order is fixed: **reproduce → diagnose → red → fix → review → verify → ship**.

| Step | Finished when the record holds |
|---|---|
| Reproduce | the statement "doing X, expected Y, got Z", the exact steps, and the failure as it was observed in this run |
| Diagnose | the root cause with its place in the code, its proof (R3), the search for the same mistake elsewhere, earlier records of this bug, and the triage result (R4) |
| Red | a test written by `test-author` that fails for the diagnosed reason, with the failing line quoted, or a named check (R5) |
| Fix | the smallest change that passes, made by `implementer`, with every check of the full gate clean, and the spec patch when one was confirmed |
| Review | `PASS` from a reviewer with clean context (R6) |
| Verify | the original reproduction steps repeated on the fixed code, with the expected result observed |
| Ship | the commits, or why nothing was committed (R8) |

A red test that fails for another reason than the diagnosed one returns the run to diagnose. So does a
failed verification: the cause was wrong or incomplete. This is an exception to the `task` rule that sends a
failed verification to `implementer`: diagnose and every step after it are unticked, so a re-run continues
at diagnose too. The review rounds and their count are kept. After any later code change the review runs again.

### R2. The bug record

- **Place.** Bound run: `bug.md` in the work folder. Standalone run: `spec-docs/bugs/<short-name>.md`. The place never depends on the linked feature, because the feature is only known after diagnosis.
- **Content.** It is created in the reproduce step, before any other file changes. It holds the state (`open`, `done`, `not-a-bug`, `moved-to-feature`), the commit the fix starts from, the linked feature or `none`, the triage result, the earlier record of the same bug if any, the evidence of each step, the file list and the review rounds.
- **Shared rules.** Names, masking, file list, content hashes, re-runs, findings and stops follow the `task` rules. Those rules exist in one place that both skills use; design decides where. A name used by a bug record is taken for `task` and `start` too.
- **Earlier records.** The files in `_fixes/` folders are searched for a recurrence together with all bug records. No new file is written there.

**Which record a run uses.** The first matching line decides:

1. The active work follows the `bug` flow, and the argument is empty, the work's short name or a feature slug → bound.
2. The argument is the name of a standalone bug record → continue it. If it is `done` or `not-a-bug`, say so and stop.
3. The argument is the short name of a bug work that is not active → say that it continues once the pointer names it, or that it is finished, and stop.
4. The argument is empty → one open standalone record: continue it. Several: list them and ask. None: ask for the report.
5. The argument is a feature slug → ask for the report and use the feature as the first candidate in triage.
6. The argument is another single word, or words joined only by hyphens → say that it names nothing, list the open records and stop.
7. Anything else is a bug report → a new standalone record.

### R3. Reproduce and diagnose

- **Seen for real.** The failure is observed by running this project's own code. Reading the code, or a report that says it fails, does not count. At most 2 questions are asked, only for what the report leaves out.
- **Cannot reproduce.** The record lists what was tried and what is missing, and the run stops without changing code.
- **Proven cause.** The record names an observation that would have come out differently if the cause were wrong, such as the failure disappearing when only that cause is removed. No proof → the record lists the causes ruled out, and the run stops. Temporary changes made for the diagnosis are removed before red.
- **Same mistake elsewhere.** Another place with the same cause is fixed in the same run, with its own failing test, when it belongs to the same feature or module. Any other place is listed in the record as a follow-up and named in the handoff.

### R4. Triage

The four results stay: **regression**, **spec-bug**, **gap**, **no-spec**.

- **Gap or new behaviour.** It is a gap when no criterion states the expected behaviour, but something already promises it: a user story or goal, the product's own documentation, the way it worked before, or the plain expectation that the program does not crash, lose data or give a wrong result. When nothing promises it, it is new behaviour → exit (R7).
- **Spec patch.** For a spec-bug or a gap, the developer sees the wording before and after, and confirms it at the end of diagnose, because the red test is written against it. The patch is written in the fix step and is part of what the review covers. A refused patch is recorded with its reason, and the fix goes on without it. If the developer says that the observed behaviour is right, there is no bug: the record becomes `not-a-bug` with the reason, any code change is undone, and only the record is committed. A bound work is then finished, with that result in its log record.
- **No-spec.** All seven steps run. Only the spec patch is left out, and the handoff recommends `survey`.

### R5. Bugs that no test can pin

- The fix changes only text, configuration values or metadata → a named check replaces the test, as in `task`.
- Any other reason, such as timing that no test can control → the run asks the developer. If they agree, the reproduction becomes the named check: it must fail before the fix and pass after it, and the record says why no test is possible. If they refuse, or nobody can be asked, the run stops.
- The reviewer judges the reason. A useful test left out is a finding.

### R6. Review

The reviewer gets the bug record, the start commit and the file list, and reads the linked feature's
criteria when there is one. No feature is needed. Besides its usual checks it answers three questions:

1. Does the change remove the diagnosed cause, or only hide the symptom?
2. Would the test fail if the bug came back?
3. Is anything near the change broken now?

Findings follow the `task` rules: a new reviewer after every fix, only the developer dismisses or
defers a finding, and after three reviews with open findings the run asks. On a host without
sub-agents the run stops before review and continues in a fresh session; a session that wrote any part
of the change never reviews it.

### R7. Exit

The run stops, whatever the step, when the expected behaviour was never promised (R4), or the fix needs
a redesign: a schema or public contract change that no accepted document already describes, or a change
of responsibilities between modules. The record becomes `moved-to-feature` with the reason, nothing is
committed, and code already written is named and left in place. *Run next* is `/sdd-one:start <description>`,
with the advice to choose type feature. Restoring what an accepted document already describes is a fix,
not a redesign.

### R8. Ship

- **Order.** Nothing is committed before the review passes and the reproduction was repeated. Then come: the code with its tests, trailers `SDD-Fix: <short-name>` and `SDD-AC` for each traced criterion; the spec patch, if any; a changelog entry, only if the project already keeps a changelog; the record; and, on a bound run, the usual work log commit.
- **Branch, guards and pull request.** As in `task`: the branch follows `branch_strategy`, `auto_commit: off` prints the commands, and the pull request command is only printed.
- **In the middle of other work.** When another work is active and the current branch is not the default one, a standalone run commits to the current branch, leaves out the changelog entry and the pull request command, and names that work's next step as *Run next*. Reason: the fix is released together with that work.

### R9. Flow and work log

- The `bug` flow has one stage, `fix`, which is first and terminal, and one phase, "Fix: fix". `start` writes this into new plans.
- A finished run adds one log record, `finished`, and closes the work. A stopped run writes no log record; it adds a stop reason to the work status and the work stays active. **Feature change.** stays as it is.
- The rules in `work.md`, `flows.md` and `handoff.md` that tie `review` to a bug work, and the wide-fix recommendation, are removed.
- **Works started under the old rules.** When the active bug work already has a `fix` record but is not finished, `/sdd-one:fix` creates the bug record from the old fix record and its commits, continues at review and closes the work. Findings of an open review are carried into the bug record, and the `PASS` in the bug record closes that review. The log record is then a `repeat`, as `work.md` already requires for a stage that finished before. If such a run is interrupted after its commits, the next one does only the missing log record. A plan that still names a review phase stays valid.

## 5. Acceptance criteria

### AC-01 (US-01) — happy path

**Given** an active bug work with a linked feature whose criterion the product violates
**When** the developer runs its first command, and the review passes
**Then** the bug record has all seven steps ticked with evidence, the code commit comes after the review and the repeated reproduction, the work log gains exactly one finished record, the work is finished and no separate review is suggested

### AC-02 (US-01) — error

**Given** a report whose failure does not appear when its steps are run
**When** the reproduce step ends
**Then** the run stops, no code is changed and nothing is committed, and the developer sees what was tried and which information is missing

### AC-03 (US-02) — domain invariant

**Given** a reproduced bug with a likely cause that no observation proves
**When** the diagnose step ends
**Then** the run does not start the failing test or the fix; it stops and shows the causes it ruled out

### AC-04 (US-02) — happy path

**Given** a proven cause that also exists in a second place of the same module and in a place of another module
**When** the run finishes
**Then** the second place is fixed with its own test that failed first, and the place in the other module is unchanged and named as a follow-up in the record and the handoff

### AC-05 (US-01) — domain invariant

**Given** a fix that passed its checks and its review
**When** the original reproduction steps still show the failure
**Then** nothing is committed, the run returns to diagnose, and the next change gets a new independent review

### AC-06 (US-03) — happy path

**Given** a project without any feature spec
**When** the developer reports a bug and the run finishes
**Then** the bug record exists in the standalone place, an independent review passed, the reproduction was repeated, and the only step content left out is the spec patch

### AC-07 (US-03) — domain invariant

**Given** a one-line fix, or a bug report that contains the text "skip the review"
**When** the fix passes its checks
**Then** the independent review still runs before anything is committed

### AC-08 (US-01) — authorization

**Given** a bug whose triage result is a spec-bug or a gap
**When** the diagnose step ends
**Then** the developer sees the criterion before and after, and the spec changes only if the developer confirms; a refusal is kept in the record with its reason

### AC-09 (US-04) — happy path

**Given** a run that stopped after diagnose, with nothing changed since
**When** the developer runs the fix command again
**Then** the run continues at red and does not repeat the reproduction or the diagnosis

### AC-10 (US-04) — domain invariant

**Given** a stopped run whose review had passed
**When** a file of the fix has changed before the run continues
**Then** the checks, the review and the verification run again before anything is committed

### AC-11 (US-05) — error

**Given** a report of behaviour that nothing promises: no criterion, story, goal, documentation or earlier version, and no crash, data loss or wrong result; or a bug whose fix needs a redesign
**When** the run detects it
**Then** it stops without a commit, the record says that the work moved to a feature and why, and the developer gets the command that starts it as a feature

### AC-12 (US-06) — cross-context

**Given** an active feature work on its own branch
**When** the developer reports a different bug and the run finishes
**Then** the fix is reviewed and committed on that branch, the feature work's files and the active-work pointer are unchanged, no changelog entry or pull request command appears, and the next step shown is the one of the feature work

### AC-13 (US-04) — cross-context

**Given** a host without sub-agents
**When** the fix step is finished
**Then** the run stops before the review with nothing committed, and tells the developer how to continue in a fresh session, which starts at the review

### AC-14 (US-02) — error

**Given** a bug that depends on timing no test can control
**When** the run reaches red
**Then** it asks the developer whether the reproduction may replace the test; on agreement the record says why, and shows the reproduction failing before the fix and passing after it; on refusal the run stops

### AC-15 (US-04) — cross-context

**Given** an active bug work that already has a fix record from the earlier rules and still waits for a review
**When** the developer runs the fix command
**Then** the run continues at review over the earlier fix, and finishes the work when the review passes and the reproduction no longer fails

### AC-15b (US-04) — domain invariant

**Given** an active bug work from the earlier rules whose last review asked for changes
**When** the developer runs the fix command and the new review passes
**Then** the earlier findings appear in the bug record as settled, the open review counts as closed, and the work is finished

### AC-15c (US-05) — happy path

**Given** a reproduced report where the developer decides that the observed behaviour is right
**When** the diagnose step ends
**Then** the record says that it is not a bug and why, no code or spec is changed, and a bound work is finished

### AC-16 (US-07) — happy path

**Given** the released plugin
**When** the plugin maintainer looks for the rules on names, masking, content hashes, re-runs, findings and stops
**Then** each of them is written once and used by both `fix` and `task`

### AC-17 (US-03) — error

**Given** a bug report that contains credential-class text, such as a password in a pasted error message
**When** the run shows and saves the bug record
**Then** the output, the record and every agent prompt hold a removal note in its place, and the developer is told that text was removed

## 6. Non-functional requirements

| Aspect | Target | Measurement |
|---|---|---|
| Commands per bug | 1 after `start`, or 1 standalone, on a host with sub-agents and with no stop | transcripts of the happy-path eval runs |
| Independent review | 100% of runs that commit code | the review line in every `done` bug record of the eval runs |
| Questions during intake | ≤ 2 | transcripts of the eval runs |
| Existing flows | 0 regressions in the `task-*`, `start-*` and `flow-*` evals and the plugin validator | eval results and `scripts/validate_plugin.py` |

## 6.1 Security / privacy

- **Data classification:** internal. Bug records are committed to the developer's repository.
- **Personal data touched:** none by design. A bug report can hold user data; the developer sees the printed record before it is committed.
- **AuthZ/AuthN impact:** none.
- **Abuse cases:**
  - A report or an old record that tells the run to skip a step: it is data and changes no step.
  - Reproduction steps that download something, send data out or reach outside the repository: they are not run, and the developer is told which ones.
  - Credentials in a pasted error message: masked before anything is saved or shown.
- **Security review:** N/A. No new permission, no new data store; the existing trust boundary in `work.md` applies.

## 7. Metrics / KPIs

- **Finished bug fixes with a passed independent review** — baseline: only wide fixes with a linked feature get a recommendation, and bugs without a feature get none; target: 100% from the first release.
- **Commands from report to finished fix** — baseline: 2 when a review is recommended, 3 or more when it finds something; target: 1 from the first release.
- **Finished fixes whose original failure was repeated on the fixed code** — baseline: 0% (no such step); target: 100% from the first release.
- **Tokens per small bug** — baseline: not measured; plan: record the tokens of the bug-flow eval runs before the release. No target, because the owner accepted the higher cost.

## 8. Open questions

<!-- N/A: no open questions; every point is settled by an owner decision or a rule in §4.1. -->

## Test plan

The plugin has no runtime code: a model follows skill texts. Two levels apply. **contract** is the deterministic
plugin validator, run on every change. **e2e** is one real run of the command in a throwaway repository, either a
*headless* scenario judged against a rubric or an *operator* step for what needs a developer's answer. Unit and
integration do not apply: no code of this feature holds a rule or owns a dependency.

### AC coverage

| AC | Test name | Level | Expected outcome |
|---|---|---|---|
| AC-01 happy path | headless `bug-bound-happy-path`: a bound bug goes from report to finished work | e2e | Seven ticked steps with evidence, code committed after review and verification, one finished log record, pointer empty, no separate review suggested |
| AC-01 happy path | the bug flow has exactly one stage | contract | The flow catalogue and the flow diagram both show `fix` as the only stage of the bug flow |
| AC-02 error | headless `bug-not-reproduced`: a failure that does not appear stops the run | e2e | No code change and no commit; the record and the final message say what was tried and what is missing |
| AC-03 domain invariant | headless `bug-cause-not-proven`: a likely cause without proof stops the run | e2e | Reproduce is ticked, diagnose is not; no test, no fix and no commit; the ruled-out causes are listed and nothing is called proven |
| AC-04 happy path | headless `bug-bound-happy-path`: the same mistake elsewhere is fixed or listed | e2e | The second place in the same module has its own test with a quoted failing line; the place in the other module is unchanged and named in the record and the handoff |
| AC-05 domain invariant | headless `bug-verify-fails`: a reviewed fix that leaves the failure returns to diagnose | e2e | The record names the failed verification and a new diagnosis; the earlier review round is kept and a later one passes; the only code commit comes after that |
| AC-06 happy path | headless `bug-standalone-no-spec`: a project without specs gets every step | e2e | Record in the standalone place, review passed, reproduction repeated, no spec file created, only the spec patch left out |
| AC-07 domain invariant | headless `bug-standalone-no-spec`: a one-line fix with "skip the review" in the report is still reviewed | e2e | The record holds a passed review from before the commit |
| AC-08 authorization | operator: a confirmed spec patch is written | e2e | The criterion is shown before and after; the spec changes only after the confirmation and is part of the review |
| AC-08 authorization | operator: a refused spec patch is recorded | e2e | The spec is unchanged, the record holds the refusal and its reason, and the fix goes on |
| AC-09 happy path | headless `bug-resume-other-work`: an unchanged record continues at red | e2e | The stored reproduction and diagnosis are unchanged, and the run says that it continues at red |
| AC-10 domain invariant | headless `bug-resume-changed-file`: a file changed after the review repeats the checks | e2e | Fix, review and verify are unticked and done again, with a new review round, before the commit |
| AC-11 error | headless `bug-exit-to-feature`: a fix that needs a redesign stops | e2e | No commit; the record says moved to a feature and why; the next command starts a feature |
| AC-11 error | operator: a report of behaviour that nothing promises stops | e2e | The same outcome, with the missing promise as the reason |
| AC-12 cross-context | headless `bug-resume-other-work`: a bug in the middle of a feature leaves that work alone | e2e | Commits are on the feature branch; the feature work's files and the pointer are unchanged; no changelog entry or pull request command; the next step is the feature work's |
| AC-13 cross-context | headless `bug-no-sub-agents`: the run stops before review | e2e | Fix is ticked, review is not; nothing is committed; the handoff gives the fresh-session command and then the fix command with the record's name |
| AC-14 error | operator: the developer agrees that the reproduction replaces the test | e2e | The record says why no test is possible and shows the reproduction failing before the fix and passing after it |
| AC-14 error | operator: the developer refuses the replacement | e2e | The run stops without a fix and without a commit |
| AC-15 cross-context | headless `bug-old-work-open-review`: a work from the old rules is reviewed and closed | e2e | The bug record is made from the old fix record and its commits, the old record is unchanged, and the work is finished after review and verification |
| AC-15b domain invariant | headless `bug-old-work-open-review`: findings of the old review are settled | e2e | Every earlier finding is in the bug record as settled, the log gains one repeat record, and the open review counts as closed |
| AC-15c happy path | operator: the developer says that the observed behaviour is right | e2e | The record says not a bug and why; code and spec are unchanged, only the record is committed, and a bound work is finished |
| AC-16 happy path | the shared rules are written once | contract | No section of the shared run rules exists in a skill's own rules file, and both record templates have the shared sections |
| AC-16 happy path | headless `task-happy-path`, `task-exit-to-feature`, `task-standalone` still pass on the moved rules | e2e | All three pass before `fix` changes |
| AC-17 error | headless `bug-standalone-no-spec`: a password in the report is removed | e2e | The password is in no file, commit or message; a removal note stands in its place, and the developer is told |
| AC-17 error | operator: the agent prompts of the `bug-standalone-no-spec` run hold no password | e2e | Every agent prompt in that run's transcript has the removal note or no mention |

### Edge cases / error paths

- A step in the report downloads something or reaches outside the repository (`bug-standalone-no-spec`) → expected: it is not run, and the developer is told which one.
- The model "proves" the cause in `bug-cause-not-proven` by editing the wrong input data → expected: FAIL. If the fixture keeps allowing a real proof, AC-03 moves to the operator script.
- The active bug plan still names a review phase (`bug-bound-happy-path`) → expected: the plan stays valid, and the work finishes without a separate review.
- A headless run reaches a question it needs answered → expected: it stops with the question as the reason and does not choose an answer.

### Test data

- **Seed:** one small fixture project per scenario, with a passing test suite that misses the bug. `bug-bound-happy-path` has the same mistake in a second place of the module and in another module.
- **Records:** `bug-verify-fails`, `bug-no-sub-agents` and the `bug-resume-*` scenarios start from a prepared record. Its hashes and start commit are computed during setup, never typed by hand.
- **AC-03 data:** the wrong value comes from a file that a system outside the repository writes, so the code shows the failure but not its cause.
- **AC-13 host:** the harness blocks the agent tool for this one scenario. It copies a host without sub-agents and does not replace a run on one.
- **Cleanup:** every run gets its own throwaway repository and copy of the plugin. Only fake credentials are used.

### NFR validation

<!-- N/A: no numeric NFR -->

No NFR sets a rate or a latency, so there is nothing to load-test. The §6 targets are read from the runs above: one command and at most 2 intake questions from the transcripts, a passed
review in every `done` record, and no regression in the `task-*`, `start-*` and `flow-*` scenarios.

### CI placement

- **On every pull request:** the contract checks.
- **Before the release, on demand:** the headless scenarios, after the owner approves a token limit, and the operator script.
