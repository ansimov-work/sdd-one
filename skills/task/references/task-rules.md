# Task rules — what differs from the shared run rules

> The detail behind [`../SKILL.md`](../SKILL.md), read together with the
> [shared run rules](../../_shared/run-rules.md). The record is the file made from
> [`../templates/task.md`](../templates/task.md).

## What task supplies

| Point | Value |
|---|---|
| Record and input | a **task record**; bound `spec-docs/work/<NNN>__<short-name>/task.md`, standalone `spec-docs/tasks/<short-name>.md`; the input is the **description** |
| Command | `/sdd-one:task <short-name>` · `/sdd-one:task <description>` |
| Steps | record, red, code, review, verify, ship; the code step is **code** |
| Hash lines | one, `record`, see below |
| Own re-run rows | none |
| Late check | it fails there, because the change is missing: quote the failing line of the test, or the value the named check finds |
| Agent brief | `title` = goal, `acs` = the `AC-NN` ids, `dod` = the criteria hold and the checks pass; nothing is added to the reviewer prompt |
| Failed verification | it is added to the last review round as a finding |
| Exit list | **new user-facing behaviour, a schema change or a public contract change** |

**Hash line `record`.** In the hash command `<line>` is `record` and `<sections>` is
`Goal|Criteria|How to verify`. A difference in it unticks every **red** and everything after it, so the new
hashes go on the record line.

In planning-only mode the draft record may need the explore and clarify steps.

## Which record

Run the [entry check](../../_shared/work.md#entry-check) first: `task` matches the active work when
its flow is `task` and the argument is empty or equals the work's short name. Then take the **first**
row that matches:

| # | Situation | Do |
|---|---|---|
| 1 | the active work follows the `task` flow, and the argument is empty or its short name | entry check passed → **bound**: `spec-docs/work/<NNN>__<short-name>/task.md`. Validity failed → print the entry note, leave its record alone, ask for a description |
| 2 | the argument is the name of a standalone record | continue it |
| 3 | the argument is the short name of a task work that is not active | say it continues once `spec-docs/work/work_in_progress` names it (or that it is finished); stop |
| 4 | no argument | one `open` standalone record → name it and continue. Several → list name, goal and next step of each and ask which. None → ask for a description |
| 5 | a single word, or words joined only by hyphens, that names nothing above | say so, list the open standalone records, stop. Never build from it: it may be a mistyped name |
| 6 | anything else | a description → a **new standalone record**, `spec-docs/tasks/<short-name>.md` |

An existing record's `state` decides what continuing means:

- `open` → [Re-run](../../_shared/run-rules.md#re-run).
- `done` → say so and stop. Exception: the record is bound and its work log has no `task` record yet →
  only the [record step](../../_shared/work.md#record-step) is left; do it.
- `moved-to-feature` → print the [exit](../../_shared/run-rules.md#exit) handoff again and stop.

**Above a new record** print the active task work and every open standalone record, each with
`/sdd-one:task <its short name>`.

## Old step name

Up to version 0.4.0 the code step was called `build`, or `build 1 (<part>)` in a split record. In an existing
record such a line **is** the code step, and every rule about the code step applies to it. Keep its name, tick
or untick it in place, and add no `code` line next to it. The name alone is never a difference and never a
reason to untick a step.

## Split tasks

A split record has one red and one code step per part. For the shared rules this means:

- Never-used paths are removed from the file list before the **last** code step is ticked.
- `test-author` and `implementer` get only the part's criteria and files.
- A changed test repeats the red of its own part. Any other difference unticks **every** code step.
- A fix for a finding in one part unticks that part's code step and every later one.
