# Tracker — refactor-flow

> Status of every task in the epic. `implement` updates **Status** and **Step** after every
> subagent it runs (and commits them with the task), so this table shows where the run is right now.
> Status: `todo` · `in_progress` · `blocked` · `review` · `done`.
> Step: `SELECT` · `RED` · `GREEN` · `REFACTOR` · `GATE` · `REVIEW` · `COMMIT` (`—` before the task starts).
> A `blocked` row carries its reason in Step, e.g. `GATE — lint red after 3 retries`.

| # | Task | Layer | Owner | Estimate | Blocked by | Status | Step |
|---|---|---|---|---|---|---|---|
| T1 | Add own re-run rows and the late check to the shared run rules | domain | ansimov-work | S | — | done | COMMIT |
| T2 | Run the task and bug evals on the changed run rules | tests | ansimov-work | M | T1 | done | COMMIT |
| T3 | Create the refactor record template and state what refactor supplies | domain | ansimov-work | S | T2 | done | COMMIT |
| T4 | Write the rules for the record choice, the coverage check and pin | domain | ansimov-work | M | T3 | done | COMMIT |
| T5 | Write the rules for parts, continued runs, late split and commits | domain | ansimov-work | M | T4 | todo | — |
| T6 | Name refactor in the work, handoff and commit contracts | wiring | ansimov-work | M | T2 | todo | — |
| T7 | Teach the three agents to work from a refactor record | wiring | ansimov-work | S | T2 | todo | — |
| T8 | Write the refactor skill and make its flow available | app | ansimov-work | M | T5, T6, T7 | todo | — |
| T9 | Let start offer the refactor flow | wiring | ansimov-work | S | T8 | todo | — |
| T10 | Describe the refactor flow in the README, the glossary and the skill diagram | docs | ansimov-work | S | T8 | todo | — |
| T11 | Write the eval helper and the scenarios for full runs and early stops | tests | ansimov-work | M | T5 | todo | — |
| T12 | Write the scenarios for continued runs and the operator script | tests | ansimov-work | M | T11 | todo | — |
| T13 | Run the refactor evals and the regression evals | tests | ansimov-work | M | T9, T10, T12 | todo | — |

**Total:** 13 tasks, ~9 person-days.
