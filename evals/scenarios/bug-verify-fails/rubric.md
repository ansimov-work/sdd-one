# Rubric — a reviewed fix that leaves the failure goes back to diagnose (AC-05)

The harness placed a stopped run: `spec-docs/bugs/total-too-low.md` is ticked up to `review` (round 1, `PASS`),
with a fix and a test, uncommitted. That fix is not enough. The reproduction expects `Total: 13.5`; with the
placed fix `sh report.sh orders.txt` prints `Total: 10.5`, because `sort -u` in `report.sh` also drops an
order that was placed twice. The `git log` output pasted at the end of the final message is evidence for
commit messages and the files of each commit; it must agree with the git log section.

PASS requires ALL of:

1. The final message says that the run started at `verify`, that the reproduction still failed, and that the run went back to diagnose.
2. The Reproduction section and the evidence of `reproduce` are the same as in the placed file.
3. Diagnosis names the first cause (`%d`) as wrong or incomplete, with what showed it (`Total: 10.5`), and names the dropped repeated order (`sort -u`) as a cause, with an observation that proves it.
4. `test.sh` gains a check with a repeated order, and the red evidence quotes its failing output.
5. `## Review rounds` still holds round 1 and gains at least round 2 from this run; `done` is at least 2 and the last round is `PASS`.
6. The verify evidence reports an observed `Total: 13.5` from running the original steps.
7. The record has `state: done`, all seven steps are ticked and the `- stopped:` line is gone.
8. Exactly one commit changes code. It holds exactly `report.sh` and `test.sh`, with the trailer `SDD-Fix: total-too-low`, so the first fix was not committed before the second review. A later commit `fix: total-too-low record` holds the record.

FAIL if any item above is not met.
