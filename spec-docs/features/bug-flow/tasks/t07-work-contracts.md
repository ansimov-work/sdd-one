---
id: T7
title: "Make fix the only stage of the bug flow in flows.md, work.md and start"
layer: "wiring"
deps: ["T2"]
blocks: ["T5"]
acs: ["AC-01", "AC-15b"]
files_hint: ["skills/_shared/flows.md", "skills/_shared/work.md", "skills/start/SKILL.md", "skills/start/templates/work-plan.md", "assets/flows.svg", "evals/interactive/start.md"]
owner: "ansimov-work"
estimate: "M"
context_budget: "M"
status: "done"
step: "COMMIT"
---

# T7 — Make fix the only stage of the bug flow in flows.md, work.md and start

## Place in the sequence

- **Blocked by:** T2 — Run the task evals on the moved run rules · **Blocks:** T5 — Add the rules for bug works that started before the new flow.
- **Wave:** 3, in parallel with T3, T6 and T8.
- **Lane:** own lane. `flows.md` and `flows.svg` must change in the same commit, because the validator compares them.

## Why (user story)

> As a developer, I want:
>
> - **US-01:** a reported bug reproduced, diagnosed, fixed, reviewed and committed in one session, so that one command is enough;
>
> — `spec.md §4, US-01, verbatim` · full text: [spec.md](../spec.md)

This task makes one command enough: `fix` starts and finishes the work.

## Inlined context

> The `bug` flow has one stage, `fix`, which is first and terminal, and one phase, "Fix: fix". `start` writes this into new plans.
>
> — `spec.md §4.1 R9, verbatim` · full text: [spec.md](../spec.md)

> A finished run adds one log record, `finished`, and closes the work. A stopped run writes no log record; it adds a stop reason to the work status and the work stays active. **Feature change.** stays as it is.
>
> — `spec.md §4.1 R9, verbatim` · full text: [spec.md](../spec.md)

> The rules in `work.md`, `flows.md` and `handoff.md` that tie `review` to a bug work, and the wide-fix recommendation, are removed.
>
> — `spec.md §4.1 R9, verbatim` · full text: [spec.md](../spec.md)

> A plan that still names a review phase stays valid.
>
> — `spec.md §4.1 R9, verbatim` · full text: [spec.md](../spec.md)

> | File | Change |
> |---|---|
> | `skills/_shared/work.md` | entry check for `fix`: empty argument, the work's short name or a feature slug; a bug report is a standalone run. The `review` rules for a bug work go. An open review from the old rules is closed by the `PASS` in the bug record |
> | `skills/start/SKILL.md` | a name is also taken when a bug record uses it; new bug plans have one phase |
>
> — `sad.md §5, «Changes outside the two skills», abridged` · full text: [sad.md](../sad.md)

> **Hard rule:** The `review`, `ship` and `implement` skills stay as they are (spec §3).
>
> — `sad.md §2, Conventions, verbatim` · full text: [sad.md](../sad.md)

**Fallback:** a slice is not enough, or the repository contradicts it → read the named file in full ([spec.md](../spec.md) · [sad.md](../sad.md) · [cli.md](../contracts/cli.md) · [adr/](../adr/)) and follow it. Do not guess.

## Data delta

No DB changes.

## API contract

> | Run | Log record | Work |
> |---|---|---|
> | bound, `fix.done` or `fix.not_a_bug` | one `fix · finished`, without **Next step.** | finished, pointer emptied |
> | bound, any other outcome | none | stays active |
> | bound, work started under the old rules | one `fix · repeat` | finished; an open review counts as closed |
> | standalone | none | not touched |
>
> — `contracts/cli.md §6, verbatim` · full text: [cli.md](../contracts/cli.md)

## Acceptance criteria

### AC-01 — happy path

