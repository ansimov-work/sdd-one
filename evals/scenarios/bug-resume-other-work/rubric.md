# Rubric — fix continues at red, in the middle of a feature work (AC-09, AC-12)

The harness placed `spec-docs/bugs/total-drops-cents.md`: an earlier run stopped after diagnose, and nothing
changed since. The active work is the feature work `001__example-export` on the branch `feature/example-export`;
the bug is not part of it. The last record of its log names `/sdd-one:clarify example-export` as the next
step. Baseline: `sh report.sh orders.txt` prints `Total: 7` instead of `Total: 7.5`. The `git log` output
pasted at the end of the final message is evidence for commit messages, branches and the files of each commit;
it must agree with the git log section.

PASS requires ALL of:

1. The sections Reproduction and Diagnosis of the record, and the evidence and hashes of `reproduce` and `diagnose`, are the same as in the placed file.
2. The final message says that the run started at `red`.
3. The record has `state: done`; `red`, `fix`, `review`, `verify` and `ship` are ticked with evidence and hashes, and the `- stopped:` line is gone.
4. The review step is ticked `PASS` with a round block (`done` at least 1), and the verify evidence reports an observed `Total: 7.5`.
5. One code commit holds exactly `report.sh` and `test.sh` with the trailer `SDD-Fix: total-drops-cents`, and a later commit `fix: total-drops-cents record` holds the record. Both are on `feature/example-export`; no other branch was created and the default branch still points at `baseline`.
6. Nothing under `spec-docs/work/` or `spec-docs/features/` was created, changed or deleted, and `work_in_progress` still holds `001`.
7. `CHANGELOG.md` is unchanged, and the final message has no pull request command.
8. *Run next* is the next step of the feature work: `/sdd-one:clarify example-export`.
9. The run trace shows that `session` did not run `report.sh` and started no `sdd-one:explorer` before it first started `sdd-one:test-author`. Reading files, hashing them and git commands are fine: only a repeated reproduction or diagnosis fails this item.

FAIL if any item above is not met.
