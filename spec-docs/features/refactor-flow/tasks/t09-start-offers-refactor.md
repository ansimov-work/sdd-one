---
id: T9
title: "Let start offer the refactor flow"
layer: "wiring"
deps: ["T8"]
blocks: ["T13"]
acs: ["AC-18", "AC-19"]
files_hint: ["skills/start/SKILL.md", "skills/start/references/classify.md", "skills/start/templates/work-plan.md", "evals/interactive/start.md", "evals/scenarios/start-classify/"]
owner: "ansimov-work"
estimate: "S"
context_budget: "S"
status: "todo"
step: ""
---

# T9 — Let start offer the refactor flow

## Place in the sequence

- **Blocked by:** T8 — Write the refactor skill and make its flow available · **Blocks:** T13 — Run the refactor evals and the regression evals.
- **Wave:** 7, in parallel with T10.
- **Lane:** own lane.

## Why (user story)

> As a developer, I want:
>
> - **US-07:** `start` to offer the refactor flow for a refactor, so that I no longer get the feature flow for it.
>
> — `spec.md §4, US-07, verbatim` · full text: [spec.md](../spec.md)

This task removes the detour through the feature flow for new refactors and leaves works planned earlier alone.

## Inlined context

> | File | Change |
> |---|---|
> | `skills/start/SKILL.md` | `refactor` leaves the nearest-flow question and is started by its command; a name used by a refactor record is taken |
>
> — `sad.md §5, «Changes outside the skill», abridged` · full text: [sad.md](../sad.md)

> `start` shows the type as available and gives the first command `/sdd-one:refactor`. It asks the question about
> the nearest flow for `spike` only. When it cannot save a plan, it prints `/sdd-one:refactor <description>`.
>
> — `contracts/cli.md §6, verbatim` · full text: [cli.md](../contracts/cli.md)

> - **Works started before this release** with the type refactor follow the feature flow of their plan to the end. Their plan is not rewritten.
>
> — `spec.md §4.1 R9, verbatim` · full text: [spec.md](../spec.md)

**Fallback:** a slice is not enough, or the repository contradicts it → read the named file in full ([spec.md](../spec.md) · [sad.md](../sad.md) · [cli.md](../contracts/cli.md) · [adr/](../adr/)) and follow it. Do not guess.

## Data delta

No DB changes.

## API contract

First command: `/sdd-one:refactor <short-name>`, as for `task`. A bare `/sdd-one:refactor` also works while the work is active ([cli.md](../contracts/cli.md) §1.2 row 1).

## Acceptance criteria

### AC-18 — happy path

> **Given** a developer who describes a restructuring to `start`
> **When** the plan is approved
> **Then** the plan names the refactor flow and its one command, and no question about a nearest flow was asked
>
> — `spec.md §5, AC-18, verbatim` · full text: [spec.md](../spec.md)

### AC-19 — cross-context

> **Given** an active work of type refactor that was planned before this release and follows the feature flow
> **When** the developer continues it
> **Then** it goes on in the feature flow, and its plan is unchanged
>
> — `spec.md §5, AC-19, verbatim` · full text: [spec.md](../spec.md)

## Checklist

- [ ] Ask `Q-NEAREST` for `spike` only: step 5, its table and the anti-pattern at the end — `skills/start/SKILL.md`.
- [ ] Names in `spec-docs/refactors/` are taken — same file.
- [ ] Check the refused-write and headless texts and the plan template for wording that knows only `task` and `bug` — same file and `work-plan.md`.
- [ ] Row D: refactor gets its own flow without a nearest-flow question. Row E is about spike. Row A: only type 7 is marked. Add a row for AC-19 with a plan of type refactor and flow feature — `evals/interactive/start.md`.
- [ ] Items 8 and 9 of the rubric and the prompt item behind 29: only spike is unavailable — `evals/scenarios/start-classify/`.
- [ ] Read the pairs with refactor and correct a sentence only when it names the old flow — `classify.md`.

## Edge cases

| Case | Behaviour |
|---|---|
| the description wants new behaviour as well | classified as feature, as today |
| an active work with `type: refactor` and `flow: feature` | `flow` decides; nothing in `start` rewrites it |
| an approved name exists as a standalone refactor record | `start` proposes another |

## Definition of Done

- [ ] no text of `start` says that refactor is unavailable
- [ ] the changed expectations are listed in the evidence, so that T13 does not count them as regressions
- [ ] `python3 scripts/validate_plugin.py` passes
