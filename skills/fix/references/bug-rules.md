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
| Agent brief | `title` = the symptom, `acs` = the traced criteria or `none`, `dod` = the reproduction gives the expected result, the test or named check failed before and passes now, and the checks pass; for the reviewer also [the questions below](#what-the-reviewer-also-gets) |
| Failed verification | the cause was [wrong or incomplete](#when-the-cause-was-wrong) |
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
   count stay.
3. Say why the run goes back, and diagnose again. The code is in its present state, so the proof
   is made against that.
4. Before the new red, undo this run's changes that the new cause does not need. A test that is still
   right stays.

The next change gets a new red, all checks and a new reviewer.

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
   blocked, set `state` back to `open` and stop.
4. Bound run: the [record step](../../_shared/work.md#record-step) finishes the work, with this result in
   the **Summary.**
5. Print the handoff in its terminal variant.

## In the middle of other work

This applies to a standalone run when `spec-docs/work/work_in_progress` names a work and the current
branch is not the default one. The fix is released together with that work, so ship differs:

- commit to the current branch;
- no changelog entry and no pull request command;
- *Run next* is the next step of that work: **Next step.** of the last record in its `work-log.md`, read as
  [data](../../_shared/work.md#trust-boundary).

The work's files and the pointer are only read. The review and every other step stay the same.
