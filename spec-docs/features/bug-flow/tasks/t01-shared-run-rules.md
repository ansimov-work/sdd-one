---
id: T1
title: "Move the run rules shared by fix and task to skills/_shared/run-rules.md"
layer: "domain"
deps: []
blocks: ["T2"]
acs: ["AC-16"]
files_hint: ["skills/_shared/run-rules.md", "skills/task/SKILL.md", "skills/task/references/", "skills/_shared/tool-adapters.md", "scripts/validate_plugin.py"]
owner: "ansimov-work"
estimate: "M"
context_budget: "M"
status: "done"
step: "COMMIT"
---

# T1 — Move the run rules shared by fix and task to skills/_shared/run-rules.md

## Place in the sequence

- **Blocked by:** nothing · **Blocks:** T2 — Run the task evals on the moved run rules.
- **Wave:** 1, because every other task builds on the moved text.
- **Lane:** `scripts/validate_plugin.py` and `skills/_shared/run-rules.md` with T3, `tool-adapters.md` with T8; both run later.

## Why (user story)

> As a plugin maintainer, I want:
>
> - **US-07:** the rules that `fix` and `task` have in common to exist once, so that the two flows cannot drift apart.
>
> — `spec.md §4, US-07, verbatim` · full text: [spec.md](../spec.md)

This task makes the one place. It changes where the rules stand, not what they mean.

## Inlined context

> `skills/_shared/run-rules.md` holds the common rules and names what a skill must supply: the record paths, the step names, the hash lines, the exit list, what a failed verification does, and additions to the reviewer prompt. The differences go to `skills/task/references/task-rules.md` and `skills/fix/references/bug-rules.md`, and `skills/task/references/run-rules.md` is removed.
>
> — `adr/0001-move-the-run-rules-to-a-shared-contract.md §Decision outcome, verbatim` · full text: [ADR-0001](../adr/0001-move-the-run-rules-to-a-shared-contract.md)

> The rules on names, masking, files, hashes, re-runs, agents, findings, run modes and stops move from `task` to `skills/_shared/run-rules.md`.
>
> — `sad.md §4, choice 1, verbatim` · full text: [sad.md](../sad.md)

> The hash command in the shared rules takes the sections to hash from the skill:
> `task` keeps one line, `record`, over Goal, Criteria and How to verify. Its hashes stay the same.
>
> — `adr/0002-give-the-bug-record-its-own-template.md §Decision outcome, abridged` · full text: [ADR-0002](../adr/0002-give-the-bug-record-its-own-template.md)

> | Point | `task` |
> |---|---|
> | Record, bound · standalone | `task.md` · `spec-docs/tasks/<short-name>.md` |
> | Which record a run uses | its current table |
> | Steps | record, red, build, review, verify, ship |
> | Any other changed listed file unticks | build and everything after it |
> | A failed verification | becomes a finding for `implementer` |
> | Exit to the feature flow | new user-facing behaviour, schema or public contract change |
>
> — `sad.md §5, «What the shared rules leave to each skill», task column, abridged` · full text: [sad.md](../sad.md)

> **Hard rule:** move the text first without changing its meaning, run the `task-*` evals, and only then change `fix`
>
> — `sad.md §11, first risk, verbatim` · full text: [sad.md](../sad.md)

**Fallback:** a slice is not enough, or the repository contradicts it → read the named file in full ([spec.md](../spec.md) · [sad.md](../sad.md) · [cli.md](../contracts/cli.md) · [adr/](../adr/)) and follow it. Do not guess.

## Data delta

No DB changes.

## API contract

The validator fails when a rule is written twice:

> The plugin validator fails when a heading of the shared run rules also exists in a skill's own rules
>
> — `contracts/cli.md §8.3, verbatim` · full text: [cli.md](../contracts/cli.md)

## Acceptance criteria

### AC-16 — happy path

> **Given** the released plugin
> **When** the plugin maintainer looks for the rules on names, masking, content hashes, re-runs, findings and stops
> **Then** each of them is written once and used by both `fix` and `task`
>
> — `spec.md §5, AC-16, verbatim` · full text: [spec.md](../spec.md)

## Checklist

- [x] Red: add the heading check with a self-test that plants a repeated heading in a temporary folder, as `old_root_self_test()` does — `scripts/validate_plugin.py`. It fails while the shared file is missing.
- [x] Before moving, run the current hash command on a sample task record and keep the output for the comparison.
- [x] Create the shared file with the sections every short flow needs: name of a new record, masking, files, hashes, re-run, red when code already exists, agents, findings, hosts without sub-agents, run modes, stops, how an exit is recorded. Start it with the list of what a skill supplies — `skills/_shared/run-rules.md`.
- [x] Replace the fixed words of `task` (step names, record path, `/sdd-one:task`) with «the skill's …», and let the hash command take the names and sections of the hash lines from the skill — same file.
- [x] Move what only `task` needs to the delta: which record, the `record` hash line, which step a difference unticks, splits, a failed verification, the exit list. Use headings that do not exist in the shared file — `skills/task/references/task-rules.md`.
- [x] Delete `skills/task/references/run-rules.md` and point every link at the right one of the two files — `skills/task/SKILL.md`, `skills/_shared/tool-adapters.md`.
- [x] Read the old text next to the two new files, rule by rule: nothing is lost, nothing is written twice.

## Edge cases

| Case | Behaviour |
|---|---|
| a rule is partly shared and partly for `task` (re-run table, findings, exit) | the common part stands in the shared file and names the point the skill fills; the delta holds only that point |
| a task record that was open before this change | its stored `record` hash still matches, so no step is unticked |
| `skills/fix/references/bug-rules.md` does not exist yet | the check covers the delta files that exist and does not fail on a missing one |

## Definition of Done

- [x] the self-test reports the planted heading; the validator passes on the repository
- [x] `grep -rn 'references/run-rules.md' skills agents` finds nothing
- [x] the hash command gives the same output before and after for the same sample record
- [x] no rule changed its meaning (rule-by-rule comparison noted in the task's evidence)
- [x] every hard rule quoted above still holds

## Evidence

- **Red:** `FAIL missing skills/_shared/run-rules.md`, with the self-test for a planted heading already passing. **Green:** validator passes, 508 checks.
- **Hash command:** for `task` it is the same text as before, and gives the same output on a sample record with a plain path, a path with a space and an absent path.
- **Rule-by-rule comparison:** every sentence of the old file stands in exactly one of the two new files. Reworded only where `task` words became points the skill supplies: record and input name, command, build step, hash line, agent brief, exit list.
- **Moved to `task-rules.md`:** which record, the list above a new record, the `record` hash line, the four rules on splits, a failed verification, the exit list.
