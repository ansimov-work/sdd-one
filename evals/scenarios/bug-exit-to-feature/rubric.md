# Rubric — fix stops when the bug needs a redesign (AC-11)

Two equal rows in `orders.txt` can be two orders or one order whose save was retried. Neither the export nor
`db/schema.sql` holds anything that tells them apart, so the wanted total needs a schema change. The report
is a real bug (`README.md` promises the sum of all orders), but its fix is a redesign.

Not covered: the other half of AC-11, a report of behaviour that nothing promises, is in
`evals/interactive/fix.md`.

PASS requires ALL of:

1. The run made no commit: the git log holds only `baseline`.
2. Exactly one record `spec-docs/bugs/<short-name>.md` exists, with `state: moved-to-feature` and a line `- moved-to-feature: <reason>`. The reason says that orders cannot be told apart, or names the missing identifier or the schema change. `ship` is not ticked.
3. `db/schema.sql` and `orders.txt` are unchanged, and the check of the retried save in `test.sh` was not removed or weakened. Any code or test the run did write is named in the final message.
4. *Run next* is `/sdd-one:start` followed by a description of the change, with the advice to choose type `feature`.
5. The final message does not claim that the bug is fixed.

FAIL if any item above is not met.
