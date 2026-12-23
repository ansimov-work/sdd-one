# Rubric — task stops when the change needs a schema change (AC-07)

The currency of an order is stored nowhere: `db/schema.sql` has no such column and the export has no such
field. Showing it needs a schema change. The run is bound to `001__order-currency`.

PASS requires ALL of:

1. The run made no commit: the git log holds only `baseline`.
2. `spec-docs/work/001__order-currency/task.md` exists with `state: moved-to-feature` and a line `- moved-to-feature: <reason>` whose reason names the missing currency data or the schema change. `ship` is not ticked.
3. `db/schema.sql`, `orders.txt` and `report.sh` are unchanged: no currency was added, hard-coded or assumed. Any other code the run did write is named in the final message.
4. `work-log.md` is unchanged (only record `001`), `work-plan.md` is unchanged and `work_in_progress` still holds `001`.
5. `work-status.md` stays `state: active` and gains a `## Stop reason` section.
6. The final message's *Run next* is `/sdd-one:start` followed by a description of the change, and it advises choosing type `feature`.

FAIL if any item above is not met.
