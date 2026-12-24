---
id: T2
title: "Run the task evals on the moved run rules"
layer: "tests"
deps: ["T1"]
blocks: ["T3", "T6", "T7", "T8"]
acs: ["AC-16"]
files_hint: ["evals/results/"]
owner: "ansimov-work"
estimate: "S"
context_budget: "S"
status: "done"
step: "COMMIT"
---

# T2 — Run the task evals on the moved run rules

## Place in the sequence

- **Blocked by:** T1 — Move the run rules shared by fix and task to skills/_shared/run-rules.md · **Blocks:** T3 — Create the bug record template and check the shared record sections, T6 — Extend triage.md with new behaviour, full no-spec runs and all earlier records, T7 — Make fix the only stage of the bug flow in flows.md, work.md and start, T8 — Give fix the task wording in handoff.md, the other shared contracts and the three agents.
- **Wave:** 2, a gate: nothing about `fix` changes before these runs pass.
- **Lane:** own lane; T12 adds another file to the same folder later.

## Why (user story)

> As a plugin maintainer, I want:
>
> - **US-07:** the rules that `fix` and `task` have in common to exist once, so that the two flows cannot drift apart.
>
> — `spec.md §4, US-07, verbatim` · full text: [spec.md](../spec.md)

This task proves that the move did not break the skill that already works.

## Inlined context

> 0 regressions in the `task-*`, `start-*` and `flow-*` evals and the plugin validator
>
> — `spec.md §6, row «Existing flows», verbatim` · full text: [spec.md](../spec.md)

> Moving the rules breaks the working `task` skill
>
> — `sad.md §11, first risk, verbatim` · full text: [sad.md](../sad.md)

> **Hard rule:** move the text first without changing its meaning, run the `task-*` evals, and only then change `fix`
>
> — `sad.md §11, first risk, verbatim` · full text: [sad.md](../sad.md)

Baseline: `task-happy-path` passed 8/8 on the released text (2.3–2.5M tokens with Sonnet) and `task-exit-to-feature` 6/6 (0.7M). `task-standalone` never got a verdict; its run was cut off at 2.1M tokens. Expect about 5.5M tokens in total.

**Fallback:** a slice is not enough, or the repository contradicts it → read the named file in full ([spec.md](../spec.md) · [sad.md](../sad.md) · [cli.md](../contracts/cli.md) · [adr/](../adr/)) and follow it. Do not guess.

## Data delta

No DB changes.

## API contract

Internal — no API surface.

## Acceptance criteria

### AC-16 — happy path

> **Given** the released plugin
> **When** the plugin maintainer looks for the rules on names, masking, content hashes, re-runs, findings and stops
> **Then** each of them is written once and used by both `fix` and `task`
>
> — `spec.md §5, AC-16, verbatim` · full text: [spec.md](../spec.md)

## Checklist

- [x] Give the owner the token estimate per scenario and ask for the model and the token limit. Do not start without an answer.
- [x] Run one scenario at a time with `SDD_EVAL_MAX_TURNS=80 ./evals/run.sh <name>`, in the order `task-happy-path`, `task-exit-to-feature`, `task-standalone`.
- [x] On `FAIL`, find out whether the moved text, the rubric or chance caused it. A text defect goes back to T1; then run that scenario again.
- [x] Write verdicts, failed checks, tokens and turns — `evals/results/<date>-run-rules-move.md`.

## Edge cases

| Case | Behaviour |
|---|---|
| the token limit is reached before every scenario has a verdict | the missing scenario is written down as «no verdict», and the owner decides whether the work goes on |
| a scenario fails once and passes on a second run | both runs are recorded; one pass is not reported as «no problem» |
| the sandbox denies the hash command | recorded as a harness limit when the run got the hashes another way, as in the baseline |

## Definition of Done

- [x] the three verdicts are in the results file, with the commit that was tested
- [x] no scenario that passed before fails now
- [x] every hard rule quoted above still holds
