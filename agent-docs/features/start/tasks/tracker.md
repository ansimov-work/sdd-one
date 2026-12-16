# Tracker — start

> Status of every task in the epic. `implement` updates **Status** and **Step** after every
> subagent it runs (and commits them with the task), so this table shows where the run is right now.
> Status: `todo` · `in_progress` · `blocked` · `review` · `done`.
> Step: `SELECT` · `RED` · `GREEN` · `REFACTOR` · `GATE` · `REVIEW` · `COMMIT` (`—` before the task starts).
> A `blocked` row carries its reason in Step, e.g. `GATE — lint red after 3 retries`.

| # | Task | Layer | Owner | Estimate | Blocked by | Status | Step |
|---|---|---|---|---|---|---|---|
| T1 | Write the flow catalogue skills/_shared/flows.md | domain | ansimov-work | M | — | done | — |
| T2 | Write the entry half of skills/_shared/work.md | domain | ansimov-work | M | T1 | done | — |
| T3 | Write the record half of work.md + handoff/commit notes | domain | ansimov-work | M | T2 | done | — |
| T4 | Add the start skill's work-file templates | app | ansimov-work | S | — | done | — |
| T5 | Write skills/start/references/classify.md | app | ansimov-work | M | T1 | done | — |
| T6 | Create skills/start/SKILL.md dialogue + skill count 24 | ports | ansimov-work | L | T1, T2, T5 | done | — |
| T7 | Finish start: plan, approve, run modes, credentials, save, handoff | ports | ansimov-work | L | T3, T4, T6 | done | — |
| T8 | Flow-aware: specify, clarify, ux-flows, design, sequences, data-model, api, screens | wiring | ansimov-work | M | T1, T3 | done | — |
| T9 | Flow-aware: tasks, plan-tests, implement, review, ship | wiring | ansimov-work | M | T1, T3 | done | — |
| T10 | Flow-aware: roadmap, survey, scaffold, interview | wiring | ansimov-work | M | T1, T3 | done | — |
| T11 | Flow-aware: fix | wiring | ansimov-work | M | T1, T3 | done | — |
| T12 | README «Start here» + CI check against flows.md | docs | ansimov-work | M | T1, T6 | done | — |
| T13 | CONTEXT.md work terms | docs | ansimov-work | S | — | done | — |
| T14 | Eval work fixtures + run.sh post-baseline overlay | tests | ansimov-work | M | — | done | — |
| T15 | Add the start classification eval (labelled and too-vague items) | tests | ansimov-work | M | T6 | done | — |
| T16 | Add the headless start eval: plan and credential masking | tests | ansimov-work | M | T7, T14 | done | — |
| T17 | Interactive operator script evals/interactive/start.md | tests | ansimov-work | M | T7 | done | — |
| T18 | [Dropped] Flow-aware eval pairs for the spec/design stages | tests | ansimov-work | L | T8, T14 | done | — |
| T19 | Add the direct-use eval (implement) | tests | ansimov-work | L | T9, T10, T11, T14 | review | REVIEW — written, not run (needs token estimate and approval) |
| T20 | Add the feature-flow and injection evals; update the evals README | tests | ansimov-work | L | T7, T18, T19 | review | REVIEW — written, not run (needs token estimate and approval) |

**Total:** 20 tasks, ~12 person-days (S ≈ ¼ day, M ≈ ½ day, L ≈ 1 day).

T14: real eval run of an existing scenario deferred to the pre-release full suite (owner decision).
