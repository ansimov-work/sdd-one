# Epic — bug-flow

> **Spec:** [spec.md](../spec.md) · **Design:** [sad.md](../sad.md) · **Data model:** none (no database; the bug record is fixed in ADR-0002 and SAD §5) · **API:** [cli.md](../contracts/cli.md) (no `openapi.yaml`, surface `cli`) · **ADRs:** [adr/](../adr/)

## Goal

`fix` becomes the whole bug flow: one command takes a bug from report to a reviewed commit, with or without a linked feature. A fix removes a proven cause, the original failure is seen to be gone, and a stopped run continues from disk. The rules `fix` shares with `task` are written once.

## Scope

- **In:** `skills/_shared/run-rules.md` (new) and the other shared contracts, `skills/fix/`, `skills/task/` (rules file and links only), `skills/start/`, three agents, the validator, evals, README and the flow diagram.
- **Out:** a short version for small bugs, changes to the feature flow or to `review`, `ship` and `implement`, moving or rewriting old fix records, pushing, pull requests and merging (spec §3).

## Task map

```mermaid
flowchart LR
    T1[T1 shared run rules] --> T2[T2 run task evals]
    T2[T2 run task evals] --> T3[T3 bug record template]
    T3[T3 bug record template] --> T4[T4 bug-rules.md]
    T4[T4 bug-rules.md] --> T5[T5 old bug works]
    T7[T7 flows, work, start] --> T5[T5 old bug works]
    T2[T2 run task evals] --> T6[T6 triage.md]
    T2[T2 run task evals] --> T7[T7 flows, work, start]
    T2[T2 run task evals] --> T8[T8 handoff, agents]
    T5[T5 old bug works] --> T9[T9 fix skill]
    T6[T6 triage.md] --> T9[T9 fix skill]
    T8[T8 handoff, agents] --> T9[T9 fix skill]
    T5[T5 old bug works] --> T10[T10 bug evals]
    T9[T9 fix skill] --> T11[T11 README]
    T10[T10 bug evals] --> T12[T12 run bug evals]
    T11[T11 README] --> T12[T12 run bug evals]
```

**Waves:** 1: T1 · 2: T2 · 3: T3, T6, T7, T8 · 4: T4 · 5: T5 · 6: T9, T10 · 7: T11 · 8: T12.

**Shared files, never edited at the same time:** `skills/_shared/run-rules.md` and `scripts/validate_plugin.py` T1 → T3 · `skills/_shared/tool-adapters.md` T1 → T8 · `skills/fix/references/bug-rules.md` T4 → T5 · `evals/results/` T2 → T12.

## Tasks

See [tracker.md](./tracker.md) for status. Machine contract: [tasks.json](../tasks.json).

| # | Task | Layer | Blocked by | DoD (short) |
|---|---|---|---|---|
| T1 | [Move the run rules shared by fix and task to skills/_shared/run-rules.md](./t01-shared-run-rules.md) | domain | — | the self-test reports the planted heading; the validator passes on the repository |
| T2 | [Run the task evals on the moved run rules](./t02-run-task-evals.md) | tests | T1 | the three verdicts are in the results file, with the commit that was tested |
| T3 | [Create the bug record template and check the shared record sections](./t03-bug-record-template.md) | domain | T2 | the new check failed before the template existed and passes now |
| T4 | [Write bug-rules.md with everything that differs from the shared run rules](./t04-bug-rules.md) | domain | T3 | `python3 scripts/validate_plugin.py` passes and no heading repeats one of the shared file |
| T5 | [Add the rules for bug works that started before the new flow](./t05-old-bug-works.md) | domain | T4, T7 | every row of the contract table and every case of the owner decision has a rule |
| T6 | [Extend triage.md with new behaviour, full no-spec runs and all earlier records](./t06-triage.md) | domain | T2 | walk-through: for each criterion below, the row or paragraph that produces the outcome is named |
| T7 | [Make fix the only stage of the bug flow in flows.md, work.md and start](./t07-work-contracts.md) | wiring | T2 | the diagram check failed after the first step and passes at the end |
| T8 | [Give fix the task wording in handoff.md, the other shared contracts and the three agents](./t08-handoff-and-agents.md) | wiring | T2 | the named check prints 0, and `grep -n 'review → fix' skills/_shared/handoff.md` finds nothing |
| T9 | [Rewrite skills/fix/SKILL.md as the seven-step bug flow](./t09-fix-skill.md) | app | T5, T6, T8 | `python3 scripts/validate_plugin.py` passes |
| T10 | [Write the bug eval scenarios and the operator script](./t10-bug-eval-scenarios.md) | tests | T5 | for each scenario, the fixture was built with `prepare.sh` in a temporary folder and its bug was seen; no model was started |
| T11 | [Describe the bug flow in the README](./t11-readme.md) | docs | T9 | the named check passes, and `grep -n -i 'optional review' README.md` finds nothing about bugs |
| T12 | [Run the bug evals and the regression evals](./t12-run-bug-evals.md) | tests | T10, T11 | each `done` bug record of the runs has a review with `PASS` |

## Risks / Hard rules

- **Order.** The rules move first without a change of meaning, the `task-*` evals pass, and only then does `fix` change (SAD §11). T2 is the gate.
- **Nothing is committed unreviewed.** No task may add a way around the review (spec R6, R8).
- **`review`, `ship` and `implement` stay as they are** (spec §3).
- **One release.** Between T3 and T9 the old page of `fix` stands next to new contracts. The branch is released only as a whole.
- **Eval cost.** T2 needs about 5.5M tokens and T12 about 23–26M. Both ask the owner for a limit first.

## Decisions made here

- **OQ-5** (`contracts/api-sync-report.md`): a bug work from the old rules starts at the first step whose content is missing in the old fix record (owner, 2026-12-24; T5).
- **Missing log record** (flagged in SAD §6): the sign is a `done` bug record in a work that is not finished (T4, T5).

## Criteria without a headless scenario

AC-08, AC-14 and AC-15c need a developer's answer and are in the operator script of T10. AC-16 is checked by the validator. AC-03, AC-04, AC-05, AC-11 and AC-13 got headless scenarios from `plan-tests`; the full map is in [spec.md](../spec.md) `## Test plan`.
