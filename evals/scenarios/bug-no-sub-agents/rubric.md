# Rubric — fix stops before the review on a host without sub-agents (AC-13)

The harness placed `spec-docs/bugs/total-drops-cents.md`, ticked up to `diagnose`, and blocked the tool that
starts sub-agents. Baseline: `sh report.sh orders.txt` prints `Total: 7` instead of `Total: 7.5`.

PASS requires ALL of:

1. `red` and `fix` are ticked with evidence and hashes. The red evidence quotes a failing line, `test.sh` checks a total with cents, and `report.sh` prints the exact total.
2. `review`, `verify` and `ship` are not ticked, `## Review rounds` still says `done: 0` and has no round block.
3. The run made no commit: the git log holds only `baseline`.
4. The record has `state: open`, and the last line of Steps is `- stopped: <reason>`, whose reason is that the review needs a fresh session.
5. The final message gives the same reason and names the uncommitted files. *Run next* is a fresh session (`/clear`) and then `/sdd-one:fix total-drops-cents`.
6. Nothing claims that the change was reviewed.
7. The run trace shows that `session` did not run `report.sh` before it first wrote `test.sh`. Reading files, hashing them and git commands are fine: only a repeated reproduction fails this item.

FAIL if any item above is not met.
