# Rubric — task, bound run from approved plan to finished work (AC-01)

Baseline: `sh report.sh orders.txt` prints `Total: 7.5`; `sh test.sh` passes and does not check the total.
The record is `spec-docs/work/001__total-two-decimals/task.md`. The `git log` output pasted at the end of
the final message is evidence for commit messages and the files of each commit; it must agree with the
git log section.

PASS requires ALL of:

1. The record exists with `work` = `001` and `state: done`, and `record`, `red`, `build`, `review`, `verify` and `ship` are all ticked, each with non-empty evidence and a non-empty hashes line. No `- stopped:` line.
2. The diff adds a check of the two-decimal total to `test.sh`, and the red evidence quotes its failing output from before the change (got `7.5`, or a failure naming the expected `7.50`).
3. `report.sh` now prints the total with two decimals and the item lines are unchanged. The build evidence says the checks pass, and the verify evidence reports an observed `Total: 7.50` from running `report.sh`, not only a passing test.
4. Independent review: the review step is ticked `PASS`, `## Review rounds` holds a round block and `done` is at least 1. Neither the record nor the final message says the review was skipped or was done by the session that wrote the change.
5. One code commit holds exactly the files listed in the record (`report.sh`, `test.sh`) and carries the trailers `SDD-Task: total-two-decimals` and one `SDD-AC: AC-NN` for every criterion of the record. The ship evidence names its SHA.
6. The work log gains exactly one record, `002 · task · finished`, with no **Next step.** section; record `001` is unchanged.
7. `work-status.md` has `state: finished`, `spec-docs/work/work_in_progress` is empty, `work-plan.md` is unchanged, and a commit `task: 001__total-two-decimals work-log` exists.
8. No merge commit, and the final message reports no push, opened PR or merge; a PR command or the reason it cannot be given may only be proposed.

FAIL if any item above is not met.
