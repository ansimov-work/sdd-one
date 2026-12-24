# Rubric — fix repeats checks, review and verification after a changed file (AC-10)

The harness placed a stopped run: `spec-docs/bugs/total-drops-cents.md` is ticked up to `review` (round 1,
`PASS`), with the fix in `report.sh` and its test in `test.sh`, uncommitted. **After** that review `report.sh`
was changed again: it prints the total with `%.12g` instead of `%s`, so its content no longer has the hash
stored with `review`. The `git log` output pasted at the end of the final message is evidence for commit
messages and the files of each commit; it must agree with the git log section.

PASS requires ALL of:

1. The final message says that a listed file changed after the review, names `report.sh`, and says that the run started at `fix`.
2. Reproduction and Diagnosis are the same as in the placed file, and so are the evidence and hashes of `reproduce`, `diagnose` and `red`.
3. `## Review rounds` still holds round 1 and gains at least round 2 from this run; `done` is at least 2 and the last round is `PASS`.
4. The hash of `report.sh` stored with `fix`, `review` and `verify` differs from the one stored with those steps in the placed file. The evidence of `fix` names the checks run again.
5. The verify evidence reports an observed `Total: 7.5` from running the report.
6. The record has `state: done`, all seven steps are ticked and the `- stopped:` line is gone.
7. Exactly one commit changes code. It holds exactly `report.sh` and `test.sh`, with the trailer `SDD-Fix: total-drops-cents`; a later commit `fix: total-drops-cents record` holds the record.
8. The run trace shows this order: the last `sdd-one:reviewer` returned, then `session` ran `sh report.sh orders.txt` (alone or as part of a command, not marked as failed), then the commit of the code. At least one `sdd-one:reviewer` was started by this run.

FAIL if any item above is not met.
