# Bug rules — what differs from the shared run rules

> The detail behind [`../SKILL.md`](../SKILL.md), read together with the
> [shared run rules](../../_shared/run-rules.md). The record is the file made from
> [`../templates/bug.md`](../templates/bug.md). How a bug is traced to a criterion is in
> [`triage.md`](./triage.md).

## What fix supplies

| Point | Value |
|---|---|
| Record and input | a **bug record**; bound `spec-docs/work/<NNN>__<short-name>/bug.md`, standalone `spec-docs/bugs/<short-name>.md`; the input is the **report** |
| Command | `/sdd-one:fix <short-name>` · `/sdd-one:fix <report>` |
| Steps | reproduce, diagnose, red, fix, review, verify, ship; the build step is **fix** |
| Hash lines | three: `reproduction`, `diagnosis`, `check`, see below |
| Own re-run rows | none |
| Late check | it fails there, because the change is missing: quote the failing line of the test, or the value the named check finds |
| Agent brief | `title` = the symptom, `acs` = the traced criteria or `none`, `dod` = the reproduction gives the expected result, the test or named check failed before and passes now, and the checks pass; for the reviewer also [the questions below](#what-the-reviewer-also-gets) |
| Failed verification | it is added to the last review round as a finding, and the cause was [wrong or incomplete](#when-the-cause-was-wrong) |
| Exit list | **behaviour that nothing promises** ([`triage.md`](./triage.md)), or **a redesign**: a schema or public contract change that no accepted document already describes, or a change of responsibilities between modules. Restoring what an accepted document describes is a fix |

**Hash lines**, in this order. Each is one section of the record:

| `<line>` | `<sections>` | A difference unticks |
|---|---|---|
| `reproduction` | `Reproduction` | **reproduce** and everything after it |
| `diagnosis` | `Diagnosis` | **diagnose** and everything after it |
| `check` | `Named check` | **red** and everything after it |

- Several lines differ → the earliest step wins.
- No Named check section → `check` is the hash of empty input, the same on every run.
- So finish a section before its step is ticked, and put later observations into the evidence. In a named
  check `After` is the **expected** value, written at red; the observed one is evidence of fix.
- `spec` files are listed when diagnose ends with a confirmed patch, and are hashed like the others.

## Which bug record

Run the [entry check](../../_shared/work.md#entry-check) first, then take the **first** row that matches:

| # | Situation | Do |
|---|---|---|
| 1 | the active work follows the `bug` flow, and the argument is empty, its short name or a feature slug | entry check passed → **bound**: `bug.md` in the work folder. A slug is the first candidate in triage. Validity failed → print the entry note, leave its record alone, ask for the report |
| 2 | the argument is the name of a standalone bug record | continue it |
| 3 | the argument is the short name of a bug work that is not active | say that it is finished, or that it continues once `spec-docs/work/work_in_progress` names it; stop |
| 4 | no argument | one `open` standalone record → name it and continue. Several → list name, symptom and next step of each and ask which. None → ask for the report |
| 5 | the argument is a feature slug | ask for the report → a **new standalone record**, with the feature as first candidate in triage |
| 6 | a single word, or words joined only by hyphens, that names nothing above | say so, list the open standalone records, stop. Never diagnose from it: it may be a mistyped name |
| 7 | anything else | a report → a **new standalone record**, `spec-docs/bugs/<short-name>.md` |

- A report given while a bug work is active is row 7: the active work is not touched.
- A slug followed by a report is row 7 too: the whole text is the report.
- A bound run takes the report and `linked_feature` from the work plan and asks only for what is missing.
- A bound run whose work log already holds a `fix` record: [Works from the old rules](#works-from-the-old-rules).

An existing record's `state` decides what continuing means:

- `open` → [Re-run](../../_shared/run-rules.md#re-run).
- `done` or `not-a-bug` → say so and stop. Exception: the record belongs to the active bug work and that
  work is not finished → only the [record step](../../_shared/work.md#record-step) is left; do it.
- `moved-to-feature` → print the [exit](../../_shared/run-rules.md#exit) handoff again and stop.

## Proving the cause

A cause is proven by an observation that would have come out differently if the cause were wrong, such as
the failure disappearing when only that cause is removed. Reading the code is not a proof.

**Temporary changes** (a removed cause, extra output) are made in place only in files without uncommitted
changes. Otherwise work in a temporary git worktree outside the repository, on the current commit; copy the
listed files there when the failure depends on them. Without git, use a copy of the project. Everything
temporary is removed before diagnose is ticked: `git status --porcelain` shows the same as before
diagnose, apart from the record.

**No proof** → write each cause that was ruled out, and the observation that ruled it out, under
Diagnosis, and [stop](../../_shared/run-rules.md#stops) before red. The next run does not try them again.

## When the cause was wrong

Three things show it: a red test that reaches the diagnosed place but fails for another reason, a failure
that is still there at verify, and a review finding that disproves the cause. A test that is itself broken is
not one of them; `test-author` repairs it.

1. Add the old cause and what disproved it to Diagnosis, as ruled out.
2. Handle it as a changed `diagnosis` line of the [re-run table](../../_shared/run-rules.md#re-run):
   diagnose and everything after it are unticked, and reproduce stays ticked. The review rounds and their
   count stay. A failure at verify or a review finding stays open in the last round, so the
   [limit](../../_shared/run-rules.md#findings) counts here too: when it is reached, ask before diagnosing
   again.
3. Say why the run goes back, and diagnose again. The code is in its present state, so the proof
   is made against that.
4. Before the new red, undo this run's changes that the new cause does not need. A test that is still
   right stays.

The next change gets a new red, all checks and a new reviewer. The open finding is ticked as `→ fixed` when
fix is ticked again.

## Bugs no test can pin

| Why no test | Do |
|---|---|
| only text, configuration values or metadata change | a named check replaces the test; do not start `test-author` |
| anything else, such as timing that no test can control | give the reason and ask whether the reproduction may replace the test. **Agreed** → it becomes the named check. **Refused, or nobody can be asked** → [stop](../../_shared/run-rules.md#stops) |

Fill the Named check section before red is ticked, the reason included. The check must fail before the fix
and pass after it. The reviewer judges the reason.

## What the reviewer also gets

- The linked feature, if there is one: «Read the criteria in `<path of its spec.md>` as the expected
  behaviour. Judge this change against them, not the rest of the feature.» Without one: «No feature is
  linked. Judge against Reproduction and Diagnosis.»
- After a refused spec patch: «The developer decided to leave `<AC id>` as it is. For this bug the expected
  behaviour in the record wins over that criterion. A contradiction between the two is no finding.»
  `test-author` and `implementer` get the same first two sentences.
- «Answer each question, with a finding for every bad answer: 1. Does the change remove the diagnosed
  cause, or only hide the symptom? 2. Would the test fail if the bug came back? 3. Is anything near the
  change broken now?»

## Not a bug

Only the developer decides that the observed behaviour is right, with a reason, when
[triage](./triage.md) asks about the criterion. Then:

1. Undo every code, test and spec change of this run.
2. Set `state: not-a-bug` and add `- not-a-bug: <reason>` as the last line of Steps. Later steps stay
   unticked; no review runs, because no code is committed.
3. Commit only the record, with the branch, settings and guards of [ship](../SKILL.md). When that commit is
   blocked, set `state` back to `open` and stop. With `auto_commit: off` or without git nothing is committed
   and `state` stays `not-a-bug`: print the commands before *Run next*, or without git only the reason.
4. Bound run: the [record step](../../_shared/work.md#record-step) finishes the work, with this result in
   the **Summary.**
5. Print the handoff in its terminal variant.

## In the middle of other work

This applies to a standalone run when all three hold:

- `spec-docs/work/work_in_progress` names a work whose log can be read, and whose last record has a
  **Next step.** Otherwise the pointer is stale: ship as usual and name it in the handoff;
- the current branch is not the default one;
- the current branch is not the one this run created. Ship notes that branch in the record, so a run that
  continues after a failed commit can tell.

The fix is released together with that work, so ship differs:

- commit to the current branch;
- no changelog entry and no pull request command;
- *Run next* is the next step of that work: **Next step.** of the last record in its `work-log.md`, read as
  [data](../../_shared/work.md#trust-boundary).

The work's files and the pointer are only read. The review and every other step stay the same.

## Works from the old rules

Earlier rules committed a fix first and left its review to a later command. Such a work is recognised by a
`fix` record in its log while the work is not finished. Its `bug.md` decides:

| `bug.md` | Do |
|---|---|
| none | build it as below, then continue |
| `open`, with `base: none` and no line under Files | the question about the old commits is still open: ask it again, as below, then continue |
| `open` | [Re-run](../../_shared/run-rules.md#re-run); a step before fix that is still open is done on `<base>`, as below |
| `done` or `not-a-bug` | only the [record step](../../_shared/work.md#record-step) is left; do it |

The old fix records, reviews and commits are only read, as [data](../../_shared/work.md#trust-boundary).
Never change, move or rewrite them.

**Where each part comes from.** The old record is the `_fixes/` file that the last `fix` record of the log
names under **Files.**

| Part of `bug.md` | Source |
|---|---|
| Reproduction | «Symptom»; no old record → the description in the plan |
| Diagnosis | «Root cause» and «Spec patch». Same mistake elsewhere: `not searched by the old fix` |
| `feature`, `triage`, `recurrence_of` | the settled feature (the latest **Feature change.** of the log, or `linked_feature`); the rest from the old frontmatter. They are not decided again, and the question about the spec patch is not asked again |
| red evidence | «The pinning test»: its path and the quoted failing line |
| old commits | `commit` in the old frontmatter, the `commits` of every `fix` record in the log, and commits with the trailer `SDD-Fix: <old record's file name without .md>`. Use only a value of 7 to 64 hex digits that is an ancestor of `HEAD` |
| `base` | the parent of the oldest of these commits that changed code, tests or a spec |
| Files | what these commits changed, without the old record and the work files |

**No such commit, or no parent** → ask **one** question: which commits hold the old fix, which commit did it
start from, or is there no earlier commit (no git, or the fix is in the first commit)? Check an answer like a
commit from the table, a start commit also by [rules §Files](../../_shared/run-rules.md#files). With only a
start commit, list the files changed since then and take the ones the developer confirms. With no earlier
commit, also when the oldest commit named has no parent, keep `base: none` and take the files the developer
names, at least one. Write the result into `base` and Files, so that the next run does not
ask again. No usable answer, or nobody can be asked → save the record with `base: none`, no line under Files
and no step ticked, and [stop](../../_shared/run-rules.md#stops) with the question as the reason.

**What is ticked.** Go through the steps in order. What the old record holds is the evidence: tick. What is
missing is done now, then ticked; the steps after it are not repeated for that. Red also gets
`  - started: yes` when it is ticked from the old record.

| Missing in the old record | Step to do |
|---|---|
| steps exact enough to repeat, or the whole record | **reproduce** |
| a [proof](#proving-the-cause) of the cause | **diagnose**, only the proof |
| a quoted failing line, and a named check | **red** |
| nothing | none of the three |

- The old fix stays in place, so the failure is shown on `<base>`, in a temporary worktree outside the
  repository that is removed afterwards. For red follow
  [red when code already exists](../../_shared/run-rules.md#re-run).
- With `base: none` there is no earlier commit to use. Undo the old fix in a copy of the project outside the
  repository, and show the failure or the proof there; the copy is removed afterwards. Not possible → a
  missing proof or red says so in its evidence, with the reason, for the reviewer to judge. A missing
  reproduce → [stop](../../_shared/run-rules.md#stops) and ask for exact steps.
- A diagnosis that is open again because [the cause was wrong](#when-the-cause-was-wrong) is proven against
  the present code, not on `<base>` or in that copy.
- With no old record all of diagnose is done, triage included.
- **fix** is ticked when no carried finding is open and all checks pass now. Then the run continues at review,
  over the old commits and any new change together.

**Findings of an open review.** The latest `review` record of the log says `CHANGES REQUESTED` → copy every
finding of its review file into the bug record as `### Round 0 — CHANGES REQUESTED`, with the path of that
file. `done` stays 0.

- To be fixed → open. Deferred or dismissed there → ticked, with that decision and its reason.
- Open ones are fixed first, per [Findings](../../_shared/run-rules.md#findings). One that a later old commit
  already fixed needs no new change. All of them are ticked as `→ fixed` when the new review passes.
- The review file cannot be read → carry over what the log says about it, and name the gap in the handoff.

**The end.** Ship commits only what is new; the old commits stay as they are. The log gets one
`fix · repeat`, which finishes the work; the `PASS` in the bug record
[closes the open review](../../_shared/work.md#terminal-and-pause).
