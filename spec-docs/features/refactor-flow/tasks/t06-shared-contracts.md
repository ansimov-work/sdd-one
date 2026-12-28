---
id: T6
title: "Name refactor in the work, handoff and commit contracts"
layer: "wiring"
deps: ["T2"]
blocks: ["T8"]
acs: ["AC-12", "AC-13", "AC-17", "AC-21"]
files_hint: ["skills/_shared/work.md", "skills/_shared/handoff.md", "skills/_shared/write-and-commit.md", "skills/_shared/self-check.md", "skills/_shared/tool-adapters.md", "skills/_shared/agent-roster.md", "skills/_shared/settings-file.md"]
owner: "ansimov-work"
estimate: "M"
context_budget: "M"
status: "todo"
step: ""
---

# T6 — Name refactor in the work, handoff and commit contracts

## Place in the sequence

- **Blocked by:** T2 — Run the task and bug evals on the changed run rules · **Blocks:** T8 — Write the refactor skill and make its flow available.
- **Wave:** 3, in parallel with T3 and T7.
- **Lane:** own lane.

## Why (user story)

> As a developer, I want:
>
> - **US-04:** a stopped run to continue where it stopped, so that no proof is lost and nothing changed goes unreviewed;
> - **US-05:** the run to stop when the change needs a design decision or is too large, so that I am not left with half a restructuring;
>
> As a plugin maintainer, I want:
>
> - **US-08:** `refactor` to use the shared run rules, so that three short flows cannot drift apart.
>
> — `spec.md §4, US-04, US-05, US-08, verbatim` · full text: [spec.md](../spec.md)

This task gives the new flow its place in the contracts that every flow shares, without changing them for the others.

## Inlined context

> | File | Change |
> |---|---|
> | `skills/_shared/work.md` | entry check for `refactor`: empty argument or the short name of the work; refactor records are named where task and bug records are |
> | `skills/_shared/handoff.md` | terminal and stopped variants for `refactor`; `split` and a late split list the smaller refactors with their commands |
> | `skills/_shared/write-and-commit.md`, `self-check.md`, `tool-adapters.md`, `agent-roster.md`, `settings-file.md` | `refactor` is named beside `task` and `fix`; the commit through a temporary index is allowed for the two cases in §8 |
>
> — `sad.md §5, «Changes outside the skill», abridged` · full text: [sad.md](../sad.md)

> - **Run next** after `refactor.done`: **Done** with the pull request command. Below it, only when there are any:
>   - each remaining refactor in order, as `/sdd-one:refactor <description>`;
>   - each known bug, as `/sdd-one:fix <report>`.
>
> — `contracts/cli.md §5.2, verbatim` · full text: [cli.md](../contracts/cli.md)

> On a bound run, every
> outcome without a finished work also writes `## Stop reason` into the work status, adds no log record and
> leaves the work active
>
> — `contracts/cli.md §4, verbatim` · full text: [cli.md](../contracts/cli.md)

**Fallback:** a slice is not enough, or the repository contradicts it → read the named file in full ([spec.md](../spec.md) · [sad.md](../sad.md) · [cli.md](../contracts/cli.md) · [adr/](../adr/)) and follow it. Do not guess.

## Data delta

No DB changes.

## API contract

> - **No `SDD-AC` and no `SDD-Task`:** a refactor has no acceptance criteria and is not a task.
>
> — `contracts/cli.md §7, verbatim` · full text: [cli.md](../contracts/cli.md)

The entry check follows [cli.md](../contracts/cli.md) §1.2 row 1: `refactor` matches when the argument is empty or the short name of the work.

## Acceptance criteria

### AC-12 — error

> **Given** a refactor that turns out to need a design decision, a public contract change or a data schema change
> **When** the run detects it
> **Then** it stops without a commit, the record says that the work moved to a feature and why, and the developer gets the command that starts it as a feature
>
> — `spec.md §5, AC-12, verbatim` · full text: [spec.md](../spec.md)

### AC-13 — error

> **Given** a description whose restructuring needs more than five parts
> **When** the record step ends
> **Then** no code is changed, and the developer gets an ordered list of smaller refactors, each with a command that can be run as it is
>
> — `spec.md §5, AC-13, verbatim` · full text: [spec.md](../spec.md)

### AC-17 — cross-context

> **Given** a host without sub-agents
> **When** the restructure step is finished
> **Then** the run stops before the review with nothing committed, and tells the developer how to continue in a fresh session, which starts at the review
>
> — `spec.md §5, AC-17, verbatim` · full text: [spec.md](../spec.md)

### AC-21 — error

> **Given** a description or a saved output that contains credential-class text, such as a password
> **When** the run shows, saves or commits the record
> **Then** a removal note stands in its place in the output, the record and every agent prompt, and the developer is told that text was removed
>
> — `spec.md §5, AC-21, verbatim` · full text: [spec.md](../spec.md)

## Checklist

- [ ] Entry check, records as data, masking and the stopped stage name `refactor` and the refactor record — `skills/_shared/work.md`.
- [ ] Terminal and stopped variants, the table row, and the lists after `split` and after a late split — `skills/_shared/handoff.md`.
- [ ] Commit only after review and verification, trailer `SDD-Refactor` without `SDD-AC`, the temporary index for its two cases, `branch_strategy` — `skills/_shared/write-and-commit.md`.
- [ ] Name `refactor` where `task` and `fix` stand together — `self-check.md`, `tool-adapters.md`, `agent-roster.md`, `settings-file.md`.
- [ ] Do not touch `flows.md`: the validator accepts it only together with the skill (T8).
- [ ] Link `refactor-rules.md` only as a file: its section headings come with T4 and T5.

## Edge cases

| Case | Behaviour |
|---|---|
| a work of type refactor whose plan names the feature flow | the entry check reads `flow`, not `type`: its stages bind as before (AC-19) |
| a bound run ends as `split` | the work stays active with a stop reason; the smaller refactors run standalone |
| a sentence that names only `task` and `fix` is right as it is | it stays; note it in the evidence |

## Definition of Done

- [ ] a search for `task` next to `fix` in the seven files is in the evidence, each hit changed or explained
- [ ] `python3 scripts/validate_plugin.py` passes
