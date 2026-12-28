---
id: T1
title: "Add own re-run rows and the late check to the shared run rules"
layer: "domain"
deps: []
blocks: ["T2"]
acs: ["AC-20"]
files_hint: ["skills/_shared/run-rules.md", "skills/task/references/task-rules.md", "skills/fix/references/bug-rules.md", "scripts/validate_plugin.py"]
owner: "ansimov-work"
estimate: "S"
context_budget: "M"
status: "done"
step: "COMMIT"
---

# T1 — Add own re-run rows and the late check to the shared run rules

## Place in the sequence

- **Blocked by:** nothing · **Blocks:** T2 — Run the task and bug evals on the changed run rules.
- **Wave:** 1, because every rule of `refactor` builds on the changed file.
- **Lane:** `scripts/validate_plugin.py` with T3 and T11, which run later.

## Why (user story)

> As a plugin maintainer, I want:
>
> - **US-08:** `refactor` to use the shared run rules, so that three short flows cannot drift apart.
>
> — `spec.md §4, US-08, verbatim` · full text: [spec.md](../spec.md)

This task opens the shared rules for a third user and leaves the runs of `task` and `fix` as they are.

## Inlined context

> | New point | `task` and `fix` | `refactor` |
> |---|---|---|
> | Own re-run rows, read after the row of the hash lines | none | a behaviour check that differs from its content at pin, apart from listed reference edits, unticks pin and everything after it |
> | Late check: what a check added when the code exists must show on `base` | it fails there | a goal check fails there; a behaviour check passes there and is then proved |
>
> The values of `task` and `fix` are the rules they follow today, so their runs do not change.
>
> — `adr/0002-let-each-skill-supply-re-run-rows-and-the-late-check-rule.md §Decision outcome, verbatim` · full text: [ADR-0002](../adr/0002-let-each-skill-supply-re-run-rows-and-the-late-check-rule.md)

**Hard rule:**

> | Risk / debt | Severity | Mitigation | Owner |
> |---|---|---|---|
> | The change of the shared rules breaks `task` or `fix` | Medium | change the shared file first, fill in today's behaviour, run the `task-*` and `bug-*` evals, and only then build `refactor` | plugin maintainer |
>
> — `sad.md §11, first risk, abridged` · full text: [sad.md](../sad.md)

> A name used there is taken for `task`, `fix` and `start` too.
>
> — `spec.md §4.1 R7, verbatim` · full text: [spec.md](../spec.md)

**Fallback:** a slice is not enough, or the repository contradicts it → read the named file in full ([spec.md](../spec.md) · [sad.md](../sad.md) · [cli.md](../contracts/cli.md) · [adr/](../adr/)) and follow it. Do not guess.

## Data delta

No DB changes.

## API contract

The validator learns one of the checks of the contract:

> when a
> skill does not fill in every point of the shared table
>
> — `contracts/cli.md §8.3, verbatim` · full text: [cli.md](../contracts/cli.md)

## Acceptance criteria

### AC-20 — happy path

> **Given** the released plugin
> **When** the plugin maintainer looks for the rules on names, masking, content hashes, re-runs, findings and stops
> **Then** each of them is written once and used by `refactor`, `task` and `fix`, and the latter two behave as before
>
> — `spec.md §5, AC-20, verbatim` · full text: [spec.md](../spec.md)

## Checklist

- [x] Red: add a check that every point of the table under «What the skill supplies» is a row of the table in each skill's own rules file, with a self-test that plants a missing row — `scripts/validate_plugin.py`. Add the two points to the shared table first, so that the check fails for `task` and `fix`.
- [x] Describe the two points in the table, add one row to the re-run table directly after the row for the hash lines, and let «Red when code already exists» ask the skill's late check instead of always demanding a failure — `skills/_shared/run-rules.md`.
- [x] Name `spec-docs/refactors/<short-name>.md` in the check for a free name — same file.
- [x] Fill in the two points with today's behaviour: no own rows; a late check fails on `base` — `skills/task/references/task-rules.md`, `skills/fix/references/bug-rules.md`.
- [x] Read the old and the new shared text next to each other and note in the evidence that no rule of `task` or `fix` changed.

## Edge cases

| Case | Behaviour |
|---|---|
| a skill has no own re-run rows | the point says `none`, and the next row of the shared table decides |
| an open task or bug record from before this change | its hashes still match, because the hash command is unchanged |
| a changed test in `task` whose build was never ticked | repeats that red, as today |

## Definition of Done

- [x] the new check failed before the two skills filled in the points and passes now; its self-test reports the planted gap
- [x] the hash command in `run-rules.md` is unchanged
- [x] every hard rule quoted above still holds
