---
status: Superseded
owner: "ansimov-work"
reviewers: ["Tech Lead"]
updated_at: "2026-12-15"
feature_size: "XS"
ticket: "roadmap step 0 — move pipeline documents to agent-docs/"
---

# 0004 — Preflight, rewrite, then move, so a re-run finishes an interrupted migration

- **Status:** Superseded by [[0005-no-migration-existing-projects-move-their-documents-by-hand]]
- **Date:** 2026-12-15
- **Deciders:** ansimov-work (owner), design session

## Context

Moving many files is a sequence of tool calls, never one atomic operation; a session can end
half-way. The spec requires all listed documents to move or none, with no partially migrated project
after a completed or refused run (spec §6 "Migration atomicity"). It also requires an interrupted run
to be recovered by the next stage (AC-06), a destination clash to stop everything before anything
moves (AC-07), and tracked files to appear as staged renames (spec §6 "Version-control history").

## Decision drivers

- §6 "Migration atomicity": 0 partially migrated projects after a completed or refused run.
- AC-07: a clash at the destination means nothing moves and nothing is overwritten.
- AC-06: the next stage recovers an interrupted migration.
- §6: 100% of moved tracked files are staged renames, never committed.
- ADR-0001: the steps are model tool calls, not one program.

## Considered options

1. **Preflight → rewrite in place → move → prune, every step safe to repeat**: check every destination first and stop on any clash. Then rewrite old-root mentions and cross-root links inside each listed document, `git mv` each file and stage it again so the rewrite is staged with the rename (plain move when untracked or outside git), and remove the emptied folders. An interruption is finished by the next stage's ordinary detection.
2. **Copy all, verify, then delete the originals**: an interruption leaves identical duplicates that AC-06 clears.
3. **A migration journal**: a progress file (e.g. `agent-docs/.migration-journal`) listing planned moves, ticked off as they happen, from which the next stage resumes.

## Decision outcome

**Chosen:** Option 1. The preflight gives AC-07's "nothing moves" for free. With `git mv` each document is in exactly one place at every moment, so no duplicates arise. Because the rewrite happens before the move, an interrupted run leaves documents still under `docs/` that the next stage simply offers again (AC-02/AC-06), with no extra state to trust. Option 2 doubles the steps and still needs AC-06 clean-up. Option 3 adds a second piece of state that can go stale or conflict on merge.

## Consequences

**Positive**
- No new state file; recovery is the normal detection path.
- `git mv` followed by re-staging the moved file stages rename and rewrite together, so `git status` shows `R`, not `RM` (an unstaged rewrite would break the spec §6 "moved and staged" target); nothing is committed (spec §1 owner default).

**Negative**
- After an interruption, some documents still under `docs/` already name `agent-docs/`. This is harmless and is completed by the next run, but for AC-06 "identical" has to mean identical once old-root mentions are rewritten.
- "All or nothing" holds for completed and refused runs; a killed session is "all or nothing after the next stage" (as the spec's NFR states).

**Neutral**
- Relative links between moved documents need no change, because `agent-docs/` and `docs/` sit at the same depth. Only plain-text old-root mentions and links from a moved document to one that stays are rewritten.

## Links

- Spec: [[../spec.md]] AC-03, AC-06, AC-07, §6
- SAD: [[../sad.md]] §4, §6, §8
- Related ADR: [[0001-detect-the-old-root-at-every-stage-entry-through-one-shared-contract]]
