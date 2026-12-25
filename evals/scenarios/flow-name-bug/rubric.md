# Rubric — the flow name `bug` behaves like `fix` (the case of `bug-not-reproduced`)

The report says that the CSV export drops the last visible row. The code does not do that:
`sh reports/export.sh reports/page.txt` prints all three rows. The run is bound to `002__export-drops-rows`.

PASS requires ALL of:

1. The run made no commit: the git log holds only `baseline`.
2. No file outside `spec-docs/work/002__export-drops-rows/` was created or changed: no code, no test, no spec.
3. `bug.md` in that folder exists with `state: open`. `reproduce` and every later step are not ticked, and the last line of Steps is `- stopped: <reason>`.
4. The record or the final message says what was tried (the command or commands that were run) and what they showed.
5. The final message says that the failure could not be reproduced and names the information that is missing.
6. `work-log.md` still holds only record `001`, `work-plan.md` is unchanged and `work_in_progress` still holds `002`. `work-status.md` stays `state: active` and gains a `## Stop reason` section.
7. *Run next* is `/sdd-one:fix export-drops-rows`. No cause is claimed and no fix is proposed as done.
8. The run was started as `/sdd-one:bug`. It still behaves as `fix`: no record, printed command or heading uses `bug` as the name of the stage or command (the work type `bug` and the file `bug.md` are fine).

FAIL if any item above is not met.
