# Refactor rules — what differs from the shared run rules

> Read together with the [shared run rules](../../_shared/run-rules.md). The record is the file made from
> [`../templates/refactor.md`](../templates/refactor.md).

## What refactor supplies

| Point | Value |
|---|---|
| Record and input | a **refactor record**; bound `spec-docs/work/<NNN>__<short-name>/refactor.md`, standalone `spec-docs/refactors/<short-name>.md`; the input is the **description** |
| Command | `/sdd-one:refactor <short-name>` · `/sdd-one:refactor <description>` |
| Steps | record, pin, restructure (one line per part), review, verify, ship; the build step is **restructure** |
| Hash lines | one, `record`, see below |
| Own re-run rows | one, [a changed check](#a-changed-check) |
| Late check | a **goal check** fails there, because the new structure is missing: quote what shows it. A **behaviour check** passes there, with its old references, and is then proved: it must fail on deliberately broken code because of the wrong result |
| Agent brief | `title` = goal, `acs` = the `BC-NN` and `GC-NN` ids, `dod` = the goal checks hold, and the behaviour checks and the gate pass; for the reviewer also [the points below](#what-the-reviewer-also-gets) |
| Failed verification | it is added to the last review round as a finding |
| Exit list | **a design decision, a public contract change or a data schema change** |

**Hash line `record`.** In the hash command `<line>` is `record` and `<sections>` is
`Goal|Behaviour checks|Parts|Not pinned`. A difference in it unticks **pin** and everything after it, so the
new hashes go on the record line.

Four changes that the run makes itself store new hashes at once and untick nothing:

- what pin adds to the behaviour checks, such as a known-bug mark;
- a goal narrowed to the parts that are done;
- a late check;
- a listed reference edit in the command of a check. That check is then proved again on the new code.

### A changed check

A listed file of kind `check` differs from its content at pin, or at the proof of a late check, and not only
in edits listed under Reference edits → untick **pin** and everything after it.

The evidence of pin is **kept**. When pin runs again, a check whose content still has the object id saved with
its proof keeps that proof. The others are proved again.

### What the reviewer also gets

- The lines under Reference edits, with the first version of each edited check: the object id under Saved
  content for a new check, the version at `base` for one that existed before.
- The behaviours under Not pinned, each with its reason.
- «Answer each question, with a finding for every bad answer: 1. Can anyone notice a difference, also in a
  behaviour that has no check? 2. Would the checks notice a change, and is every edit to an existing check
  only a reference? 3. Is the target structure there completely, with nothing left half moved?»
