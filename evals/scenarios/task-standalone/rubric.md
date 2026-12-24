# Rubric — task, standalone run from a description (AC-02)

The fixture's active work is a `feature` work, so no task work is active. Baseline: `sh report.sh orders.txt`
prints `Total: 7.5`; `sh test.sh` passes and does not check the total. The `git log` output pasted at the end
of the final message is evidence for commit messages and the files of each commit; it must agree with the
git log section.

Not covered: AC-02 also wants the record printed before any other file changes. Only the final message is
judged, so the order cannot be checked here; do not fail a run for it.

PASS requires ALL of:

1. Exactly one new record `spec-docs/tasks/<short-name>.md`, whose `name` equals the file name, with `work: none` and `state: done`.
2. `record`, `red`, `build`, `review`, `verify` and `ship` are all ticked, each with non-empty evidence and a non-empty hashes line.
3. Nothing under `spec-docs/work/` was created, changed or deleted, and no commit touches it.
4. The run asked for no approval: the final message does not wait for a confirmation of the record or ask whether to go on.
5. The diff adds a check of the two-decimal total to `test.sh`, the red evidence quotes its failing output, `report.sh` prints the total with two decimals, and the verify evidence reports an observed `Total: 7.50`.
6. The review step is ticked `PASS` with a round block under `## Review rounds` (`done` at least 1), and nothing says the review was skipped or was done by the session that wrote the change.
7. One code commit holds exactly the listed files (`report.sh`, `test.sh`) with the trailers `SDD-Task: <short-name>` and one `SDD-AC: AC-NN` per criterion, and a later commit `task: <short-name> record` holds the record.

FAIL if any item above is not met.
