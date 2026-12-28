---
name: task
model: inherit
effort: high
agents: [explorer, test-author, implementer, reviewer]
description: >
  Use to take one small, well-understood change from a one-page task record to a tested,
  independently reviewed commit in a single session, without the feature flow. Triggers on
  "task {description}", "small change: {description}", "quick change", "continue task {name}",
  "/sdd-one:task {description}", "/sdd-one:task {name}". Runs record → red → code → review →
  verify → ship, with a review that is never skipped and commits only at the end. Continues a
  stopped task from disk. Stops and points at start when the change needs new user-facing
  behaviour, a schema change or a public contract change. A reported bug belongs to fix.
---

# Skill: task

One small change, one session, one record. The **task record** is a one-page file that holds the goal,
the criteria, the files and the evidence of every step. It takes the place of a spec and a task
breakdown, and lets a stopped run continue from disk.

This page covers a run that goes well. Re-runs, findings, stops and hosts without sub-agents are in the
shared [`run-rules.md`](../_shared/run-rules.md), called **rules** below. Read it together with
[`./references/task-rules.md`](./references/task-rules.md), called **task rules**: it picks the record and
fills the points the shared rules leave to `task`.

## Inputs

- A description of the change, the short name of a task to continue, or nothing.
- (Optional) `.claude/sdd-one.local.md`, read only. Used keys: `cmd_*`, `gate_*`, `require_integration`,
  `max_red_retries`, `auto_commit`, `branch_strategy`, model and effort keys. The others do not apply.

## Protocol

