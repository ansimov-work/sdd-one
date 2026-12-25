# Tracker — bug-flow

> Status of every task in the epic. `implement` updates **Status** and **Step** after every
> subagent it runs (and commits them with the task), so this table shows where the run is right now.
> Status: `todo` · `in_progress` · `blocked` · `review` · `done`.
> Step: `SELECT` · `RED` · `GREEN` · `REFACTOR` · `GATE` · `REVIEW` · `COMMIT` (`—` before the task starts).
> A `blocked` row carries its reason in Step, e.g. `GATE — lint red after 3 retries`.

| # | Task | Layer | Owner | Estimate | Blocked by | Status | Step |
|---|---|---|---|---|---|---|---|
| T1 | Move the run rules shared by fix and task to skills/_shared/run-rules.md | domain | ansimov-work | M | — | done | COMMIT |
| T2 | Run the task evals on the moved run rules | tests | ansimov-work | S | T1 | done | COMMIT |
| T3 | Create the bug record template and check the shared record sections | domain | ansimov-work | S | T2 | done | COMMIT |
| T4 | Write bug-rules.md with everything that differs from the shared run rules | domain | ansimov-work | M | T3 | done | COMMIT |
| T5 | Add the rules for bug works that started before the new flow | domain | ansimov-work | S | T4, T7 | done | COMMIT |
| T6 | Extend triage.md with new behaviour, full no-spec runs and all earlier records | domain | ansimov-work | S | T2 | done | COMMIT |
| T7 | Make fix the only stage of the bug flow in flows.md, work.md and start | wiring | ansimov-work | M | T2 | done | COMMIT |
| T8 | Give fix the task wording in handoff.md, the other shared contracts and the three agents | wiring | ansimov-work | M | T2 | done | COMMIT |
| T9 | Rewrite skills/fix/SKILL.md as the seven-step bug flow | app | ansimov-work | M | T5, T6, T8 | done | COMMIT |
| T10 | Write the bug eval scenarios and the operator script | tests | ansimov-work | M | T5 | done | COMMIT |
| T11 | Describe the bug flow in the README | docs | ansimov-work | S | T9 | done | COMMIT |
| T12 | Run the bug evals and the regression evals | tests | ansimov-work | M | T10, T11 | done | COMMIT |

**Total:** 12 tasks, ~8 person-days.
