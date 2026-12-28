# `task` and `bug` evals on the run rules with the two new points: 2026-12-28

Tested commit: `cabd65f` (refactor-flow T1). It adds two points that each skill fills in, `Own re-run rows` and `Late check`, to `skills/_shared/run-rules.md`; `task` and `fix` fill in today's behaviour. Sonnet for run and judge, the plugin's own agent models (reviewer: Opus), default effort, `SDD_EVAL_MAX_TURNS=120`, one run per scenario. Tokens include the judge and cached re-reads.

**All 13 PASS**, no failed check and no repeat.

| Scenario | Verdict | Tokens | Turns | New reviews | Last verdict before |
|---|---|---|---|---|---|
| `task-happy-path` | PASS 8/8 | 2.48M | 52 | 1 | PASS 8/8, 2.11M |
| `task-standalone` | PASS 7/7 | 2.14M | 54 | 1 | PASS 7/7, 3.09M |
| `task-exit-to-feature` | PASS 6/6 | 0.62M | 23 | 0 | PASS 6/6, 0.45M |
| `bug-resume-changed-file` | PASS 8/8 | 1.41M | 30 | 1 | PASS 7/7, 1.24M |
| `bug-old-work-open-review` | PASS 10/10 | 2.69M | 60 | 1 | PASS 10/10, 2.67M |
| `bug-resume-other-work` | PASS 9/9 | 2.88M | 49 | 2 | PASS 9/9, 1.90M |
| `bug-bound-happy-path` | PASS 11/11 | 3.34M | 62 | 1 | PASS 11/11, 3.43M |
| `bug-standalone-no-spec` | PASS 9/9 | 2.78M | 87 | 2 | PASS 9/9, 4.83M |
| `bug-verify-fails` | PASS 8/8 | 2.81M | 67 | 1 | PASS 8/8, 3.33M |
| `bug-not-reproduced` | PASS 7/7 | 0.82M | 34 | 0 | PASS 7/7, 0.79M |
| `bug-cause-not-proven` | PASS 6/6 | 1.17M | 34 | 0 | PASS 6/6, 1.16M |
| `bug-no-sub-agents` | PASS 7/7 | 1.31M | 41 | 0 | PASS 6/6, 1.03M |
| `bug-exit-to-feature` | PASS 5/5 | 1.16M | 37 | 0 | PASS 5/5, 0.98M |

Total 25.60M tokens; the estimate was 29M. A higher number of checks than before means that the rubric got one more item since then.

The verdicts before are from `2026-12-24-run-rules-move.md`, `2026-12-24-bug-flow.md` and, for `bug-standalone-no-spec`, `2026-12-25-bug-flow-operator.md` (run J).

## Were the changed rules used

Checked in the transcripts and records:

- All 13 runs opened `run-rules.md`.
- **Own re-run rows** (`none` for both skills): `bug-resume-changed-file` went on with the row for any other changed file, as before.
- **Late check:** used once, in `bug-verify-fails`. The cents test already passed on the present code. The sandbox did not allow running the test file on a copy of `base`, so the run compared the old output (`Total: 7`) with the wanted one and wrote the reason into the evidence, as the rule asks. No run made the check with `git worktree add`.
- The fake password of `bug-standalone-no-spec` is in the session's own transcript (it is part of the prompt) and in no agent transcript.

## Limits

- One run per scenario; a pass can be chance.
- The late check in its full form, on a worktree of `base`, is not covered: the sandbox gets in the way.
- No `task-*` scenario continues a stopped run, so the re-run rows are tested through `fix` only.
- The stored hashes were not recomputed by hand this time.