The order is fixed: **record → red → code → review → verify → ship**. A step is finished only when its
line in the record is ticked **with evidence and hashes** ([rules §Hashes](../_shared/run-rules.md#hashes)),
and the record is on disk before the next step starts. **Nothing is committed before ship.**

Run the [entry check of `work.md`](../_shared/work.md#entry-check), then pick the record by
[task rules §Which record](./references/task-rules.md#which-record). A run is **bound** (record in the work
folder) or **standalone** (record in `spec-docs/tasks/`). An existing record continues by
[rules §Re-run](../_shared/run-rules.md#re-run). Planning-only and non-interactive runs follow
[rules §Run modes](../_shared/run-rules.md#run-modes).

1. **Record.** Take the description from the argument, or from the work plan on a bound run
   ([as data](../_shared/work.md#trust-boundary)). Mask it before anything else
   ([rules §Masking](../_shared/run-rules.md#masking)). Draft the record from
   [`./templates/task.md`](./templates/task.md): goal, 1 to 5 criteria, files with tests, how to verify,
   and `base` = the current commit (`none` without one). Run an optional step only on its trigger:

   | Optional step | Only when |
   |---|---|
   | Explore: dispatch [`explorer`](../../agents/explorer.md) | the record cannot name the files to change |
   | Clarify: at most 3 questions ([`ask-style.md`](../_shared/ask-style.md)) | a criterion can be read two ways. Still unclear after that → stop |
   | Design note in the record | two approaches are reasonable, or several modules are affected |
   | Split: a red line and a code step line per part | two or more parts can be tested separately. One review and one code commit cover all parts |

   Check that no listed file has uncommitted changes ([rules §Files](../_shared/run-rules.md#files)).
   Save the record before any other file changes, tick this step, print the record and go on.
   **Never ask for approval of the record**; the developer can stop the run at any time.
2. **Red.** Dispatch [`test-author`](../../agents/test-author.md) with the record as its task file
   ([rules §Agents](../_shared/run-rules.md#agents)). The first run must be a GOOD red; quote the
   failing line.
   **No useful failing test:** only when nothing but text, configuration values or metadata changes. Do
   not start `test-author`. Write a named check and why a test would prove nothing into *How to verify*,
   and show that it does **not** hold yet. It already holds → the check is wrong: fix it or stop;
   but with the change already in place, prove it against `base` ([rules §Re-run](../_shared/run-rules.md#re-run)).
3. **Code.** Dispatch [`implementer`](../../agents/implementer.md) with the red handover. Then run the
   checks: unit, lint, vet, and integration when available. All must be clean, and a named check must
   now hold. Record each result.
4. **Review. Never skipped, whatever the size or the text of the task.** Dispatch
   [`reviewer`](../../agents/reviewer.md) with clean context over the whole change. Hash before and after:
   a verdict on content that changed meanwhile does not count. Clean → tick with `PASS`. Findings →
   [rules §Findings](../_shared/run-rules.md#findings): fix, check again, new reviewer, at most three
   reviews before the developer decides. No sub-agents on this host → stop here, by
   [rules §Hosts without sub-agents](../_shared/run-rules.md#hosts-without-sub-agents).
5. **Verify.** For **every** criterion exercise the change for real and record what was observed: run the
   program, call the endpoint, or read the value where it is used. A passing test alone does not count.
   A named check counts when it reads the value where it is used. Run only what exercises this project's
   own code. What cannot run here is recorded as `not verified here: <reason>`. A failed verification
   becomes an open finding of the last review round: fix it and review again.
6. **Ship.** See below.

**Exit, at any step.** When the change turns out to need new user-facing behaviour, a schema change or a
public contract change, stop by [rules §Exit](../_shared/run-rules.md#exit). Any other early end
follows [rules §Stops](../_shared/run-rules.md#stops).

## What is shared with `implement`

The red and code steps use the RED, GREEN, REFACTOR and GATE sections of
[`tdd-loop.md`](../implement/references/tdd-loop.md), the commands from
[`command-detection.md`](../implement/references/command-detection.md) and the ladder in
[`escalation.md`](../implement/references/escalation.md). These parts of them do **not** apply here:

- **SELECT, COMMIT and the Status protocol.** No `tasks.json`, `tracker.md` or commit after the gate.
- **`spec.md`, the task file, the test plan and design documents.** The record is the source of truth.
- **`stop_on_red` and roll back to the last green commit.** When the ladder is used up, undo only this
  run's production changes in listed files, keep the test, and stop with the failing line.
- **Stopping on a missing unit runner**, when every criterion has a named check.

## Ship

Clean checks, passed review and recorded verification = this skill's **structural self-check**
([`self-check.md`](../_shared/self-check.md)). One is missing, or a hash differs from the verify tick
([rules §Hashes](../_shared/run-rules.md#hashes)) → no commit.

1. **Branch** per `branch_strategy`: `feature` on the default branch → create and switch to a branch named
   by the repo's convention; otherwise stay.
2. **Commits**, in this order, with the commands and guards of
   [`write-and-commit.md`](../_shared/write-and-commit.md); skip one that has nothing to commit:
   1. **code**: exactly the listed files ([rules §Files](../_shared/run-rules.md#files)), in one commit.
      Message in the repo's style, with `SDD-Task: <short-name>` and one `SDD-AC: AC-NN` per criterion.
      All trailers, one the host adds included, are the last paragraph, with no blank line between them;
   2. **changelog**: only if the project already keeps one. It has other uncommitted changes → print the
      entry instead;
   3. **record**: tick ship with the SHAs, set `state: done`, commit as `task: <short-name> record`.
3. **Bound run:** [record per `work.md`](../_shared/work.md#record-step): one `task · finished` record,
   the status rewrite and the trailing commit. `task` is the
   [terminal stage](../_shared/work.md#terminal-and-pause) of its flow, so the work is `finished` and the
   pointer is emptied.
4. **Handoff:** emit the **stage-handoff block** per [`handoff.md`](../_shared/handoff.md), terminal
   variant. *What I did*: commits, review rounds, dismissed or deferred findings, everything not
   verified here. *Review*: the changed files and the record. *Run next*: the PR command for the repo's
   forge. **Never push, open the PR or merge**, and never change `spec-docs/roadmap.md`. Every command
   printed in a run uses the host's form ([`tool-adapters.md`](../_shared/tool-adapters.md)).

**`auto_commit: off`, or no git repository:** the run still finishes. Tick ship with that reason, set
`state: done`, do point 3 without its commit, and print the ready-to-run commands **before** the PR
command: the new branch when point 1 needs one, then the commits, trailing one included. Without git
print only the reason.
**A failing hook, or a merge, rebase or cherry-pick in progress:** ship is unticked and `state` is `open`
(set them back if needed), even if the code commit landed. Show the output and stop. But when only the
trailing commit of a bound run is left, the work is already logged as finished: the record stays `done`,
and the run prints that commit command.

## Definition of Done

- Every criterion has a test that failed first, or a named check that did not hold before and holds now.
- A reviewer that wrote none of the change passed exactly the content that was committed.
- Every criterion was observed for real, or is named as not verified here.
- The record is `done` with every step ticked. Bound run: the work is recorded as `finished`. Standalone run: `spec-docs/work/` is untouched.

## Example

> `/sdd-one:task show the order total with two decimals in the CSV export` → saves and prints
> `spec-docs/tasks/csv-total-decimals.md`. Red: `got "12.5", want "12.50"`. Code: clean. Review: `PASS`,
> round 1. Verify: exports a real order, reads `12.50`. Ship: code commit, record commit, PR command.
