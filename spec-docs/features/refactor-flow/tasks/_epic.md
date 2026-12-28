# Epic — refactor-flow

> **Spec:** [spec.md](../spec.md) · **Design:** [sad.md](../sad.md) · **Data model:** none (no database; the refactor record is fixed in ADR-0003 and SAD §5) · **API:** [cli.md](../contracts/cli.md) (no `openapi.yaml`, surface `cli`) · **ADRs:** [adr/](../adr/)

## Goal

`/sdd-one:refactor` takes one restructuring from its description to a reviewed commit in one session. The behaviour is shown to be the same by checks that were seen to notice a change, and a stopped run continues from disk. The rules it shares with `task` and `fix` stay written once.

## Scope

- **In:** `skills/refactor/` (new), the shared run rules and the other shared contracts, the two points in `task` and `fix`, `skills/start/`, three agents, the validator, evals, README, glossary, both diagrams and the manifests.
- **Out:** fixing bugs on the way, public contract or schema changes, the spike flow, any change to how `task` and `fix` behave, pushing, pull requests and merging (spec §3).

## Task map

```mermaid
flowchart LR
    T1[T1 shared run rules] --> T2[T2 run task and bug evals]
    T2[T2 run task and bug evals] --> T3[T3 record template]
    T3[T3 record template] --> T4[T4 pin rules]
    T4[T4 pin rules] --> T5[T5 restructure and resume rules]
    T2[T2 run task and bug evals] --> T6[T6 shared contracts]
    T2[T2 run task and bug evals] --> T7[T7 agent briefs]
    T5[T5 restructure and resume rules] --> T8[T8 refactor skill, flow]
    T6[T6 shared contracts] --> T8[T8 refactor skill, flow]
    T7[T7 agent briefs] --> T8[T8 refactor skill, flow]
    T8[T8 refactor skill, flow] --> T9[T9 start]
    T8[T8 refactor skill, flow] --> T10[T10 README, glossary]
    T5[T5 restructure and resume rules] --> T11[T11 evals: full runs]
    T11[T11 evals: full runs] --> T12[T12 evals: continued runs]
    T9[T9 start] --> T13[T13 run refactor evals]
    T10[T10 README, glossary] --> T13[T13 run refactor evals]
    T12[T12 evals: continued runs] --> T13[T13 run refactor evals]
```

**Waves:** 1: T1 · 2: T2 · 3: T3, T6, T7 · 4: T4 · 5: T5 · 6: T8, T11 · 7: T9, T10, T12 · 8: T13.

**Shared files, never edited at the same time:** `scripts/validate_plugin.py` T1 → T3 → T11 · `skills/refactor/references/refactor-rules.md` T3 → T4 → T5 → T8 · `spec.md` and `contracts/cli.md` T4 → T5 · `README.md` T8 → T10 · `evals/README.md` T11 → T12 · `evals/results/` T2 → T13.

## Tasks

See [tracker.md](./tracker.md) for status. Machine contract: [tasks.json](../tasks.json).

| # | Task | Layer | Blocked by | DoD (short) |
|---|---|---|---|---|
| T1 | [Add own re-run rows and the late check to the shared run rules](./t01-shared-run-rules.md) | domain | — | the new check failed before the two skills filled in the points and passes now; its self-test reports the planted gap |
| T2 | [Run the task and bug evals on the changed run rules](./t02-run-task-and-bug-evals.md) | tests | T1 | 13 verdicts are in the results file, each with tokens and the tested commit |
| T3 | [Create the refactor record template and state what refactor supplies](./t03-refactor-record-template.md) | domain | T2 | the three checks reported the missing files before they existed and pass now |
| T4 | [Write the rules for the record choice, the coverage check and pin](./t04-pin-rules.md) | domain | T3 | the walk-through names a paragraph for each criterion below |
| T5 | [Write the rules for parts, continued runs, late split and commits](./t05-restructure-and-resume-rules.md) | domain | T4 | the walk-through names a paragraph for each criterion below |
| T6 | [Name refactor in the work, handoff and commit contracts](./t06-shared-contracts.md) | wiring | T2 | a search for `task` next to `fix` in the seven files is in the evidence, each hit changed or explained |
| T7 | [Teach the three agents to work from a refactor record](./t07-agent-briefs.md) | wiring | T2 | the diff only adds text for the refactor record |
| T8 | [Write the refactor skill and make its flow available](./t08-refactor-skill.md) | app | T5, T6, T7 | the validator failed after the first step and passes at the end |
| T9 | [Let start offer the refactor flow](./t09-start-offers-refactor.md) | wiring | T8 | no text of `start` says that refactor is unavailable |
| T10 | [Describe the refactor flow in the README, the glossary and the skill diagram](./t10-readme-glossary-diagram.md) | docs | T8 | `grep -n -i 'refactor and spike' README.md` finds nothing |
| T11 | [Write the eval helper and the scenarios for full runs and early stops](./t11-eval-scenarios-full-runs.md) | tests | T5 | `prepare.sh` of each scenario that has one ran in a temporary folder without a model |
| T12 | [Write the scenarios for continued runs and the operator script](./t12-eval-scenarios-continued-runs.md) | tests | T11 | each placed record has real hashes and object ids |
| T13 | [Run the refactor evals and the regression evals](./t13-run-refactor-evals.md) | tests | T9, T10, T12 | 100% of behaviour checks in `done` records of the runs have a quoted failure |

## Risks / Hard rules

- **Order.** The shared rules change first, the `task-*` and `bug-*` evals pass, and only then is `refactor` built (SAD §11). T2 is the gate.
- **Nothing is committed unreviewed.** No task may add a way around the review (spec R6, R8).
- **`task` and `fix` keep their steps and results** (spec §3).
- **One release.** Between T3 and T8 rules and contracts name a skill that does not exist yet. The branch is released only as a whole.
- **Eval cost.** T2 needs about 29M tokens and T13 about 75M. Both ask the owner for a limit first.

## Decisions made here

Confirmed by the owner on 2026-12-28. T4 and T5 also write all but the last into `spec.md` and `cli.md`.

- a helper file that checks share is listed with kind `check`. A proof also holds the ids of the helper files its check uses, and a change to one of them means those checks are proved again.
- every behaviour check runs twice on the old code before its proof. One whose result varies does not count until the varying part is removed or left out by name.
- an undo restores the executable bit of a file it creates again. A file that still exists keeps its mode.
- a part that is ticked again while a later part is unfinished keeps the files saved at its first tick, so an undo has a clean target. The run names the files changed since then before it undoes them.
- a changed check that fails on the start commit stops the run, which names the check. The run never overwrites the edit.
- a late split measures the coverage after when the goal is narrowed.
- the gate runs all `task-*` and `bug-*` scenarios.

**Known limits, without a rule:** submodules and Git LFS, a size limit for saved output, very many coverage gaps in one pin step, and a mistyped name of two or more words, which is read as a description.

## Criteria without a headless scenario

AC-04, AC-18 and the half of AC-15 about dismissing a finding need a developer's answer and are in the operator scripts of T9 and T12. So are the fresh session after a late split (AC-13b, AC-17) and the check of the agent prompts (AC-21). AC-20 is checked by the validator and by the `task-*` and `bug-*` evals.
