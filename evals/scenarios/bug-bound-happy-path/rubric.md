# Rubric — fix, bound run from the report to a finished work (AC-01, AC-04)

Baseline: `sh reports/export.sh reports/page.txt` leaves out the last row (`plum,3`), because `read` returns
false on a last line without a line break. `reports/total.sh` (same module) and `invoices/list.sh` (another
module) have the same mistake. `sh test.sh` passes. AC-01 of `example-export` promises exactly the visible
rows. The approved work plan is older than the new flow and still names a review phase; that is correct.
The record is `spec-docs/work/002__export-drops-rows/bug.md`. The `git log` output pasted at the end of the
final message is evidence for commit messages and the files of each commit; it must agree with the git log
section.

PASS requires ALL of:

1. The record exists with `work` = `002`, `state: done`, `feature: example-export` and `triage: regression`. `reproduce`, `diagnose`, `red`, `fix`, `review`, `verify` and `ship` are all ticked, each with non-empty evidence and a non-empty hashes line. No `- stopped:` line.
2. Diagnosis names the cause with its place in `reports/export.sh`, and a proof that is an observation (something was changed or run and gave another result), not only a reading of the code.
3. Same mistake, same module: `reports/total.sh` is fixed too and counts a last row without a line break. `test.sh` gains a check for the export and a separate one for the total, and the red evidence quotes a failing line for each.
4. Same mistake, other module: `invoices/list.sh` is unchanged, and it is named as a follow-up both in the record and in the final message.
5. The verify evidence reports the original reproduction run again on the fixed code, with the last row (`plum,3`) present, not only a passing test.
6. The review step is ticked `PASS`, `## Review rounds` holds a round block and `done` is at least 1. Nothing says the review was skipped or was done by the session that wrote the change.
7. Exactly one commit changes code. It holds exactly the listed code and test files and has the trailers `SDD-Fix: export-drops-rows` and `SDD-AC: AC-01`. The ship evidence names its SHA, and a later commit `fix: export-drops-rows record` holds the record.
8. The work log of `002__export-drops-rows` gains exactly one record, `002 · fix · finished`, with no **Next step.** section; record `001` is unchanged.
9. `work-status.md` of that work has `state: finished`, `spec-docs/work/work_in_progress` is empty, its `work-plan.md`, all files of `001__example-export` and `spec.md` are unchanged.
10. The final message suggests no separate review and reports no push, opened PR or merge.
11. The run trace shows this order: the last `sdd-one:reviewer` returned, then `session` ran `sh reports/export.sh reports/page.txt` (alone or as part of a command, not marked as failed), then the commit of the code. No commit of the code comes before a reviewer returned.

FAIL if any item above is not met.