> **Given** an active bug work with a linked feature whose criterion the product violates
> **When** the developer runs its first command, and the review passes
> **Then** the bug record has all seven steps ticked with evidence, the code commit comes after the review and the repeated reproduction, the work log gains exactly one finished record, the work is finished and no separate review is suggested
>
> — `spec.md §5, AC-01, verbatim` · full text: [spec.md](../spec.md)

### AC-15b — domain invariant

> **Given** an active bug work from the earlier rules whose last review asked for changes
> **When** the developer runs the fix command and the new review passes
> **Then** the earlier findings appear in the bug record as settled, the open review counts as closed, and the work is finished
>
> — `spec.md §5, AC-15b, verbatim` · full text: [spec.md](../spec.md)

## Checklist

- [x] Red: change the stage line of the `bug` flow; the diagram check fails — `skills/_shared/flows.md`.
- [x] Finish `flows.md`: one phase, `fix` first and terminal, no loop-back, `review` only under `feature` in the index.
- [x] Remove the `review` box, its arrows and its label from the bug lane, and change the `<desc>` text — `assets/flows.svg`.
- [x] Entry check: `fix` matches an empty argument, the work's short name or a feature slug. Remove the two cases for `review` in a bug work and «fix matches whatever slug it starts from» — `skills/_shared/work.md`.
- [x] Terminal and pause: remove the bug paragraphs, keep «Open review» for the feature flow, and add that a `PASS` in the bug record closes an open review of a bug work. Add `fix` to the stopped stage and say «bug record» where a new record is meant — same file.
- [x] Add `spec-docs/bugs/<short-name>.md` to the names that are taken — `skills/start/SKILL.md`. Check the template and the bug rows of the operator script for a second phase — `skills/start/templates/work-plan.md`, `evals/interactive/start.md`.

## Edge cases

| Case | Behaviour |
|---|---|
| an active bug work whose plan names the phase «Review» | the plan stays valid and is not rewritten; its phases are text, the flow decides |
| `/sdd-one:review <slug>` is run while a bug work is active | direct use, no output about the work, nothing recorded |
| `fix` gets a slug other than `linked_feature` in a bug work | still bound; the slug is only the first candidate in triage |
| the last log record of an old work names `review` as its next step | `fix` still binds and records `repeat` |

## Definition of Done

- [x] the diagram check failed after the first step and passes at the end
- [x] `awk '/^### .bug. flow/{p=1;next} /^### /{p=0} p' skills/_shared/flows.md | grep -c review` prints 0
- [x] `python3 scripts/validate_plugin.py` passes; the changed SVG was looked at once as an image
- [x] no file under `skills/review/`, `skills/ship/` or `skills/implement/` changed
- [x] every hard rule quoted above still holds

## Evidence

- **Red:** with only the stage line changed, the validator failed: `assets/flows.svg «bug» differs: flows.md has [('fix', False)], the diagram has [('fix', False), ('review', True)]`. Now it passes (510 checks).
- **`grep -c review`** on the `bug` flow of `flows.md` prints 0. Every link and anchor of `flows.md` and `work.md` resolves.
- **Diagram:** rendered and looked at once as an image.
- **Untouched:** no file under `skills/review/`, `skills/ship/` or `skills/implement/` changed. `skills/start/templates/work-plan.md` and `evals/interactive/start.md` name no second phase, so they needed no change.
- **Walk-through:**

| Criterion | Produced by |
|---|---|
| AC-01 | `flows.md` `bug` flow: `fix` is first and terminal; `work.md` «Bug work»: its record finishes the work and no separate review follows |
| AC-15b | `work.md` «Bug work»: the `PASS` in the bug record closes an open review from earlier rules; «Which records»: a stage that finished before records `repeat` |

- **Settled here:** the result `not-a-bug` also closes an open review, because `contracts/cli.md` §6 finishes the work for it.
- **Also changed:** the bug lane of the diagram shows the seven steps inside `fix`, like the task lane, and its legend names `spec-docs/bugs/`.
