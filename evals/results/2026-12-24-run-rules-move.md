# `task` evals on the moved run rules — 2026-12-24

Tested commit: `46864bb` (bug-flow T1). Sonnet for run and judge, default effort, `SDD_EVAL_MAX_TURNS=80`, one run per scenario. All three PASS.

| Scenario | Verdict | Failed checks | Tokens | Turns | Review rounds | Before the move |
|---|---|---|---|---|---|---|
| `task-happy-path` | PASS 8/8 | none | 3.56M | 81 | 2 | PASS 8/8, 2.3–2.5M |
| `task-exit-to-feature` | PASS 6/6 | none | 0.45M | 28 | 0 | PASS 6/6, 0.7M |
| `task-standalone` | PASS 7/7 | none | 3.09M | 57 | 2 | no verdict, cut off at 2.1M |

Total 7.10M tokens, judge and cached re-reads included; the estimate was 5.5M. Both long runs needed a second review round.

- The stored `record` hash was recomputed for all three records and matches in every ticked step.
- The sandbox denied the combined hash command in every run. The runs got the hashes another way: a harness limit, as before the move.
- `task-happy-path` ended at the turn cap. Raise it for the next runs.

Limits: one run per scenario. Continuing a stopped run, split tasks and hosts without sub-agents have no `task-*` scenario.
