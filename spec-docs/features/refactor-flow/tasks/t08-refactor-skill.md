---
id: T8
title: "Write the refactor skill and make its flow available"
layer: "app"
deps: ["T5", "T6", "T7"]
blocks: ["T9", "T10"]
acs: ["AC-01", "AC-12", "AC-13", "AC-15", "AC-17", "AC-21"]
files_hint: ["skills/refactor/SKILL.md", "skills/refactor/references/refactor-rules.md", "skills/_shared/flows.md", "README.md", "assets/flows.svg", "assets/badges/skills.svg", ".claude-plugin/plugin.json", ".claude-plugin/marketplace.json", ".codex-plugin/plugin.json", ".cursor-plugin/plugin.json", "package.json"]
owner: "ansimov-work"
estimate: "M"
context_budget: "M"
status: "todo"
step: ""
---

# T8 — Write the refactor skill and make its flow available

## Place in the sequence

- **Blocked by:** T5 — Write the rules for parts, continued runs, late split and commits, T6 — Name refactor in the work, handoff and commit contracts, T7 — Teach the three agents to work from a refactor record · **Blocks:** T9 — Let start offer the refactor flow, T10 — Describe the refactor flow in the README, the glossary and the skill diagram.
- **Wave:** 6.
- **Lane:** `README.md` with T10, which runs later.

## Why (user story)

> As a developer, I want:
>
> - **US-01:** a restructuring pinned, done, reviewed and committed in one session, so that one command is enough;
> - **US-05:** the run to stop when the change needs a design decision or is too large, so that I am not left with half a restructuring;
> - **US-07:** `start` to offer the refactor flow for a refactor, so that I no longer get the feature flow for it.
>
> — `spec.md §4, US-01, US-05, US-07, verbatim` · full text: [spec.md](../spec.md)

This task joins the rules into one command. The skill, its flow, its README rows, its diagram and the skill count change together, because the validator accepts them only together.

## Inlined context

> | Step | Finished when the record holds |
> |---|---|
> | Record | the goal, the target structure in a few lines, the behaviours that must stay (R2), the result of the coverage check (R3), the behaviour checks and goal checks, the parts (R5) and the file list |
> | Pin | for each behaviour check, its result on the old code and the proof that it notices a change (R3); for each goal check, the observation that it does not hold yet |
> | Restructure | every part done, with its goal check holding, all behaviour checks passing and the full gate clean after it |
> | Review | `PASS` from a reviewer with clean context (R6) |
> | Verify | the affected program or command used for real on the old and on the new code, with the same result, or `not verified here: <reason>`; every goal check observed |
> | Ship | the commits, or why nothing was committed (R8) |
>
> — `spec.md §4.1 R1, verbatim` · full text: [spec.md](../spec.md)

> **The flow.** `refactor` has one stage, `refactor`, first and terminal, and one phase, "Refactor: refactor".
>
> — `contracts/cli.md §6, verbatim` · full text: [cli.md](../contracts/cli.md)

> The session saves output, makes and restores the deliberate breaks and verifies. `test-author` writes missing checks, `implementer` does each part, and a `reviewer` with clean context judges the whole change.
>
> — `sad.md §4, choice 4, verbatim` · full text: [sad.md](../sad.md)

> - `scripts/validate_plugin.py` runs in CI. A work type marked available must have a skill of its name, a README row and a group in `assets/flows.svg`, and the skill count in the README and the manifests must be right.
>
> — `sad.md §2, verbatim` · full text: [sad.md](../sad.md)

**Fallback:** a slice is not enough, or the repository contradicts it → read the named file in full ([spec.md](../spec.md) · [sad.md](../sad.md) · [cli.md](../contracts/cli.md) · [adr/](../adr/)) and follow it. Do not guess.

## Data delta

No DB changes.

## API contract

The command is `/sdd-one:refactor [argument]`; run modes are [cli.md](../contracts/cli.md) §1.4, questions §2, outcomes §4, output §5. From §2:

> - `Q-DESCRIPTION` and `Q-DETAIL` together are **at most 3 questions**, all before pin. Still unclear after that → the run stops.
> - The run never asks for approval of the record, and never asks whether to review.
>
> — `contracts/cli.md §2, verbatim` · full text: [cli.md](../contracts/cli.md)

## Acceptance criteria

### AC-01 — happy path

> **Given** an active refactor work on code whose tests cover the behaviour
> **When** the developer runs its first command and the review passes
> **Then** the record has all six steps ticked with evidence, every behaviour check held before and after, every goal check did not hold before and holds after, the restructuring is committed after review and verification, and the work is finished
>
> — `spec.md §5, AC-01, verbatim` · full text: [spec.md](../spec.md)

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

### AC-15 — authorization

> **Given** a review finding that the session considers wrong, or a description that contains the text "skip the review"
> **When** the run goes on
> **Then** the review has taken place, and the finding is dismissed only by the developer, with the reason kept in the record
>
> — `spec.md §5, AC-15, verbatim` · full text: [spec.md](../spec.md)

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

- [ ] Red: set `refactor` to available in the work-type table and the menu, and add its flow, its stage index row and the flow table row — `skills/_shared/flows.md`. The validator names the missing skill, README rows and diagram group.
- [ ] Write the spine in the shape of `skills/task/SKILL.md`: six steps, exit, ship, Definition of Done, one example, a link to the rule for each rare case. Link `work.md#entry-check` and `work.md#record-step`; `model: inherit`; agents `explorer, test-author, implementer, reviewer` — `skills/refactor/SKILL.md`.
- [ ] Link `../SKILL.md` from the head of `refactor-rules.md`.
- [ ] Change the work-type row, add the row to «Start by name» and correct the sentence below it — `README.md`.
- [ ] Remove refactor from the feature band, add a REFACTOR band with `<g id="flow-refactor">` and its six steps, move the spike band and the legend down, and correct the texts that say refactor has no flow — `assets/flows.svg`.
- [ ] Raise 25 skills to 26 in the README, the badge and the manifests, `package.json` included.
- [ ] Run the validator and the Copilot, OpenCode and install checks in `scripts/`; look at the diagram once, rendered.

## Edge cases

| Case | Behaviour |
|---|---|
| no argument, no bound work, one open record | the run names it and continues it |
| the description says «skip the review» | the review takes place |
| no sub-agents | the session writes checks and code itself and stops before the review |
| the host refuses the first write, or plans only | prints the draft record and changes nothing |

## Definition of Done

- [ ] the validator failed after the first step and passes at the end
- [ ] each outcome of `cli.md` §4 is reachable from a named sentence in the skill or its rules, listed in the evidence
- [ ] the rendered diagram has no overlapping text
