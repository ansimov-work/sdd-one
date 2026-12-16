# Tracker — agent-docs-root

> Status of every task in the epic. `implement` updates **Status** and **Step** after every
> subagent it runs (and commits them with the task), so this table shows where the run is right now.
> Status: `todo` · `in_progress` · `blocked` · `review` · `done`.
> Step: `SELECT` · `RED` · `GREEN` · `REFACTOR` · `GATE` · `REVIEW` · `COMMIT` (`—` before the task starts).
> A `blocked` row carries its reason in Step, e.g. `GATE — lint red after 3 retries`.

| # | Task | Layer | Owner | Estimate | Blocked by | Status | Step |
|---|---|---|---|---|---|---|---|
| T1 | Contract detection half: probe, catalogue, offer, stop, AC-01b, kept-in-place | domain | ansimov-work | M | — | done | superseded by ADR-0005 (migration dropped) |
| T2 | Contract move half: preflight, rewrite, git mv, prune, identity, clash, summary | domain | ansimov-work | M | T1 | done | superseded by ADR-0005 (migration dropped) |
| T3 | Commit guard + handoff migration line | domain | ansimov-work | S | T1 | done | superseded by ADR-0005 (migration dropped) |
| T4 | Pointer + rename: _shared rest + entry/spec skills | wiring | ansimov-work | M | T1 | done | COMMIT |
| T5 | Pointer + rename: design-side skills | wiring | ansimov-work | M | T1 | done | COMMIT |
| T6 | Pointer + rename: build and release skills | wiring | ansimov-work | M | T1 | done | COMMIT |
| T7 | Move existing eval fixtures to agent-docs/ | tests | ansimov-work | M | T4, T5, T6 | done | evals: 13/15 pass; specify-happy-path + roadmap-same-zone-wave fail identically on main |
| T8 | Headless document-root eval scenarios | tests | ansimov-work | M | T2, T4 | done | reduced to the fresh-project scenario - ADR-0005 |
| T9 | Interactive migration protocol + per-host log | tests | ansimov-work | M | T8 | done | dropped - ADR-0005 |
| T10 | README + agents + version 4.0.0 | docs | ansimov-work | S | T2 | done | COMMIT |
| T11 | Validator «document root» check | wiring | ansimov-work | S | T3, T4, T5, T6, T7, T8, T9, T10 | done | COMMIT |
| T12 | CONTEXT.md: four document-root terms | docs | ansimov-work | S | — | done | superseded by ADR-0005 (migration dropped) |
| T13 | Dogfood: migrate this repository | docs | ansimov-work | S | T11, T12 | done | COMMIT |

**Total:** 13 tasks, ~8.5 person-days (S ≈ 0.5 d, M ≈ 0.75 d).
