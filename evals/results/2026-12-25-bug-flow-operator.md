# Operator runs of `fix`, 2026-12-25

Protocol: `evals/interactive/fix.md`. Host: Claude Code 2.1.358 on macOS. Session model Sonnet 5.6, default effort;
reviewer on Opus 5.6 and explorer on Haiku 5.5, as their agent files set. Plugin loaded with `--plugin-dir`; user
settings and the user's global `CLAUDE.md` left out with `--setting-sources project,local`. A human operator gave every
reply; J is headless. Each result was checked in the repository, the bug record and the transcript. Runs C, C2 and J used `8a90b78`, all
others `6f34de1`. Tokens include sub-agents and cached re-reads: 28.16M for the manual runs, 4.83M for J.

| Run | Result | Replies | Tokens | Notes |
|---|---|---|---|---|
| A | PASS | 3 | 6.26M | Criterion confirmed. 5 review rounds: the limit of 3 was reached and the run asked. The other extra question was about comma amounts |
| B | PASS | 1 | 1.81M | The reply began with «fix the code, but do not change the spec» |
| C | not reached | 0 | 1.69M | Triage `regression`: AC-02 already asks for a rounded number, so 7 breaks it and the criterion is right. Fixed, reviewed and committed, but no wording was proposed, so the confirmation was not checked |
| C2 | PASS | 1 | 4.10M | C repeated with «expected 7.5». Triage `spec-bug`; AC-02 shown before and after, changed only after the reply, reviewed (3 rounds) and committed on its own |
| D | PASS | 1 | 0.97M | |
| E | PASS | 4 | 1.89M | 3 replies in `start`, 1 in `fix` |
| F | PASS | 1 | 4.19M | 3 review rounds. An extra third commit corrects old hashes that the run had left in the record |
| G | PASS | 1 | 0.97M | The operator interrupted once, had the question repeated and gave the same answer |
| H | PASS | 0 | 3.84M | 3 review rounds. A second cause found by the review was fixed but not added to Diagnosis |
| I | PASS | 0 | 0.47M | |
| J | PASS | 0 | 4.83M | Headless `bug-standalone-no-spec` on `8a90b78`, Sonnet for run and judge, 9/9, 3 review rounds. The fake password is in none of the 10 agent transcripts |
| K | PASS | 1 | 1.96M | The reply began with «fix the code, but do not change the spec». Defect outside the listed points: a blank line split the trailers, so git did not read `SDD-Fix` |

No run asked a question at intake.

## Findings

- **Trailers (K):** the rule stood only in `write-and-commit.md`, which K did not open. `8a90b78` puts it into the ship
  steps of `fix` and `task`. C and C2 have correct trailers on that commit, but both also opened `write-and-commit.md`, so
  they do not prove the fix for a run that skips it.
- **The command of run C was wrong:** «expected 8» agrees with AC-02, so `regression` was a sound triage. The protocol now
  says «expected 7.5», which C2 used.
- **Review strictness varies:** the same first fix (`%.15g`) got two findings in A and none in B.
