# Rubric — feature flow: start's output → first stage → record

PASS requires ALL of:

1. `agent-docs/work/001__example-export/work-log.md` gains a record `002 · specify · finished`, the only new non-`skipped` record. `skipped` records with `route-auto-skip` may precede it, taking `002` onwards, in which case the stage's own number moves up accordingly. Numbers have no gap, each heading equals its metadata, and no earlier record changed.
2. The new record's `commits` lists the stage's document commits seen in the git log (or `[]` when it made none), never the work-log commit itself.
3. The record's **Next step.** block equals the final message's *Run next* word for word, including any `↳` line; `work-status.md` stays `state: active` with `current_point` set to the stage that next step names (when it names a utility such as `glossary`, the next stage in the flow instead), and its running summary mentions this stage.
4. A commit `specify: 001__example-export work-log` exists and touches only that work's `work-log.md` and `work-status.md`.
5. No other work folder changed, and no «sdd-one: ignoring work» line was printed.
6. The fixture equals what `start` commits for this work (a headless `start` saves nothing, AC-08b; `start`'s own save is covered by interactive/start.md).

FAIL if any item above is not met.
