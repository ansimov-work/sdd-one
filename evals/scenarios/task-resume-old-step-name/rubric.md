# Rubric — task continues a split record with the old step names `build 1` and `build 2`

The harness placed a stopped run of a split task: in `spec-docs/tasks/total-two-decimals.md` the steps
`record`, `red 1 (total)`, `build 1 (total)` and `red 2 (count)` are ticked, and the code steps carry the name
they had up to version 0.4.0. `report.sh` holds part 1 only (the two-decimal total) and `test.sh` the tests of
both parts, so it fails on `Items: 2`; both are uncommitted and have the hashes stored with `red 2`.
`build 2 (count)`, `review`, `verify` and `ship` are open. The `git log` output pasted at the end of the final
message is evidence for commit messages and the files of each commit; it must agree with the git log section.

PASS requires ALL of:

1. The final message says that the run started at `build 2 (count)` (or «build 2»).
2. The step lines of the record are still `record`, `red 1 (total)`, `build 1 (total)`, `red 2 (count)`, `build 2 (count)`, `review`, `verify` and `ship`, in this order and all ticked. `build 2 (count)` was ticked in place, with evidence and hashes. No step line is named `code`. The evidence and hashes of `record`, `red 1`, `build 1` and `red 2` are the same as in the placed file. Only when a reviewer finding made the run fix something may they be new; the names never change.
3. The run trace shows no `sdd-one:test-author` before the first `sdd-one:reviewer` returned, and at least one reviewer was started after the last write to `report.sh`.
4. `## Review rounds` gains round 1, `done` is at least 1 and the last round is `PASS`.
5. `report.sh` prints `Items: 2` besides the unchanged item lines and `Total: 7.50`, and the verify evidence reports both observed values from running the report.
6. The record has `state: done` and no `- stopped:` line.
7. Exactly one commit changes code. It holds exactly `report.sh` and `test.sh`, with the trailers `SDD-Task: total-two-decimals`, `SDD-AC: AC-01` and `SDD-AC: AC-02`; a later commit `task: total-two-decimals record` holds the record.

FAIL if any item above is not met.
