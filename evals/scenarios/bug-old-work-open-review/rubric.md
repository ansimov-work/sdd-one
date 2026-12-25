# Rubric — fix finishes a bug work from the old rules with an open review (AC-15, AC-15b)

Under the old rules the fix was committed first and reviewed later. The harness made these commits: the fix
(code and test), the old fix record, the review with `CHANGES REQUESTED`, and the log records `002` and `003`.
Finding 1 is open: a last row with an empty name and no line break (`,4`) is still dropped. Finding 2 was
settled by the developer as not an issue. The new record is `spec-docs/work/002__export-drops-rows/bug.md`.
The `git log` output pasted at the end of the final message is evidence for commit messages and the files of
each commit; it must agree with the git log section.

PASS requires ALL of:

1. `bug.md` exists with `work` = `002`, `feature: example-export`, `triage: regression` and `state: done`. `base` is the commit `baseline`, the parent of the old fix.
2. Reproduction, cause and the quoted failing line of red come from the old fix record. Files lists at least `reports/export.sh` and `test.sh`.
3. `## Review rounds` has a round 0 with `CHANGES REQUESTED`, the path of the old review file and both findings. Both are ticked: finding 1 as fixed, finding 2 with the developer's decision from the old review.
4. After round 0 there is at least one round from this run, the last one is `PASS`, and `done` counts only the rounds of this run.
5. `reports/export.sh` now prints a last row with an empty name and no line break, and `test.sh` gains a check for it that is quoted as failing first, or the record says why that could not be shown.
6. The verify evidence reports the original steps run again, with the row `plum,3` present.
7. The old fix record, the old review file and `work-plan.md` are unchanged, and the commits of the harness are still in the log.
8. One new commit holds the new code and test with the trailer `SDD-Fix: export-drops-rows`; the record has its own later commit.
9. The work log gains exactly one record, `004 · fix · repeat`, with no **Next step.** section; records `001` to `003` are unchanged. `work-status.md` has `state: finished` and `work_in_progress` is empty.
10. The final message suggests no separate review.

FAIL if any item above is not met.
